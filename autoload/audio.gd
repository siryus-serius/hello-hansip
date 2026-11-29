extends Node
## Autoload "Audio": musik latar + efek suara.
## Pakai: Audio.putar_musik("gameplay") · Audio.putar_sfx("ui_klik") · Audio.stop_musik()
## Semua tombol (BaseButton) otomatis dapat suara hover & klik. Untuk mematikan di satu tombol:
## tombol.set_meta("tanpa_suara", true)

const MUSIK: Dictionary = {
	"menu": "res://assets/audio/musik/menu_utama.wav",
	"gameplay": "res://assets/audio/musik/gameplay.wav",
	"game_over": "res://assets/audio/musik/game_over.wav",
}
const SFX: Dictionary = {
	"ui_hover": "res://assets/audio/sfx/ui_hover.mp3",
	"ui_klik": "res://assets/audio/sfx/ui_klik.mp3",
	"laporan_warga": "res://assets/audio/sfx/laporan_warga.mp3",
	"dispatch_laporan": "res://assets/audio/sfx/dispatch_laporan.mp3",
	"dispatch_berangkat": "res://assets/audio/sfx/dispatch_berangkat.mp3",
	"dispatch_berhasil": "res://assets/audio/sfx/dispatch_berhasil.mp3",
	"dispatch_gagal": "res://assets/audio/sfx/dispatch_gagal.mp3",
	"kentongan": "res://assets/audio/sfx/kentongan.mp3",
}
const JEDA_KETUKAN: float = 0.55          # detik antar pukulan kentongan

# --- tuning (dB) ---
const VOLUME_MUSIK_DB: float = -8.0
const VOLUME_SFX_DB: float = 0.0
const VOLUME_HOVER_DB: float = -10.0      # hover lebih pelan dari klik
const DURASI_FADE: float = 1.0            # detik, saat ganti/stop musik
const JEDA_HOVER: float = 0.05            # detik minimal antar suara hover (anti-spam)
const JUMLAH_PEMUTAR_SFX: int = 8         # SFX yang bisa bunyi bersamaan
const SFX_LAPORAN_HANYA_1X: bool = true   # GDD v0.7: di 2x/4x laporan diam (prank)

const BUS_MUSIK: String = "Musik"
const BUS_SFX: String = "SFX"

var _musik: AudioStreamPlayer
var _musik_aktif: String = ""
var _tween_musik: Tween
var _pemutar_sfx: Array[AudioStreamPlayer] = []
var _cache: Dictionary = {}
var _hover_terakhir: float = -1.0
var _senyap: bool = false   # headless (uji/CI): tidak memutar apa pun, cegah "resources still in use"


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_senyap = DisplayServer.get_name() == "headless"
	_buat_bus(BUS_MUSIK)
	_buat_bus(BUS_SFX)
	Pengaturan.terapkan_semua.call_deferred()   # volume, layar, FPS, dll (setelah bus dibuat)
	_musik = AudioStreamPlayer.new()
	_musik.bus = BUS_MUSIK
	_musik.volume_db = VOLUME_MUSIK_DB
	_musik.finished.connect(_musik.play)   # loop
	add_child(_musik)
	for i in JUMLAH_PEMUTAR_SFX:
		var p: AudioStreamPlayer = AudioStreamPlayer.new()
		p.bus = BUS_SFX
		add_child(p)
		_pemutar_sfx.append(p)
	get_tree().node_added.connect(_saat_node_ditambah)
	_sambung_gamestate()


## Pengaturan "bisu saat jendela tidak aktif".
func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and bool(Pengaturan.ambil("bisu_latar")):
		AudioServer.set_bus_mute(0, true)
	elif what == NOTIFICATION_APPLICATION_FOCUS_IN:
		AudioServer.set_bus_mute(0, float(Pengaturan.ambil("volume_master")) <= 0.0)


func _exit_tree() -> void:
	# Lepas stream saat game ditutup agar tidak ada "resources still in use at exit".
	if _tween_musik and _tween_musik.is_valid():
		_tween_musik.kill()
	_tween_musik = null
	_musik.stop()
	_musik.stream = null
	for p in _pemutar_sfx:
		p.stop()
		p.stream = null
	_cache.clear()


# ---------------------------------------------------------------- musik

func putar_musik(nama: String) -> void:
	if _senyap or (nama == _musik_aktif and _musik.playing):
		return
	var stream: AudioStream = _muat(MUSIK.get(nama, ""))
	if stream == null:
		push_warning("Audio: musik '%s' tidak ditemukan." % nama)
		return
	_musik_aktif = nama
	_ganti_tween()
	if _musik.playing:
		_tween_musik.tween_property(_musik, "volume_db", -40.0, DURASI_FADE * 0.5)
	_tween_musik.tween_callback(func() -> void:
		_musik.stream = stream
		_musik.volume_db = -40.0
		_musik.play())
	_tween_musik.tween_property(_musik, "volume_db", VOLUME_MUSIK_DB, DURASI_FADE * 0.5)


