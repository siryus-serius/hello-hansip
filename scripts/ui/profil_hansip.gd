extends PanelContainer
## Kartu profil hansip (klik hansip di peta): potret, nama, pangkat, Kepala, tugas & RT, kelelahan, stres,
## status, sifat & hobi, stat & trait kalau Kepala Hansip. Diperbarui langsung selama terbuka.

signal minta_buka_panel_hansip

const LEBAR: float = 330.0
const WARNA_KARTU: Color = Color("6e4029")
const WARNA_TEPI: Color = Color("5fd35f")
const WARNA_TEKS: Color = Color(1.0, 0.96, 0.86)
const WARNA_REDUP: Color = Color(1.0, 0.96, 0.86, 0.75)
const WARNA_BAHAYA: Color = Color("ff8a70")
const WARNA_BAIK: Color = Color("b6f08a")
const TEX_BAR_LELAH: Texture2D = preload("res://assets/ui/bar/uang.png")
const TEX_BAR_STRES: Texture2D = preload("res://assets/ui/bar/kesehatan.png")
const SELANG_SEGAR: float = 0.25   # detik nyata

var hansip: Hansip = null
var _potret: TextureRect
var _nama: Label
var _info: Label
var _status: Label
var _teks_lelah: Label
var _bar_lelah: TextureProgressBar
var _teks_stres: Label
var _bar_stres: TextureProgressBar
var _kepala: Label
var _kopi: Button
var _gorengan: Button
var _pilih_healing: OptionButton
var _tombol_healing: Button
var _jenis_healing: Array[String] = []
var _timer: float = 0.0


func _ready() -> void:
	visible = false
	custom_minimum_size = Vector2(LEBAR, 0)
	var gaya: StyleBoxFlat = StyleBoxFlat.new()
	gaya.bg_color = WARNA_KARTU
	gaya.border_color = WARNA_TEPI
	gaya.set_border_width_all(3)
	gaya.set_content_margin_all(8)
	add_theme_stylebox_override("panel", gaya)
	var kol: VBoxContainer = VBoxContainer.new()
	kol.add_theme_constant_override("separation", 3)
	add_child(kol)
	var atas: HBoxContainer = HBoxContainer.new()
	atas.add_theme_constant_override("separation", 8)
	kol.add_child(atas)
	_potret = TextureRect.new()
	_potret.custom_minimum_size = Vector2(52, 52)
	_potret.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_potret.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	atas.add_child(_potret)
	var identitas: VBoxContainer = VBoxContainer.new()
	identitas.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	identitas.add_theme_constant_override("separation", 0)
	atas.add_child(identitas)
	_nama = _label(16, WARNA_TEKS)
	identitas.add_child(_nama)
	_info = _label(12, WARNA_REDUP)
	identitas.add_child(_info)
	var tutup: Button = _tombol("x", tutup_profil)
	tutup.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	atas.add_child(tutup)
	_status = _label(13, WARNA_BAIK)
	kol.add_child(_status)
	_teks_lelah = _label(12, WARNA_TEKS)
	kol.add_child(_teks_lelah)
	_bar_lelah = _bar(TEX_BAR_LELAH)
	kol.add_child(_bar_lelah)
	_teks_stres = _label(12, WARNA_TEKS)
	kol.add_child(_teks_stres)
	_bar_stres = _bar(TEX_BAR_STRES)
	kol.add_child(_bar_stres)
	_kepala = _label(12, WARNA_BAIK)
	kol.add_child(_kepala)
	# Rawat langsung dari peta: kopi, gorengan, healing (pereda stres).
	var rawat: HFlowContainer = HFlowContainer.new()
	rawat.add_theme_constant_override("h_separation", 4)
	kol.add_child(rawat)
	_kopi = _tombol(tr("Kopi"), func() -> void: GameState.beri_kopi(hansip))
	rawat.add_child(_kopi)
	_gorengan = _tombol(tr("Gorengan"), func() -> void: GameState.beri_gorengan(hansip))
	rawat.add_child(_gorengan)
	_pilih_healing = OptionButton.new()
	_pilih_healing.focus_mode = Control.FOCUS_NONE
	_pilih_healing.add_theme_font_size_override("font_size", 12)
	rawat.add_child(_pilih_healing)
	_tombol_healing = _tombol(tr("Healing"), func() -> void:
		if _pilih_healing.selected >= 0 and _pilih_healing.selected < _jenis_healing.size():
			GameState.healing(hansip, _jenis_healing[_pilih_healing.selected]))
	rawat.add_child(_tombol_healing)
	kol.add_child(_tombol(tr("Atur di panel Hansip"), func() -> void: minta_buka_panel_hansip.emit()))
	GameState.hansip_berubah.connect(_segarkan)


