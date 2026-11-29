extends Control
## Menu utama: langit senja (bintang, bulan, awan), desa bergulir (parallax), kunang-kunang,
## hansip mengejar maling di jalan, logo memantul & bergoyang, tombol pop-in.
## Semua dibangun lewat kode; angka di const di bawah. Argumen uji: --screenshot=path --tunggu=N

const SCENE_DESA: String = "res://scenes/desa.tscn"
const TEX_LOGO: Texture2D = preload("res://assets/ui/logo/hello_hansip.png")
const TEX_EMOTE_SERU: Texture2D = preload("res://assets/ui/emote/exclamation.png")
const TEX_EMOTE_HATI: Texture2D = preload("res://assets/ui/emote/heart.png")
const TEX_LAMPU: Texture2D = preload("res://assets/properti/lampu_jalan.png")
const PANEL_PENGATURAN: GDScript = preload("res://scripts/ui/panel_pengaturan.gd")   # teks_slot()

# --- langit ---
const WARNA_LANGIT: Array[Color] = [Color("1c1b48"), Color("5a3a78"), Color("c9667a"), Color("f6a96c")]
const JUMLAH_BINTANG: int = 70
const POS_BULAN: Vector2 = Vector2(1090, 118)
const RADIUS_BULAN: float = 38.0
const JUMLAH_AWAN: int = 5
const KEC_AWAN: Vector2 = Vector2(6.0, 14.0)      # px/detik (min, maks)

# --- desa ---
const Y_TANAH: float = 596.0                      # garis dasar rumah
const Y_JALAN: float = 642.0                      # garis kaki karakter
const SKALA_RUMAH: float = 1.5
const KEC_DESA: float = 22.0                      # px/detik ke kiri
const KEC_BUKIT_JAUH: float = 6.0
const WARNA_BUKIT_JAUH: Color = Color("3d2f5e")
const WARNA_BUKIT_DEKAT: Color = Color("2c4a3e")
const WARNA_JALAN: Color = Color("8f563b")
const WARNA_RUMPUT: Color = Color("3b6531")
const OFFSET_CAHAYA_LAMPU: Vector2 = Vector2(-14, -76)   # dari pusat sprite ke kepala lampu (skala 1.3)
const RADIUS_CAHAYA_LAMPU: float = 26.0
const WARNA_CAHAYA_LAMPU: Color = Color(1.0, 0.86, 0.35, 0.3)
const VERSI: String = "v0.1 prototipe"

# --- karakter ---
const SKALA_KARAKTER: float = 3.0
const KEC_MALING: float = 230.0
const KEC_HANSIP: float = 215.0
const KEC_WARGA: float = 45.0
const JEDA_KEJAR: float = 0.7                     # hansip muncul setelah maling
const SELANG_ADEGAN: Vector2 = Vector2(5.0, 8.0)  # detik antar adegan

# --- logo & tombol ---
const SKALA_LOGO: float = 1.7
const Y_LOGO: float = 54.0
const Y_TOMBOL: float = 300.0
const UKURAN_TOMBOL: Vector2 = Vector2(280, 46)
const JARAK_TOMBOL: float = 10.0
const NAMA_DESA_MAKS: int = 18
const USULAN_NAMA_DESA: Array[String] = [
	"Sukamaju", "Sukatani", "Mekarsari", "Sumberrejo", "Tanjungsari", "Wonosari", "Karangasem", "Sindangjaya",
	"Margamulya", "Cibeureum", "Pagerwangi", "Sidomukti", "Jatiluhur", "Kembangsari", "Rukun Makmur", "Gotong Royong",
]
const BAHASA: Array = [["id", "Bahasa Indonesia"], ["en", "English"]]
# --- kredit (juga dicatat di CREDITS.md) ---
const KREDIT_TIM: Array = [
	["Jaasir Yusuf Muhammad", "Lead Programmer"],
	["Varrel Aditya Pratama Avianto", "Lead Sound Engineer & Programmer"],
	["Pandega Abror Abiyyu Jagad", "2D Artist"],
	["Muhammad Rasyadiaz Yogatama", "UI/UX"],
]
const KREDIT_ASET: Array = [
	["Tree Asset Pack", "bigbuckbunny.itch.io/trees-assets-pack"],
	["RPG Building Pack", "the-pixel-nook.itch.io/rpg-building-pack"],
	["Pixelated Water Shader", "fcidade.itch.io/pixel-water-godot-shader-free"],
	["Pixel Grass & Flowers", "styloo.itch.io/pixel-grass-and-flowers"],
	["Tiny Neighbours (NPC)", "vryell.itch.io/tiny-neighbours"],
	["Font Bitcount Single", "Petr van Blokland / TYPETR (SIL OFL)"],
	["Dibuat dengan", "Godot Engine"],
]
const UKURAN_PANEL_KREDIT: Vector2 = Vector2(640, 460)
const KEC_GULIR_KREDIT: float = 28.0   # px/detik
const WARNA_TOMBOL: Color = Color("8f5a3c")
const WARNA_TOMBOL_TEPI: Color = Color("4a2a1a")
const WARNA_TOMBOL_SOROT: Color = Color("b0714b")
const WARNA_TOMBOL_TEKAN: Color = Color("704430")
const WARNA_TEKS: Color = Color(1.0, 0.96, 0.86)
const WARNA_GARIS: Color = Color(0.2, 0.12, 0.08)
const WARNA_PANEL: Color = Color("6e4029")

