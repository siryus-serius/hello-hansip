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
	7: "res://scripts/ui/panel_laporan.gd",
	8: "res://scripts/ui/panel_pengaturan.gd",
}
const NAV_DISPATCH: int = 0
const NAV_HANSIP: int = 1
const NAV_WARGA: int = 6
const NAV_LAPORAN: int = 7
const NAV_MISI: int = 5
## Ikon tombol navigasi (urutan = NAV). Teks diambil dari NAV.
const IKON_NAV: Array[String] = [
	"res://assets/ui/notif/maling.png", "res://assets/karakter/potret_01.png", "res://assets/kendaraan/motor_bebek.png",
	"res://assets/bangunan/pos_hansip.png", "res://assets/ui/trait/penghasilan.png", "res://assets/ui/emote/exclamation.png",
	"res://assets/karakter/potret_pedagang_1.png", "res://assets/ui/tombol/statistik.png", "res://assets/ui/tombol/pengaturan.png",
]
const TINGGI_NAV: float = 60.0
const SCRIPT_TOMBOL_NAV: GDScript = preload("res://scripts/ui/tombol_nav.gd")
const SCRIPT_KALAH: GDScript = preload("res://scripts/ui/layar_kalah.gd")
const SCRIPT_KONSOL: GDScript = preload("res://scripts/ui/konsol_cheat.gd")
## Tombol kecepatan HUD: nilai kecepatan → label (lihat GameState.PILIHAN_KECEPATAN).
const LABEL_KECEPATAN: Dictionary[int, String] = {3: "3x", 8: "8x"}
# Efek "angin" saat dipercepat: garis-garis melintas layar, makin cepat makin banyak.
const JUMLAH_GARIS_ANGIN: int = 18
const KEC_GARIS_ANGIN: float = 900.0     # px/detik pada 8x
const WARNA_GARIS_ANGIN: Color = Color(1.0, 1.0, 1.0, 0.14)
const LAMA_NOTIF_MISI: float = 7.0       # detik kartu "Misi baru" tampil
const NOTIF_MISI_Y: float = 88.0         # tepat di bawah kotak jam, di atas panel (panel mulai y 160)
const NOTIF_MISI_MAKS: int = 1           # kartu terbaru menggantikan yang lama (daftar lengkap di tab Misi)
const WARNA_NOTIF_MISI_TEPI: Color = Color("ffd27a")

var _panel_nav: Dictionary[int, PanelDasar] = {}
var _laporan: PanelDasar
var _jeda_otomatis: bool = false
var _wadah_notif_misi: VBoxContainer
var _tombol_nav: Array[TombolNav] = []
var _lapisan_angin: Control
var _garis_angin: Array[Line2D] = []
var _label_cepat: Label

