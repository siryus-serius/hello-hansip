extends Node2D
## Peta desa mode Kades (GDD v1.6). Jalan berupa kurva (jalan desa + gang), rumah berjajar rapat
## di pinggir jalan (ditempatkan otomatis), empang berbentuk bebas, pohon makin rapat ke pinggir,
## warga berjalan di jalan. Argumen uji (setelah "--"): --jam=22  --screenshot=C:/path/x.png  --zoom=1

const UKURAN_PETA: Vector2 = Vector2(2400, 1600)
# Seed peta ada di GameState.biji_dunia (acak tiap start; kunci dengan argumen --seed=N).

const TEX_RUMPUT: Texture2D = preload("res://assets/tanah/desa/rumput.png")
const TEX_JALAN: Texture2D = preload("res://assets/jalan/tanah_lurus.png")
const TEX_LAMPU: Texture2D = preload("res://assets/properti/lampu_jalan.png")
const SHADER_AIR: Shader = preload("res://assets/shader/pixel_water.gdshader")
const SCRIPT_WARGA: GDScript = preload("res://scripts/desa/warga.gd")
const SCRIPT_TUTORIAL: GDScript = preload("res://scripts/ui/tutorial.gd")

# Jalan grid lurus (kotak-kotak). Indeks 0 = jalan desa utama, sisanya gang. Ujung di luar peta = tembus.
const JALAN: Array[Dictionary] = [
	{"lebar": 64.0, "titik": [Vector2(-40, 800), Vector2(2440, 800)]},
	{"lebar": 44.0, "titik": [Vector2(200, 400), Vector2(2200, 400)]},
	{"lebar": 44.0, "titik": [Vector2(200, 1200), Vector2(2200, 1200)]},
	{"lebar": 44.0, "titik": [Vector2(600, -40), Vector2(600, 1200)]},
	{"lebar": 44.0, "titik": [Vector2(1200, 400), Vector2(1200, 1640)]},
	{"lebar": 44.0, "titik": [Vector2(1800, -40), Vector2(1800, 1640)]},
	{"lebar": 36.0, "titik": [Vector2(300, 800), Vector2(300, 1450)]},
	{"lebar": 36.0, "titik": [Vector2(900, 1200), Vector2(900, 1500)]},
	{"lebar": 36.0, "titik": [Vector2(2100, 400), Vector2(2100, 800)]},
]
const BAKE_JALAN: float = 8.0
const NAMA_JALAN: Array[String] = ["Jalan Desa", "Gang Mawar", "Gang Melati", "Gang Kenanga", "Gang Anggrek", "Gang Dahlia", "Gang Kamboja", "Gang Seroja", "Gang Teratai"]
const WARNA_TENGAH_JALAN: Color = Color("8f563b")
const TEBAL_TEPI_JALAN: float = 0.1   # bagian lebar jalan yang berupa garis tepi (dari tekstur)

# Penanda laporan di peta
const TEX_PENANDA: Texture2D = preload("res://assets/ui/notif/maling.png")
const TINGGI_PENANDA: float = 40.0
const WARNA_PERKIRAAN: Color = Color(1.0, 0.55, 0.3, 0.8)
const MODE_DISPATCH: int = 100
const MODE_SIANG: int = 200                # + indeks RT
const WARNA_TEKS_UANG: Color = Color("ffe066")
const UKURAN_TEKS_UANG: int = 18
const LAMA_TEKS_UANG: float = 2.0          # detik nyata
const JARAK_NAIK_TEKS_UANG: float = 40.0
const SEBARAN_SIANG: Vector2 = Vector2(48.0, 34.0)   # hansip siang bersantai di sekitar pos
const KOTAK_KLIK_HANSIP: Rect2 = Rect2(-14.0, -36.0, 28.0, 40.0)   # relatif ke kaki sosok
const WARNA_PENANDA_MISI: Color = Color(1.0, 0.85, 0.35)   # penanda misi Balai Desa (kuning)
const WARNA_KABUT: Color = Color(0.04, 0.05, 0.09, 0.62)   # wilayah yang belum terbuka
const WARNA_TEPI_KABUT: Color = Color(1.0, 0.82, 0.4, 0.9)
# Massa protes di depan balai (misi gagal)
const TEX_EMOTE_MARAH: Texture2D = preload("res://assets/ui/emote/angry.png")
const MASSA_PER_BARIS: int = 8
const MASSA_JARAK: float = 18.0          # jarak antar orang dalam baris
const MASSA_JARAK_BARIS: float = 14.0
const MASSA_DEPAN: float = 14.0          # jarak baris pertama dari tapak balai (ke arah jalan)
const KEC_MASSA: float = 40.0            # px per detik (× kecepatan game)

# Empang (bentuk bebas)
const EMPANG_PUSAT: Vector2 = Vector2(1500, 1430)
const EMPANG_RADIUS: Vector2 = Vector2(190, 110)
const EMPANG_TITIK: int = 28
const TEPI_EMPANG: float = 1.12

# Bangunan tetap: [tekstur, jalan, x_kira2, sisi (-1 utara/kiri, 1 selatan/kanan), skala]
const BANGUNAN_TETAP: Array = [
	["bangunan/balai_desa", 0, 960.0, -1, 2.0],
	["bangunan/pos_hansip", 0, 1100.0, 1, 1.0],
	["properti/bangku_1", 0, 1080.0, -1, 0.5],
	["properti/tempat_sampah", 0, 850.0, -1, 0.5],
]

# Rumah berjajar + pekarangan
const VARIAN_RUMAH: Array[int] = [1, 2, 3, 4, 5, 6]   # 7 & 8 (gaya kota) untuk status Maju
const JARAK_RUMAH_MIN: float = 2.0
const JARAK_RUMAH_MAX: float = 12.0
const PELUANG_KEBUN_KOSONG: float = 0.1
const PELUANG_BARIS_KEDUA: float = 0.6
const JARAK_BARIS_KEDUA: float = 70.0
const JARAK_DARI_JALAN: float = 4.0
const BAGIAN_ALAS: float = 0.62      # bagian bawah sprite yang dianggap tapak (atap boleh tumpang)
const JAUH_MAKS_DARI_JALAN: float = 140.0
const PEKARANGAN_SAMPING: float = 8.0
const PEKARANGAN_DEPAN: float = 12.0
const LEBAR_GERBANG: float = 18.0
const PELUANG_PAGAR_SEMAK: float = 0.45
const TEX_PAGAR_H: Texture2D = preload("res://assets/properti/pagar_1.png")
const TEX_PAGAR_V: Texture2D = preload("res://assets/properti/pagar_v.png")
const TEX_SEMAK_H: Texture2D = preload("res://assets/properti/semak_h.png")
const TEX_SEMAK_V: Texture2D = preload("res://assets/properti/semak_v.png")

# Pemancingan di empang (GDD §6.2 healing mancing, §21 usaha pemancingan)
const SCRIPT_PEMANCING: GDScript = preload("res://scripts/desa/pemancing.gd")
const TEX_DERMAGA: Texture2D = preload("res://assets/properti/dermaga.png")
const SUDUT_DERMAGA: float = -PI / 2.0                       # utara
const SUDUT_PEMANCING_TEPI: Array[float] = [PI, 0.15, PI * 0.7]   # barat, timur, barat daya

const JARAK_LAMPU: float = 300.0
# Lahan pos kamling untuk RT yang belum punya pos: {indeks RT: [jalan, x, sisi]}
# Lahan calon pos kamling (disisihkan sejak awal agar tidak ditempati rumah): [jalan, x, sisi].
# Disusun agar tiap RT di semua pembagian (2/4/6 RT) punya minimal satu lahan.
const POS_KANDIDAT: Array = [[1, 400.0, -1], [1, 1000.0, 1], [1, 2000.0, -1], [2, 500.0, -1], [2, 2000.0, -1], [0, 1650.0, -1]]
const TEX_CCTV: Texture2D = preload("res://assets/properti/cctv.png")
const TEX_KENDARAAN: Dictionary[String, Texture2D] = {
	"Onthel": preload("res://assets/kendaraan/onthel.png"),
	"Motor Bebek": preload("res://assets/kendaraan/motor_bebek.png"),
	"Motor Trail": preload("res://assets/kendaraan/motor_trail.png"),
}
const JARAK_MENEPI: float = 70.0          # warga dalam radius ini menepi saat kendaraan lewat
const SCRIPT_MALING: GDScript = preload("res://scripts/desa/sosok_maling.gd")
const OFFSET_MALING: Vector2 = Vector2(34.0, 12.0)   # di pekarangan samping depan rumah
# Ujung jalan yang tembus ke luar desa (tempat maling kabur)
const JALAN_KELUAR: Array[Vector2] = [Vector2(0, 800), Vector2(2400, 800), Vector2(600, 0), Vector2(1800, 0), Vector2(1200, 1600), Vector2(1800, 1600)]
const WARNA_LAMPU_SURYA: Color = Color(0.75, 0.9, 1.0)
const PERCOBAAN_LAMPU_BARU: int = 60
const ENERGI_TEPLOK: float = 0.45
const WARNA_MALAM_PADAM: Color = Color(0.07, 0.08, 0.17)
const POHON_DIPAKAI: Array[int] = [1, 4, 8, 9, 12]   # tanpa cemara (06, 07) & pohon raksasa (05)
const PERCOBAAN_POHON: int = 1400
const JARAK_POHON_PENUH: float = 260.0   # makin jauh dari jalan, makin rapat (kebun)
const JUMLAH_DETAIL_RUMPUT: int = 420