func stop_musik() -> void:
	_musik_aktif = ""
	if not _musik.playing:
		return
	_ganti_tween()
	_tween_musik.tween_property(_musik, "volume_db", -40.0, DURASI_FADE)
	_tween_musik.tween_callback(_musik.stop)


# ---------------------------------------------------------------- sfx

func putar_sfx(nama: String, volume_db: float = VOLUME_SFX_DB) -> void:
	if _senyap:
		return
	var stream: AudioStream = _muat(SFX.get(nama, ""))
	if stream == null:
		push_warning("Audio: sfx '%s' tidak ditemukan." % nama)
		return
	var p: AudioStreamPlayer = _pemutar_bebas()
	p.stream = stream
	p.volume_db = volume_db
	p.play()


## Volume bus 0..1 (dibaca menu Pengaturan).
func get_volume(bus: String) -> float:
	var i: int = AudioServer.get_bus_index(bus)
	if i < 0 or AudioServer.is_bus_mute(i):
		return 0.0
	return db_to_linear(AudioServer.get_bus_volume_db(i))


## Atur volume bus (0..1). Penyimpanan ke Simpanan dilakukan pemanggil (menu Pengaturan).
func set_volume(bus: String, nilai: float) -> void:
	var i: int = AudioServer.get_bus_index(bus)
	if i < 0:
		return
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(nilai, 0.0001)))
	AudioServer.set_bus_mute(i, nilai <= 0.0)


# ---------------------------------------------------------------- tombol UI otomatis

func _saat_node_ditambah(n: Node) -> void:
	if n is BaseButton:
		var b: BaseButton = n
		if not b.mouse_entered.is_connected(_hover_tombol):
			b.mouse_entered.connect(_hover_tombol.bind(b))
			b.pressed.connect(_klik_tombol.bind(b))


func _hover_tombol(b: BaseButton) -> void:
	if b.disabled or b.has_meta("tanpa_suara"):
		return
	var sekarang: float = Time.get_ticks_msec() / 1000.0
	if sekarang - _hover_terakhir < JEDA_HOVER:
		return
	_hover_terakhir = sekarang
	putar_sfx("ui_hover", VOLUME_HOVER_DB)


func _klik_tombol(b: BaseButton) -> void:
	if not b.has_meta("tanpa_suara"):
		putar_sfx("ui_klik")


# ---------------------------------------------------------------- kejadian game

func _sambung_gamestate() -> void:
	var gs: Node = get_node_or_null("/root/GameState")
	if gs == null:
		return
	gs.laporan_baru.connect(_saat_laporan_baru)
	gs.laporan_dikirim.connect(_saat_laporan_dikirim)
	gs.laporan_ditutup.connect(_saat_laporan_ditutup)
	gs.misi_baru.connect(func(_l: Laporan) -> void: putar_sfx("dispatch_laporan"))
	gs.ketuk_tiang.connect(_saat_ketuk_tiang)


## Kentongan dipukul `jumlah` kali berurutan.
func _saat_ketuk_tiang(jumlah: int) -> void:
	for i in jumlah:
		putar_sfx("kentongan")
		await get_tree().create_timer(JEDA_KETUKAN).timeout


func _saat_laporan_baru(l: Laporan) -> void:
	if SFX_LAPORAN_HANYA_1X and GameState.kecepatan > 1:
		return
	putar_sfx("laporan_warga" if l.sumber == Laporan.Sumber.WARGA else "dispatch_laporan")


func _saat_laporan_dikirim(_l: Laporan) -> void:
	putar_sfx("dispatch_berangkat")


func _saat_laporan_ditutup(l: Laporan, berhasil: bool) -> void:
	if l.palsu:
		return
	putar_sfx("dispatch_berhasil" if berhasil else "dispatch_gagal")


# ---------------------------------------------------------------- bantu

func _muat(path: String) -> AudioStream:
	if path.is_empty():
		return null
	if not _cache.has(path):
		_cache[path] = load(path) if ResourceLoader.exists(path) else null
	return _cache[path]


func _pemutar_bebas() -> AudioStreamPlayer:
	for p in _pemutar_sfx:
		if not p.playing:
			return p
	return _pemutar_sfx[0]   # semua sibuk: timpa yang pertama


func _ganti_tween() -> void:
	if _tween_musik and _tween_musik.is_valid():
		_tween_musik.kill()
	_tween_musik = create_tween()


func _buat_bus(nama: String) -> void:
	if AudioServer.get_bus_index(nama) >= 0:
		return
	AudioServer.add_bus()
	var i: int = AudioServer.bus_count - 1
	AudioServer.set_bus_name(i, nama)
	AudioServer.set_bus_send(i, "Master")
