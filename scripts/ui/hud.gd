extends CanvasLayer
## HUD mode Kades (REFERENSI-UI.md §1): kartu desa, Bar Maling, jam & kecepatan, uang, navigasi bawah.

const NAV: Array[String] = ["Dispatch", "Hansip", "Kendaraan", "Bangun", "Keuangan", "Misi", "Warga", "Laporan", "Pengaturan"]
const WARNA_TEKS: Color = Color(1.0, 0.96, 0.86)
const WARNA_GARIS: Color = Color(0.2, 0.12, 0.08)
const UKURAN_FONT: int = 16
const GARIS_FONT: int = 5
const REDUP: Color = Color(0.55, 0.55, 0.55)
const BAR_MALING_BAHAYA: float = 80.0
const LAMA_TOAST: float = 4.0
const LAMA_KEJADIAN: float = 6.0
const KEJADIAN_MAKS: int = 5
const WARNA_TOMBOL: Color = Color("8f5a3c")
const WARNA_TOMBOL_TEPI: Color = Color("5f3a28")
const WARNA_TOMBOL_SOROT: Color = Color("a56b48")
const WARNA_TOMBOL_TEKAN: Color = Color("704430")
const WARNA_TOMBOL_MATI: Color = Color("5a4a42")
const SCENE_PANEL: PackedScene = preload("res://scenes/ui/panel.tscn")
const LAYER_HUD: int = 5
const SCRIPT_PROFIL: GDScript = preload("res://scripts/ui/profil_hansip.gd")
const POSISI_PROFIL_BAWAH: float = 60.0   # di atas bilah navigasi bawah

var _profil: PanelContainer
const INDEKS_PENGATURAN: int = 8
const SCRIPT_NOTIFIKASI: GDScript = preload("res://scripts/ui/notifikasi.gd")
const LEBAR_NOTIF: float = 330.0
const TEX_NOTIF_MALING: Texture2D = preload("res://assets/ui/notif/maling.png")
const TEX_NOTIF_PADAM: Texture2D = preload("res://assets/ui/notif/mati_listrik.png")
const PANEL_NAV: Dictionary[int, String] = {
	0: "res://scripts/ui/panel_dispatch.gd",
	1: "res://scripts/ui/panel_hansip.gd",
	2: "res://scripts/ui/panel_kendaraan.gd",
	3: "res://scripts/ui/panel_bangun.gd",
	6: "res://scripts/ui/panel_warga.gd",
	4: "res://scripts/ui/panel_keuangan.gd",
	5: "res://scripts/ui/panel_misi.gd",
	8: "res://scripts/ui/panel_pengaturan.gd",
}
const NAV_MISI: int = 5
const LAMA_NOTIF_MISI: float = 7.0       # detik kartu "Misi baru" tampil
const NOTIF_MISI_Y: float = 88.0         # tepat di bawah kotak jam, di atas panel (panel mulai y 160)
const NOTIF_MISI_MAKS: int = 1           # kartu terbaru menggantikan yang lama (daftar lengkap di tab Misi)
const WARNA_NOTIF_MISI_TEPI: Color = Color("ffd27a")

var _panel_nav: Dictionary[int, PanelDasar] = {}
var _laporan: PanelDasar
var _jeda_otomatis: bool = false
var _wadah_notif_misi: VBoxContainer

@onready var akar: Control = $Akar
@onready var tombol_kecepatan: Dictionary[int, TextureButton] = {
	0: %TombolJeda, 1: %Tombol1x, 2: %Tombol2x, 4: %Tombol4x,
}

var _waktu_toast: float = 0.0


