extends CanvasLayer
## Layar Game Over (kepercayaan habis). Dipasang HUD saat GameState.game_over.
## Papan GAME OVER jatuh memantul, alasan, statistik, tombol Muat simpanan otomatis / Menu Utama.

const LAYER_KALAH: int = 20
const TEX_GAME_OVER: Texture2D = preload("res://assets/ui/panel/game_over.png")
const SCENE_MENU: String = "res://scenes/menu_utama.tscn"
const SCENE_DESA: String = "res://scenes/desa.tscn"
const SKALA_PAPAN: float = 0.45
const WARNA_TEKS: Color = Color(1.0, 0.96, 0.86)

var alasan: String = ""


func _ready() -> void:
	layer = LAYER_KALAH
	Audio.putar_musik("game_over")
	var ukuran: Vector2 = get_viewport().get_visible_rect().size
	var redup: ColorRect = ColorRect.new()
	redup.color = Color(0.05, 0.02, 0.04, 0.0)
	redup.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(redup)
	create_tween().tween_property(redup, "color:a", 0.78, 0.6)

	var papan: TextureRect = TextureRect.new()
	papan.texture = TEX_GAME_OVER
	papan.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	papan.size = TEX_GAME_OVER.get_size() * SKALA_PAPAN
	papan.pivot_offset = papan.size / 2.0
	var tujuan: Vector2 = Vector2((ukuran.x - papan.size.x) / 2.0, 70.0)
	papan.position = tujuan - Vector2(0, 500)
	add_child(papan)
	var tw: Tween = create_tween()
	tw.tween_interval(0.3)
	tw.tween_property(papan, "position", tujuan, 0.9).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func() -> void:
		var goyang: Tween = papan.create_tween().set_loops()
		goyang.tween_property(papan, "rotation", deg_to_rad(-2.0), 1.2).set_trans(Tween.TRANS_SINE)
		goyang.tween_property(papan, "rotation", deg_to_rad(2.0), 1.2).set_trans(Tween.TRANS_SINE))

	var kol: VBoxContainer = VBoxContainer.new()
	kol.add_theme_constant_override("separation", 8)
	kol.position = Vector2((ukuran.x - 560.0) / 2.0, tujuan.y + papan.size.y + 16.0)
	kol.custom_minimum_size = Vector2(560, 0)
	kol.modulate.a = 0.0
	add_child(kol)
	kol.add_child(_label(alasan, 18, Color("ff9a80")))
	kol.add_child(_label(tr("%s bertahan %d hari · %d maling tertangkap · %d kecurian · Balai Lv%d") % [
		GameState.nama_desa, GameState.hari, GameState.total_tertangkap, GameState.total_kecurian, GameState.level_balai], 14, WARNA_TEKS))
	var baris: HBoxContainer = HBoxContainer.new()
	baris.alignment = BoxContainer.ALIGNMENT_CENTER
	baris.add_theme_constant_override("separation", 12)
	kol.add_child(baris)
	var muat: Button = _tombol(tr("Muat simpanan otomatis"), func() -> void:
		if GameState.muat_dari_slot(GameState.SLOT_OTOMATIS):
			GameState.set_kecepatan(1)
			get_tree().change_scene_to_file(SCENE_DESA))
	muat.disabled = not Simpanan.ada_slot(GameState.SLOT_OTOMATIS)
	baris.add_child(muat)
	baris.add_child(_tombol(tr("Menu Utama"), func() -> void: get_tree().change_scene_to_file(SCENE_MENU)))
	var tk: Tween = create_tween()
	tk.tween_interval(1.3)
	tk.tween_property(kol, "modulate:a", 1.0, 0.5)


func _label(teks: String, ukuran: int, warna: Color) -> Label:
	var l: Label = Label.new()
	l.text = teks
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", warna)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 5)
	return l


func _tombol(teks: String, aksi: Callable) -> Button:
	var b: Button = Button.new()
	b.text = teks
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(220, 44)
	b.add_theme_font_size_override("font_size", 16)
	b.pressed.connect(aksi)
	return b
