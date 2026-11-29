extends VBoxContainer
## Kartu notifikasi laporan (kanan layar): maling / mati listrik, dengan tombol Dispatch satu klik
## (kirim hansip saran), Buka (panel Dispatch), Tutup. Kartu hilang sendiri setelah laporan ditangani.
## Fitur "prank" (GDD §24.3): di 2x/4x kartu hanya tampil sebentar (30 menit game) lalu hilang.

signal minta_buka_dispatch(l: Laporan)

const TEX_MALING: Texture2D = preload("res://assets/ui/notif/maling.png")
const TEX_PADAM: Texture2D = preload("res://assets/ui/notif/mati_listrik.png")
const KARTU_MAKS: int = 4
const MENIT_TAMPIL_CEPAT: float = 30.0    # di 2x/4x
const LAMA_KONFIRMASI: float = 2.5        # detik nyata kartu "Dikirim" sebelum hilang
const WARNA_KARTU: Color = Color("6e4029")
const WARNA_TEPI: Color = Color("c94a3a")
const WARNA_TEPI_PADAM: Color = Color("e0b23a")
const WARNA_TEKS: Color = Color(1.0, 0.96, 0.86)
const WARNA_REDUP: Color = Color(1.0, 0.96, 0.86, 0.75)

var _kartu: Dictionary = {}   # Laporan → {"node", "detail", "tombol", "sisa_tampil", "selesai"}


func _ready() -> void:
	add_theme_constant_override("separation", 6)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	GameState.laporan_baru.connect(_tambah)
	GameState.laporan_berubah.connect(_perbarui)
	GameState.waktu_berubah.connect(_perbarui_waktu)


func _tambah(l: Laporan) -> void:
	if _kartu.has(l):
		return
	while _kartu.size() >= KARTU_MAKS:
		_hapus(_kartu.keys()[0])
	var p: PanelContainer = PanelContainer.new()
	var gaya: StyleBoxFlat = StyleBoxFlat.new()
	gaya.bg_color = WARNA_KARTU
	gaya.border_color = WARNA_TEPI_PADAM if l.teplok() else WARNA_TEPI
	gaya.set_border_width_all(3)
	gaya.set_content_margin_all(6)
	p.add_theme_stylebox_override("panel", gaya)
	add_child(p)
	var baris: HBoxContainer = HBoxContainer.new()
	baris.add_theme_constant_override("separation", 8)
	p.add_child(baris)
	var ikon: TextureRect = TextureRect.new()
	ikon.texture = TEX_PADAM if l.teplok() else TEX_MALING
	ikon.custom_minimum_size = Vector2(30, 52)
	ikon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ikon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	baris.add_child(ikon)
	var kol: VBoxContainer = VBoxContainer.new()
	kol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kol.add_theme_constant_override("separation", 2)
	baris.add_child(kol)
	var judul: Label = _label("%s!" % l.jenis.to_upper() if not l.teplok() else l.jenis, 14, WARNA_TEKS)
	kol.add_child(judul)
	var detail: Label = _label("", 12, WARNA_REDUP)
	detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	kol.add_child(detail)
	var tombol_baris: HFlowContainer = HFlowContainer.new()   # tombol turun baris kalau tidak muat
	tombol_baris.add_theme_constant_override("separation", 4)
	kol.add_child(tombol_baris)
	var kirim: Button = _tombol("Dispatch", func() -> void: _dispatch(l))
	tombol_baris.add_child(kirim)
	tombol_baris.add_child(_tombol("Buka", func() -> void: minta_buka_dispatch.emit(l)))
	tombol_baris.add_child(_tombol("x", func() -> void: _hapus(l)))
	_kartu[l] = {"node": p, "detail": detail, "tombol": kirim, "sisa_tampil": MENIT_TAMPIL_CEPAT, "selesai": false}
	_isi_detail(l)
	p.modulate.a = 0.0
	p.create_tween().tween_property(p, "modulate:a", 1.0, 0.25)


func _dispatch(l: Laporan) -> void:
	var h: Hansip = GameState.kirim_cepat(l)
	if h == null:
		GameState.kejadian.emit("Tidak ada hansip yang siap dikirim.", true)
		return
	if GameState.kecepatan == 0:
		GameState.set_kecepatan(1)   # lanjutkan setelah jeda otomatis


func _isi_detail(l: Laporan) -> void:
	var k: Dictionary = _kartu[l]
	var detail: Label = k["detail"]
	var tombol: Button = k["tombol"]
	if l.status != Laporan.Status.MASUK:
		var nama: PackedStringArray = PackedStringArray()
		for h in l.dikirim:
			nama.append(h.nama + (" (%s)" % GameState.nama_kendaraan(h) if h.kendaraan >= 0 else ""))
		detail.text = "%s · dikirim: %s" % [l.nama_tempat, ", ".join(nama) if not nama.is_empty() else "-"]
		tombol.text = "Dikirim"
		tombol.disabled = true
		if not k["selesai"]:
			k["selesai"] = true
			var tw: Tween = (k["node"] as Control).create_tween()
			tw.tween_interval(LAMA_KONFIRMASI)
			tw.tween_callback(_hapus.bind(l))
		return
	var saran: Hansip = GameState.saran(l)
	var waktu: String = "Listrik menyala lagi ±%d mnt" % int(l.sisa_menit) if l.teplok() else "%d mnt sebelum kabur" % int(l.sisa_menit)
	detail.text = "%s · %s · %s" % [l.nama_tempat, l.teks_sumber(), waktu]
	if saran:
		tombol.text = "Dispatch: %s (%d mnt)" % [saran.nama, int(GameState.eta(saran, l) + GameState.waktu_kerja(l))]
		tombol.disabled = false
	else:
		tombol.text = "Tidak ada hansip siap"
		tombol.disabled = true


func _perbarui() -> void:
	for l: Laporan in _kartu.keys():
		if not GameState.laporan_aktif.has(l) and l.status == Laporan.Status.MASUK:
			_hapus(l)   # ditutup tanpa dikirim (kedaluwarsa / diabaikan)
		elif _kartu.has(l):
			_isi_detail(l)


var _menit_terakhir: float = -1.0
func _perbarui_waktu() -> void:
	var lewat: float = GameState.menit - _menit_terakhir if _menit_terakhir >= 0.0 else 0.0
	if lewat < 0.0:
		lewat += 1440.0
	_menit_terakhir = GameState.menit
	for l: Laporan in _kartu.keys():
		if not _kartu.has(l):
			continue
		var k: Dictionary = _kartu[l]
		if k["selesai"]:
			continue
		if GameState.kecepatan > 1 and not bool(Pengaturan.ambil("mode_santai")):
			k["sisa_tampil"] = float(k["sisa_tampil"]) - lewat
			if float(k["sisa_tampil"]) <= 0.0:
				_hapus(l)
				continue
		if lewat >= 0.5 or Engine.get_process_frames() % 30 == 0:
			_isi_detail(l)


func _hapus(l: Laporan) -> void:
	if not _kartu.has(l):
		return
	var node: Control = _kartu[l]["node"]
	_kartu.erase(l)
	node.queue_free()


func _label(teks: String, ukuran: int, warna: Color) -> Label:
	var lbl: Label = Label.new()
	lbl.text = teks
	lbl.add_theme_font_size_override("font_size", ukuran)
	lbl.add_theme_color_override("font_color", warna)
	return lbl


func _tombol(teks: String, aksi: Callable) -> Button:
	var b: Button = Button.new()
	b.text = teks
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 12)
	b.pressed.connect(aksi)
	return b