func _ready() -> void:
	akar.theme = Tema.buat()
	%NamaDesa.text = GameState.nama_desa
	layer = LAYER_HUD   # di atas penanda peta (layer 1)
	_perbarui_status()
	GameState.bangunan_berubah.connect(_perbarui_status)
	GameState.listrik_berubah.connect(func(_p: bool) -> void: _perbarui_waktu())
	for k: int in tombol_kecepatan:
		tombol_kecepatan[k].pressed.connect(GameState.set_kecepatan.bind(k))
	_buat_nav()
	var notif: VBoxContainer = VBoxContainer.new()
	notif.set_script(SCRIPT_NOTIFIKASI)
	notif.anchor_left = 1.0
	notif.anchor_right = 1.0
	notif.offset_left = -LEBAR_NOTIF - 8.0
	notif.offset_right = -8.0
	notif.offset_top = 160.0
	akar.add_child(notif)
	notif.connect("minta_buka_dispatch", _buka_dispatch)
	_profil = PanelContainer.new()
	_profil.set_script(SCRIPT_PROFIL)
	_profil.anchor_top = 1.0
	_profil.anchor_bottom = 1.0
	_profil.offset_left = 8.0
	_profil.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_profil.offset_top = -POSISI_PROFIL_BAWAH
	_profil.offset_bottom = -POSISI_PROFIL_BAWAH
	akar.add_child(_profil)
	_profil.connect("minta_buka_panel_hansip", func() -> void: _tekan_nav(1))
	for i: int in PANEL_NAV:
		_panel_nav[i] = _buat_panel(PANEL_NAV[i])
	_laporan = _buat_panel("res://scripts/ui/laporan_pagi.gd")
	GameState.waktu_berubah.connect(_perbarui_waktu)
	GameState.kecepatan_berubah.connect(_perbarui_kecepatan)
	GameState.uang_berubah.connect(_perbarui_uang)
	GameState.kejadian.connect(_tambah_kejadian)
	GameState.laporan_baru.connect(_laporan_masuk)
	GameState.misi_baru.connect(_misi_masuk)
	_panel_nav[0].ditutup.connect(_dispatch_ditutup)
	_buat_wadah_notif_misi()
	%NamaDesa.tooltip_text = tr("Seed peta: %d") % GameState.biji_dunia
	%NamaDesa.mouse_filter = Control.MOUSE_FILTER_PASS
	_perbarui_waktu()
	_perbarui_kecepatan(GameState.kecepatan)
	_perbarui_uang()
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--panel="):
			_tekan_nav.call_deferred(int(arg.trim_prefix("--panel=")) - 1)


func _process(delta: float) -> void:
	if _waktu_toast > 0.0:
		_waktu_toast -= delta
		%Toast.visible = _waktu_toast > 0.0


func _unhandled_key_input(event: InputEvent) -> void:
	var kunci: InputEventKey = event as InputEventKey
	if not kunci or not kunci.pressed or kunci.echo:
		return
	if kunci.physical_keycode == KEY_SPACE:
		if not _laporan.visible:
			GameState.set_kecepatan(1 if GameState.kecepatan == 0 else 0)
	elif kunci.physical_keycode >= KEY_1 and kunci.physical_keycode <= KEY_9:
		_tekan_nav(kunci.physical_keycode - KEY_1)
	elif kunci.physical_keycode == KEY_ESCAPE:
		_tekan_nav(INDEKS_PENGATURAN)   # panel yang terbuka sudah menutup dirinya sendiri dengan Esc


func _buat_tema() -> Theme:
	var tema: Theme = Theme.new()
	tema.default_font_size = UKURAN_FONT
	tema.set_color("font_color", "Label", WARNA_TEKS)
	tema.set_color("font_outline_color", "Label", WARNA_GARIS)
	tema.set_constant("outline_size", "Label", GARIS_FONT)
	for jenis in ["Button", "OptionButton"]:
		tema.set_stylebox("normal", jenis, _gaya_tombol(WARNA_TOMBOL))
		tema.set_stylebox("hover", jenis, _gaya_tombol(WARNA_TOMBOL_SOROT))
		tema.set_stylebox("pressed", jenis, _gaya_tombol(WARNA_TOMBOL_TEKAN))
		tema.set_stylebox("disabled", jenis, _gaya_tombol(WARNA_TOMBOL_MATI))
		tema.set_color("font_color", jenis, WARNA_TEKS)
		tema.set_color("font_disabled_color", jenis, Color(WARNA_TEKS, 0.45))
		tema.set_font_size("font_size", jenis, 14)
	tema.set_color("font_color", "TooltipLabel", WARNA_TEKS)
	return tema


func _gaya_tombol(warna: Color) -> StyleBoxFlat:
	var g: StyleBoxFlat = StyleBoxFlat.new()
	g.bg_color = warna
	g.border_color = WARNA_TOMBOL_TEPI
	g.set_border_width_all(2)
	g.shadow_color = Color(0, 0, 0, 0.35)
	g.shadow_size = 0
	g.shadow_offset = Vector2(2, 2)
	g.content_margin_left = 10
	g.content_margin_right = 10
	g.content_margin_top = 4
	g.content_margin_bottom = 4
	return g