var _ukuran: Vector2
var _awan: Array[Node2D] = []
var _kec_awan: Array[float] = []
var _bukit_jauh: Node2D
var _desa: Node2D
var _panjang_desa: float = 0.0
var _pelaku: Array[Dictionary] = []   # {"node", "sprite", "kec", "kulit", "fps", "t"}
var _lapisan_jalan: Node2D
var _sisa_adegan: float = 2.0
var _adegan_ke: int = 0
var _logo: TextureRect
var _tombol: Array[Button] = []
var _panel_atur: PanelContainer
var _panel_kredit: PanelContainer
var _panel_muat: PanelContainer
var _panel_nama: PanelContainer
var _isian_nama: LineEdit
var _isi_kredit: VBoxContainer
var _tw_kredit: Tween
var _tirai: ColorRect
var _sibuk: bool = false
var _path_screenshot: String = ""
var _frame_screenshot: int = 120
var _frame: int = 0


func _ready() -> void:
	_ukuran = get_viewport_rect().size
	GameState.set_kecepatan(0)   # jam desa berhenti selama di menu
	Audio.putar_musik("menu")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--screenshot="):
			_path_screenshot = arg.trim_prefix("--screenshot=")
		elif arg.begins_with("--tunggu="):
			_frame_screenshot = int(arg.trim_prefix("--tunggu="))
	_buat_langit()
	_buat_bukit()
	_buat_desa()
	_buat_jalan()
	_lapisan_jalan = Node2D.new()   # karakter di atas jalan, di bawah logo/tombol/tirai
	add_child(_lapisan_jalan)
	_buat_kunang()
	_buat_logo()
	_buat_pengaturan()
	_buat_panel_muat()
	_buat_panel_nama()
	_buat_kredit()
	_buat_tombol()
	for p: Control in [_panel_atur, _panel_muat, _panel_nama, _panel_kredit]:
		move_child(p, -1)   # popup di atas tombol
	_buat_kaki()
	_tirai = ColorRect.new()
	_tirai.color = Color.BLACK
	_tirai.set_anchors_preset(Control.PRESET_FULL_RECT)
	_tirai.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_tirai)
	create_tween().tween_property(_tirai, "color:a", 0.0, 0.8)
	if OS.get_cmdline_user_args().has("--kredit"):   # uji: buka panel kredit
		_buka_kredit.call_deferred()


func _process(delta: float) -> void:
	for i in _awan.size():
		_awan[i].position.x += _kec_awan[i] * delta
		if _awan[i].position.x > _ukuran.x + 160.0:
			_awan[i].position.x = -160.0
	_bukit_jauh.position.x -= KEC_BUKIT_JAUH * delta
	if _bukit_jauh.position.x <= -_ukuran.x:
		_bukit_jauh.position.x += _ukuran.x
	_desa.position.x -= KEC_DESA * delta
	if _desa.position.x <= -_panjang_desa:
		_desa.position.x += _panjang_desa
	_sisa_adegan -= delta
	if _sisa_adegan <= 0.0:
		_sisa_adegan = randf_range(SELANG_ADEGAN.x, SELANG_ADEGAN.y)
		_mulai_adegan()
	_gerakkan_pelaku(delta)
	if not _path_screenshot.is_empty():
		_frame += 1
		if _frame == _frame_screenshot:
			get_viewport().get_texture().get_image().save_png(_path_screenshot)
			get_tree().quit()


# ---------------------------------------------------------------- langit

func _buat_langit() -> void:
	var grad: Gradient = Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.45, 0.78, 1.0])
	grad.colors = PackedColorArray(WARNA_LANGIT)
	var tex: GradientTexture2D = GradientTexture2D.new()
	tex.gradient = grad
	tex.fill_from = Vector2(0.5, 0.0)
	tex.fill_to = Vector2(0.5, 1.0)
	tex.width = 8
	tex.height = 256
	var langit: TextureRect = TextureRect.new()
	langit.texture = tex
	langit.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	langit.set_anchors_preset(Control.PRESET_FULL_RECT)
	langit.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	langit.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(langit)
	# bintang berkelip
	for i in JUMLAH_BINTANG:
		var b: ColorRect = ColorRect.new()
		var s: float = 2.0 if randf() < 0.8 else 3.0
		b.size = Vector2(s, s)
		b.position = Vector2(randf_range(0, _ukuran.x), randf_range(0, _ukuran.y * 0.5))
		b.color = Color(1, 1, 0.9, randf_range(0.3, 0.9))
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(b)
		var tw: Tween = b.create_tween().set_loops()
		tw.tween_interval(randf_range(0.0, 2.0))
		tw.tween_property(b, "modulate:a", 0.15, randf_range(0.6, 1.4)).set_trans(Tween.TRANS_SINE)
		tw.tween_property(b, "modulate:a", 1.0, randf_range(0.6, 1.4)).set_trans(Tween.TRANS_SINE)
	# bulan + cahaya berdenyut
	for lapis in 3:
		var cahaya: Polygon2D = Polygon2D.new()
		cahaya.polygon = _elips(Vector2.ZERO, Vector2.ONE * RADIUS_BULAN * (1.5 + lapis * 0.6), 32)
		cahaya.color = Color(1.0, 0.95, 0.75, 0.08)
		cahaya.position = POS_BULAN
		add_child(cahaya)
		var tw: Tween = cahaya.create_tween().set_loops()
		tw.tween_property(cahaya, "scale", Vector2.ONE * 1.08, 1.8 + lapis * 0.4).set_trans(Tween.TRANS_SINE)
		tw.tween_property(cahaya, "scale", Vector2.ONE, 1.8 + lapis * 0.4).set_trans(Tween.TRANS_SINE)
	var bulan: Polygon2D = Polygon2D.new()
	bulan.polygon = _elips(Vector2.ZERO, Vector2.ONE * RADIUS_BULAN, 32)
	bulan.color = Color("fff3c4")
	bulan.position = POS_BULAN
	add_child(bulan)
	for k: Array in [[Vector2(-12, -8), 7.0], [Vector2(10, 10), 9.0], [Vector2(14, -14), 4.0]]:
		var kawah: Polygon2D = Polygon2D.new()
		kawah.polygon = _elips(k[0], Vector2.ONE * float(k[1]), 16)
		kawah.color = Color("f1dc9a")
		bulan.add_child(kawah)
	# awan
	for i in JUMLAH_AWAN:
		var awan: Node2D = Node2D.new()
		for j in 3:
			var gumpal: Polygon2D = Polygon2D.new()
			gumpal.polygon = _elips(Vector2(j * 34 - 34, -absf(j - 1) * -8.0), Vector2(46, 20 + (12 if j == 1 else 0)), 20)
			gumpal.color = Color(1.0, 0.85, 0.9, 0.16)
			awan.add_child(gumpal)
		awan.position = Vector2(randf_range(0, _ukuran.x), randf_range(60, 300))
		awan.scale = Vector2.ONE * randf_range(0.7, 1.3)
		add_child(awan)
		_awan.append(awan)
		_kec_awan.append(randf_range(KEC_AWAN.x, KEC_AWAN.y))