# Warga
const JUMLAH_NPC_SHEET: int = 15
const WARGA_SIANG: int = 34
const WARGA_MALAM: int = 4
const SELANG_ATUR_WARGA: float = 0.7

# Siang/malam
const WARNA_MALAM: Color = Color(0.13, 0.15, 0.3)
const RADIUS_LAMPU: float = 1.6
const ENERGI_LAMPU: float = 0.9

@onready var tanah: Node2D = $Tanah
@onready var jalan_node: Node2D = $Jalan
@onready var objek: Node2D = $Objek
@onready var cahaya_malam: CanvasModulate = $CahayaMalam
@onready var kamera: Camera2D = $Kamera
@onready var hud: CanvasLayer = get_node_or_null("HUD")

var _hansip_kursor: Hansip = null   # hansip di bawah kursor (hover)

var _kurva: Array[Curve2D] = []
var _titik_jalan: Dictionary[Vector2i, Array] = {}   # grid 64 px → [[titik, setengah_lebar], ...]
var _tapak: Array[Rect2] = []                         # tapak bangunan/pohon (anti tumpang)
var _poligon_empang: PackedVector2Array
var _gradasi_langit: Gradient
var _lampu: Array[PointLight2D] = []
var _lampu_jenis: Array[String] = []               # "jalan", "surya", "bangunan" (per lampu)
var _pos_cadangan: Array[Vector2] = []             # lahan yang disisihkan untuk pos baru
var _cadang_terakhir: Vector2
var _label_usaha: Dictionary = {}                  # id usaha → Label di peta
var _area: Rect2 = GameState.WILAYAH_TERBUKA[1]     # wilayah yang rumah & lampunya sudah terdaftar
var _rumah_terkunci: Array[Dictionary] = []         # {pos, tempat} di wilayah berkabut
var _lampu_terkunci: Array[Vector2] = []
var _kabut: Node2D
var _area_kabut: Rect2                              # area terang yang sedang digambar (dianimasikan)
var _graf: AStar2D
var _ikuti_hansip: bool = false   # uji: kamera mengikuti hansip pertama
var _sosok_maling: Dictionary = {}   # Laporan → sosok maling di peta
var _simpul_ruas: Array = []                       # per ruas jalan: id simpul berurutan
var _warga: Array[Node2D] = []
var _tex_npc: Array[Texture2D] = []
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _timer_warga: float = 0.0
var _posisi_pos: Vector2 = Vector2.ZERO
var _posisi_balai: Vector2 = Vector2.ZERO
var _massa: Array[Node2D] = []          # warga protes di depan balai
var _massa_tujuan: Array[Vector2] = []
var _sosok_hansip: Dictionary[Hansip, Node2D] = {}
var _tugas_tampil: Dictionary[Hansip, int] = {}
var _malam_tampil: bool = false
var _penanda: Dictionary[Laporan, Node2D] = {}
var _lapisan_penanda: CanvasLayer
var _nomor_rumah: Array[int] = []
var _path_screenshot: String = ""
var _frame: int = 0
var _frame_screenshot: int = 90   # --tunggu=N (frame) sebelum screenshot


func _ready() -> void:
	_rng.seed = GameState.biji_dunia
	seed(GameState.biji_dunia)
	_nomor_rumah.resize(JALAN.size())
	_nomor_rumah.fill(0)
	Audio.putar_musik("gameplay")
	_baca_argumen()
	_buat_tanah()
	_buat_jalan()
	_buat_empang()
	_buat_pemancingan()
	for b in BANGUNAN_TETAP:
		if _tempel_di_jalan("res://assets/%s.png" % b[0], int(b[1]), float(b[2]), int(b[3]), float(b[4])):
			var terpasang: Vector2 = (objek.get_child(objek.get_child_count() - 1) as Node2D).position
			if b[0] == "bangunan/pos_hansip":
				_posisi_pos = terpasang
			elif b[0] == "bangunan/balai_desa":
				_posisi_balai = terpasang
	GameState.rt[0].posisi_pos = _posisi_pos
	for c: Array in POS_KANDIDAT:
		var j: int = c[0]
		var y_jalan: float = (JALAN[j]["titik"][0] as Vector2).y
		var d: float = _kurva[j].get_closest_offset(Vector2(float(c[1]), y_jalan))
		if _coba_pasang("res://assets/bangunan/pos_hansip.png", _kurva[j], d, int(c[2]), 1.0, j, false, 0.0, true) > 0.0:
			_pos_cadangan.append(_cadang_terakhir)
	GameState.penempat_pos = _pasang_pos
	GameState.penempat_lampu = _pasang_lampu_baru
	GameState.penempat_cctv = _pasang_cctv
	_bangun_graf_jalan()
	GameState.penentu_rute = _rute
	_buat_lampu_jalan()
	_buat_rumah()
	_buat_pohon()
	_buat_detail_rumput()
	# Game dimuat: kembalikan state + bangunan buatan pemain. Game baru: catat jumlah lampu bawaan.
	if GameState.ada_muatan():
		GameState.terapkan_muatan(_pasang_pos_di, _pasang_lampu_di)
	else:
		GameState.jumlah_lampu_awal = GameState.jumlah_lampu()
	_buat_kabut()
	_terapkan_wilayah(false)   # game dimuat: buka wilayah sesuai level Balai tersimpan
	GameState.wilayah_meluas.connect(_terapkan_wilayah.bind(true))
	# Guncangan layar: kebakaran masuk, laporan/misi gagal.
	GameState.misi_baru.connect(func(l: Laporan) -> void:
		if l.misi == "kebakaran":
			kamera.call("guncang", 8.0, 0.5))
	GameState.laporan_ditutup.connect(func(_l: Laporan, berhasil: bool) -> void:
		if not berhasil:
			kamera.call("guncang", 5.0, 0.3))
	for i in JUMLAH_NPC_SHEET:
		_tex_npc.append(load("res://assets/karakter/npc/npc_%02d.png" % (i + 1)))
	_buat_gradasi_langit()
	kamera.ukuran_peta = UKURAN_PETA
	kamera.position = Vector2(1000, 720)
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--kamera="):
			var xy: PackedStringArray = arg.trim_prefix("--kamera=").split(",")
			kamera.position = Vector2(float(xy[0]), float(xy[1]))
	for h in GameState.hansip:
		h.posisi = GameState.rt[h.rt].pusat()
	_lapisan_penanda = CanvasLayer.new()
	_lapisan_penanda.layer = 1
	_lapisan_penanda.follow_viewport_enabled = true
	add_child(_lapisan_penanda)
	GameState.waktu_berubah.connect(_perbarui_langit)
	GameState.hansip_berubah.connect(_atur_hansip)
	GameState.laporan_berubah.connect(_atur_penanda)
	GameState.listrik_berubah.connect(func(_p: bool) -> void: _perbarui_langit())
	GameState.warga_berubah.connect(_atur_label_usaha)
	GameState.laporan_baru.connect(_maling_muncul)
	GameState.laporan_berubah.connect(_maling_terlihat)
	GameState.laporan_ditutup.connect(_maling_selesai)
	GameState.bonus_uang.connect(_teks_uang_melayang)
	GameState.rt_berubah.connect(_atur_hansip)
	_perbarui_langit()
	_atur_jumlah_warga(true)
	_atur_hansip()
	if OS.get_cmdline_user_args().has("--padam"):
		GameState._durasi_padam = 120.0
		GameState._mulai_padam.call_deferred()
	if OS.get_cmdline_user_args().has("--laporan"):
		GameState._buat_laporan.call_deferred("Maling Jemuran", GameState.lokasi_rumah[5], 70.0, Laporan.Sumber.WARGA, false)
	if OS.get_cmdline_user_args().has("--profil"):   # uji: buka profil hansip pertama & arahkan kamera
		(func() -> void:
			var h: Hansip = GameState.hansip[0]
			if _sosok_hansip.has(h):
				kamera.position = _sosok_hansip[h].position
			hud.call("tampilkan_profil", h)).call_deferred()
	if OS.get_cmdline_user_args().has("--uji-lv4"):
		_uji_lv4.call_deferred()
	# Tutorial sekali saja: diminta menu "Main Baru" (atau paksa dengan --tutorial).
	if GameState.tutorial_diminta or OS.get_cmdline_user_args().has("--tutorial"):
		var tut: CanvasLayer = CanvasLayer.new()
		tut.set_script(SCRIPT_TUTORIAL)
		tut.set("hud", $HUD)
		add_child(tut)


