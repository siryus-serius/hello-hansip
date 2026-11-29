class_name Tema
extends RefCounted
## Tema UI bersama (HUD, panel, menu utama): teks krem bergaris cokelat, tombol kayu.

const WARNA_TEKS: Color = Color(1.0, 0.96, 0.86)
const WARNA_GARIS: Color = Color(0.2, 0.12, 0.08)
const UKURAN_FONT: int = 16
const GARIS_FONT: int = 5
const WARNA_TOMBOL: Color = Color("8f5a3c")
const WARNA_TOMBOL_TEPI: Color = Color("5f3a28")
const WARNA_TOMBOL_SOROT: Color = Color("a56b48")
const WARNA_TOMBOL_TEKAN: Color = Color("704430")
const WARNA_TOMBOL_MATI: Color = Color("5a4a42")


static func buat() -> Theme:
	var tema: Theme = Theme.new()
	tema.default_font_size = UKURAN_FONT
	tema.set_color("font_color", "Label", WARNA_TEKS)
	tema.set_color("font_outline_color", "Label", WARNA_GARIS)
	tema.set_constant("outline_size", "Label", GARIS_FONT)
	for jenis in ["Button", "OptionButton", "CheckButton"]:
		tema.set_stylebox("normal", jenis, gaya_tombol(WARNA_TOMBOL))
		tema.set_stylebox("hover", jenis, gaya_tombol(WARNA_TOMBOL_SOROT))
		tema.set_stylebox("pressed", jenis, gaya_tombol(WARNA_TOMBOL_TEKAN))
		tema.set_stylebox("disabled", jenis, gaya_tombol(WARNA_TOMBOL_MATI))
		tema.set_color("font_color", jenis, WARNA_TEKS)
		tema.set_color("font_disabled_color", jenis, Color(WARNA_TEKS, 0.45))
		tema.set_font_size("font_size", jenis, 14)
	tema.set_color("font_color", "TooltipLabel", WARNA_TEKS)
	return tema


static func gaya_tombol(warna: Color) -> StyleBoxFlat:
	var g: StyleBoxFlat = StyleBoxFlat.new()
	g.bg_color = warna
	g.border_color = WARNA_TOMBOL_TEPI
	g.set_border_width_all(2)
	g.content_margin_left = 10
	g.content_margin_right = 10
	g.content_margin_top = 4
	g.content_margin_bottom = 4
	return g