func _buat_bukit() -> void:
	_bukit_jauh = Node2D.new()
	add_child(_bukit_jauh)
	for salin in 2:
		var p: Polygon2D = Polygon2D.new()
		p.polygon = _bentuk_bukit(_ukuran.x, 470.0, 50.0, 3.0, 0.7)
		p.color = WARNA_BUKIT_JAUH
		p.position.x = salin * _ukuran.x
		_bukit_jauh.add_child(p)
	var dekat: Polygon2D = Polygon2D.new()
	dekat.polygon = _bentuk_bukit(_ukuran.x, 540.0, 34.0, 2.0, 2.1)
	dekat.color = WARNA_BUKIT_DEKAT
	add_child(dekat)


## Bukit sinus yang menyambung di x=0 dan x=lebar (bisa diulang).
func _bentuk_bukit(lebar: float, y_dasar: float, tinggi: float, gelombang: float, fase: float) -> PackedVector2Array:
	var titik: PackedVector2Array = PackedVector2Array()
	var n: int = 48
	for i in n + 1:
		var x: float = lebar * i / n
		var t: float = TAU * gelombang * i / n
		titik.append(Vector2(x, y_dasar - tinggi * (0.6 * sin(t + fase) + 0.4 * sin(t * 2.0 + fase * 1.7))))
	titik.append(Vector2(lebar, _ukuran.y))
	titik.append(Vector2(0, _ukuran.y))
	return titik


# ---------------------------------------------------------------- desa bergulir

func _buat_desa() -> void:
	_desa = Node2D.new()
	add_child(_desa)
	var isi: Node2D = Node2D.new()
	_desa.add_child(isi)
	var x: float = 20.0
	var urutan: int = 0
	while x < _ukuran.x + 200.0:
		var path: String
		var skala: float = SKALA_RUMAH
		match urutan % 4:
			0, 2:
				path = "res://assets/bangunan/rumah_%d.png" % randi_range(1, 6)
			1:
				path = "res://assets/properti/pohon_%02d.png" % [1, 4, 8, 9, 12].pick_random()
				skala = 1.4
			_:
				path = TEX_LAMPU.resource_path
				skala = 1.3
		var tex: Texture2D = load(path)
		var sp: Sprite2D = Sprite2D.new()
		sp.texture = tex
		sp.scale = Vector2.ONE * skala
		sp.offset = Vector2(0.0, -tex.get_height() / 2.0)
		sp.position = Vector2(x + tex.get_width() * skala / 2.0, Y_TANAH)
		sp.modulate = Color(0.78, 0.72, 0.9)   # nuansa senja
		isi.add_child(sp)
		if path == TEX_LAMPU.resource_path:
			_tambah_cahaya_lampu(isi, sp.position + OFFSET_CAHAYA_LAMPU)
		x += tex.get_width() * skala + randf_range(6.0, 26.0)
		urutan += 1
	_panjang_desa = x
	var kedua: Node2D = isi.duplicate()
	kedua.position.x = _panjang_desa
	_desa.add_child(kedua)
	for lampu in kedua.get_children():
		if lampu is Polygon2D:
			_denyut(lampu)


func _tambah_cahaya_lampu(induk: Node2D, pos: Vector2) -> void:
	var c: Polygon2D = Polygon2D.new()
	c.polygon = _elips(Vector2.ZERO, Vector2.ONE * RADIUS_CAHAYA_LAMPU, 24)
	c.color = WARNA_CAHAYA_LAMPU
	c.position = pos
	induk.add_child(c)
	_denyut(c)


func _denyut(c: Polygon2D) -> void:
	var tw: Tween = c.create_tween().set_loops()
	tw.tween_property(c, "scale", Vector2.ONE * 1.15, randf_range(0.9, 1.3)).set_trans(Tween.TRANS_SINE)
	tw.tween_property(c, "scale", Vector2.ONE * 0.92, randf_range(0.9, 1.3)).set_trans(Tween.TRANS_SINE)