@onready var akar: Control = $Akar
@onready var tombol_kecepatan: Dictionary[int, TextureButton] = {
	0: %TombolJeda, 1: %Tombol1x, 3: %Tombol2x, 8: %Tombol4x,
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
		if LABEL_KECEPATAN.has(k):
			(tombol_kecepatan[k].get_node("Label") as Label).text = LABEL_KECEPATAN[k]
			tombol_kecepatan[k].tooltip_text = tr("Kecepatan %s") % LABEL_KECEPATAN[k]
	_buat_efek_angin()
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
		_panel_nav[i].ditutup.connect(_perbarui_nav)
	_laporan = _buat_panel("res://scripts/ui/laporan_pagi.gd")
	_panel_nav[NAV_LAPORAN].ditutup.connect(_dispatch_ditutup)
	for s: Signal in [GameState.laporan_berubah, GameState.warga_berubah, GameState.hansip_berubah]:
		s.connect(_perbarui_nav)
	GameState.game_over.connect(_game_over)
	var konsol: CanvasLayer = CanvasLayer.new()
	konsol.set_script(SCRIPT_KONSOL)
	add_child(konsol)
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
	_gerakkan_angin(delta)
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
	_perbarui_nav()


## Fitur "prank" (GDD §24.3): di 1x laporan menghentikan game & menampilkan kartu notifikasi (tombol Dispatch
## langsung; tombol Buka → tab Dispatch / Laporan warga). Di 3x/8x kartu hanya tampil sebentar tanpa jeda,
## kecuali Mode Santai. Bisa dimatikan di Pengaturan ("Jeda otomatis"). Auto dispatch = tanpa jeda.
func _laporan_masuk(_l: Laporan) -> void:
	_perbarui_nav()
	var jeda: bool = (GameState.kecepatan == 1 and bool(Pengaturan.ambil("jeda_laporan"))) \
		or (GameState.kecepatan > 1 and bool(Pengaturan.ambil("mode_santai")))
	if not jeda or _laporan.visible or (GameState.auto_dispatch and GameState.bisa_auto_dispatch()):
		return
	GameState.set_kecepatan(0)
	_jeda_otomatis = true


## Klik hansip di peta → kartu profil (dipanggil peta).
func tampilkan_profil(h: Hansip) -> void:
	_profil.call("tampilkan", h)


func profil_terbuka() -> Hansip:
	return _profil.get("hansip") if _profil.visible else null


## Tombol "Buka" di kartu notifikasi: laporan warga → tab Laporan, lainnya → tab Dispatch.
func _buka_dispatch(l: Laporan = null) -> void:
	for p: PanelDasar in _panel_nav.values():
		p.visible = false
	var warga: bool = l != null and l.tugas == "maling" and l.sumber == Laporan.Sumber.WARGA
	_panel_nav[NAV_LAPORAN if warga else NAV_DISPATCH].buka()
	_perbarui_nav()


func _game_over(alasan: String) -> void:
	for p: PanelDasar in _panel_nav.values():
		p.visible = false
	var layar: CanvasLayer = CanvasLayer.new()
	layar.set_script(SCRIPT_KALAH)
	layar.set("alasan", alasan)
	add_child(layar)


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
	_perbarui_nav()
	if _panel_nav[NAV_MISI].visible:
		_panel_nav[NAV_MISI].segarkan()
	if not bool(Pengaturan.ambil("notif_misi")):
		return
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


## Navigasi bawah bergambar (TombolNav): ikon + nama pendek + badge pintasan & jumlah.
func _buat_nav() -> void:
	for c in %NavBawah.get_children():
		c.free()
	%NavBawah.offset_top = -TINGGI_NAV - 8.0
	for i in NAV.size():
		var tombol: TombolNav = SCRIPT_TOMBOL_NAV.new()
		tombol.name = "Tombol%s" % NAV[i]
		tombol.siapkan(i + 1, tr(NAV[i]), _ikon_nav(i))
		tombol.pressed.connect(_tekan_nav.bind(i))
		%NavBawah.add_child(tombol)
		_tombol_nav.append(tombol)
	_perbarui_nav.call_deferred()


## Ikon: papan maling & emote dipotong bagian pentingnya saja.
func _ikon_nav(i: int) -> Texture2D:
	var tex: Texture2D = load(IKON_NAV[i])
	var potong: Rect2 = Rect2()
	if IKON_NAV[i].ends_with("notif/maling.png"):
		potong = Rect2(0, 0, tex.get_width(), tex.get_width())   # papan tanpa tiang
	elif IKON_NAV[i].contains("/emote/"):
		potong = Rect2(48, 0, 16, 16)                            # frame terakhir emote
	if potong.size == Vector2.ZERO:
		return tex
	var a: AtlasTexture = AtlasTexture.new()
	a.atlas = tex
	a.region = potong
	return a


## Badge jumlah & sorot panel yang terbuka.
func _perbarui_nav() -> void:
	if _tombol_nav.is_empty():
		return
	var dispatch: int = 0
	var warga_lapor: int = 0
	for l in GameState.laporan_aktif:
		if l.status != Laporan.Status.MASUK:
			continue
		if l.tugas == "maling" and l.sumber == Laporan.Sumber.WARGA:
			warga_lapor += 1
		else:
			dispatch += 1
	var misi: int = GameState.misi_aktif.filter(func(m: Laporan) -> bool: return m.status == Laporan.Status.MASUK).size()
	var hansip_masalah: int = GameState.hansip.filter(func(h: Hansip) -> bool: return h.tumbang or h.sisa_mogok > 0).size()
	_tombol_nav[NAV_DISPATCH].set_jumlah(dispatch)
	_tombol_nav[NAV_LAPORAN].set_jumlah(warga_lapor)
	_tombol_nav[NAV_MISI].set_jumlah(misi)
	_tombol_nav[NAV_HANSIP].set_jumlah(hansip_masalah)
	_tombol_nav[NAV_WARGA].set_jumlah(GameState.pengajuan_pindah.size() + GameState.pengajuan_usaha.size())
	for i in _tombol_nav.size():
		_tombol_nav[i].set_aktif(_panel_nav.has(i) and _panel_nav[i].visible)


# ---------------------------------------------------------------- efek kecepatan

func _buat_efek_angin() -> void:
	_lapisan_angin = Control.new()
	_lapisan_angin.set_anchors_preset(Control.PRESET_FULL_RECT)
	_lapisan_angin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_lapisan_angin.visible = false
	akar.add_child(_lapisan_angin)
	akar.move_child(_lapisan_angin, 0)   # di belakang kotak HUD
	var layar: Vector2 = get_viewport().get_visible_rect().size
	for i in JUMLAH_GARIS_ANGIN:
		var g: Line2D = Line2D.new()
		var panjang: float = randf_range(60.0, 180.0)
		g.points = PackedVector2Array([Vector2.ZERO, Vector2(panjang, 0)])
		g.width = randf_range(1.0, 2.5)
		g.default_color = WARNA_GARIS_ANGIN
		g.position = Vector2(randf_range(0, layar.x), randf_range(90, layar.y - 90))
		_lapisan_angin.add_child(g)
		_garis_angin.append(g)
	_label_cepat = Label.new()
	_label_cepat.add_theme_font_size_override("font_size", 18)
	_label_cepat.add_theme_color_override("font_color", Color("ffd27a"))
	_label_cepat.position = Vector2(layar.x / 2.0 - 30.0, 84.0)
	_lapisan_angin.add_child(_label_cepat)
	var denyut: Tween = _label_cepat.create_tween().set_loops()
	denyut.tween_property(_label_cepat, "modulate:a", 0.35, 0.35)
	denyut.tween_property(_label_cepat, "modulate:a", 1.0, 0.35)


func _gerakkan_angin(delta: float) -> void:
	if not _lapisan_angin.visible:
		return
	var layar: Vector2 = get_viewport().get_visible_rect().size
	var kec: float = KEC_GARIS_ANGIN * float(GameState.kecepatan) / 8.0
	for i in _garis_angin.size():
		var g: Line2D = _garis_angin[i]
		g.visible = i < int(JUMLAH_GARIS_ANGIN * GameState.kecepatan / 8.0) + 4
		g.position.x -= kec * delta * (0.7 + 0.03 * i)
		if g.position.x < -200.0:
			g.position = Vector2(layar.x + randf_range(0, 200), randf_range(90, layar.y - 90))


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
	%StatusDesa.text = tr("%s · Balai Lv%d · %d RT") % [tr(GameState.status_desa()), GameState.level_balai, GameState.rt.size()]


func _perbarui_kecepatan(k: int) -> void:
	for kunci: int in tombol_kecepatan:
		tombol_kecepatan[kunci].modulate = Color.WHITE if kunci == k else REDUP
		if kunci == k and k > 0:   # tombol yang dipilih memantul
			var t: TextureButton = tombol_kecepatan[kunci]
			t.pivot_offset = t.size / 2.0
			var tw: Tween = t.create_tween()
			tw.tween_property(t, "scale", Vector2.ONE * 1.25, 0.08)
			tw.tween_property(t, "scale", Vector2.ONE, 0.25).set_trans(Tween.TRANS_BACK)
	if _lapisan_angin:
		_lapisan_angin.visible = k > 1
		_label_cepat.text = ">> %dx" % k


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
