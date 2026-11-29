class_name PanelDasar
extends NinePatchRect
## Panel jendela umum: judul, tombol tutup, isi bergulir. Turunannya mengisi `isi` lewat _bangun()/segarkan().

signal ditutup

const WARNA_KARTU: Color = Color("6e4029")
const WARNA_TEPI_KARTU: Color = Color("4a2a1a")
const WARNA_REDUP: Color = Color(1.0, 0.96, 0.86, 0.75)
const WARNA_BAHAYA: Color = Color("ff8a70")
const WARNA_BAIK: Color = Color("b6f08a")

@onready var judul: Label = $Judul
@onready var isi: VBoxContainer = $Gulir/Isi


func _ready() -> void:
	$Tutup.pressed.connect(tutup)
	visible = false
	_bangun()


func buka() -> void:
	visible = true
	segarkan()


func tutup() -> void:
	visible = false
	ditutup.emit()


func _unhandled_key_input(event: InputEvent) -> void:
	var k: InputEventKey = event as InputEventKey
	if visible and k and k.pressed and k.physical_keycode == KEY_ESCAPE:
		tutup()
		get_viewport().set_input_as_handled()


## Turunan: buat kontrol sekali.
func _bangun() -> void:
	pass


## Turunan: perbarui angka.
func segarkan() -> void:
	pass


# ---- pembantu ----

func label(teks: String, ukuran: int = 15, warna: Color = Color(1, 0.96, 0.86)) -> Label:
	var l: Label = Label.new()
	l.text = teks
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", warna)
	# Bungkus teks agar tidak keluar dari kartu/panel (font Bitcount lebar).
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l


func tombol(teks: String, aksi: Callable) -> Button:
	var b: Button = Button.new()
	b.text = teks
	b.pressed.connect(aksi)
	b.focus_mode = Control.FOCUS_NONE
	return b


func kartu() -> PanelContainer:
	var p: PanelContainer = PanelContainer.new()
	var gaya: StyleBoxFlat = StyleBoxFlat.new()
	gaya.bg_color = WARNA_KARTU
	gaya.border_color = WARNA_TEPI_KARTU
	gaya.set_border_width_all(2)
	gaya.set_content_margin_all(8)
	p.add_theme_stylebox_override("panel", gaya)
	return p


func bar(tex: Texture2D, lebar: float) -> TextureProgressBar:
	var b: TextureProgressBar = TextureProgressBar.new()
	b.texture_under = tex
	b.texture_progress = tex
	b.tint_under = Color(0.25, 0.22, 0.22)
	b.nine_patch_stretch = true
	b.custom_minimum_size = Vector2(lebar, 18)
	return b


func rupiah(n: int) -> String:
	var s: String = str(absi(n))
	var hasil: String = ""
	while s.length() > 3:
		hasil = "." + s.substr(s.length() - 3) + hasil
		s = s.substr(0, s.length() - 3)
	return "%sRp %s%s" % ["-" if n < 0 else "", s, hasil]
