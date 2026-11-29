extends PanelDasar
## Panel Hansip (nav 2): daftar hansip, kelelahan & stres, pilih tugas malam & RT, kopi/gorengan, healing, pangkat, rekrut.

const TEX_BAR_LELAH: Texture2D = preload("res://assets/ui/bar/uang.png")
const TEX_BAR_STRES: Texture2D = preload("res://assets/ui/bar/kesehatan.png")
const UKURAN_POTRET: float = 56.0

var _ringkas: Label
var _baris: Array[Dictionary] = []
var _daftar: VBoxContainer
var _rekrut: VBoxContainer
var _kepala: VBoxContainer
var _hasil_selidik: String = ""
var _kunci_kartu: Vector3i = Vector3i(-1, -1, -1)   # (jumlah hansip, jumlah RT, level balai)


func _bangun() -> void:
	judul.text = tr("Hansip")
	_ringkas = label("", 14, WARNA_REDUP)
	_ringkas.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	isi.add_child(_ringkas)
	_kepala = VBoxContainer.new()
	isi.add_child(_kepala)
	_daftar = VBoxContainer.new()
	_daftar.add_theme_constant_override("separation", 8)
	isi.add_child(_daftar)
	_rekrut = VBoxContainer.new()
	_rekrut.add_theme_constant_override("separation", 6)
	isi.add_child(_rekrut)
	_bangun_kartu()
	GameState.hansip_berubah.connect(_jika_terlihat)


func _bangun_kartu() -> void:
	for c in _daftar.get_children():
		c.free()
	_baris.clear()
	for h in GameState.hansip:
		_baris.append(_buat_kartu(h))
	if not GameState.waktu_berubah.is_connected(_jika_terlihat_jam):
		GameState.waktu_berubah.connect(_jika_terlihat_jam)


func _jika_terlihat() -> void:
	if visible:
		segarkan()


var _jam_terakhir: int = -1
func _jika_terlihat_jam() -> void:
	if visible and GameState.jam() != _jam_terakhir:
		_jam_terakhir = GameState.jam()
		segarkan()


