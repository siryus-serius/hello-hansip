class_name FormPengaturan
extends RefCounted
## Form pengaturan bertab, dipakai menu utama & panel Pengaturan dalam game.
## FormPengaturan.bangun(dengan_bahasa) -> TabContainer. Tiap kontrol langsung menyimpan lewat Pengaturan.atur().

const WARNA_TEKS: Color = Color(1.0, 0.96, 0.86)
const WARNA_REDUP: Color = Color(1.0, 0.96, 0.86, 0.7)
const WARNA_PANEL: Color = Color("5c3522")
const WARNA_TAB: Color = Color("8f5a3c")
const WARNA_TAB_AKTIF: Color = Color("b0714b")
const WARNA_TEPI: Color = Color("4a2a1a")
const BAHASA: Array = [["id", "Bahasa Indonesia"], ["en", "English"]]
const SKALA_UI: Array[float] = [0.85, 1.0, 1.15, 1.3]
const LEBAR_LABEL: float = 230.0

## saat_bahasa_berubah: dipanggil setelah bahasa diganti (menu memuat ulang scene-nya).
## (Sengaja bukan static var: Callable statis yang menunjuk scene bikin crash saat keluar.)
static func bangun(dengan_bahasa: bool, saat_bahasa_berubah: Callable = Callable()) -> TabContainer:
	var tab: TabContainer = TabContainer.new()
	tab.custom_minimum_size = Vector2(520, 300)
	tab.add_theme_stylebox_override("panel", _kotak(WARNA_PANEL, 12))
	tab.add_theme_stylebox_override("tab_selected", _kotak(WARNA_TAB_AKTIF, 6))
	tab.add_theme_stylebox_override("tab_unselected", _kotak(WARNA_TAB, 6))
	tab.add_theme_stylebox_override("tab_hovered", _kotak(WARNA_TAB_AKTIF, 6))
	for k: String in ["font_selected_color", "font_unselected_color", "font_hovered_color"]:
		tab.add_theme_color_override(k, WARNA_TEKS)

	var tampil: VBoxContainer = _halaman(tab, _t("Tampilan"))
	_saklar(tampil, _t("Layar penuh"), "layar_penuh")
	_saklar(tampil, _t("VSync"), "vsync")
	var teks_fps: PackedStringArray = PackedStringArray()
	for f in Pengaturan.PILIHAN_FPS:
		teks_fps.append(_t("Tanpa batas") if f == 0 else str(f))
	_pilihan(tampil, _t("Batas FPS"), "batas_fps", Pengaturan.PILIHAN_FPS, teks_fps)
	_saklar(tampil, _t("Tampilkan FPS"), "tampil_fps")
	var teks_skala: PackedStringArray = PackedStringArray()
	for s in SKALA_UI:
		teks_skala.append("%d%%" % roundi(s * 100.0))
	_pilihan(tampil, _t("Ukuran tampilan"), "skala_ui", SKALA_UI, teks_skala)
	_saklar(tampil, _t("Guncangan layar"), "guncang_layar")

	var suara: VBoxContainer = _halaman(tab, _t("Suara"))
	_geser(suara, _t("Volume utama"), "volume_master")
	_geser(suara, _t("Musik"), "volume_musik")
	_geser(suara, _t("Efek suara"), "volume_sfx")
	_saklar(suara, _t("Bisu saat jendela tidak aktif"), "bisu_latar")

	var main: VBoxContainer = _halaman(tab, _t("Gameplay"))
	_geser(main, _t("Kecepatan kamera"), "kec_kamera", 0.5, 2.0, 0.1, true)
	_saklar(main, _t("Geser kamera di tepi layar"), "geser_tepi")
	_saklar(main, _t("Jeda otomatis saat laporan masuk (1x)"), "jeda_laporan")
	_saklar(main, _t("Mode Santai: laporan juga menjeda di kecepatan tinggi & kartu notifikasi tidak hilang sendiri"), "mode_santai")
	_saklar(main, _t("Notifikasi misi Balai Desa"), "notif_misi")
	var cek: CheckButton = _saklar_manual(main, _t("Tampilkan tutorial lagi saat Main Baru"),
		not bool(Simpanan.ambil("tutorial_selesai", false)))
	cek.toggled.connect(func(nyala: bool) -> void: Simpanan.simpan("tutorial_selesai", not nyala))

	if dengan_bahasa:
		var bhs: VBoxContainer = _halaman(tab, _t("Bahasa"))
		var pilih: OptionButton = OptionButton.new()
		pilih.focus_mode = Control.FOCUS_NONE
		for b: Array in BAHASA:
			pilih.add_item(b[1])
			if b[0] == TranslationServer.get_locale().substr(0, 2):
				pilih.select(pilih.item_count - 1)
		pilih.item_selected.connect(func(i: int) -> void:
			Simpanan.simpan("bahasa", BAHASA[i][0])
			TranslationServer.set_locale(BAHASA[i][0])
			if saat_bahasa_berubah.is_valid():
				saat_bahasa_berubah.call())
		bhs.add_child(_baris(_t("Bahasa"), pilih))
	return tab


