extends PanelDasar
## Panel Keuangan (nav 5): dua kantong uang, arus harian, evaluasi Dana Desa, BUMDes, galang dana, gudang supply.
## Dibuat visual: ubin angka besar, warna hijau/merah, nilai evaluasi berupa huruf besar + bar.

const JUMLAH_BELI: int = 5
const TEX_KOIN: Texture2D = preload("res://assets/ui/trait/penghasilan.png")
const WARNA_NILAI: Dictionary = {"A": Color("7fe07a"), "B": Color("b6f08a"), "C": Color("ffd27a"), "D": Color("ffa260"), "E": Color("ff6a5a")}
const WARNA_EMAS: Color = Color("ffd27a")


func _bangun() -> void:
	judul.text = tr("Keuangan Desa")
	GameState.uang_berubah.connect(_jika_terlihat)
	GameState.hansip_berubah.connect(_jika_terlihat)
	GameState.bangunan_berubah.connect(_jika_terlihat)


func _jika_terlihat() -> void:
	if visible:
		segarkan()


func segarkan() -> void:
	for c in isi.get_children():
		c.queue_free()
	_ubin_uang()
	var dua: HBoxContainer = HBoxContainer.new()
	dua.add_theme_constant_override("separation", 8)
	isi.add_child(dua)
	dua.add_child(_kartu_arus())
	dua.add_child(_kartu_evaluasi())
	isi.add_child(_kartu_bumdes())
	isi.add_child(_kartu_galang())
	isi.add_child(_kartu_supply())


# ---- ubin uang ----

func _ubin_uang() -> void:
	var baris: HBoxContainer = HBoxContainer.new()
	baris.add_theme_constant_override("separation", 8)
	isi.add_child(baris)
	baris.add_child(_ubin(tr("Kas Operasional"), GameState.kas_operasional, tr("gaji, supply, listrik, perawatan")))
	baris.add_child(_ubin(tr("Anggaran Pembangunan"), GameState.anggaran_pembangunan, tr("bangunan, CCTV, kendaraan")))
	var pindah: Button = tombol(tr("Kas → Anggaran\n%s") % rupiah(GameState.JUMLAH_PINDAH_DANA),
		func() -> void: GameState.pindah_dana(GameState.JUMLAH_PINDAH_DANA))
	pindah.tooltip_text = tr("Boleh (sumbangan kas ke pembangunan). Sebaliknya tidak boleh: Dana Desa tidak untuk gaji.")
	pindah.size_flags_vertical = Control.SIZE_EXPAND_FILL
	baris.add_child(pindah)


func _ubin(teks: String, nilai: int, keterangan: String) -> PanelContainer:
	var k: PanelContainer = kartu()
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	k.add_child(h)
	var ikon: TextureRect = TextureRect.new()
	ikon.texture = TEX_KOIN
	ikon.custom_minimum_size = Vector2(40, 40)
	ikon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ikon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	h.add_child(ikon)
	var v: VBoxContainer = VBoxContainer.new()
	v.add_theme_constant_override("separation", 0)
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	v.add_child(label(teks, 13, WARNA_REDUP))
	v.add_child(label(rupiah(nilai), 22, WARNA_BAHAYA if nilai < 0 else WARNA_EMAS))
	v.add_child(label(keterangan, 11, WARNA_REDUP))
	return k


# ---- arus harian ----

func _kartu_arus() -> PanelContainer:
	var k: PanelContainer = kartu()
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v: VBoxContainer = VBoxContainer.new()
	k.add_child(v)
	v.add_child(label(tr("Arus kas per hari (05:00)"), 16))
	var biaya: Dictionary = GameState.biaya_harian()
	var masuk: Array = [
		[tr("Iuran warga"), GameState.iuran_harian()],
		[tr("Retribusi usaha"), GameState.retribusi_harian()],
		[tr("BUMDes"), GameState.hasil_bumdes()],
	]
	var keluar: Array = [
		[tr("Gaji hansip"), int(biaya["gaji"])],
		[tr("Listrik"), int(biaya["listrik"])],
		[tr("Perawatan"), int(biaya["perawatan"])],
	]
	if GameState.sisa_cicilan > 0:
		keluar.append([tr("Cicilan bank"), GameState.CICILAN])
	var grid: GridContainer = GridContainer.new()
	grid.columns = 2
	v.add_child(grid)
	var bersih: int = 0
	for m: Array in masuk:
		if int(m[1]) > 0:
			_baris_uang(grid, m[0], int(m[1]))
			bersih += int(m[1])
	for m: Array in keluar:
		_baris_uang(grid, m[0], -int(m[1]))
		bersih -= int(m[1])
	_baris_uang(grid, tr("Bersih"), bersih, 16)
	return k