## Uji visual: desa Lv4 berstatus Maju, beberapa usaha/CCTV/kendaraan, satu hansip dikirim naik motor.
func _uji_lv4() -> void:
	var gs: Node = GameState
	gs.set_kecepatan(2)   # tanpa jeda otomatis laporan
	_ikuti_hansip = OS.get_cmdline_user_args().has("--ikuti")
	gs.jumlah_kk = 620
	gs.kepercayaan = 70.0
	gs.anggaran_pembangunan = 5000000
	for nama: String in ["Warung Kopi", "Konter Pulsa", "Toko Kelontong", "Bengkel Motor"]:
		gs.pengajuan_usaha.append({"nama": nama, "tingkat": gs.JENIS_USAHA[nama]["tingkat"], "sampai": 99})
		gs.setujui_usaha(gs.pengajuan_usaha.back())
	gs._cek_status([] as Array[String])
	gs.level_balai = 4
	gs.beli_kendaraan("Motor Bebek")
	gs.beli_kendaraan("Onthel")
	gs.beli_perangkat("NVR")
	gs.beli_cctv("IP HD", 0)
	gs.beli_cctv("Analog", 1)
	gs.beli_genset("Panel Surya")
	gs.pasang_lampu(0, true)
	gs.bangunan_berubah.emit()
	var l: Laporan = gs._buat_laporan("Maling Ayam", gs.lokasi_rumah[40], 90.0, Laporan.Sumber.CCTV, false)
	var d: Array[Hansip] = [gs.hansip[0]]
	gs.kirim(l, d)
	if OS.get_cmdline_user_args().has("--lihat-maling"):
		kamera.position = l.lokasi
	for i in 30:
		_munculkan_warga()


func _process(delta: float) -> void:
	_timer_warga -= delta
	if _timer_warga <= 0.0:
		_timer_warga = SELANG_ATUR_WARGA
		_atur_jumlah_warga(false)
		_atur_massa()
		if GameState.is_malam() != _malam_tampil:
			_atur_hansip()
	_sinkron_hansip()
	_perbarui_sorot()
	_gerakkan_massa(delta * float(GameState.kecepatan))
	if _ikuti_hansip:
		kamera.position = GameState.hansip[0].posisi
	for l: Laporan in _penanda:
		var lbl: Label = _penanda[l].get_node("Waktu")
		lbl.text = tr("%d mnt") % maxi(int(l.sisa_menit), 0) if l.status == Laporan.Status.MASUK else l.teks_status()
	if not _path_screenshot.is_empty():
		_frame += 1
		if _frame == _frame_screenshot:
			get_viewport().get_texture().get_image().save_png(_path_screenshot)
			get_tree().quit()


func _baca_argumen() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--jam="):
			GameState.menit = float(arg.trim_prefix("--jam=")) * 60.0
			GameState.waktu_berubah.emit.call_deferred()
		elif arg.begins_with("--misi="):   # uji: --misi=selokan|maling|gaduh|atap|makan|kebakaran
			GameState.buat_misi.call_deferred(arg.trim_prefix("--misi="))
		elif arg.begins_with("--tunggu="):
			_frame_screenshot = int(arg.trim_prefix("--tunggu="))
		elif arg.begins_with("--massa="):  # uji: --massa=10 (warga protes di depan balai)
			GameState._ubah_massa.call_deferred(float(arg.trim_prefix("--massa=")))
		elif arg.begins_with("--screenshot="):
			_path_screenshot = arg.trim_prefix("--screenshot=")
		elif arg.begins_with("--zoom="):
			kamera.set("_zoom_level", int(arg.trim_prefix("--zoom=")))
			kamera.zoom = Vector2.ONE * float(arg.trim_prefix("--zoom="))


# ---------------------------------------------------------------- tanah & jalan

func _buat_tanah() -> void:
	var rumput: Sprite2D = Sprite2D.new()
	rumput.texture = TEX_RUMPUT
	rumput.centered = false
	rumput.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	rumput.region_enabled = true
	rumput.region_rect = Rect2(Vector2.ZERO, UKURAN_PETA)
	tanah.add_child(rumput)


func _buat_jalan() -> void:
	for data in JALAN:
		var kurva: Curve2D = Curve2D.new()
		kurva.bake_interval = BAKE_JALAN
		var titik: Array = data["titik"]
		for t: Vector2 in titik:
			kurva.add_point(t)
		_kurva.append(kurva)
		var setengah: float = float(data["lebar"]) / 2.0
		for p in kurva.get_baked_points():
			var sel: Vector2i = Vector2i(p / 64.0)
			if not _titik_jalan.has(sel):
				_titik_jalan[sel] = []
			_titik_jalan[sel].append([p, setengah])
	# Gang digambar dulu, jalan utama paling atas agar pertemuan jalan rapi.
	for i in range(JALAN.size() - 1, -1, -1):
		var garis: Line2D = Line2D.new()
		garis.points = _kurva[i].get_baked_points()
		garis.width = float(JALAN[i]["lebar"])
		garis.texture = TEX_JALAN
		garis.texture_mode = Line2D.LINE_TEXTURE_TILE
		garis.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		garis.joint_mode = Line2D.LINE_JOINT_SHARP
		jalan_node.add_child(garis)
	_tambal_simpang()


## Tutup garis tepi yang saling silang di perempatan/pertigaan supaya tampak menyatu.
func _tambal_simpang() -> void:
	for i in JALAN.size():
		for j in range(i + 1, JALAN.size()):
			var a: Array = JALAN[i]["titik"]
			var b: Array = JALAN[j]["titik"]
			var a_datar: bool = absf((a[1] as Vector2).y - (a[0] as Vector2).y) < 1.0
			var b_datar: bool = absf((b[1] as Vector2).y - (b[0] as Vector2).y) < 1.0
			if a_datar == b_datar:
				continue
			var p: Variant = Geometry2D.segment_intersects_segment(a[0], a[1], b[0], b[1])
			if p == null:
				continue
			var h: Array = a if a_datar else b                       # jalan horizontal
			var v: Array = b if a_datar else a                       # jalan vertikal
			var wh: float = float(JALAN[i if a_datar else j]["lebar"])
			var wv: float = float(JALAN[j if a_datar else i]["lebar"])
			var eh: float = wh * TEBAL_TEPI_JALAN
			var ev: float = wv * TEBAL_TEPI_JALAN
			var c: Vector2 = p
			var h_kiri: bool = minf((h[0] as Vector2).x, (h[1] as Vector2).x) < c.x - wv / 2.0
			var h_kanan: bool = maxf((h[0] as Vector2).x, (h[1] as Vector2).x) > c.x + wv / 2.0
			var v_atas: bool = minf((v[0] as Vector2).y, (v[1] as Vector2).y) < c.y - wh / 2.0
			var v_bawah: bool = maxf((v[0] as Vector2).y, (v[1] as Vector2).y) > c.y + wh / 2.0
			# Tepi jalan horizontal dibuka di tempat jalan vertikal masuk (atas/bawah).
			if v_atas:
				_tambal(Rect2(c.x - wv / 2.0 + ev, c.y - wh / 2.0, wv - ev * 2.0, wh / 2.0))
			if v_bawah:
				_tambal(Rect2(c.x - wv / 2.0 + ev, c.y, wv - ev * 2.0, wh / 2.0))
			# Tepi jalan vertikal dibuka di tempat jalan horizontal lewat (kiri/kanan).
			if h_kiri:
				_tambal(Rect2(c.x - wv / 2.0, c.y - wh / 2.0 + eh, wv / 2.0, wh - eh * 2.0))
			if h_kanan:
				_tambal(Rect2(c.x, c.y - wh / 2.0 + eh, wv / 2.0, wh - eh * 2.0))


func _tambal(r: Rect2) -> void:
	var tambal: ColorRect = ColorRect.new()
	tambal.color = WARNA_TENGAH_JALAN
	tambal.position = r.position.round()
	tambal.size = r.size.round()
	jalan_node.add_child(tambal)


## Graf jalan untuk rute hansip (dispatch): simpul = ujung ruas + titik simpang, sisi = potongan ruas.
func _bangun_graf_jalan() -> void:
	_graf = AStar2D.new()
	_simpul_ruas.clear()
	for i in JALAN.size():
		var a: Vector2 = JALAN[i]["titik"][0]
		var b: Vector2 = JALAN[i]["titik"][1]
		var titik: Array[Vector2] = [a.clamp(Vector2.ZERO, UKURAN_PETA), b.clamp(Vector2.ZERO, UKURAN_PETA)]
		for j in JALAN.size():
			if i == j:
				continue
			var p: Variant = Geometry2D.segment_intersects_segment(a, b, JALAN[j]["titik"][0], JALAN[j]["titik"][1])
			if p != null:
				titik.append((p as Vector2).round())
		titik.sort_custom(func(x: Vector2, y: Vector2) -> bool: return a.distance_squared_to(x) < a.distance_squared_to(y))
		var ids: Array[int] = []
		for t in titik:
			ids.append(_id_simpul(t))
		for k in range(1, ids.size()):
			if ids[k] != ids[k - 1]:
				_graf.connect_points(ids[k - 1], ids[k])
		_simpul_ruas.append(ids)