func _buat_kartu(h: Hansip) -> Dictionary:
	var k: PanelContainer = kartu()
	_daftar.add_child(k)
	var baris: HBoxContainer = HBoxContainer.new()
	baris.add_theme_constant_override("separation", 12)
	k.add_child(baris)

	var potret: TextureRect = TextureRect.new()
	potret.texture = load("res://assets/karakter/potret_%02d.png" % h.potret)
	potret.custom_minimum_size = Vector2(UKURAN_POTRET, UKURAN_POTRET)
	potret.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	potret.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	baris.add_child(potret)

	var info: VBoxContainer = VBoxContainer.new()
	info.custom_minimum_size = Vector2(190, 0)
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.add_theme_constant_override("separation", 0)
	baris.add_child(info)
	var nama: Label = label("", 16)
	info.add_child(nama)
	info.add_child(label(tr("%s · hobi %s") % [tr(h.sifat), tr(h.hobi)], 12, WARNA_REDUP))
	var status: Label = label("", 13)
	info.add_child(status)

	var kolom_bar: VBoxContainer = VBoxContainer.new()
	kolom_bar.custom_minimum_size = Vector2(150, 0)
	kolom_bar.add_theme_constant_override("separation", 0)
	baris.add_child(kolom_bar)
	var teks_lelah: Label = label("", 12)
	kolom_bar.add_child(teks_lelah)
	var bar_lelah: TextureProgressBar = bar(TEX_BAR_LELAH, 150)
	kolom_bar.add_child(bar_lelah)
	var teks_stres: Label = label("", 12)
	kolom_bar.add_child(teks_stres)
	var bar_stres: TextureProgressBar = bar(TEX_BAR_STRES, 150)
	kolom_bar.add_child(bar_stres)

	var aksi: VBoxContainer = VBoxContainer.new()
	aksi.add_theme_constant_override("separation", 4)
	baris.add_child(aksi)
	var baris_pilih: HBoxContainer = HBoxContainer.new()
	aksi.add_child(baris_pilih)
	var pilih: OptionButton = OptionButton.new()
	pilih.focus_mode = Control.FOCUS_NONE
	for nama_tugas in Hansip.NAMA_TUGAS:
		pilih.add_item(tr(nama_tugas))
	pilih.item_selected.connect(func(i: int) -> void: GameState.ganti_tugas(h, i as Hansip.Tugas))
	baris_pilih.add_child(pilih)
	var pilih_rt: OptionButton = OptionButton.new()
	pilih_rt.focus_mode = Control.FOCUS_NONE
	pilih_rt.tooltip_text = tr("RT tempat bertugas: patroli & jaga pos hanya mengawasi RT ini.")
	for r in GameState.rt:
		pilih_rt.add_item(r.nama())
	pilih_rt.item_selected.connect(func(i: int) -> void: GameState.ganti_rt(h, i))
	baris_pilih.add_child(pilih_rt)
	var tombol_baris: HBoxContainer = HBoxContainer.new()
	aksi.add_child(tombol_baris)
	var kopi: Button = tombol(tr("Kopi"), func() -> void: GameState.beri_kopi(h))
	var gorengan: Button = tombol(tr("Gorengan"), func() -> void: GameState.beri_gorengan(h))
	kopi.tooltip_text = tr("Kelelahan −15 (gelas ke-2 ½, ke-3 ¼). Lebih dari 3 gelas: susah tidur.")
	gorengan.tooltip_text = tr("Kelelahan −10. Kopi + gorengan saat Jaga Pos: bonus.")
	tombol_baris.add_child(kopi)
	tombol_baris.add_child(gorengan)
	# Healing (siang, sekali sehari): pilihan bertambah sesuai level balai.
	var pilih_healing: OptionButton = OptionButton.new()
	pilih_healing.focus_mode = Control.FOCUS_NONE
	var jenis_healing: Array[String] = GameState.healing_tersedia()
	for j in jenis_healing:
		var d: Dictionary = Hansip.HEALING[j]
		pilih_healing.add_item(tr("%s (−%d stres%s)") % [tr(String(d["nama"])), int(d["stres"]), "" if int(d["biaya"]) == 0 else ", " + rupiah(int(d["biaya"]))])
	pilih_healing.tooltip_text = tr("Hobi %s: efek ×1,5. Siang saja, sekali sehari.") % tr(h.hobi)
	tombol_baris.add_child(pilih_healing)
	var healing: Button = tombol(tr("Healing"), func() -> void:
		GameState.healing(h, jenis_healing[maxi(pilih_healing.selected, 0)]))
	tombol_baris.add_child(healing)
	var pangkat: Button = tombol(tr("Naik pangkat Senior (%s)") % rupiah(GameState.BIAYA_NAIK_PANGKAT), func() -> void: GameState.naik_pangkat(h))
	pangkat.tooltip_text = tr("Butuh Balai Lv%d dan %d keberhasilan. Efektivitas +10%%.") % [GameState.LEVEL_SENIOR, Hansip.XP_SENIOR]
	aksi.add_child(pangkat)
	var jadi_kepala: Button = tombol("Jadikan Kepala Hansip", func() -> void: GameState.angkat_kepala(h))
	jadi_kepala.tooltip_text = "%s\nTrait: %s" % [_teks_stat(h), ", ".join(h.trait_kepala)]
	aksi.add_child(jadi_kepala)
	return {"h": h, "nama": nama, "status": status, "teks_lelah": teks_lelah, "bar_lelah": bar_lelah,
		"teks_stres": teks_stres, "bar_stres": bar_stres, "pilih": pilih, "pilih_rt": pilih_rt, "kopi": kopi,
		"gorengan": gorengan, "healing": healing, "pangkat": pangkat, "jadi_kepala": jadi_kepala}


func _teks_stat(h: Hansip) -> String:
	var bagian: PackedStringArray = PackedStringArray()
	for s in Hansip.STAT_KEPALA:
		bagian.append("%s %d" % [s.capitalize(), int(h.stat.get(s, 0))])
	return " · ".join(bagian)


