class_name TombolNav
extends Button
## Tombol navigasi bawah bergambar: ikon besar + nama pendek, badge angka pintasan (kiri atas),
## badge jumlah merah (kanan atas, mis. laporan masuk), sorot emas saat panelnya terbuka.
## Animasi: ikon melompat saat disorot, tombol penyok saat diklik, badge berdenyut saat bertambah.

const UKURAN: Vector2 = Vector2(118, 60)
const UKURAN_IKON: float = 32.0
const WARNA: Color = Color("8f5a3c")
const WARNA_SOROT: Color = Color("a56b48")
const WARNA_TEKAN: Color = Color("704430")
const WARNA_TEPI: Color = Color("5f3a28")
const WARNA_AKTIF: Color = Color("ffd27a")
const WARNA_TEKS: Color = Color(1.0, 0.96, 0.86)
const WARNA_BADGE: Color = Color("d6453a")

var _ikon: TextureRect
var _nama: Label
var _badge: Label
var _aktif: bool = false
var _jumlah: int = 0


func siapkan(nomor: int, judul: String, ikon: Texture2D) -> void:
	custom_minimum_size = UKURAN
	focus_mode = Control.FOCUS_NONE
	tooltip_text = "%s (%d)" % [judul, nomor]
	_atur_gaya()
	var kol: VBoxContainer = VBoxContainer.new()
	kol.set_anchors_preset(Control.PRESET_FULL_RECT)
	kol.alignment = BoxContainer.ALIGNMENT_CENTER
	kol.add_theme_constant_override("separation", 0)
	kol.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(kol)
	var bingkai: Control = Control.new()   # wadah ikon agar ikon bisa melompat tanpa menggeser layout
	bingkai.custom_minimum_size = Vector2(UKURAN_IKON, UKURAN_IKON)
	bingkai.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	bingkai.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kol.add_child(bingkai)
	_ikon = TextureRect.new()
	_ikon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE   # harus sebelum size, kalau tidak ukuran = ukuran gambar
	_ikon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_ikon.texture = ikon
	_ikon.size = Vector2(UKURAN_IKON, UKURAN_IKON)
	_ikon.pivot_offset = _ikon.size / 2.0
	bingkai.clip_contents = false
	_ikon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bingkai.add_child(_ikon)
	_nama = Label.new()
	_nama.text = judul
	_nama.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_nama.add_theme_font_size_override("font_size", 12)
	_nama.add_theme_color_override("font_color", WARNA_TEKS)
	_nama.add_theme_color_override("font_outline_color", Color(0.2, 0.12, 0.08))
	_nama.add_theme_constant_override("outline_size", 4)
	_nama.clip_text = true
	_nama.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kol.add_child(_nama)
	add_child(_lencana(str(nomor), Color(0, 0, 0, 0.45), Vector2(3, 3)))
	_badge = _lencana("", WARNA_BADGE, Vector2(UKURAN.x - 22, -6))
	_badge.visible = false
	add_child(_badge)
	pivot_offset = UKURAN / 2.0
	mouse_entered.connect(_sorot.bind(true))
	mouse_exited.connect(_sorot.bind(false))
	button_down.connect(func() -> void:
		var tw: Tween = create_tween()
		tw.tween_property(self, "scale", Vector2(1.06, 0.9), 0.05))
	button_up.connect(func() -> void:
		var tw: Tween = create_tween()
		tw.tween_property(self, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK))


## Badge merah jumlah (0 = sembunyi). Berdenyut saat jumlahnya naik.
func set_jumlah(n: int) -> void:
	if n == _jumlah:
		return
	var naik: bool = n > _jumlah
	_jumlah = n
	_badge.visible = n > 0
	_badge.text = str(n) if n < 10 else "9+"
	if naik and n > 0:
		_badge.pivot_offset = _badge.size / 2.0
		var tw: Tween = _badge.create_tween()
		tw.tween_property(_badge, "scale", Vector2.ONE * 1.5, 0.1)
		tw.tween_property(_badge, "scale", Vector2.ONE, 0.3).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)


func set_aktif(nyala: bool) -> void:
	if nyala == _aktif:
		return
	_aktif = nyala
	_atur_gaya()


func _atur_gaya() -> void:
	add_theme_stylebox_override("normal", _kotak(WARNA))
	add_theme_stylebox_override("hover", _kotak(WARNA_SOROT))
	add_theme_stylebox_override("pressed", _kotak(WARNA_TEKAN))
	add_theme_stylebox_override("focus", StyleBoxEmpty.new())


func _kotak(warna: Color) -> StyleBoxFlat:
	var g: StyleBoxFlat = StyleBoxFlat.new()
	g.bg_color = warna.lightened(0.12) if _aktif else warna
	g.border_color = WARNA_AKTIF if _aktif else WARNA_TEPI
	g.set_border_width_all(3 if _aktif else 2)
	g.set_corner_radius_all(4)
	g.shadow_color = Color(0, 0, 0, 0.35)
	g.shadow_offset = Vector2(2, 3)
	return g


func _lencana(teks: String, warna: Color, pos: Vector2) -> Label:
	var l: Label = Label.new()
	l.text = teks
	l.position = pos
	l.custom_minimum_size = Vector2(18, 18)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size", 11)
	l.add_theme_color_override("font_color", Color.WHITE)
	var g: StyleBoxFlat = StyleBoxFlat.new()
	g.bg_color = warna
	g.set_corner_radius_all(9)
	g.content_margin_left = 4
	g.content_margin_right = 4
	l.add_theme_stylebox_override("normal", g)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _sorot(masuk: bool) -> void:
	var tw: Tween = _ikon.create_tween()
	if masuk:
		tw.tween_property(_ikon, "position:y", -6.0, 0.1).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.parallel().tween_property(_ikon, "scale", Vector2.ONE * 1.15, 0.1)
		tw.tween_property(_ikon, "position:y", 0.0, 0.25).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	else:
		tw.tween_property(_ikon, "scale", Vector2.ONE, 0.12)
		tw.parallel().tween_property(_ikon, "position:y", 0.0, 0.12)