func _id_simpul(t: Vector2) -> int:
	for id in _graf.get_point_ids():
		if _graf.get_point_position(id).distance_squared_to(t) < 4.0:
			return id
	var baru: int = _graf.get_available_point_id()
	_graf.add_point(baru, t)
	return baru


## Rute lewat jalan dari a ke b: a → titik jalan terdekat → simpang-simpang → titik jalan dekat b → b.
func _rute(a: Vector2, b: Vector2) -> PackedVector2Array:
	var ja: Array = _proyeksi_jalan(a)
	var jb: Array = _proyeksi_jalan(b)
	var id_a: int = _graf.get_available_point_id()
	_graf.add_point(id_a, ja[0])
	var id_b: int = id_a + 1
	_graf.add_point(id_b, jb[0])
	for id in _simpul_ruas[ja[1]]:
		_graf.connect_points(id_a, id)
	for id in _simpul_ruas[jb[1]]:
		_graf.connect_points(id_b, id)
	if ja[1] == jb[1]:
		_graf.connect_points(id_a, id_b)
	var jalur: PackedVector2Array = _graf.get_point_path(id_a, id_b)
	_graf.remove_point(id_a)
	_graf.remove_point(id_b)
	if jalur.is_empty():
		return PackedVector2Array([b])
	jalur.append(b)
	return jalur


## [titik terdekat di jalan, indeks ruas]
func _proyeksi_jalan(p: Vector2) -> Array:
	var terbaik: Vector2 = p
	var ruas: int = 0
	var jarak: float = INF
	for i in JALAN.size():
		var q: Vector2 = Geometry2D.get_closest_point_to_segment(p, JALAN[i]["titik"][0], JALAN[i]["titik"][1])
		q = q.clamp(Vector2.ZERO, UKURAN_PETA)
		if p.distance_squared_to(q) < jarak:
			jarak = p.distance_squared_to(q)
			terbaik = q
			ruas = i
	return [terbaik, ruas]


func _bebas_dari_jalan(kotak: Rect2, jarak: float) -> bool:
	var luas: Rect2 = kotak.grow(jarak + 40.0)
	var a: Vector2i = Vector2i((luas.position / 64.0).floor())
	var b: Vector2i = Vector2i((luas.end / 64.0).floor())
	for x in range(a.x, b.x + 1):
		for y in range(a.y, b.y + 1):
			var sel: Vector2i = Vector2i(x, y)
			if not _titik_jalan.has(sel):
				continue
			for t: Array in _titik_jalan[sel]:
				if kotak.grow(float(t[1]) + jarak).has_point(t[0]):
					return false
	return true


func _jarak_ke_jalan(p: Vector2) -> float:
	var terbaik: float = INF
	var pusat: Vector2i = Vector2i(p / 64.0)
	for x in range(pusat.x - 5, pusat.x + 6):
		for y in range(pusat.y - 5, pusat.y + 6):
			var sel: Vector2i = Vector2i(x, y)
			if not _titik_jalan.has(sel):
				continue
			for t: Array in _titik_jalan[sel]:
				terbaik = minf(terbaik, p.distance_to(t[0]) - float(t[1]))
	return terbaik


func _kotak_bebas(kotak: Rect2) -> bool:
	if not Rect2(Vector2.ZERO, UKURAN_PETA).encloses(kotak):
		return false
	for t in _tapak:
		if t.intersects(kotak):
			return false
	if _poligon_empang.size() > 0:
		var r: Rect2 = Rect2(EMPANG_PUSAT - EMPANG_RADIUS * TEPI_EMPANG, EMPANG_RADIUS * 2.0 * TEPI_EMPANG).grow(10.0)
		if r.intersects(kotak):
			return false
	return true


# ---------------------------------------------------------------- empang

func _buat_empang() -> void:
	var titik: PackedVector2Array = PackedVector2Array()
	var fase_a: float = _rng.randf_range(0.0, TAU)   # bentuk empang beda tiap seed
	var fase_b: float = _rng.randf_range(0.0, TAU)
	for i in EMPANG_TITIK:
		var sudut: float = TAU * float(i) / float(EMPANG_TITIK)
		var goyang: float = 1.0 + 0.12 * sin(sudut * 3.0 + fase_a) + 0.07 * sin(sudut * 5.0 + fase_b) + _rng.randf_range(-0.03, 0.03)
		titik.append(Vector2(cos(sudut) * EMPANG_RADIUS.x, sin(sudut) * EMPANG_RADIUS.y) * goyang)
	var lumpur: Polygon2D = Polygon2D.new()
	var titik_tepi: PackedVector2Array = PackedVector2Array()
	for t in titik:
		titik_tepi.append(t * TEPI_EMPANG)
	lumpur.polygon = titik_tepi
	lumpur.color = Color(0.42, 0.32, 0.2)
	lumpur.position = EMPANG_PUSAT
	tanah.add_child(lumpur)
	var air: Polygon2D = Polygon2D.new()
	air.polygon = titik
	air.position = EMPANG_PUSAT
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = SHADER_AIR
	mat.set_shader_parameter("pixel_size", 2)
	mat.set_shader_parameter("land_amount", 0.0)
	mat.set_shader_parameter("speed", 0.05)
	mat.set_shader_parameter("swell", 0.2)
	mat.set_shader_parameter("crest_amount", 0.3)
	mat.set_shader_parameter("cloud_shadow", 0.25)
	mat.set_shader_parameter("color_deep", Color(0.12, 0.3, 0.3))
	mat.set_shader_parameter("color_mid", Color(0.17, 0.4, 0.37))
	mat.set_shader_parameter("color_light", Color(0.25, 0.51, 0.45))
	mat.set_shader_parameter("color_shallow", Color(0.34, 0.6, 0.5))
	mat.set_shader_parameter("color_crest", Color(0.66, 0.85, 0.76))
	air.material = mat
	tanah.add_child(air)
	_poligon_empang = titik
	# Alang-alang di tepi
	for i in 26:
		var t: Vector2 = titik[_rng.randi_range(0, titik.size() - 1)] * _rng.randf_range(1.22, 1.35)
		var rumput: Sprite2D = Sprite2D.new()
		rumput.texture = load("res://assets/tanah/desa/rumput_detail_%d.png" % _rng.randi_range(1, 6))
		rumput.position = EMPANG_PUSAT + t
		tanah.add_child(rumput)


# ---------------------------------------------------------------- bangunan

func _tempel_di_jalan(path: String, idx_jalan: int, x_kira: float, sisi: int, skala: float) -> bool:
	var kurva: Curve2D = _kurva[idx_jalan]
	var titik: PackedVector2Array = kurva.get_baked_points()
	var terbaik: int = 0
	for i in titik.size():
		if absf(titik[i].x - x_kira) < absf(titik[terbaik].x - x_kira):
			terbaik = i
	return _coba_pasang(path, kurva, kurva.get_closest_offset(titik[terbaik]), sisi, skala, idx_jalan) > 0.0


## Mencoba memasang sprite di pinggir jalan pada jarak d. Mengembalikan lebar yang dipakai (0 = gagal).
## pekarangan = rumah dengan pagar; k_tambah = mundur dari jalan (baris kedua).
func _coba_pasang(path: String, kurva: Curve2D, d: float, sisi: int, skala: float, idx_jalan: int, pekarangan: bool = false, k_tambah: float = 0.0, cadang: bool = false) -> float:
	var tex: Texture2D = load(path)
	var w: float = tex.get_width() * skala
	var h: float = tex.get_height() * skala
	var p: Vector2 = kurva.sample_baked(d)
	var arah: Vector2 = (kurva.sample_baked(d + 4.0) - kurva.sample_baked(d - 4.0)).normalized()
	var normal: Vector2 = Vector2(-arah.y, arah.x) * float(sisi)
	var mulai: float = float(JALAN[idx_jalan]["lebar"]) / 2.0 + k_tambah
	var k: float = mulai
	while k < mulai + JAUH_MAKS_DARI_JALAN:
		var pos: Vector2 = (p + normal * k).round()
		var tapak: Rect2 = Rect2(pos.x - w / 2.0, pos.y - h * BAGIAN_ALAS, w, h * BAGIAN_ALAS)
		if pekarangan:
			tapak = Rect2(tapak.position.x - PEKARANGAN_SAMPING, tapak.position.y - 4.0,
					tapak.size.x + PEKARANGAN_SAMPING * 2.0, tapak.size.y + 4.0 + PEKARANGAN_DEPAN)
		if _bebas_dari_jalan(tapak, JARAK_DARI_JALAN):
			if not _kotak_bebas(tapak.grow(JARAK_RUMAH_MIN / 2.0)):
				return 0.0
			_tapak.append(tapak)
			if cadang:
				_cadang_terakhir = pos
				return w
			_tambah_sprite(tex, pos, skala)
			if pekarangan:
				_buat_pagar(tapak, normal, pos.x)
				_nomor_rumah[idx_jalan] += 1
				var tempat: String = "%s No. %d" % [NAMA_JALAN[idx_jalan], _nomor_rumah[idx_jalan]]
				if _area.has_point(pos):
					GameState.daftar_rumah(pos, tempat)
				else:   # di wilayah berkabut: didaftarkan saat Balai naik level
					_rumah_terkunci.append({"pos": pos, "tempat": tempat})
			return w + (PEKARANGAN_SAMPING * 2.0 if pekarangan else 0.0)
		k += 4.0
	return 0.0


