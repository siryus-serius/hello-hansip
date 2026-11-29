extends Control
## Menu utama: Lanjutkan (kalau ada simpanan), Main Baru, Keluar.

const SCENE_DESA: String = "res://scenes/desa.tscn"
const WARNA_LATAR: Color = Color("2a3b2a")
const TEX_BALAI: Texture2D = preload("res://assets/bangunan/balai_desa.png")
const TEX_POS: Texture2D = preload("res://assets/bangunan/pos_hansip.png")
const TEX_HANSIP: Texture2D = preload("res://assets/karakter/potret_01.png")
const TEX_PANEL: Texture2D = preload("res://assets/ui/panel/template.png")


func _ready() -> void:
	theme = Tema.buat()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var latar: ColorRect = ColorRect.new()
	latar.color = WARNA_LATAR
	latar.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(latar)
	_gambar(TEX_BALAI, Vector2(640, 370), 3.5)
	_gambar(TEX_POS, Vector2(330, 420), 3.0)
	_gambar(TEX_HANSIP, Vector2(960, 420), 3.0)

	var panel: NinePatchRect = NinePatchRect.new()
	panel.texture = TEX_PANEL
	for s in [SIDE_LEFT, SIDE_TOP, SIDE_RIGHT, SIDE_BOTTOM]:
		panel.set_patch_margin(s, 24)
	panel.position = Vector2(440, 40)
	panel.size = Vector2(400, 150)
	add_child(panel)
	var judul: Label = Label.new()
	judul.text = "Hello Hansip"
	judul.add_theme_font_size_override("font_size", 48)
	judul.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	judul.position = Vector2(0, 26)
	judul.size = Vector2(400, 60)
	panel.add_child(judul)
	var sub: Label = Label.new()
	sub.text = "Kampungmu, hansipmu, kopimu."
	sub.add_theme_font_size_override("font_size", 16)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	sub.position = Vector2(0, 92)
	sub.size = Vector2(400, 24)
	panel.add_child(sub)

	var tombol: VBoxContainer = VBoxContainer.new()
	tombol.position = Vector2(500, 540)
	tombol.size = Vector2(280, 150)
	tombol.add_theme_constant_override("separation", 8)
	add_child(tombol)
	var lanjut: Button = _tombol("Lanjutkan", _lanjutkan)
	lanjut.disabled = not GameState.ada_simpanan()
	tombol.add_child(lanjut)
	if GameState.ada_simpanan():
		var info: Label = Label.new()
		info.text = GameState.info_simpanan()
		info.add_theme_font_size_override("font_size", 12)
		info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		tombol.add_child(info)
	tombol.add_child(_tombol("Main Baru", _main_baru))
	tombol.add_child(_tombol("Keluar", func() -> void: get_tree().quit()))
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--screenshot="):
			await get_tree().create_timer(0.5).timeout
			get_viewport().get_texture().get_image().save_png(arg.trim_prefix("--screenshot="))
			get_tree().quit()


func _gambar(tex: Texture2D, pos: Vector2, skala: float) -> void:
	var s: Sprite2D = Sprite2D.new()
	s.texture = tex
	s.position = pos
	s.scale = Vector2.ONE * skala
	add_child(s)


func _tombol(teks: String, aksi: Callable) -> Button:
	var b: Button = Button.new()
	b.text = teks
	b.custom_minimum_size = Vector2(280, 40)
	b.add_theme_font_size_override("font_size", 18)
	b.pressed.connect(aksi)
	return b


func _lanjutkan() -> void:
	if GameState.siapkan_muat():
		get_tree().change_scene_to_file(SCENE_DESA)


func _main_baru() -> void:
	GameState.mulai_baru()
	get_tree().change_scene_to_file(SCENE_DESA)