func _buat_jalan() -> void:
	var rumput_atas: ColorRect = ColorRect.new()
	rumput_atas.color = WARNA_RUMPUT.darkened(0.15)
	rumput_atas.position = Vector2(0, Y_TANAH)
	rumput_atas.size = Vector2(_ukuran.x, 18)
	add_child(rumput_atas)
	var jalan: ColorRect = ColorRect.new()
	jalan.color = WARNA_JALAN
	jalan.position = Vector2(0, Y_TANAH + 18)
	jalan.size = Vector2(_ukuran.x, 50)
	add_child(jalan)
	var rumput: ColorRect = ColorRect.new()
	rumput.color = WARNA_RUMPUT
	rumput.position = Vector2(0, Y_TANAH + 68)
	rumput.size = Vector2(_ukuran.x, _ukuran.y - Y_TANAH - 68)
	add_child(rumput)


func _buat_kunang() -> void:
	var p: CPUParticles2D = CPUParticles2D.new()
	p.amount = 40
	p.lifetime = 5.0
	p.preprocess = 5.0
	p.emission_shape = CPUParticles2D.EMISSION_SHAPE_RECTANGLE
	p.emission_rect_extents = Vector2(_ukuran.x / 2.0, 140)
	p.position = Vector2(_ukuran.x / 2.0, 520)
	p.direction = Vector2.UP
	p.spread = 180.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 4.0
	p.initial_velocity_max = 16.0
	p.scale_amount_min = 2.0
	p.scale_amount_max = 4.0
	var ramp: Gradient = Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.3, 0.7, 1.0])
	ramp.colors = PackedColorArray([Color(1, 0.95, 0.4, 0), Color(1, 0.95, 0.4, 0.9), Color(0.8, 1, 0.4, 0.8), Color(1, 0.95, 0.4, 0)])
	p.color_ramp = ramp
	add_child(p)


# ---------------------------------------------------------------- adegan jalan

## Bergantian: maling bawa karung dikejar hansip, atau warga jalan santai (kadang bawa hati).
func _mulai_adegan() -> void:
	_adegan_ke += 1
	var dari_kiri: bool = _adegan_ke % 2 == 0
	if _adegan_ke % 3 == 0:
		var w: Dictionary = _buat_pelaku(dari_kiri, KEC_WARGA, 8.0)
		if randf() < 0.5:
			_pasang_emote(w["node"], TEX_EMOTE_HATI)
		return
	var maling: Dictionary = _buat_pelaku(dari_kiri, KEC_MALING, 14.0)
	_jadikan_maling(maling["node"])
	get_tree().create_timer(JEDA_KEJAR).timeout.connect(func() -> void:
		var h: Dictionary = _buat_pelaku(dari_kiri, KEC_HANSIP, 14.0)
		_jadikan_hansip(h["node"])
		_pasang_emote(h["node"], TEX_EMOTE_SERU))


func _buat_pelaku(dari_kiri: bool, kec: float, fps: float) -> Dictionary:
	var node: Node2D = Node2D.new()
	node.position = Vector2(-40.0 if dari_kiri else _ukuran.x + 40.0, Y_JALAN + randf_range(-4, 4))
	var sp: Sprite2D = Sprite2D.new()
	sp.texture = load("res://assets/karakter/npc/npc_%02d.png" % randi_range(1, 15))
	sp.region_enabled = true
	sp.region_rect = Rect2(0, 16, 8 * 16, 12 * 16)
	sp.hframes = 8
	sp.vframes = 12
	sp.offset = Vector2(0, -8)
	sp.scale = Vector2.ONE * SKALA_KARAKTER
	sp.flip_h = dari_kiri
	node.add_child(sp)
	_lapisan_jalan.add_child(node)
	var d: Dictionary = {"node": node, "sprite": sp, "kec": kec if dari_kiri else -kec, "kulit": randi_range(0, 2), "fps": fps, "t": 0.0}
	_pelaku.append(d)
	return d


func _gerakkan_pelaku(delta: float) -> void:
	for i in range(_pelaku.size() - 1, -1, -1):
		var d: Dictionary = _pelaku[i]
		var node: Node2D = d["node"]
		node.position.x += float(d["kec"]) * delta
		d["t"] = float(d["t"]) + delta
		var kolom: int = 4 + int(float(d["t"]) * float(d["fps"])) % 4
		(d["sprite"] as Sprite2D).frame = (int(d["kulit"]) * 4 + 1) * 8 + kolom
		node.position.y += sin(float(d["t"]) * float(d["fps"]) * 1.6) * 0.4   # memantul kecil
		if node.position.x < -80.0 or node.position.x > _ukuran.x + 80.0:
			node.queue_free()
			_pelaku.remove_at(i)


func _jadikan_maling(node: Node2D) -> void:
	var s: float = SKALA_KARAKTER / 2.0
	var topeng: Polygon2D = Polygon2D.new()   # penutup mata hitam
	topeng.polygon = PackedVector2Array([Vector2(-7, -24), Vector2(7, -24), Vector2(7, -21), Vector2(-7, -21)])
	topeng.color = Color(0.08, 0.08, 0.1)
	topeng.scale = Vector2.ONE * s
	node.add_child(topeng)
	var karung: Polygon2D = Polygon2D.new()
	karung.polygon = _elips(Vector2(0, -16), Vector2(8, 9), 14)
	karung.color = Color("c9a46a")
	var ke_kanan: bool = (node.get_child(0) as Sprite2D).flip_h
	karung.position = Vector2(-14.0 if ke_kanan else 14.0, 0.0)   # karung di punggung (belakang arah lari)
	karung.scale = Vector2.ONE * s
	node.add_child(karung)
	var tw: Tween = karung.create_tween().set_loops()
	tw.tween_property(karung, "rotation", 0.25, 0.15)
	tw.tween_property(karung, "rotation", -0.25, 0.15)