func _buat_panel(path_script: String) -> PanelDasar:
	var p: NinePatchRect = SCENE_PANEL.instantiate()
	p.set_script(load(path_script))
	akar.add_child(p)
	return p as PanelDasar


func _tekan_nav(i: int) -> void:
	if _laporan.visible:
		return
	if not _panel_nav.has(i):
		_tambah_kejadian(tr("%s: segera hadir.") % tr(NAV[i]), false)
		return
	var buka: bool = not _panel_nav[i].visible
	for p: PanelDasar in _panel_nav.values():
		p.visible = false
	if buka:
		_panel_nav[i].buka()


## Fitur "prank" (GDD §24.3): di 1x laporan menghentikan game & menampilkan kartu notifikasi
## (tombol Dispatch langsung). Di 2x/4x kartu hanya tampil sebentar tanpa jeda. Auto dispatch = tanpa jeda.
func _laporan_masuk(_l: Laporan) -> void:
	var jeda: bool = GameState.kecepatan == 1 or (GameState.mode_santai and GameState.kecepatan > 1)
	if not jeda or _laporan.visible or (GameState.auto_dispatch and GameState.bisa_auto_dispatch()):
		return
	GameState.set_kecepatan(0)
	_jeda_otomatis = true


## Klik hansip di peta → kartu profil (dipanggil peta).
func tampilkan_profil(h: Hansip) -> void:
	_profil.call("tampilkan", h)


func profil_terbuka() -> Hansip:
	return _profil.get("hansip") if _profil.visible else null


func _buka_dispatch() -> void:
	for p: PanelDasar in _panel_nav.values():
		p.visible = false
	_panel_nav[0].buka()


## Notif misi Balai Desa: kartu di atas tengah layar (suara dari Audio), tombol Lihat membuka tab Misi.
## Tidak menjeda game.
func _buat_wadah_notif_misi() -> void:
	_wadah_notif_misi = VBoxContainer.new()
	_wadah_notif_misi.anchor_left = 0.5
	_wadah_notif_misi.anchor_right = 0.5
	_wadah_notif_misi.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_wadah_notif_misi.offset_top = NOTIF_MISI_Y
	_wadah_notif_misi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wadah_notif_misi.add_theme_constant_override("separation", 6)
	akar.add_child(_wadah_notif_misi)


func _misi_masuk(l: Laporan) -> void:
	var k: PanelContainer = PanelContainer.new()
	var gaya: StyleBoxFlat = _gaya_tombol(WARNA_TOMBOL_TEKAN)
	gaya.border_color = WARNA_NOTIF_MISI_TEPI
	gaya.set_border_width_all(3)
	gaya.set_content_margin_all(10)
	k.add_theme_stylebox_override("panel", gaya)
	var baris: HBoxContainer = HBoxContainer.new()
	baris.add_theme_constant_override("separation", 12)
	k.add_child(baris)
	var teks: VBoxContainer = VBoxContainer.new()
	baris.add_child(teks)
	var judul: Label = Label.new()
	judul.text = tr("MISI DARI BALAI DESA")
	judul.add_theme_font_size_override("font_size", 13)
	judul.add_theme_color_override("font_color", WARNA_NOTIF_MISI_TEPI)
	teks.add_child(judul)
	var isi: Label = Label.new()
	isi.text = "%s · %s" % [tr(l.jenis), l.nama_tempat]
	teks.add_child(isi)
	var lihat: Button = Button.new()
	lihat.text = tr("Lihat (%d)") % (NAV_MISI + 1)
	lihat.focus_mode = Control.FOCUS_NONE
	lihat.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	lihat.pressed.connect(func() -> void:
		if not _panel_nav[NAV_MISI].visible:
			_tekan_nav(NAV_MISI)
		k.queue_free())
	baris.add_child(lihat)
	_wadah_notif_misi.add_child(k)
	while _wadah_notif_misi.get_child_count() > NOTIF_MISI_MAKS:
		_wadah_notif_misi.get_child(0).free()
	k.modulate.a = 0.0
	var tw: Tween = k.create_tween()
	tw.tween_property(k, "modulate:a", 1.0, 0.25)
	tw.tween_interval(LAMA_NOTIF_MISI)
	tw.tween_property(k, "modulate:a", 0.0, 0.6)
	tw.tween_callback(k.queue_free)
	if _panel_nav[NAV_MISI].visible:
		_panel_nav[NAV_MISI].segarkan()


