extends CanvasLayer
## Tutorial "Main Baru" (sekali saja; status di Simpanan "tutorial_selesai").
## Mas Joko (hansip senior) menjelaskan HUD langkah demi langkah: layar redup, bagian yang dibahas disorot.
## Game dijeda selama tutorial. Enter/Spasi = lanjut, Esc = lewati. Dipasang oleh desa.gd.

const LAYER_TUTORIAL: int = 10                    # di atas HUD (5)
const TEX_POTRET: Texture2D = preload("res://assets/karakter/potret_01.png")
const WARNA_REDUP: Color = Color(0.03, 0.02, 0.06, 0.62)
const WARNA_SOROT: Color = Color("ffd27a")
const WARNA_KARTU: Color = Color("6e4029")
const WARNA_TEPI: Color = Color("4a2a1a")
const WARNA_TEKS: Color = Color(1.0, 0.96, 0.86)
const LEBAR_KARTU: float = 660.0
const Y_KARTU: float = 300.0
const DETIK_PER_HURUF: float = 0.018
const LEBIH_SOROT: float = 6.0

## [path node di HUD (kosong = tanpa sorotan), teks]
const LANGKAH: Array = [
	["", "Selamat datang, Pak Kades! Saya Joko, hansip paling senior di sini.\nTugas Bapak: jaga kampung dari maling, urus para hansip, dan bikin warga betah. Saya tunjukkan caranya, ya!"],
	["Akar/PanelWaktu", "Ini jam desa. Malam (22:00–05:00) waktunya ronda.\nAtur kecepatan waktu di sini, atau tekan Spasi untuk jeda."],
	["Akar/PanelMaling", "Ini Bar Maling. Makin penuh, makin besar peluang maling datang.\nTurunkan dengan menugaskan hansip ronda keliling, ketuk tiang, atau jaga pos."],
	["Akar/PanelUang", "Uang desa ada dua kantong: Anggaran Pembangunan dan Kas Operasional.\nKepercayaan warga itu nyawa Bapak. Jangan sampai anjlok!"],
	["Akar/NavBawah", "Semua menu ada di bawah (tombol 1–9).\nDispatch (1) untuk laporan patroli & CCTV, Laporan (8) untuk laporan warga, Hansip (2) untuk atur tugas, Misi (6) untuk permintaan Balai Desa. Angka merah = ada yang menunggu!"],
	["", "Kalau ada misi atau laporan, akan ada bunyi dan kartu notifikasi.\nKalau misi gagal, warga berkumpul protes di depan Balai Desa dan kepercayaan turun pelan-pelan. Jangan dibiarkan!"],
	["", "Geser peta pakai WASD atau seret klik kanan, zoom pakai scroll.\nSudah siap? Selamat bertugas, Pak Kades!"],
]

var hud: Node                     # diisi desa.gd
var _ke: int = -1
var _redup: Array[ColorRect] = []
var _sorot: Panel
var _kartu: PanelContainer
var _teks: Label
var _nomor: Label
var _lanjut: Button
var _tw_ketik: Tween


func _ready() -> void:
	layer = LAYER_TUTORIAL
	for i in 4:
		var r: ColorRect = ColorRect.new()
		r.color = WARNA_REDUP
		r.mouse_filter = Control.MOUSE_FILTER_STOP   # cegah klik peta/HUD selama tutorial
		add_child(r)
		_redup.append(r)
	_sorot = Panel.new()
	var gaya: StyleBoxFlat = StyleBoxFlat.new()
	gaya.bg_color = Color(0, 0, 0, 0)
	gaya.border_color = WARNA_SOROT
	gaya.set_border_width_all(4)
	gaya.set_corner_radius_all(4)
	_sorot.add_theme_stylebox_override("panel", gaya)
	_sorot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_sorot)
	var denyut: Tween = _sorot.create_tween().set_loops()
	denyut.tween_property(_sorot, "modulate:a", 0.35, 0.5).set_trans(Tween.TRANS_SINE)
	denyut.tween_property(_sorot, "modulate:a", 1.0, 0.5).set_trans(Tween.TRANS_SINE)
	_buat_kartu()
	GameState.set_kecepatan(0)
	_tampilkan.call_deferred(0)


func _buat_kartu() -> void:
	_kartu = PanelContainer.new()
	var gaya: StyleBoxFlat = StyleBoxFlat.new()
	gaya.bg_color = WARNA_KARTU
	gaya.border_color = WARNA_SOROT
	gaya.set_border_width_all(3)
	gaya.shadow_color = Color(0, 0, 0, 0.45)
	gaya.shadow_offset = Vector2(5, 5)
	gaya.set_content_margin_all(14)
	_kartu.add_theme_stylebox_override("panel", gaya)
	_kartu.custom_minimum_size = Vector2(LEBAR_KARTU, 0)
	add_child(_kartu)
	var baris: HBoxContainer = HBoxContainer.new()
	baris.add_theme_constant_override("separation", 14)
	_kartu.add_child(baris)
	var potret: TextureRect = TextureRect.new()
	potret.texture = TEX_POTRET
	potret.custom_minimum_size = Vector2(96, 96)
	potret.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	potret.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	potret.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	baris.add_child(potret)
	var goyang: Tween = potret.create_tween().set_loops()
	goyang.tween_property(potret, "rotation", deg_to_rad(3.0), 0.6).set_trans(Tween.TRANS_SINE)
	goyang.tween_property(potret, "rotation", deg_to_rad(-3.0), 0.6).set_trans(Tween.TRANS_SINE)
	potret.pivot_offset = Vector2(48, 96)
	var kol: VBoxContainer = VBoxContainer.new()
	kol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kol.add_theme_constant_override("separation", 8)
	baris.add_child(kol)
	var judul: Label = _label(tr("Mas Joko · Hansip Senior"), 14, WARNA_SOROT)
	kol.add_child(judul)
	_teks = _label("", 16, WARNA_TEKS)
	_teks.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_teks.custom_minimum_size = Vector2(LEBAR_KARTU - 160.0, 96)
	kol.add_child(_teks)
	var bawah: HBoxContainer = HBoxContainer.new()
	bawah.add_theme_constant_override("separation", 8)
	kol.add_child(bawah)
	_nomor = _label("", 13, Color(WARNA_TEKS, 0.7))
	_nomor.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bawah.add_child(_nomor)
	var lewati: Button = _tombol(tr("Lewati"))
	lewati.pressed.connect(_selesai)
	bawah.add_child(lewati)
	_lanjut = _tombol(tr("Lanjut >"))
	_lanjut.pressed.connect(_maju)
	bawah.add_child(_lanjut)
	_kartu.resized.connect(func() -> void: _kartu.pivot_offset = _kartu.size / 2.0)