static func _t(s: String) -> String:
	return TranslationServer.translate(s)


static func _halaman(tab: TabContainer, judul: String) -> VBoxContainer:
	var v: VBoxContainer = VBoxContainer.new()
	v.name = judul
	v.add_theme_constant_override("separation", 8)
	tab.add_child(v)
	return v


static func _baris(teks: String, kontrol: Control) -> HBoxContainer:
	var h: HBoxContainer = HBoxContainer.new()
	var l: Label = Label.new()
	l.text = teks
	l.custom_minimum_size.x = LEBAR_LABEL
	l.add_theme_color_override("font_color", WARNA_TEKS)
	l.add_theme_font_size_override("font_size", 15)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	h.add_child(l)
	kontrol.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	kontrol.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	h.add_child(kontrol)
	return h


static func _saklar_manual(induk: VBoxContainer, teks: String, nyala: bool) -> CheckButton:
	var c: CheckButton = CheckButton.new()
	c.focus_mode = Control.FOCUS_NONE
	c.button_pressed = nyala
	induk.add_child(_baris(teks, c))
	return c


static func _saklar(induk: VBoxContainer, teks: String, kunci: String) -> void:
	var c: CheckButton = _saklar_manual(induk, teks, bool(Pengaturan.ambil(kunci)))
	c.toggled.connect(func(nyala: bool) -> void: Pengaturan.atur(kunci, nyala))


static func _geser(induk: VBoxContainer, teks: String, kunci: String, mn: float = 0.0, mx: float = 1.0,
		langkah: float = 0.05, kali: bool = false) -> void:
	var h: HBoxContainer = HBoxContainer.new()
	var s: HSlider = HSlider.new()
	s.min_value = mn
	s.max_value = mx
	s.step = langkah
	s.value = float(Pengaturan.ambil(kunci))
	s.focus_mode = Control.FOCUS_NONE
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(s)
	var nilai: Label = Label.new()
	nilai.custom_minimum_size.x = 52
	nilai.add_theme_color_override("font_color", WARNA_REDUP)
	nilai.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	var tulis: Callable = func(v: float) -> void:
		nilai.text = ("%.1fx" % v) if kali else ("%d%%" % roundi(v * 100.0))
	tulis.call(s.value)
	h.add_child(nilai)
	s.value_changed.connect(func(v: float) -> void:
		tulis.call(v)
		Pengaturan.atur(kunci, v))
	induk.add_child(_baris(teks, h))


static func _pilihan(induk: VBoxContainer, teks: String, kunci: String, nilai: Array, label: PackedStringArray) -> void:
	var o: OptionButton = OptionButton.new()
	o.focus_mode = Control.FOCUS_NONE
	var sekarang: Variant = Pengaturan.ambil(kunci)
	for i in nilai.size():
		o.add_item(label[i])
		if is_equal_approx(float(nilai[i]), float(sekarang)):
			o.select(i)
	o.item_selected.connect(func(i: int) -> void: Pengaturan.atur(kunci, nilai[i]))
	induk.add_child(_baris(teks, o))


static func _kotak(warna: Color, margin: int) -> StyleBoxFlat:
	var g: StyleBoxFlat = StyleBoxFlat.new()
	g.bg_color = warna
	g.border_color = WARNA_TEPI
	g.set_border_width_all(2)
	g.set_content_margin_all(margin)
	return g