func _jadikan_hansip(node: Node2D) -> void:
	var topi: Polygon2D = Polygon2D.new()
	topi.color = Color("3f6b2a")
	topi.polygon = PackedVector2Array([Vector2(-7, -31), Vector2(7, -31), Vector2(7, -27), Vector2(9, -26), Vector2(-9, -26), Vector2(-7, -27)])
	topi.scale = Vector2.ONE * SKALA_KARAKTER / 2.0
	node.add_child(topi)


func _pasang_emote(node: Node2D, tex: Texture2D) -> void:
	var e: Sprite2D = Sprite2D.new()
	e.texture = tex
	e.hframes = 4
	e.frame = 3
	e.scale = Vector2.ONE * 2.0
	e.position = Vector2(0, -62)
	node.add_child(e)
	var tw: Tween = e.create_tween().set_loops()
	tw.tween_property(e, "position:y", -70.0, 0.25).set_trans(Tween.TRANS_SINE)
	tw.tween_property(e, "position:y", -62.0, 0.25).set_trans(Tween.TRANS_SINE)


# ---------------------------------------------------------------- logo & tombol

func _buat_logo() -> void:
	_logo = TextureRect.new()
	_logo.texture = TEX_LOGO
	_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	_logo.size = TEX_LOGO.get_size() * SKALA_LOGO
	_logo.pivot_offset = _logo.size / 2.0
	var tujuan: Vector2 = Vector2((_ukuran.x - _logo.size.x) / 2.0, Y_LOGO)
	_logo.position = tujuan - Vector2(0, 420)
	_logo.gui_input.connect(_klik_logo)
	add_child(_logo)
	var tw: Tween = create_tween()
	tw.tween_interval(0.3)
	tw.tween_property(_logo, "position", tujuan, 1.1).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw.tween_property(_logo, "scale", Vector2(1.12, 0.88), 0.09)
	tw.tween_property(_logo, "scale", Vector2(0.94, 1.06), 0.12)
	tw.tween_property(_logo, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK)
	tw.tween_callback(_goyang_logo.bind(tujuan))


func _goyang_logo(dasar: Vector2) -> void:
	var naik: Tween = _logo.create_tween().set_loops()
	naik.tween_property(_logo, "position:y", dasar.y - 8.0, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	naik.tween_property(_logo, "position:y", dasar.y, 1.4).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	var putar: Tween = _logo.create_tween().set_loops()
	putar.tween_property(_logo, "rotation", deg_to_rad(1.6), 2.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	putar.tween_property(_logo, "rotation", deg_to_rad(-1.6), 2.1).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)


## Easter egg: klik logo → logo kenyal.
func _klik_logo(event: InputEvent) -> void:
	var m: InputEventMouseButton = event as InputEventMouseButton
	if m and m.pressed and m.button_index == MOUSE_BUTTON_LEFT:
		Audio.putar_sfx("ui_klik")
		var tw: Tween = _logo.create_tween()
		tw.tween_property(_logo, "scale", Vector2(1.18, 0.84), 0.08)
		tw.tween_property(_logo, "scale", Vector2(0.9, 1.12), 0.1)
		tw.tween_property(_logo, "scale", Vector2.ONE, 0.35).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func _buat_tombol() -> void:
	var data: Array = [["Main Baru", _main_baru], ["Muat Game", _buka.bind(_panel_muat)], ["Pengaturan", _buka.bind(_panel_atur)],
		["Kredit", _buka_kredit], ["Keluar", _keluar]]
	for i in data.size():
		var b: Button = Button.new()
		b.text = tr(data[i][0])
		if data[i][0] == "Muat Game" and not Simpanan.ada_simpanan():
			b.disabled = true
			b.tooltip_text = tr("Belum ada simpanan.")
		b.focus_mode = Control.FOCUS_NONE
		b.size = UKURAN_TOMBOL
		b.position = Vector2((_ukuran.x - UKURAN_TOMBOL.x) / 2.0, Y_TOMBOL + i * (UKURAN_TOMBOL.y + JARAK_TOMBOL))
		b.pivot_offset = UKURAN_TOMBOL / 2.0
		b.add_theme_font_size_override("font_size", 24)
		b.add_theme_color_override("font_color", WARNA_TEKS)
		b.add_theme_color_override("font_hover_color", Color.WHITE)
		b.add_theme_color_override("font_outline_color", WARNA_GARIS)
		b.add_theme_constant_override("outline_size", 6)
		b.add_theme_stylebox_override("normal", _gaya(WARNA_TOMBOL))
		b.add_theme_stylebox_override("hover", _gaya(WARNA_TOMBOL_SOROT))
		b.add_theme_stylebox_override("pressed", _gaya(WARNA_TOMBOL_TEKAN))
		b.add_theme_stylebox_override("disabled", _gaya(WARNA_TOMBOL.darkened(0.35)))
		b.add_theme_color_override("font_disabled_color", Color(WARNA_TEKS, 0.45))
		b.pressed.connect(_tekan.bind(b, data[i][1]))
		b.mouse_entered.connect(_sorot.bind(b, true))
		b.mouse_exited.connect(_sorot.bind(b, false))
		b.scale = Vector2.ZERO
		add_child(b)
		_tombol.append(b)
		var tw: Tween = b.create_tween()
		tw.tween_interval(1.5 + i * 0.14)
		tw.tween_property(b, "scale", Vector2.ONE, 0.45).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func _gaya(warna: Color) -> StyleBoxFlat:
	var g: StyleBoxFlat = StyleBoxFlat.new()
	g.bg_color = warna
	g.border_color = WARNA_TOMBOL_TEPI
	g.set_border_width_all(3)
	g.shadow_color = Color(0, 0, 0, 0.4)
	g.shadow_offset = Vector2(4, 4)
	g.set_content_margin_all(8)
	return g


func _sorot(b: Button, masuk: bool) -> void:
	if _sibuk or b.scale == Vector2.ZERO:
		return
	var tw: Tween = b.create_tween()
	if masuk:
		tw.tween_property(b, "scale", Vector2.ONE * 1.08, 0.12).set_trans(Tween.TRANS_BACK)
		tw.parallel().tween_property(b, "rotation", deg_to_rad(-2.0), 0.08)
		tw.tween_property(b, "rotation", deg_to_rad(2.0), 0.1)
		tw.tween_property(b, "rotation", 0.0, 0.1)
	else:
		tw.tween_property(b, "scale", Vector2.ONE, 0.12)
		tw.parallel().tween_property(b, "rotation", 0.0, 0.1)


func _tekan(b: Button, aksi: Callable) -> void:
	if _sibuk or _ada_popup():
		return
	var tw: Tween = b.create_tween()
	tw.tween_property(b, "scale", Vector2(1.15, 0.85), 0.06)
	tw.tween_property(b, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK)
	tw.tween_callback(aksi)


func _buat_kaki() -> void:
	var l: Label = Label.new()
	l.text = "© 2026 Terra Interactive"
	l.add_theme_font_size_override("font_size", 13)
	l.add_theme_color_override("font_color", Color(1, 1, 1, 0.75))
	l.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.6))
	l.add_theme_constant_override("outline_size", 4)
	l.position = Vector2(16, _ukuran.y - 28)
	add_child(l)
	var v: Label = l.duplicate()
	v.text = tr(VERSI)
	v.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	v.size = Vector2(240, 20)
	v.position = Vector2(_ukuran.x - 256, _ukuran.y - 28)
	add_child(v)