## Pagar kayu atau semak di keliling pekarangan, dengan gerbang di sisi yang menghadap jalan.
func _buat_pagar(lahan: Rect2, normal_dari_jalan: Vector2, x_rumah: float) -> void:
	var semak: bool = _rng.randf() < PELUANG_PAGAR_SEMAK
	var tex_h: Texture2D = TEX_SEMAK_H if semak else TEX_PAGAR_H
	var tex_v: Texture2D = TEX_SEMAK_V if semak else TEX_PAGAR_V
	# sisi yang menghadap jalan: 0 atas, 1 bawah, 2 kiri, 3 kanan
	var sisi_jalan: int
	if absf(normal_dari_jalan.y) >= absf(normal_dari_jalan.x):
		sisi_jalan = 0 if normal_dari_jalan.y > 0.0 else 1
	else:
		sisi_jalan = 2 if normal_dari_jalan.x > 0.0 else 3
	var kiri: float = lahan.position.x
	var kanan: float = lahan.end.x
	var atas: float = lahan.position.y
	var bawah: float = lahan.end.y
	var tengah_y: float = (atas + bawah) / 2.0
	for i in 2:
		var y: float = atas if i == 0 else bawah
		if sisi_jalan == i:
			_pagar_h(tex_h, kiri, x_rumah - LEBAR_GERBANG / 2.0, y)
			_pagar_h(tex_h, x_rumah + LEBAR_GERBANG / 2.0, kanan, y)
		else:
			_pagar_h(tex_h, kiri, kanan, y)
	for i in 2:
		var x: float = kiri if i == 0 else kanan
		if sisi_jalan == i + 2:
			_pagar_v(tex_v, x, atas, tengah_y - LEBAR_GERBANG / 2.0)
			_pagar_v(tex_v, x, tengah_y + LEBAR_GERBANG / 2.0, bawah)
		else:
			_pagar_v(tex_v, x, atas, bawah)


func _pagar_h(tex: Texture2D, x1: float, x2: float, y: float) -> void:
	if x2 - x1 < 4.0:
		return
	var sp: Sprite2D = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	sp.region_enabled = true
	sp.region_rect = Rect2(0, 0, roundf(x2 - x1), tex.get_height())
	sp.position = Vector2(roundf(x1), roundf(y))
	sp.offset = Vector2(0.0, -tex.get_height())   # urutan gambar ikut sisi bawah pagar
	objek.add_child(sp)


func _pagar_v(tex: Texture2D, x: float, y1: float, y2: float) -> void:
	if y2 - y1 < 4.0:
		return
	var sp: Sprite2D = Sprite2D.new()
	sp.texture = tex
	sp.centered = false
	sp.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
	sp.region_enabled = true
	sp.region_rect = Rect2(0, 0, tex.get_width(), roundf(y2 - y1))
	sp.position = Vector2(roundf(x), roundf(y2))
	sp.offset = Vector2(-roundf(tex.get_width() / 2.0), -roundf(y2 - y1))
	objek.add_child(sp)


## Saung (pakai sprite pos), dermaga kayu ke tengah empang, dan beberapa pemancing.
func _buat_pemancingan() -> void:
	var n: int = _poligon_empang.size()
	var idx_dermaga: int = posmod(roundi(SUDUT_DERMAGA / TAU * float(n)), n)
	var tepi: Vector2 = EMPANG_PUSAT + _poligon_empang[idx_dermaga]
	var dermaga: Sprite2D = Sprite2D.new()
	dermaga.texture = TEX_DERMAGA
	dermaga.centered = false
	dermaga.position = (tepi + Vector2(-TEX_DERMAGA.get_width() / 2.0, -14.0)).round()
	tanah.add_child(dermaga)
	var ujung: Vector2 = dermaga.position + Vector2(TEX_DERMAGA.get_width() / 2.0, TEX_DERMAGA.get_height() - 8.0)
	_tambah_pemancing(ujung, Vector2.DOWN, true)
	var saung_pos: Vector2 = (tepi + Vector2(-70.0, -18.0)).round()
	var tex_saung: Texture2D = load("res://assets/bangunan/pos_hansip.png")
	_tambah_sprite(tex_saung, saung_pos, 1.0)
	_tapak.append(Rect2(saung_pos.x - 34.0, saung_pos.y - 40.0, 68.0, 44.0))
	_tapak.append(Rect2(dermaga.position - Vector2(8, 40), Vector2(TEX_DERMAGA.get_width() + 16, 40)))
	for sudut in SUDUT_PEMANCING_TEPI:
		var i: int = posmod(roundi(sudut / TAU * float(n)), n)
		var titik: Vector2 = _poligon_empang[i]
		var pos: Vector2 = (EMPANG_PUSAT + titik * 1.1).round()
		_tambah_pemancing(pos, -titik.normalized(), false)


func _tambah_pemancing(pos: Vector2, arah_air: Vector2, hansip: bool) -> void:
	var p: Node2D = Node2D.new()
	p.set_script(SCRIPT_PEMANCING)
	p.position = pos
	objek.add_child(p)
	var tex: Texture2D = load("res://assets/karakter/npc/npc_%02d.png" % _rng.randi_range(1, JUMLAH_NPC_SHEET))
	p.call("siapkan", tex, _rng.randi_range(0, 2), arah_air, hansip, _rng.randf_range(0.0, 10.0))
	_tapak.append(Rect2(pos - Vector2(12, 24), Vector2(24, 28)))


func _tambah_sprite(tex: Texture2D, pos: Vector2, skala: float) -> Sprite2D:
	var sp: Sprite2D = Sprite2D.new()
	sp.texture = tex
	sp.scale = Vector2.ONE * skala
	sp.offset = Vector2(0.0, -tex.get_height() / 2.0)
	sp.position = pos
	objek.add_child(sp)
	if tex.resource_path.contains("balai_desa") or tex.resource_path.contains("pos_hansip"):
		_tambah_cahaya(pos + Vector2(0.0, -tex.get_height() * skala * 0.6), "bangunan")
	return sp


func _buat_lampu_jalan() -> void:
	var kurva: Curve2D = _kurva[0]
	var d: float = JARAK_LAMPU / 2.0
	var sisi: int = -1
	while d < kurva.get_baked_length():
		if _coba_pasang(TEX_LAMPU.resource_path, kurva, d, sisi, 1.0, 0) > 0.0:
			_daftarkan_lampu_terakhir()
		sisi = -sisi
		d += JARAK_LAMPU


func _daftarkan_lampu_terakhir(surya: bool = false) -> void:
	var sp: Sprite2D = objek.get_child(objek.get_child_count() - 1) as Sprite2D
	if surya:
		sp.modulate = WARNA_LAMPU_SURYA
	if _area.has_point(sp.position):
		GameState.daftar_lampu(sp.position, surya)
	else:
		_lampu_terkunci.append(sp.position)
	_tambah_cahaya(sp.position + Vector2(0.0, -TEX_LAMPU.get_height() * 0.8), "surya" if surya else "jalan")


## Dipanggil GameState saat membangun pos di RT i: pakai lahan cadangan yang ada di wilayah RT itu.
func _pasang_pos(i: int) -> bool:
	var wilayah: Rect2 = GameState.rt[i].wilayah
	for pos in _pos_cadangan:
		if wilayah.has_point(pos) and _area.has_point(pos):
			_pos_cadangan.erase(pos)
			_tambah_sprite(load("res://assets/bangunan/pos_hansip.png"), pos, 1.0)
			GameState.rt[i].posisi_pos = pos
			_perbarui_langit()
			return true
	return false


# ---------------------------------------------------------------- wilayah terbuka & kabut

## Daftarkan rumah & lampu di wilayah yang baru terbuka (bertahap per level agar urutan sama seperti main biasa),
## lalu kabut menyusut. animasi=false dipakai saat game dimuat.
func _terapkan_wilayah(animasi: bool) -> void:
	var baru: int = 0
	for lv in range(1, GameState.level_balai + 1):
		var r: Rect2 = GameState.wilayah_terbuka(lv)
		if _area.encloses(r):
			continue
		_area = r
		var sisa: Array[Dictionary] = []
		for d in _rumah_terkunci:
			if r.has_point(d["pos"]):
				GameState.daftar_rumah(d["pos"], d["tempat"])
				baru += 1
			else:
				sisa.append(d)
		_rumah_terkunci = sisa
		var sisa_lampu: Array[Vector2] = []
		for p in _lampu_terkunci:
			if r.has_point(p):
				GameState.daftar_lampu(p)
			else:
				sisa_lampu.append(p)
		_lampu_terkunci = sisa_lampu
	if baru == 0 and not animasi:
		_gambar_kabut(_area)
		return
	if animasi:
		var tw: Tween = create_tween()
		tw.tween_method(_gambar_kabut, _area_kabut, _area, 2.0).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		if baru > 0:
			GameState.kejadian.emit(tr("Wilayah desa meluas! %d rumah baru harus dijaga.") % baru, false)
	else:
		_gambar_kabut(_area)
	GameState.bangunan_berubah.emit()


