extends Control
## Splash pembuka: logo Terra Interactive fade in → tahan → fade out → menu utama.
## Klik / tombol apa saja = lewati.
## Argumen dev: --menu = langsung ke menu; argumen lain (--jam=, --misi=, --screenshot= ...) = langsung ke desa.

const SCENE_MENU: String = "res://scenes/menu_utama.tscn"
const SCENE_DESA: String = "res://scenes/desa.tscn"
const TEX_LOGO: Texture2D = preload("res://assets/ui/logo/terra_interactive.png")
const WARNA_LATAR: Color = Color("141118")
const LEBAR_LOGO: float = 560.0
const JEDA_AWAL: float = 0.4
const LAMA_MASUK: float = 1.0
const LAMA_TAHAN: float = 1.4
const LAMA_KELUAR: float = 0.8

var _logo: TextureRect
var _selesai: bool = false


func _ready() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.has("--menu"):
		_pindah.call_deferred(SCENE_MENU)
		return
	if not args.is_empty():
		_pindah.call_deferred(SCENE_DESA)
		return
	GameState.set_kecepatan(0)   # jam desa berhenti selama splash & menu
	var latar: ColorRect = ColorRect.new()
	latar.color = WARNA_LATAR
	latar.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(latar)
	_logo = TextureRect.new()
	_logo.texture = TEX_LOGO
	_logo.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR   # logo vektor, bukan pixel art
	_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	var tinggi: float = LEBAR_LOGO * TEX_LOGO.get_height() / TEX_LOGO.get_width()
	_logo.size = Vector2(LEBAR_LOGO, tinggi)
	_logo.position = (get_viewport_rect().size - _logo.size) / 2.0
	_logo.pivot_offset = _logo.size / 2.0
	_logo.modulate.a = 0.0
	_logo.scale = Vector2.ONE * 0.94
	add_child(_logo)
	var tw: Tween = create_tween()
	tw.tween_interval(JEDA_AWAL)
	tw.tween_property(_logo, "modulate:a", 1.0, LAMA_MASUK).set_trans(Tween.TRANS_SINE)
	tw.parallel().tween_property(_logo, "scale", Vector2.ONE, LAMA_MASUK + LAMA_TAHAN).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tw.tween_interval(LAMA_TAHAN)
	tw.tween_property(_logo, "modulate:a", 0.0, LAMA_KELUAR).set_trans(Tween.TRANS_SINE)
	tw.tween_callback(_pindah.bind(SCENE_MENU))


func _input(event: InputEvent) -> void:
	if _selesai or _logo == null:
		return
	if (event is InputEventKey or event is InputEventMouseButton) and event.is_pressed():
		_selesai = true
		var tw: Tween = create_tween()
		tw.tween_property(_logo, "modulate:a", 0.0, 0.25)
		tw.tween_callback(_pindah.bind(SCENE_MENU))


func _pindah(scene: String) -> void:
	_selesai = true
	get_tree().change_scene_to_file(scene)