# ---------------------------------------------------------------- aksi

func _ada_popup() -> bool:
	for p: Control in [_panel_atur, _panel_muat, _panel_nama, _panel_kredit]:
		if p.visible:
			return true
	return false


## Main Baru → popup nama desa dulu.
func _main_baru() -> void:
	_isian_nama.text = USULAN_NAMA_DESA.pick_random()
	_buka(_panel_nama)
	_isian_nama.grab_focus.call_deferred()
	_isian_nama.select_all.call_deferred()


func _mulai_baru() -> void:
	var nama: String = _isian_nama.text.strip_edges()
	if nama.is_empty():
		_goyang(_isian_nama)
		return
	if not nama.to_lower().begins_with("desa "):
		nama = "Desa " + nama
	_panel_nama.visible = false
	GameState.mulai_baru(nama)
	GameState.tutorial_diminta = not bool(Simpanan.ambil("tutorial_selesai", false))
	_transisi_ke_desa()


func _muat(slot: int) -> void:
	if not GameState.muat_dari_slot(slot):
		return
	_panel_muat.visible = false
	GameState.tutorial_diminta = false
	_transisi_ke_desa()


func _goyang(c: Control) -> void:
	var asal: float = c.position.x
	var tw: Tween = c.create_tween()
	for dx: float in [-8.0, 8.0, -5.0, 5.0, 0.0]:
		tw.tween_property(c, "position:x", asal + dx, 0.05)