func _buat_kabut() -> void:
	_kabut = Node2D.new()
	_kabut.z_index = 50   # di atas rumah & pohon
	add_child(_kabut)
	for i in 4:
		var p: Polygon2D = Polygon2D.new()
		p.color = WARNA_KABUT
		_kabut.add_child(p)
	var tepi: Line2D = Line2D.new()
	tepi.name = "Tepi"
	tepi.width = 4.0
	tepi.default_color = WARNA_TEPI_KABUT
	_kabut.add_child(tepi)
	var tanda: Label = Label.new()
	tanda.name = "Tanda"
	tanda.add_theme_font_size_override("font_size", 22)
	tanda.add_theme_color_override("font_color", Color("ffd27a"))
	tanda.add_theme_color_override("font_outline_color", Color.BLACK)
	tanda.add_theme_constant_override("outline_size", 6)
	_kabut.add_child(tanda)
	var denyut: Tween = tepi.create_tween().set_loops()
	denyut.tween_property(tepi, "modulate:a", 0.4, 1.0).set_trans(Tween.TRANS_SINE)
	denyut.tween_property(tepi, "modulate:a", 1.0, 1.0).set_trans(Tween.TRANS_SINE)


## Empat kotak gelap di luar `r` + garis tepi + tulisan level berikutnya.
func _gambar_kabut(r: Rect2) -> void:
	_area_kabut = r
	var peta: Rect2 = Rect2(Vector2.ZERO, UKURAN_PETA)
	var kotak: Array[Rect2] = [
		Rect2(peta.position.x, peta.position.y, peta.size.x, r.position.y),
		Rect2(peta.position.x, r.end.y, peta.size.x, peta.end.y - r.end.y),
		Rect2(peta.position.x, r.position.y, r.position.x, r.size.y),
		Rect2(r.end.x, r.position.y, peta.end.x - r.end.x, r.size.y),
	]
	for i in 4:
		var k: Rect2 = kotak[i]
		(_kabut.get_child(i) as Polygon2D).polygon = PackedVector2Array([k.position, Vector2(k.end.x, k.position.y), k.end, Vector2(k.position.x, k.end.y)])
	var penuh: bool = r.encloses(peta)
	var tepi: Line2D = _kabut.get_node("Tepi")
	tepi.visible = not penuh
	tepi.points = PackedVector2Array([r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y), r.position])
	var tanda: Label = _kabut.get_node("Tanda")
	var lv: int = _level_berikut()
	tanda.visible = not penuh and lv > 0
	if lv > 0:
		tanda.text = tr("Terbuka di Balai Lv%d") % lv
		tanda.position = Vector2(r.get_center().x - 150.0, maxf(r.position.y - 40.0, 6.0))


## Level Balai berikutnya yang membuka wilayah lebih luas (0 = sudah penuh).
func _level_berikut() -> int:
	for lv in range(GameState.level_balai + 1, GameState.WILAYAH_TERBUKA.size()):
		if not _area.encloses(GameState.wilayah_terbuka(lv)):
			return lv
	return 0


## Muat game: pos buatan pemain di posisi tersimpan (lahan cadangannya dipakai).
func _pasang_pos_di(pos: Vector2) -> void:
	for c in _pos_cadangan:
		if c.distance_to(pos) < 2.0:
			_pos_cadangan.erase(c)
			break
	_tambah_sprite(load("res://assets/bangunan/pos_hansip.png"), pos, 1.0)


## Muat game: lampu yang dibeli pemain di posisi tersimpan.
func _pasang_lampu_di(pos: Vector2, surya: bool) -> void:
	_tambah_sprite(TEX_LAMPU, pos, 1.0)
	_daftarkan_lampu_terakhir(surya)


## Kamera CCTV kecil di atap/teras rumah titik buta.
func _pasang_cctv(pos: Vector2, _kualitas: String) -> void:
	var sp: Sprite2D = Sprite2D.new()
	sp.texture = TEX_CCTV
	sp.position = pos + Vector2(18.0, -2.0)
	sp.offset = Vector2(0.0, -TEX_CCTV.get_height() / 2.0)
	objek.add_child(sp)


## Label nama usaha di atas rumahnya (lapisan penanda, tetap terang saat malam).
func _atur_label_usaha() -> void:
	var aktif: Array[int] = []
	for u in GameState.usaha:
		aktif.append(int(u["id"]))
	for id: int in _label_usaha.keys():
		if not aktif.has(id):
			(_label_usaha[id] as Node).queue_free()
			_label_usaha.erase(id)
	for u in GameState.usaha:
		if _label_usaha.has(int(u["id"])):
			continue
		var lbl: Label = Label.new()
		lbl.text = tr(String(u["nama"]))
		lbl.add_theme_font_size_override("font_size", 11)
		lbl.add_theme_color_override("font_color", Color("fff1c9"))
		var latar: StyleBoxFlat = StyleBoxFlat.new()
		latar.bg_color = Color(0.35, 0.2, 0.12, 0.85)
		latar.set_content_margin_all(2)
		lbl.add_theme_stylebox_override("normal", latar)
		lbl.position = (u["pos"] as Vector2) + Vector2(-30.0, -96.0)
		_lapisan_penanda.add_child(lbl)
		_label_usaha[int(u["id"])] = lbl


## Dipanggil GameState saat membeli lampu untuk RT i: cari tempat kosong di pinggir jalan RT itu.
func _pasang_lampu_baru(i: int, surya: bool = false) -> bool:
	var wilayah: Rect2 = GameState.rt[i].wilayah
	for n in PERCOBAAN_LAMPU_BARU:
		var idx: int = _rng.randi_range(0, _kurva.size() - 1)
		var kurva: Curve2D = _kurva[idx]
		var d: float = _rng.randf_range(20.0, kurva.get_baked_length() - 20.0)
		if not wilayah.has_point(kurva.sample_baked(d)) or not _area.has_point(kurva.sample_baked(d)):
			continue
		if _coba_pasang(TEX_LAMPU.resource_path, kurva, d, -1 if _rng.randf() < 0.5 else 1, 1.0, idx) > 0.0:
			_daftarkan_lampu_terakhir(surya)
			_perbarui_langit()
			return true
	return false


func _buat_rumah() -> void:
	for idx in _kurva.size():
		var kurva: Curve2D = _kurva[idx]
		for sisi: int in [-1, 1]:
			var d: float = 30.0
			while d < kurva.get_baked_length() - 30.0:
				if _rng.randf() < PELUANG_KEBUN_KOSONG:
					d += _rng.randf_range(40.0, 90.0)
					continue
				var varian: int = VARIAN_RUMAH[_rng.randi_range(0, VARIAN_RUMAH.size() - 1)]
				var path: String = "res://assets/bangunan/rumah_%d.png" % varian
				var w: float = _coba_pasang(path, kurva, d, sisi, 1.0, idx, true)
				if w > 0.0 and _rng.randf() < PELUANG_BARIS_KEDUA:
					var path2: String = "res://assets/bangunan/rumah_%d.png" % VARIAN_RUMAH[_rng.randi_range(0, VARIAN_RUMAH.size() - 1)]
					_coba_pasang(path2, kurva, d, sisi, 1.0, idx, true, JARAK_BARIS_KEDUA)
				d += (w + _rng.randf_range(JARAK_RUMAH_MIN, JARAK_RUMAH_MAX)) if w > 0.0 else 16.0


func _buat_pohon() -> void:
	for i in PERCOBAAN_POHON:
		var pos: Vector2 = Vector2(_rng.randf_range(20, UKURAN_PETA.x - 20), _rng.randf_range(40, UKURAN_PETA.y - 4)).round()
		var jarak: float = _jarak_ke_jalan(pos)
		if jarak < 24.0 or _rng.randf() > clampf(jarak / JARAK_POHON_PENUH, 0.08, 1.0):
			continue
		var tex: Texture2D = load("res://assets/properti/pohon_%02d.png" % POHON_DIPAKAI[_rng.randi_range(0, POHON_DIPAKAI.size() - 1)])
		var w: float = tex.get_width()
		var tapak: Rect2 = Rect2(pos.x - w * 0.25, pos.y - 10.0, w * 0.5, 10.0)
		if not _kotak_bebas(tapak) or Geometry2D.is_point_in_polygon(pos - EMPANG_PUSAT, _skala_poligon(_poligon_empang, 1.35)):
			continue
		_tambah_sprite(tex, pos, 1.0)
		_tapak.append(tapak)