func _input(event: InputEvent) -> void:
	var k: InputEventKey = event as InputEventKey
	if not k or not k.pressed or k.echo:
		return
	if k.physical_keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE]:
		_maju()
	elif k.physical_keycode == KEY_ESCAPE:
		_selesai()
	get_viewport().set_input_as_handled()   # jangan teruskan ke HUD (Spasi = jeda, angka = nav)


func _maju() -> void:
	if _tw_ketik and _tw_ketik.is_running():   # masih mengetik: tampilkan semua dulu
		_tw_ketik.kill()
		_teks.visible_ratio = 1.0
		return
	if _ke + 1 >= LANGKAH.size():
		_selesai()
	else:
		_tampilkan(_ke + 1)


func _tampilkan(i: int) -> void:
	_ke = i
	var path: String = LANGKAH[i][0]
	var target: Control = hud.get_node_or_null(path) as Control if hud and not path.is_empty() else null
	var ukuran: Vector2 = get_viewport().get_visible_rect().size
	if target:
		var r: Rect2 = target.get_global_rect().grow(LEBIH_SOROT)
		_atur_redup(r, ukuran)
		_sorot.visible = true
		_sorot.position = r.position
		_sorot.size = r.size
	else:
		_atur_redup(Rect2(0, 0, 0, 0), ukuran)
		_sorot.visible = false
	_teks.text = tr(LANGKAH[i][1])
	_nomor.text = "%d / %d" % [i + 1, LANGKAH.size()]
	_lanjut.text = tr("Mulai!") if i == LANGKAH.size() - 1 else tr("Lanjut >")
	# kartu muncul kenyal
	_kartu.position = Vector2((ukuran.x - LEBAR_KARTU) / 2.0, Y_KARTU)
	_kartu.scale = Vector2.ONE * 0.85
	var tw: Tween = _kartu.create_tween()
	tw.tween_property(_kartu, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_teks.visible_ratio = 0.0
	if _tw_ketik and _tw_ketik.is_valid():
		_tw_ketik.kill()
	_tw_ketik = _teks.create_tween()
	_tw_ketik.tween_property(_teks, "visible_ratio", 1.0, _teks.text.length() * DETIK_PER_HURUF)
	Audio.putar_sfx("ui_hover")


## Empat kotak redup mengelilingi area sorotan (area itu tetap terang & bisa dilihat).
func _atur_redup(r: Rect2, ukuran: Vector2) -> void:
	if r.size == Vector2.ZERO:
		_redup[0].position = Vector2.ZERO
		_redup[0].size = ukuran
		for j in range(1, 4):
			_redup[j].size = Vector2.ZERO
		return
	_redup[0].position = Vector2.ZERO
	_redup[0].size = Vector2(ukuran.x, maxf(r.position.y, 0.0))
	_redup[1].position = Vector2(0, r.end.y)
	_redup[1].size = Vector2(ukuran.x, maxf(ukuran.y - r.end.y, 0.0))
	_redup[2].position = Vector2(0, r.position.y)
	_redup[2].size = Vector2(maxf(r.position.x, 0.0), r.size.y)
	_redup[3].position = Vector2(r.end.x, r.position.y)
	_redup[3].size = Vector2(maxf(ukuran.x - r.end.x, 0.0), r.size.y)


func _selesai() -> void:
	Simpanan.simpan("tutorial_selesai", true)
	GameState.tutorial_diminta = false
	GameState.set_kecepatan(1)
	set_process_input(false)
	var tw: Tween = create_tween()
	for c in get_children():
		if c is CanvasItem:
			tw.parallel().tween_property(c, "modulate:a", 0.0, 0.3)
	tw.tween_callback(queue_free)


func _label(teks: String, ukuran: int, warna: Color) -> Label:
	var l: Label = Label.new()
	l.text = teks
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", warna)
	l.add_theme_color_override("font_outline_color", Color(0.2, 0.12, 0.08))
	l.add_theme_constant_override("outline_size", 4)
	return l


func _tombol(teks: String) -> Button:
	var b: Button = Button.new()
	b.text = teks
	b.focus_mode = Control.FOCUS_NONE
	for keadaan: String in ["normal", "hover", "pressed"]:
		var g: StyleBoxFlat = StyleBoxFlat.new()
		g.bg_color = Color("8f5a3c") if keadaan == "normal" else (Color("b0714b") if keadaan == "hover" else Color("704430"))
		g.border_color = WARNA_TEPI
		g.set_border_width_all(2)
		g.content_margin_left = 12
		g.content_margin_right = 12
		g.content_margin_top = 4
		g.content_margin_bottom = 4
		b.add_theme_stylebox_override(keadaan, g)
	b.add_theme_color_override("font_color", WARNA_TEKS)
	return b