func tampilkan(h: Hansip) -> void:
	hansip = h
	visible = true
	_jenis_healing = GameState.healing_tersedia()
	_pilih_healing.clear()
	for j in _jenis_healing:
		var d: Dictionary = Hansip.HEALING[j]
		_pilih_healing.add_item(tr("%s (−%d stres)") % [tr(String(d["nama"])), int(d["stres"])])
	_pilih_healing.select(maxi(_jenis_healing.find(h.hobi), 0))   # hobinya dulu (efek ×1,5)
	_segarkan()


func tutup_profil() -> void:
	visible = false
	hansip = null


func _process(delta: float) -> void:
	if not visible:
		return
	_timer -= delta
	if _timer <= 0.0:
		_timer = SELANG_SEGAR
		_segarkan()


func _segarkan() -> void:
	if not visible or hansip == null:
		return
	if not GameState.hansip.has(hansip):   # dipecat / keluar
		tutup_profil()
		return
	var h: Hansip = hansip
	var kepala: bool = GameState.kepala == h
	_potret.texture = load("res://assets/karakter/potret_%02d.png" % h.potret)
	_nama.text = "%s%s" % [tr("[KEPALA] ") if kepala else "", h.nama]
	_info.text = tr("%s · Skill %d · %s · hobi %s") % [tr(h.nama_pangkat()), h.skill, tr(h.sifat), tr(h.hobi)]
	var tugas: String = tr(Hansip.NAMA_TUGAS[h.tugas])
	var kegiatan: String
	if h.sedang_dispatch():
		kegiatan = tr("Menangani laporan: %s") % h.laporan.nama_tempat
		if h.kendaraan >= 0:
			kegiatan += " (%s)" % GameState.nama_kendaraan(h)
	elif h.tumbang:
		kegiatan = tr("Tumbang, tidur di rumah")
	elif h.sisa_mogok > 0:
		kegiatan = tr("Mogok %d malam lagi") % h.sisa_mogok
	elif GameState.is_malam():
		kegiatan = tr("Ronda: %s di %s") % [tugas, GameState.rt[h.rt].nama()]
	else:
		kegiatan = tr("Siang: bersantai di %s · tugas malam %s") % [GameState.rt[h.rt].nama(), tugas]
	if h.ketiduran:
		kegiatan += " · " + tr("ketiduran!")
	var bahaya: bool = h.tumbang or h.sisa_mogok > 0 or h.kelelahan >= Hansip.BATAS_NGANTUK or h.stres >= Hansip.BATAS_NGEDUMEL
	var milik: int = GameState.kendaraan_milik(h)
	var kendaraan: String = tr("Kendaraan pribadi: %s #%d") % [tr(String(GameState.kendaraan[milik]["jenis"])), milik + 1] if milik >= 0 \
		else tr("Kendaraan: pakai unit Umum (jalan kaki kalau habis)")
	_status.text = "%s\n%s · %s\n%s" % [kegiatan, tr(h.status_lelah()), tr(h.status_stres()), kendaraan]
	_status.add_theme_color_override("font_color", WARNA_BAHAYA if bahaya else WARNA_BAIK)
	_teks_lelah.text = tr("Kelelahan %d") % int(h.kelelahan)
	_bar_lelah.value = h.kelelahan
	_teks_stres.text = tr("Stres %d") % int(h.stres)
	_bar_stres.value = h.stres
	_kopi.disabled = GameState.stok_kopi <= 0 or h.sisa_mogok > 0
	_kopi.text = tr("Kopi (%d)") % GameState.stok_kopi
	_gorengan.disabled = GameState.stok_gorengan <= 0 or h.sisa_mogok > 0
	_gorengan.text = tr("Gorengan (%d)") % GameState.stok_gorengan
	_tombol_healing.disabled = h.sudah_healing or h.tumbang or h.sisa_mogok > 0
	_tombol_healing.text = tr("Sudah healing") if h.sudah_healing else tr("Healing")
	_kepala.visible = kepala
	if kepala:
		var bagian: PackedStringArray = PackedStringArray()
		for s in Hansip.STAT_KEPALA:
			bagian.append("%s %d" % [tr(s.capitalize()), int(h.stat.get(s, 0))])
		_kepala.text = "%s\n%s" % [" · ".join(bagian), tr("Trait: %s") % ", ".join(h.trait_kepala)]


func _label(ukuran: int, warna: Color) -> Label:
	var l: Label = Label.new()
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", warna)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 120
	return l


func _bar(tex: Texture2D) -> TextureProgressBar:
	var b: TextureProgressBar = TextureProgressBar.new()
	b.texture_under = tex
	b.texture_progress = tex
	b.tint_under = Color(0.25, 0.22, 0.22)
	b.nine_patch_stretch = true
	b.custom_minimum_size = Vector2(LEBAR - 20.0, 16)
	return b


func _tombol(teks: String, aksi: Callable) -> Button:
	var b: Button = Button.new()
	b.text = teks
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 12)
	b.pressed.connect(aksi)
	return b