func _skala_poligon(poli: PackedVector2Array, s: float) -> PackedVector2Array:
	var hasil: PackedVector2Array = PackedVector2Array()
	for t in poli:
		hasil.append(t * s)
	return hasil


func _buat_detail_rumput() -> void:
	for i in JUMLAH_DETAIL_RUMPUT:
		var pos: Vector2 = Vector2(_rng.randf_range(0, UKURAN_PETA.x), _rng.randf_range(0, UKURAN_PETA.y)).round()
		if _jarak_ke_jalan(pos) < 6.0 or Geometry2D.is_point_in_polygon(pos - EMPANG_PUSAT, _skala_poligon(_poligon_empang, 1.3)):
			continue
		var detail: Sprite2D = Sprite2D.new()
		detail.texture = load("res://assets/tanah/desa/rumput_detail_%d.png" % _rng.randi_range(1, 6))
		detail.position = pos
		tanah.add_child(detail)


# ---------------------------------------------------------------- warga

func _atur_jumlah_warga(langsung: bool) -> void:
	_warga = _warga.filter(func(w: Node2D) -> bool: return is_instance_valid(w) and not w.get("pulang"))
	var target: int = WARGA_MALAM if GameState.is_malam() else WARGA_SIANG
	if _warga.size() > target:
		var w: Node2D = _warga.pop_back()
		w.call("suruh_pulang")
	elif _warga.size() < target:
		var jumlah: int = (target - _warga.size()) if langsung else 1
		for i in jumlah:
			_munculkan_warga()


## Hansip tampil di peta hanya saat malam, sesuai tugas: Jaga Pos berdiri di pos,
## Keliling menyusuri gang, Ketuk Tiang menyusuri jalan desa (tempat lampu/tiang).
func _atur_hansip() -> void:
	_malam_tampil = GameState.is_malam()
	for h: Hansip in _sosok_hansip.keys():
		if not GameState.hansip.has(h):   # dipecat / keluar
			if is_instance_valid(_sosok_hansip[h]):
				_sosok_hansip[h].call("suruh_pulang")
			_sosok_hansip.erase(h)
	for h in GameState.hansip:
		# Malam: yang ronda. Siang: semua yang tidak tumbang/mogok bersantai dekat pos RT-nya.
		var siang: bool = not _malam_tampil and not h.tumbang and h.sisa_mogok <= 0
		var tampil: bool = (_malam_tampil and h.bisa_ronda()) or h.sedang_dispatch() or siang
		var mode: int = MODE_DISPATCH if h.sedang_dispatch() else (MODE_SIANG + h.rt if siang else h.tugas + h.rt * 10)
		var ada: bool = _sosok_hansip.has(h) and is_instance_valid(_sosok_hansip[h])
		if ada and (not tampil or _tugas_tampil[h] != mode):
			_sosok_hansip[h].call("suruh_pulang")
			_sosok_hansip.erase(h)
			ada = false
		if tampil and not ada:
			var idx: int = _jalan_rt(h.rt) if h.tugas == Hansip.Tugas.KELILING else 0
			var kurva: Curve2D = _kurva[idx]
			var w: Node2D = Node2D.new()
			w.set_script(SCRIPT_WARGA)
			objek.add_child(w)
			var tex: Texture2D = load("res://assets/karakter/npc/npc_%02d.png" % h.lembar_sprite)
			w.call("siapkan", tex, h.kulit, kurva, _rng.randf_range(0.0, kurva.get_baked_length()), float(JALAN[idx]["lebar"]))
			w.call("jadikan_hansip", h.tugas == Hansip.Tugas.JAGA_POS or mode >= MODE_SIANG)
			if mode == MODE_DISPATCH:
				w.set("dikendalikan", true)
				w.position = h.posisi
			elif mode >= MODE_SIANG:
				w.position = GameState.rt[h.rt].pusat() + Vector2(_rng.randf_range(-SEBARAN_SIANG.x, SEBARAN_SIANG.x), _rng.randf_range(SEBARAN_SIANG.y * 0.3, SEBARAN_SIANG.y))
			elif h.tugas == Hansip.Tugas.JAGA_POS:
				w.position = GameState.rt[h.rt].posisi_pos + Vector2(_rng.randf_range(-24.0, 24.0), 14.0)
			_sosok_hansip[h] = w
			_tugas_tampil[h] = mode


## "+Rp 7.500" kuning melayang naik lalu pudar di lokasi dispatch yang berhasil.
func _teks_uang_melayang(pos: Vector2, jumlah: int) -> void:
	var lbl: Label = Label.new()
	lbl.text = "+%s" % GameState._rp(jumlah)
	lbl.add_theme_font_size_override("font_size", UKURAN_TEKS_UANG)
	lbl.add_theme_color_override("font_color", WARNA_TEKS_UANG)
	lbl.add_theme_constant_override("outline_size", 5)
	lbl.add_theme_color_override("font_outline_color", Color(0.2, 0.12, 0.05))
	lbl.position = pos + Vector2(-40.0, -70.0)
	_lapisan_penanda.add_child(lbl)
	var tw: Tween = lbl.create_tween().set_parallel()
	tw.tween_property(lbl, "position:y", lbl.position.y - JARAK_NAIK_TEKS_UANG, LAMA_TEKS_UANG)
	tw.tween_property(lbl, "modulate:a", 0.0, LAMA_TEKS_UANG).set_delay(LAMA_TEKS_UANG * 0.5)
	tw.chain().tween_callback(lbl.queue_free)


## Hansip di bawah titik dunia p (untuk hover & klik profil). Ambil yang paling depan (y terbesar).
func _hansip_di(p: Vector2) -> Hansip:
	var terbaik: Hansip = null
	var y_terbaik: float = -INF
	for h: Hansip in _sosok_hansip:
		var w: Node2D = _sosok_hansip[h]
		if not is_instance_valid(w) or not w.visible or w.get("pulang"):
			continue
		if Rect2(w.position + KOTAK_KLIK_HANSIP.position, KOTAK_KLIK_HANSIP.size).has_point(p) and w.position.y > y_terbaik:
			terbaik = h
			y_terbaik = w.position.y
	return terbaik


## Sorot hansip di bawah kursor & yang profilnya sedang dibuka; kursor jadi tangan.
func _perbarui_sorot() -> void:
	var di_ui: bool = get_viewport().gui_get_hovered_control() != null
	var arah: Hansip = null if di_ui else _hansip_di(get_global_mouse_position())
	var terbuka: Hansip = hud.call("profil_terbuka") if hud else null
	for h: Hansip in _sosok_hansip:
		if is_instance_valid(_sosok_hansip[h]):
			_sosok_hansip[h].call("sorot", h == arah or h == terbuka)
	if arah != _hansip_kursor:
		_hansip_kursor = arah
		Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if arah else Input.CURSOR_ARROW)


func _unhandled_input(event: InputEvent) -> void:
	var klik: InputEventMouseButton = event as InputEventMouseButton
	if klik and klik.pressed and klik.button_index == MOUSE_BUTTON_LEFT:
		var h: Hansip = _hansip_di(get_global_mouse_position())
		if h and hud:
			hud.call("tampilkan_profil", h)
			get_viewport().set_input_as_handled()


## Posisi hansip: yang dikirim digerakkan GameState (sosok mengikuti), yang lain sebaliknya.
func _sinkron_hansip() -> void:
	for h in GameState.hansip:
		var ada: bool = _sosok_hansip.has(h) and is_instance_valid(_sosok_hansip[h])
		if h.sedang_dispatch():
			if ada:
				var sosok: Node2D = _sosok_hansip[h]
				if h.kendaraan >= 0 and not sosok.call("sedang_berkendara"):
					sosok.call("pakai_kendaraan", TEX_KENDARAAN[GameState.nama_kendaraan(h)])
				var lama: Vector2 = sosok.position
				sosok.call("ikuti", h.posisi)
				# Kendaraan yang sedang melaju: warga di dekatnya menepi.
				if h.kendaraan >= 0 and lama.distance_squared_to(h.posisi) > 0.01:
					for w in _warga:
						if is_instance_valid(w) and w.position.distance_to(h.posisi) < JARAK_MENEPI:
							w.call("menepi")
		elif ada:
			h.posisi = _sosok_hansip[h].position
		else:
			h.posisi = GameState.rt[h.rt].pusat()