func _dispatch_ditutup() -> void:
	if _jeda_otomatis and GameState.kecepatan == 0:
		GameState.set_kecepatan(1)
	_jeda_otomatis = false


func _tambah_kejadian(teks: String, bahaya: bool) -> void:
	var l: Label = Label.new()
	l.text = teks
	l.add_theme_font_size_override("font_size", 14)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = %Kejadian.size.x
	if bahaya:
		l.add_theme_color_override("font_color", Color("ff9a80"))
	%Kejadian.add_child(l)
	%Kejadian.move_child(l, 0)
	while %Kejadian.get_child_count() > KEJADIAN_MAKS:
		%Kejadian.get_child(%Kejadian.get_child_count() - 1).free()
	var tw: Tween = l.create_tween()
	tw.tween_interval(LAMA_KEJADIAN)
	tw.tween_property(l, "modulate:a", 0.0, 1.0)
	tw.tween_callback(l.queue_free)


func _buat_nav() -> void:
	var contoh: TextureButton = %NavBawah.get_child(0)
	for i in NAV.size():
		var tombol: TextureButton = contoh if i == 0 else contoh.duplicate()
		tombol.name = "Tombol%s" % NAV[i]
		(tombol.get_node("Label") as Label).text = "%d %s" % [i + 1, tr(NAV[i])]
		tombol.tooltip_text = tr("%s (tombol %d)") % [tr(NAV[i]), i + 1]
		if i > 0:
			%NavBawah.add_child(tombol)
	for i in %NavBawah.get_child_count():
		(%NavBawah.get_child(i) as TextureButton).pressed.connect(_tekan_nav.bind(i))


func _perbarui_waktu() -> void:
	%Tanggal.text = GameState.teks_tanggal()
	var j: int = GameState.jam()
	var fase: String = tr("Malam") if GameState.is_malam() else (tr("Pagi") if j < 10 else (tr("Siang") if j < 15 else tr("Sore")))
	%Jam.text = "%s %s" % [GameState.teks_jam(), fase]
	var r: RT = GameState.rt_terawan()
	%BarMaling.value = r.bar
	if GameState.listrik_padam:
		%JudulMaling.text = tr("MATI LISTRIK · sisa %d mnt · Bar terkunci") % int(GameState.sisa_padam)
		%Notif.texture = TEX_NOTIF_PADAM
	else:
		%JudulMaling.text = tr("Bar Maling %s %d · rata %d") % [r.nama(), int(r.bar), int(GameState.bar_rata())]
		%Notif.texture = TEX_NOTIF_MALING
	%Notif.visible = GameState.listrik_padam or r.bar >= BAR_MALING_BAHAYA
	var info: PackedStringArray = PackedStringArray()
	for x in GameState.rt:
		info.append(tr("%s: Bar %d · peluang maling %d%% per 30 mnt%s") % [x.nama(), int(x.bar),
			int(GameState.peluang_maling(x) * GameState.bobot_maling_rt() * 100.0), "" if x.ada_pos else tr(" · TANPA POS")])
	($Akar/PanelMaling as Control).tooltip_text = "\n".join(info)


func _perbarui_status() -> void:
	%StatusDesa.text = tr("%s · Balai Lv%d · %d RT") % [GameState.status_desa(), GameState.level_balai, GameState.rt.size()]


func _perbarui_kecepatan(k: int) -> void:
	for kunci: int in tombol_kecepatan:
		tombol_kecepatan[kunci].modulate = Color.WHITE if kunci == k else REDUP


func _perbarui_uang() -> void:
	%NilaiAnggaran.text = _rupiah(GameState.anggaran_pembangunan)
	%NilaiKas.text = _rupiah(GameState.kas_operasional)
	%BarPercaya.value = GameState.kepercayaan
	%NilaiPercaya.text = str(int(GameState.kepercayaan))


func _rupiah(n: int) -> String:
	var s: String = str(absi(n))
	var hasil: String = ""
	while s.length() > 3:
		hasil = "." + s.substr(s.length() - 3) + hasil
		s = s.substr(0, s.length() - 3)
	return "%sRp %s%s" % ["-" if n < 0 else "", s, hasil]
