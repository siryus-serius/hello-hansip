extends CanvasLayer
## Penunjuk FPS kecil di pojok kanan atas (Pengaturan "Tampilkan FPS").

var _label: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_label = Label.new()
	_label.add_theme_font_size_override("font_size", 12)
	_label.add_theme_color_override("font_color", Color("b6f08a"))
	_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_label.add_theme_constant_override("outline_size", 4)
	_label.position = Vector2(8, 4)
	add_child(_label)


func _process(_delta: float) -> void:
	_label.text = "FPS %d" % Engine.get_frames_per_second()