## Kartu Kepala Hansip: stat, trait, kekuatan aura, penyelidikan & pecat (GDD §14.5–14.6).
func _segarkan_kepala() -> void:
	for c in _kepala.get_children():
		c.queue_free()
	var k: PanelContainer = kartu()
	(k.get_theme_stylebox("panel") as StyleBoxFlat).border_color = Color("e0b23a")
	_kepala.add_child(k)
	var kol: VBoxContainer = VBoxContainer.new()
	kol.add_theme_constant_override("separation", 3)
	k.add_child(kol)
	var kp: Hansip = GameState.kepala
	if kp == null:
		kol.add_child(label("Belum ada Kepala Hansip! Pilih satu dengan tombol \"Jadikan Kepala Hansip\" di bawah.", 15, WARNA_BAHAYA))
		return
	var aura: float = GameState.aura_kekuatan()
	var teks_aura: String = "aura penuh" if aura >= 1.0 else ("aura setengah (stres tinggi)" if aura > 0.0 else "AURA HILANG (tumbang/mogok)")
	kol.add_child(label("Kepala Hansip: %s · %s" % [kp.nama, teks_aura], 16, WARNA_BAIK if aura >= 1.0 else WARNA_BAHAYA))
	kol.add_child(label(_teks_stat(kp), 13))
	for t in kp.trait_kepala:
		kol.add_child(label("• %s: %s" % [t, Hansip.TRAIT_KEPALA[t]], 12, WARNA_REDUP))
	var efek: Label = label("Junior: stres ×%.2f · lelah ×%.2f · efek tugas +%d%% · skill +%.1f/hari · Bar −%d%%" % [
		GameState.faktor_stres(null), GameState.faktor_lelah(null),
		int(GameState.AURA_TAKTIK_PER_POIN * GameState.stat_kepala("taktik") * aura * 100.0),
		GameState.AURA_LATIH_PER_POIN * GameState.stat_kepala("pelatihan") * aura,
		int(GameState.AURA_WIBAWA_PER_POIN * GameState.stat_kepala("wibawa") * aura * 100.0)], 12, WARNA_BAIK)
	kol.add_child(efek)
	kol.add_child(label("Selidiki kalau ada tanda janggal (stok cepat habis, biaya naik, gosip warung):", 12, WARNA_REDUP))
	var baris: HBoxContainer = HBoxContainer.new()
	kol.add_child(baris)
	baris.add_child(tombol("Audit kas (%s)" % rupiah(GameState.BIAYA_AUDIT), func() -> void: _selidik(GameState.audit_kas())))
	var tanya: Button = tombol("Tanya junior", func() -> void: _selidik(GameState.tanya_junior()))
	tanya.disabled = GameState.sudah_tanya_hari_ini
	baris.add_child(tanya)
	var sidak: Button = tombol("Sidak malam", func() -> void: _selidik(GameState.sidak()))
	sidak.disabled = not GameState.is_malam() or GameState.sudah_sidak_malam_ini
	baris.add_child(sidak)
	var pecat: Button = tombol("Pecat", func() -> void: _selidik(GameState.pecat_kepala()))
	pecat.tooltip_text = "Kalau terbukti korup: warga lega. Kalau salah tuduh: semangat anjlok, junior bisa ikut keluar."
	baris.add_child(pecat)
	if GameState.korupsi_terbukti:
		kol.add_child(label("TERBUKTI menyelewengkan %s. Putuskan: pecat atau maafkan." % rupiah(GameState.korupsi_total), 13, WARNA_BAHAYA))
	if not _hasil_selidik.is_empty():
		var hasil: Label = label(_hasil_selidik, 12)
		hasil.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		kol.add_child(hasil)
	if not GameState.bisa_ganti_kepala():
		kol.add_child(label("Ganti kepala baru bisa %d hari lagi." % (GameState.JEDA_GANTI_KEPALA - (GameState.hari - GameState.hari_ganti_kepala_terakhir)), 12, WARNA_REDUP))


func _selidik(hasil: String) -> void:
	_hasil_selidik = hasil
	segarkan()


## Lowongan: calon hansip (ganti tiap beberapa hari / pasang pengumuman), dibatasi level balai.
func _segarkan_rekrut() -> void:
	for c in _rekrut.get_children():
		c.queue_free()
	var penuh: bool = GameState.hansip.size() >= GameState.hansip_maks()
	_rekrut.add_child(label(tr("Lowongan Hansip · %d/%d%s") % [GameState.hansip.size(), GameState.hansip_maks(),
		" · " + tr("PENUH, upgrade Balai Desa untuk menambah") if penuh else ""], 17, WARNA_BAHAYA if penuh else Color(1, 0.96, 0.86)))
	for c: Hansip in GameState.calon:
		var k: PanelContainer = kartu()
		_rekrut.add_child(k)
		var baris: HBoxContainer = HBoxContainer.new()
		baris.add_theme_constant_override("separation", 12)
		k.add_child(baris)
		var potret: TextureRect = TextureRect.new()
		potret.texture = load("res://assets/karakter/potret_%02d.png" % c.potret)
		potret.custom_minimum_size = Vector2(40, 40)
		potret.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		potret.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		baris.add_child(potret)
		var info: Label = label(tr("%s · Skill %d · %s · hobi %s") % [c.nama, c.skill, tr(c.sifat), tr(c.hobi)], 14)
		info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		baris.add_child(info)
		var b: Button = tombol(tr("Rekrut (%s)") % rupiah(GameState.BIAYA_REKRUT), func() -> void: GameState.rekrut(c))
		b.disabled = penuh or GameState.kas_operasional < GameState.BIAYA_REKRUT
		baris.add_child(b)
	if GameState.calon.is_empty():
		_rekrut.add_child(label(tr("Belum ada pelamar."), 13, WARNA_REDUP))
	_rekrut.add_child(tombol(tr("Pasang pengumuman lowongan baru (%s)") % rupiah(GameState.BIAYA_PENGUMUMAN), func() -> void: GameState.pasang_pengumuman()))


