extends PanelDasar
## Panel Keuangan (nav 5): dua kantong uang (GDD §9), perkiraan harian, beli supply.

const JUMLAH_BELI: int = 5

var _teks: Label
var _supply: Label


func _bangun() -> void:
	judul.text = "Keuangan Desa"
	var k: PanelContainer = kartu()
	isi.add_child(k)
	var kol_uang: VBoxContainer = VBoxContainer.new()
	k.add_child(kol_uang)
	_teks = label("", 15)
	kol_uang.add_child(_teks)
	var pindah: Button = tombol("Pindahkan %s Kas Operasional → Anggaran Pembangunan" % rupiah(GameState.JUMLAH_PINDAH_DANA),
		func() -> void: GameState.pindah_dana(GameState.JUMLAH_PINDAH_DANA))
	pindah.tooltip_text = "Boleh (sumbangan kas ke pembangunan). Sebaliknya tidak boleh: Dana Desa tidak untuk gaji."
	kol_uang.add_child(pindah)
	var k2: PanelContainer = kartu()
	isi.add_child(k2)
	var kol: VBoxContainer = VBoxContainer.new()
	k2.add_child(kol)
	kol.add_child(label("Gudang Supply (Kas Operasional)", 16))
	_supply = label("", 14, WARNA_REDUP)
	kol.add_child(_supply)
	var baris: HBoxContainer = HBoxContainer.new()
	kol.add_child(baris)
	baris.add_child(tombol("Beli %d kopi (%s)" % [JUMLAH_BELI, rupiah(GameState.HARGA_KOPI * JUMLAH_BELI)],
		func() -> void: GameState.beli_supply("kopi", JUMLAH_BELI)))
	baris.add_child(tombol("Beli %d gorengan (%s)" % [JUMLAH_BELI, rupiah(GameState.harga_gorengan() * JUMLAH_BELI)],
		func() -> void: GameState.beli_supply("gorengan", JUMLAH_BELI)))
	baris.add_child(tombol("Beli 2 minyak tanah (%s)" % rupiah(GameState.HARGA_MINYAK * 2),
		func() -> void: GameState.beli_supply("minyak", 2)))
	GameState.uang_berubah.connect(_jika_terlihat)
	GameState.hansip_berubah.connect(_jika_terlihat)


func _jika_terlihat() -> void:
	if visible:
		segarkan()


func segarkan() -> void:
	var iuran: int = GameState.iuran_harian()
	var biaya: Dictionary = GameState.biaya_harian()
	var keluar: int = int(biaya["gaji"]) + int(biaya["listrik"]) + int(biaya["perawatan"])
	var sisa_hari: int = GameState.HARI_PER_BULAN - (GameState.hari - 1) % GameState.HARI_PER_BULAN
	_teks.text = "\n".join([
		"Kas Operasional: %s   (gaji, supply, listrik, perawatan)" % rupiah(GameState.kas_operasional),
		"Anggaran Pembangunan: %s   (bangunan, CCTV, kendaraan)" % rupiah(GameState.anggaran_pembangunan),
		"Kepercayaan warga: %d   ·   %d KK" % [int(GameState.kepercayaan), GameState.jumlah_kk],
		"",
		"Perkiraan per hari (dihitung tiap 05:00):",
		"  + Iuran warga        %s" % rupiah(iuran),
		"  + Retribusi %d usaha  %s" % [GameState.usaha.size(), rupiah(GameState.retribusi_harian())],
		"  − Gaji %d hansip      %s" % [GameState.hansip.size(), rupiah(int(biaya["gaji"]))],
		"  − Listrik %d lampu    %s" % [GameState.jumlah_lampu_listrik(), rupiah(int(biaya["listrik"]))],
		"  − Perawatan %d pos    %s" % [GameState.jumlah_pos(), rupiah(int(biaya["perawatan"]))],
		"  = Bersih             %s" % rupiah(iuran + GameState.retribusi_harian() - keluar),
		"",
		"Dana Desa %s masuk ke Anggaran Pembangunan dalam %d hari." % [rupiah(GameState.DANA_DESA_DASAR), sisa_hari],
	])
	_supply.text = "Stok kopi %d · gorengan %d · minyak tanah %d. Kopi −15 lelah, gorengan −10, minyak untuk teplok saat mati listrik." % [GameState.stok_kopi, GameState.stok_gorengan, GameState.stok_minyak]
	_supply.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