## Massa protes (misi gagal): tiap tick datang/pulang 1 orang sampai sama dengan GameState.jumlah_massa().
## Mereka berjalan dari jalan desa ke halaman depan balai lalu berdiri; sebagian pasang emote marah.
func _atur_massa() -> void:
	var target: int = GameState.jumlah_massa()
	if _massa.size() > target:
		var w: Node2D = _massa.pop_back()
		_massa_tujuan.pop_back()
		w.call("suruh_pulang")
	elif _massa.size() < target:
		var kurva: Curve2D = _kurva[0]
		var w: Node2D = Node2D.new()
		w.set_script(SCRIPT_WARGA)
		objek.add_child(w)
		var asal: float = _rng.randf_range(0.0, kurva.get_baked_length())
		w.call("siapkan", _tex_npc[_rng.randi_range(0, _tex_npc.size() - 1)], _rng.randi_range(0, 2), kurva, asal, float(JALAN[0]["lebar"]))
		w.set("dikendalikan", true)
		w.position = kurva.sample_baked(asal)
		var i: int = _massa.size()
		var kolom: int = i % MASSA_PER_BARIS
		var baris: int = i / MASSA_PER_BARIS
		var x: float = (float(kolom) - float(MASSA_PER_BARIS - 1) / 2.0) * MASSA_JARAK + (MASSA_JARAK / 2.0 if baris % 2 == 1 else 0.0)
		var tujuan: Vector2 = _posisi_balai + Vector2(x + _rng.randf_range(-3.0, 3.0), MASSA_DEPAN + float(baris) * MASSA_JARAK_BARIS)
		if i % 3 == 0:
			var emote: Sprite2D = Sprite2D.new()
			emote.texture = TEX_EMOTE_MARAH
			emote.hframes = 4
			emote.frame = 3   # frame terakhir = gelembung berisi wajah marah
			emote.position = Vector2(0.0, -44.0)
			emote.scale = Vector2.ONE * 1.5
			w.add_child(emote)
			var tw: Tween = emote.create_tween().set_loops()
			tw.tween_property(emote, "position:y", -48.0, 0.5)
			tw.tween_property(emote, "position:y", -44.0, 0.5)
		_massa.append(w)
		_massa_tujuan.append(tujuan)


func _gerakkan_massa(dt: float) -> void:
	if dt <= 0.0:
		return
	for i in _massa.size():
		var w: Node2D = _massa[i]
		if is_instance_valid(w):   # tetap dipanggil saat sudah sampai → animasi diam
			w.call("ikuti", w.position.move_toward(_massa_tujuan[i], KEC_MASSA * dt))


## Gang acak yang titik tengahnya ada di wilayah RT (rute ronda keliling).
func _jalan_rt(i: int) -> int:
	var pilihan: Array[int] = []
	for j in range(1, _kurva.size()):
		var tengah: Vector2 = _kurva[j].sample_baked(_kurva[j].get_baked_length() / 2.0)
		if GameState.rt[i].wilayah.has_point(tengah):
			pilihan.append(j)
	return pilihan.pick_random() if not pilihan.is_empty() else 0


func _atur_penanda() -> void:
	var semua: Array[Laporan] = GameState.laporan_aktif + GameState.misi_aktif
	for l: Laporan in _penanda.keys():
		if not semua.has(l):
			_penanda[l].queue_free()
			_penanda.erase(l)
	for l in semua:
		if _penanda.has(l):
			continue
		var p: Node2D = Node2D.new()
		p.position = l.lokasi_tampil
		if not l.pasti():
			var cincin: Line2D = Line2D.new()
			var titik: PackedVector2Array = PackedVector2Array()
			for i in 33:
				titik.append(Vector2.from_angle(TAU * i / 32.0) * l.radius_perkiraan)
			cincin.points = titik
			cincin.width = 2.0
			cincin.default_color = WARNA_PERKIRAAN
			p.add_child(cincin)
		var ikon: Sprite2D = Sprite2D.new()
		ikon.texture = TEX_PENANDA
		var s: float = TINGGI_PENANDA / TEX_PENANDA.get_height()
		ikon.scale = Vector2(s, s)
		ikon.offset = Vector2(0.0, -TEX_PENANDA.get_height() / 2.0)
		if l.adalah_misi():
			ikon.modulate = WARNA_PENANDA_MISI
		p.add_child(ikon)
		var lbl: Label = Label.new()
		lbl.name = "Waktu"
		lbl.position = Vector2(-40.0, -TINGGI_PENANDA - 20.0)
		lbl.size = Vector2(80.0, 18.0)
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.add_theme_constant_override("outline_size", 4)
		lbl.add_theme_color_override("font_outline_color", Color.BLACK)
		p.add_child(lbl)
		_lapisan_penanda.add_child(p)
		_penanda[l] = p
		var tw: Tween = ikon.create_tween().set_loops()
		tw.tween_property(ikon, "position:y", -4.0, 0.4)
		tw.tween_property(ikon, "position:y", 0.0, 0.4)


## Sosok maling muncul untuk laporan maling sungguhan. Lokasi pasti → langsung terlihat;
## area perkiraan → baru terlihat saat hansip menyisir (pemain tidak bisa mencari sendiri, GDD §4.3).
func _maling_muncul(l: Laporan) -> void:
	if l.tugas != "maling" or l.palsu:
		return
	var m: Node2D = Node2D.new()
	m.set_script(SCRIPT_MALING)
	m.position = l.lokasi + OFFSET_MALING
	objek.add_child(m)
	m.call("siapkan", _tex_npc.pick_random(), _rng.randi_range(0, 2))
	m.call("tampilkan", l.pasti())
	_sosok_maling[l] = m


func _maling_terlihat() -> void:
	for l: Laporan in _sosok_maling.keys():
		if is_instance_valid(_sosok_maling[l]) and l.status == Laporan.Status.SISIR:
			_sosok_maling[l].call("tampilkan", true)


func _maling_selesai(l: Laporan, berhasil: bool) -> void:
	if not _sosok_maling.has(l):
		return
	var m: Node2D = _sosok_maling[l]
	_sosok_maling.erase(l)
	if not is_instance_valid(m):
		return
	if berhasil:
		m.call("tertangkap")
	else:
		m.call("kabur", _rute(m.position, _jalan_keluar_terdekat(m.position)))


func _jalan_keluar_terdekat(p: Vector2) -> Vector2:
	var terbaik: Vector2 = JALAN_KELUAR[0]
	for k in JALAN_KELUAR:
		if p.distance_squared_to(k) < p.distance_squared_to(terbaik):
			terbaik = k
	return terbaik


func _munculkan_warga() -> void:
	var idx: int = _rng.randi_range(0, _kurva.size() - 1)
	var kurva: Curve2D = _kurva[idx]
	var w: Node2D = Node2D.new()
	w.set_script(SCRIPT_WARGA)
	objek.add_child(w)
	var tex: Texture2D = _tex_npc[_rng.randi_range(0, _tex_npc.size() - 1)]
	w.call("siapkan", tex, _rng.randi_range(0, 2), kurva, _rng.randf_range(0.0, kurva.get_baked_length()), float(JALAN[idx]["lebar"]))
	_warga.append(w)


# ---------------------------------------------------------------- cahaya & langit

func _tambah_cahaya(pos: Vector2, jenis: String) -> void:
	var grad: Gradient = Gradient.new()
	grad.set_color(0, Color(1.0, 0.9, 0.6, 1.0))
	grad.set_color(1, Color(1.0, 0.9, 0.6, 0.0))
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.gradient = grad
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(0.5, 0.0)
	tex.width = 128
	tex.height = 128
	var lampu: PointLight2D = PointLight2D.new()
	lampu.texture = tex
	lampu.texture_scale = RADIUS_LAMPU
	lampu.energy = ENERGI_LAMPU
	lampu.position = pos
	add_child(lampu)
	_lampu.append(lampu)
	_lampu_jenis.append(jenis)


func _buat_gradasi_langit() -> void:
	_gradasi_langit = Gradient.new()
	_gradasi_langit.offsets = PackedFloat32Array([0.0, 4.5 / 24.0, 6.0 / 24.0, 7.0 / 24.0, 17.0 / 24.0, 19.0 / 24.0, 21.0 / 24.0, 22.0 / 24.0, 1.0])
	_gradasi_langit.colors = PackedColorArray([
		WARNA_MALAM, WARNA_MALAM, Color(0.85, 0.75, 0.75), Color.WHITE, Color.WHITE,
		Color(1.0, 0.8, 0.65), Color(0.45, 0.42, 0.6), WARNA_MALAM, WARNA_MALAM,
	])


func _perbarui_langit() -> void:
	var langit: Color = _gradasi_langit.sample(GameState.menit / 1440.0)
	if GameState.listrik_padam:
		langit = langit.lerp(WARNA_MALAM_PADAM, 0.6)
	cahaya_malam.color = langit
	var nyala: bool = GameState.jam() >= 18 or GameState.jam() < 6
	# Saat padam: lampu surya tetap; RT berdaya genset menyala penuh; RT teplok redup; sisanya mati.
	for i in _lampu.size():
		var r: RT = GameState.rt[GameState.rt_di(_lampu[i].position)]
		var padam: bool = GameState.listrik_padam
		var teplok: bool = padam and r.teplok and not r.berdaya and _lampu_jenis[i] == "jalan"
		var hidup: bool = not padam or _lampu_jenis[i] == "surya" or r.berdaya or teplok
		_lampu[i].enabled = nyala and hidup
		_lampu[i].energy = ENERGI_TEPLOK if teplok else ENERGI_LAMPU