func _transisi_ke_desa() -> void:
	_sibuk = true
	Audio.stop_musik()
	for i in _tombol.size():
		var tw: Tween = _tombol[i].create_tween()
		tw.tween_interval(i * 0.06)
		tw.tween_property(_tombol[i], "scale", Vector2.ZERO, 0.25).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	var tl: Tween = _logo.create_tween()
	tl.tween_property(_logo, "scale", Vector2.ONE * 1.25, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tl.parallel().tween_property(_logo, "modulate:a", 0.0, 0.6)
	var t: Tween = create_tween()
	t.tween_interval(0.35)
	t.tween_property(_tirai, "color:a", 1.0, 0.6)
	t.tween_callback(func() -> void:
		GameState.set_kecepatan(1)
		get_tree().change_scene_to_file(SCENE_DESA))


func _keluar() -> void:
	_sibuk = true
	var t: Tween = create_tween()
	t.tween_property(_tirai, "color:a", 1.0, 0.4)
	t.tween_callback(get_tree().quit)


## Popup muncul kenyal di tengah layar.
func _buka(p: PanelContainer) -> void:
	p.visible = true
	p.scale = Vector2.ONE * 0.6
	p.modulate.a = 0.0
	var tw: Tween = p.create_tween()
	tw.tween_property(p, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(p, "modulate:a", 1.0, 0.2)


## Kerangka popup: panel cokelat di tengah + kolom isi (judul sudah ditambahkan).
func _popup(judul: String, lebar: float) -> Array:
	var p: PanelContainer = PanelContainer.new()
	var gaya: StyleBoxFlat = _gaya(WARNA_PANEL)
	gaya.set_content_margin_all(20)
	p.add_theme_stylebox_override("panel", gaya)
	p.custom_minimum_size = Vector2(lebar, 0)
	p.visible = false
	add_child(p)
	var kol: VBoxContainer = VBoxContainer.new()
	kol.add_theme_constant_override("separation", 10)
	p.add_child(kol)
	kol.add_child(_label(judul, 24))
	p.resized.connect(func() -> void:
		p.position = (_ukuran - p.size) / 2.0
		p.pivot_offset = p.size / 2.0)
	return [p, kol]


func _tombol_kecil(teks: String, aksi: Callable) -> Button:
	var b: Button = Button.new()
	b.text = teks
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_stylebox_override("normal", _gaya(WARNA_TOMBOL))
	b.add_theme_stylebox_override("hover", _gaya(WARNA_TOMBOL_SOROT))
	b.add_theme_stylebox_override("pressed", _gaya(WARNA_TOMBOL_TEKAN))
	b.add_theme_stylebox_override("disabled", _gaya(WARNA_TOMBOL.darkened(0.35)))
	b.add_theme_color_override("font_color", WARNA_TEKS)
	b.add_theme_color_override("font_disabled_color", Color(WARNA_TEKS, 0.45))
	b.pressed.connect(aksi)
	return b


func _buat_pengaturan() -> void:
	var r: Array = _popup(tr("Pengaturan"), 460.0)
	_panel_atur = r[0]
	var kol: VBoxContainer = r[1]
	kol.add_child(_label(tr("Bahasa"), 16))
	var pilih: OptionButton = OptionButton.new()
	pilih.focus_mode = Control.FOCUS_NONE
	for b: Array in BAHASA:
		pilih.add_item(b[1])
		if b[0] == TranslationServer.get_locale().substr(0, 2):
			pilih.select(pilih.item_count - 1)
	pilih.item_selected.connect(func(i: int) -> void:
		Simpanan.simpan("bahasa", BAHASA[i][0])
		TranslationServer.set_locale(BAHASA[i][0])
		get_tree().reload_current_scene())
	kol.add_child(pilih)
	kol.add_child(_label(tr("Musik"), 16))
	kol.add_child(_geser(Audio.BUS_MUSIK, "volume_musik"))
	kol.add_child(_label(tr("Efek suara"), 16))
	kol.add_child(_geser(Audio.BUS_SFX, "volume_sfx"))
	var cek: CheckBox = CheckBox.new()
	cek.text = tr("Tampilkan tutorial lagi saat Main Baru")
	cek.focus_mode = Control.FOCUS_NONE
	cek.add_theme_color_override("font_color", WARNA_TEKS)
	cek.button_pressed = not bool(Simpanan.ambil("tutorial_selesai", false))
	cek.toggled.connect(func(nyala: bool) -> void: Simpanan.simpan("tutorial_selesai", not nyala))
	kol.add_child(cek)
	kol.add_child(_tombol_kecil(tr("Tutup"), func() -> void: _panel_atur.visible = false))


## Muat Game: daftar slot (0 = otomatis). Slot kosong tidak bisa dipilih.
func _buat_panel_muat() -> void:
	var r: Array = _popup(tr("Muat Game"), 560.0)
	_panel_muat = r[0]
	var kol: VBoxContainer = r[1]
	for slot in Simpanan.JUMLAH_SLOT:
		var b: Button = _tombol_kecil(PANEL_PENGATURAN.teks_slot(slot), _muat.bind(slot))
		b.disabled = not Simpanan.ada_slot(slot)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size", 14)
		kol.add_child(b)
	kol.add_child(_tombol_kecil(tr("Tutup"), func() -> void: _panel_muat.visible = false))


## Main Baru: beri nama desa (Enter = mulai, tombol dadu = usulan acak).
func _buat_panel_nama() -> void:
	var r: Array = _popup(tr("Beri nama desamu"), 460.0)
	_panel_nama = r[0]
	var kol: VBoxContainer = r[1]
	kol.add_child(_label(tr("Nama ini akan dipakai sepanjang permainan."), 14))
	var baris: HBoxContainer = HBoxContainer.new()
	baris.add_theme_constant_override("separation", 8)
	kol.add_child(baris)
	var awalan: Label = _label(tr("Desa"), 20)
	baris.add_child(awalan)
	_isian_nama = LineEdit.new()
	_isian_nama.max_length = NAMA_DESA_MAKS
	_isian_nama.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_isian_nama.add_theme_font_size_override("font_size", 20)
	_isian_nama.placeholder_text = "Sukamaju"
	_isian_nama.text_submitted.connect(func(_t: String) -> void: _mulai_baru())
	baris.add_child(_isian_nama)
	baris.add_child(_tombol_kecil(tr("Acak"), func() -> void:
		_isian_nama.text = USULAN_NAMA_DESA.pick_random()
		Audio.putar_sfx("ui_klik")))
	var bawah: HBoxContainer = HBoxContainer.new()
	bawah.add_theme_constant_override("separation", 8)
	bawah.alignment = BoxContainer.ALIGNMENT_END
	kol.add_child(bawah)
	bawah.add_child(_tombol_kecil(tr("Batal"), func() -> void: _panel_nama.visible = false))
	bawah.add_child(_tombol_kecil(tr("Mulai!"), _mulai_baru))


## Kredit: daftar tim & aset bergulir ke atas pelan-pelan (berulang), klik Tutup untuk kembali.
func _buat_kredit() -> void:
	_panel_kredit = PanelContainer.new()
	var gaya: StyleBoxFlat = _gaya(WARNA_PANEL)
	gaya.set_content_margin_all(16)
	_panel_kredit.add_theme_stylebox_override("panel", gaya)
	_panel_kredit.size = UKURAN_PANEL_KREDIT
	_panel_kredit.position = (_ukuran - UKURAN_PANEL_KREDIT) / 2.0
	_panel_kredit.pivot_offset = UKURAN_PANEL_KREDIT / 2.0
	_panel_kredit.visible = false
	add_child(_panel_kredit)
	var kol: VBoxContainer = VBoxContainer.new()
	kol.add_theme_constant_override("separation", 10)
	_panel_kredit.add_child(kol)
	var jendela: Control = Control.new()   # area gulir (isi dipotong di tepinya)
	jendela.clip_contents = true
	jendela.size_flags_vertical = Control.SIZE_EXPAND_FILL
	kol.add_child(jendela)
	_isi_kredit = VBoxContainer.new()
	_isi_kredit.add_theme_constant_override("separation", 4)
	_isi_kredit.size.x = UKURAN_PANEL_KREDIT.x - 32.0
	jendela.add_child(_isi_kredit)
	var logo: TextureRect = TextureRect.new()
	logo.texture = TEX_LOGO
	logo.custom_minimum_size = TEX_LOGO.get_size() * 0.8
	logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_isi_kredit.add_child(logo)
	_isi_kredit.add_child(_label_tengah(tr("oleh Terra Interactive"), 16, WARNA_TEKS))
	_isi_kredit.add_child(_jarak(28))
	_isi_kredit.add_child(_label_tengah(tr("TIM"), 22, Color("ffd27a")))
	for t: Array in KREDIT_TIM:
		_isi_kredit.add_child(_jarak(6))
		_isi_kredit.add_child(_label_tengah(t[0], 18, WARNA_TEKS))
		_isi_kredit.add_child(_label_tengah(tr(t[1]), 14, Color(WARNA_TEKS, 0.7)))
	_isi_kredit.add_child(_jarak(28))
	_isi_kredit.add_child(_label_tengah(tr("ASET"), 22, Color("ffd27a")))
	for a: Array in KREDIT_ASET:
		_isi_kredit.add_child(_jarak(6))
		_isi_kredit.add_child(_label_tengah(tr(a[0]), 16, WARNA_TEKS))
		_isi_kredit.add_child(_label_tengah(a[1], 13, Color(WARNA_TEKS, 0.7)))
	_isi_kredit.add_child(_jarak(28))
	_isi_kredit.add_child(_label_tengah(tr("Terima kasih sudah bermain!"), 18, Color("b6f08a")))
	var tutup: Button = Button.new()
	tutup.text = tr("Tutup")
	tutup.focus_mode = Control.FOCUS_NONE
	tutup.add_theme_stylebox_override("normal", _gaya(WARNA_TOMBOL))
	tutup.add_theme_stylebox_override("hover", _gaya(WARNA_TOMBOL_SOROT))
	tutup.add_theme_stylebox_override("pressed", _gaya(WARNA_TOMBOL_TEKAN))
	tutup.add_theme_color_override("font_color", WARNA_TEKS)
	tutup.pressed.connect(func() -> void:
		_panel_kredit.visible = false
		if _tw_kredit and _tw_kredit.is_valid():
			_tw_kredit.kill())
	kol.add_child(tutup)


func _buka_kredit() -> void:
	_panel_kredit.visible = true
	_panel_kredit.scale = Vector2.ONE * 0.6
	_panel_kredit.modulate.a = 0.0
	var tw: Tween = _panel_kredit.create_tween()
	tw.tween_property(_panel_kredit, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.parallel().tween_property(_panel_kredit, "modulate:a", 1.0, 0.2)
	_gulir_kredit.call_deferred()


func _gulir_kredit() -> void:
	var tinggi_jendela: float = (_isi_kredit.get_parent() as Control).size.y
	var tinggi_isi: float = _isi_kredit.get_combined_minimum_size().y
	if _tw_kredit and _tw_kredit.is_valid():
		_tw_kredit.kill()
	_isi_kredit.position.y = 12.0
	_tw_kredit = _isi_kredit.create_tween().set_loops()
	_tw_kredit.tween_interval(1.2)
	_tw_kredit.tween_property(_isi_kredit, "position:y", -tinggi_isi, (tinggi_isi + 12.0) / KEC_GULIR_KREDIT)
	_tw_kredit.tween_property(_isi_kredit, "position:y", tinggi_jendela, 0.0)
	_tw_kredit.tween_property(_isi_kredit, "position:y", 12.0, (tinggi_jendela - 12.0) / KEC_GULIR_KREDIT)


func _label_tengah(teks: String, ukuran: int, warna: Color) -> Label:
	var l: Label = _label(teks, ukuran)
	l.add_theme_color_override("font_color", warna)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return l


func _jarak(tinggi: float) -> Control:
	var c: Control = Control.new()
	c.custom_minimum_size = Vector2(0, tinggi)
	return c


func _label(teks: String, ukuran: int) -> Label:
	var l: Label = Label.new()
	l.text = teks
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", WARNA_TEKS)
	l.add_theme_color_override("font_outline_color", WARNA_GARIS)
	l.add_theme_constant_override("outline_size", 5)
	return l


func _geser(bus: String, kunci: String) -> HSlider:
	var s: HSlider = HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = Audio.get_volume(bus)
	s.focus_mode = Control.FOCUS_NONE
	s.value_changed.connect(func(v: float) -> void:
		Audio.set_volume(bus, v)
		Simpanan.simpan(kunci, v))
	return s


func _elips(pusat: Vector2, r: Vector2, n: int) -> PackedVector2Array:
	var titik: PackedVector2Array = PackedVector2Array()
	for i in n:
		var a: float = TAU * i / n
		titik.append(pusat + Vector2(cos(a) * r.x, sin(a) * r.y))
	return titik