func segarkan() -> void:
	var kunci: Vector3i = Vector3i(GameState.hansip.size(), GameState.rt.size(), GameState.level_balai)
	if kunci != _kunci_kartu:
		_kunci_kartu = kunci
		_bangun_kartu()
	_segarkan_rekrut()
	_segarkan_kepala()
	var malam: bool = GameState.is_malam()
	_ringkas.text = tr("Hansip %d/%d · Stok kopi %d · gorengan %d · %s") % [
		GameState.hansip.size(), GameState.hansip_maks(), GameState.stok_kopi, GameState.stok_gorengan,
		tr("Ronda sedang berjalan") if malam else tr("Siang: tugas berlaku mulai 22:00. Healing untuk turunkan stres.")]
	for b in _baris:
		var h: Hansip = b["h"]
		var st: Label = b["status"]
		var teks: String = "%s · %s" % [tr(h.status_lelah()), tr(h.status_stres())]
		if h.ketiduran:
			teks += " · " + tr("ketiduran!")
		if h.sedang_dispatch():
			teks += " · " + tr("menangani laporan")
		st.text = teks
		var bahaya: bool = h.tumbang or h.sisa_mogok > 0 or h.kelelahan >= Hansip.BATAS_NGANTUK or h.stres >= Hansip.BATAS_NGEDUMEL
		st.add_theme_color_override("font_color", WARNA_BAHAYA if bahaya else WARNA_BAIK)
		(b["teks_lelah"] as Label).text = tr("Kelelahan %d") % int(h.kelelahan)
		(b["bar_lelah"] as TextureProgressBar).value = h.kelelahan
		(b["teks_stres"] as Label).text = tr("Stres %d") % int(h.stres)
		(b["bar_stres"] as TextureProgressBar).value = h.stres
		(b["pilih"] as OptionButton).select(h.tugas)
		(b["pilih"] as OptionButton).disabled = h.sisa_mogok > 0
		(b["pilih_rt"] as OptionButton).select(h.rt)
		(b["pilih_rt"] as OptionButton).disabled = h.sedang_dispatch()
		(b["kopi"] as Button).disabled = GameState.stok_kopi <= 0 or h.sisa_mogok > 0
		(b["gorengan"] as Button).disabled = GameState.stok_gorengan <= 0 or h.sisa_mogok > 0
		var hb: Button = b["healing"]
		hb.disabled = h.sudah_healing or h.tumbang or h.sisa_mogok > 0
		hb.text = tr("Sudah healing") if h.sudah_healing else tr("Healing")
		hb.tooltip_text = tr("Siang: semua hansip. Malam: hansip Libur, atau main catur sambil Jaga Pos.")
		(b["nama"] as Label).text = "%s%s · %s · Skill %d" % ["[KEPALA] " if h == GameState.kepala else "", h.nama, tr(h.nama_pangkat()), h.skill]
		var jk: Button = b["jadi_kepala"]
		jk.visible = h != GameState.kepala
		jk.disabled = not GameState.bisa_ganti_kepala()
		jk.text = "Jadikan Kepala" if GameState.kepala == null else "Ganti jadi Kepala (%s, semua stres +%d)" % [rupiah(GameState.BIAYA_GANTI_KEPALA), int(GameState.STRES_GANTI_KEPALA)]
		var pk: Button = b["pangkat"]
		pk.visible = GameState.level_balai >= GameState.LEVEL_SENIOR and h.pangkat == 0
		pk.disabled = h.xp < Hansip.XP_SENIOR or GameState.anggaran_pembangunan < GameState.BIAYA_NAIK_PANGKAT
		pk.text = tr("Naik pangkat Senior (%s) · %d/%d") % [rupiah(GameState.BIAYA_NAIK_PANGKAT), mini(h.xp, Hansip.XP_SENIOR), Hansip.XP_SENIOR]