func _baris_uang(grid: GridContainer, teks: String, nilai: int, ukuran: int = 13) -> void:
	grid.add_child(label(teks, ukuran))
	var l: Label = label(("+" if nilai >= 0 else "−") + rupiah(absi(nilai)), ukuran, WARNA_BAIK if nilai >= 0 else WARNA_BAHAYA)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	grid.add_child(l)


# ---- evaluasi & dana desa ----

func _kartu_evaluasi() -> PanelContainer:
	var k: PanelContainer = kartu()
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	k.tooltip_text = tr("Skor = 40% keamanan + 40% kepercayaan + 20% kemakmuran, dikurangi kecurian bulan ini. Nilai A ×1,4 · B ×1,15 · C ×1 · D ×0,8 · E ×0,6.")
	var v: VBoxContainer = VBoxContainer.new()
	k.add_child(v)
	v.add_child(label(tr("Evaluasi bulanan"), 16))
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	v.add_child(h)
	var nilai: Array = GameState.nilai_evaluasi()
	var huruf: Label = label(nilai[0], 44, WARNA_NILAI.get(nilai[0], Color.WHITE))
	huruf.size_flags_horizontal = Control.SIZE_FILL
	huruf.autowrap_mode = TextServer.AUTOWRAP_OFF
	h.add_child(huruf)
	var info: VBoxContainer = VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(info)
	var skor: ProgressBar = ProgressBar.new()
	skor.max_value = 100.0
	skor.value = GameState.skor_evaluasi()
	skor.custom_minimum_size = Vector2(0, 16)
	info.add_child(skor)
	info.add_child(label(tr("Pengali Dana Desa ×%.2f · kecurian bulan ini %d") % [float(nilai[1]), GameState.kecurian_bulan], 12, WARNA_REDUP))
	var sisa: int = GameState.HARI_PER_BULAN - (GameState.hari - 1) % GameState.HARI_PER_BULAN
	v.add_child(label(tr("Dana Desa berikutnya %s dalam %d hari") % [rupiah(GameState.perkiraan_dana_desa()), sisa], 13, WARNA_EMAS))
	return k


# ---- BUMDes ----

func _kartu_bumdes() -> PanelContainer:
	var k: PanelContainer = kartu()
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	k.add_child(h)
	var v: VBoxContainer = VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(v)
	var lv: int = GameState.level_bumdes
	if lv == 0:
		v.add_child(label(tr("BUMDes · belum ada"), 16))
		v.add_child(label(tr("Badan usaha milik desa: setor pendapatan ke kas tiap pagi (makin besar kalau warga percaya)."), 12, WARNA_REDUP))
	else:
		var b: Dictionary = GameState.BUMDES[lv - 1]
		v.add_child(label(tr("BUMDes · %s (Lv%d)") % [tr(b["nama"]), lv], 16))
		v.add_child(label(tr("Setor %s per hari ke Kas Operasional") % rupiah(GameState.hasil_bumdes()), 13, WARNA_BAIK))
	if lv < GameState.BUMDES.size():
		var n: Dictionary = GameState.BUMDES[lv]
		var b2: Button = tombol(tr("Buka %s\n%s · +%s/hari") % [tr(n["nama"]), rupiah(GameState.biaya(int(n["biaya"]))), rupiah(int(n["hasil"]))],
			func() -> void: GameState.bangun_bumdes())
		b2.disabled = GameState.level_balai < int(n["balai"]) or GameState.anggaran_pembangunan < GameState.biaya(int(n["biaya"]))
		if GameState.level_balai < int(n["balai"]):
			b2.tooltip_text = tr("Butuh Balai Desa Lv%d") % int(n["balai"])
		h.add_child(b2)
	return k


# ---- galang dana ----

func _kartu_galang() -> PanelContainer:
	var k: PanelContainer = kartu()
	var v: VBoxContainer = VBoxContainer.new()
	k.add_child(v)
	v.add_child(label(tr("Galang Dana"), 16))
	var h: HBoxContainer = HBoxContainer.new()
	h.add_theme_constant_override("separation", 8)
	v.add_child(h)
	var jeda_iuran: int = GameState.sisa_jeda_iuran()
	h.add_child(_aksi(tr("Iuran Sukarela"),
		tr("+%s Kas, kepercayaan %d") % [rupiah(GameState.hasil_iuran_sukarela()), int(GameState.KEPERCAYAAN_IURAN_SUKARELA)],
		tr("Minta") if jeda_iuran == 0 else tr("Tunggu %d hari") % jeda_iuran, jeda_iuran > 0,
		func() -> void: GameState.iuran_sukarela()))
	var tunggu: bool = GameState.hari_hasil_proposal >= 0
	var jeda_prop: int = GameState.sisa_jeda_proposal()
	var teks_prop: String = tr("Ajukan")
	if tunggu:
		teks_prop = tr("Menunggu jawaban")
	elif jeda_prop > 0:
		teks_prop = tr("Tunggu %d hari") % jeda_prop
	h.add_child(_aksi(tr("Proposal Kabupaten"),
		tr("%s–%s Anggaran · peluang %d%%") % [rupiah(GameState.PROPOSAL_MIN), rupiah(GameState.PROPOSAL_MAKS), int(GameState.peluang_proposal() * 100.0)],
		teks_prop, tunggu or jeda_prop > 0, func() -> void: GameState.ajukan_proposal()))
	var cicil: bool = GameState.sisa_cicilan > 0
	h.add_child(_aksi(tr("Pinjaman Bank Desa"),
		tr("+%s Kas, cicil %s × %d hari") % [rupiah(GameState.PINJAMAN), rupiah(GameState.CICILAN), GameState.LAMA_CICILAN],
		tr("Sisa cicilan %d hari") % GameState.sisa_cicilan if cicil else tr("Pinjam"), cicil,
		func() -> void: GameState.pinjam_bank()))
	return k


func _aksi(judul_aksi: String, ket: String, teks_tombol: String, mati: bool, aksi: Callable) -> PanelContainer:
	var k: PanelContainer = kartu()
	k.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var v: VBoxContainer = VBoxContainer.new()
	k.add_child(v)
	v.add_child(label(judul_aksi, 14, WARNA_EMAS))
	v.add_child(label(ket, 12, WARNA_REDUP))
	var b: Button = tombol(teks_tombol, aksi)
	b.disabled = mati
	v.add_child(b)
	return k


# ---- supply ----

func _kartu_supply() -> PanelContainer:
	var k: PanelContainer = kartu()
	var kol: VBoxContainer = VBoxContainer.new()
	k.add_child(kol)
	kol.add_child(label(tr("Gudang Supply (Kas Operasional)"), 16))
	kol.add_child(label(tr("Stok kopi %d · gorengan %d · minyak tanah %d. Kopi −15 lelah, gorengan −10, minyak untuk teplok saat mati listrik.") % [GameState.stok_kopi, GameState.stok_gorengan, GameState.stok_minyak], 13, WARNA_REDUP))
	var baris: HBoxContainer = HBoxContainer.new()
	kol.add_child(baris)
	baris.add_child(tombol(tr("Beli %d kopi (%s)") % [JUMLAH_BELI, rupiah(GameState.HARGA_KOPI * JUMLAH_BELI)],
		func() -> void: GameState.beli_supply("kopi", JUMLAH_BELI)))
	baris.add_child(tombol(tr("Beli %d gorengan (%s)") % [JUMLAH_BELI, rupiah(GameState.harga_gorengan() * JUMLAH_BELI)],
		func() -> void: GameState.beli_supply("gorengan", JUMLAH_BELI)))
	baris.add_child(tombol(tr("Beli 2 minyak tanah (%s)") % rupiah(GameState.HARGA_MINYAK * 2),
		func() -> void: GameState.beli_supply("minyak", 2)))
	return k
