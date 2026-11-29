extends PanelDasar
## Panel Bangun (nav 4, GDD §7, §20, §25–§28, REFERENSI-UI §3): upgrade Balai Desa (sekarang → berikutnya
## + syarat), Pos Kamling per RT, lampu jalan/surya, CCTV + perangkat pemantau, genset. Biaya dari Anggaran Pembangunan.

const TANDA_OK: String = "[OK]"
const TANDA_BELUM: String = "[  ]"

var _rt_cctv: int = 0   # RT tujuan pemasangan CCTV


func _bangun() -> void:
	judul.text = tr("Bangun & Upgrade")
	GameState.bangunan_berubah.connect(_jika_terlihat)
	GameState.uang_berubah.connect(_jika_terlihat)
	GameState.hansip_berubah.connect(_jika_terlihat)
	GameState.rt_berubah.connect(_jika_terlihat)


func _jika_terlihat() -> void:
	if visible:
		segarkan()


func segarkan() -> void:
	for c in isi.get_children():
		c.queue_free()
	_rt_cctv = clampi(_rt_cctv, 0, GameState.rt.size() - 1)
	var diskon: String = " · %s −15%%" % tr("Toko Bangunan") if GameState.punya_usaha("Toko Bangunan") else ""
	isi.add_child(label(tr("Anggaran Pembangunan: %s · Status desa: %s (%d KK)%s") % [
		rupiah(GameState.anggaran_pembangunan), tr(GameState.status_desa()), GameState.jumlah_kk, diskon], 14, WARNA_REDUP))
	_kartu_balai()
	isi.add_child(label(tr("Pos Kamling & Lampu per RT"), 17))
	for i in GameState.rt.size():
		_kartu_rt(i)
	_kartu_cctv()
	_kartu_genset()


func _kartu_balai() -> void:
	var lv: int = GameState.level_balai
	var kol: VBoxContainer = _kolom_kartu()
	kol.add_child(label(tr("Balai Desa Lv%d") % lv, 18))
	kol.add_child(label(_plafon(lv), 13))
	if lv >= GameState.BALAI_LEVEL_MAKS:
		kol.add_child(label(tr("Level tertinggi."), 13, WARNA_BAIK))
		return
	var n: int = lv + 1
	kol.add_child(label("Lv%d → %s" % [n, _plafon(n)], 13, WARNA_BAIK))
	kol.add_child(label(tr("Membuka: %s") % _buka(n), 12, WARNA_BAIK))
	var siap: bool = true
	for s: Array in GameState.syarat_upgrade_balai():
		var ok: bool = s[1]
		siap = siap and ok
		kol.add_child(label("%s %s" % [TANDA_OK if ok else TANDA_BELUM, s[0]], 13, WARNA_BAIK if ok else WARNA_BAHAYA))
	var b: Button = tombol(tr("Upgrade ke Lv%d") % n, func() -> void: GameState.upgrade_balai())
	b.disabled = not siap
	kol.add_child(b)


func _plafon(lv: int) -> String:
	return tr("hansip %d · pos %d (Lv maks %d) · lampu %d · CCTV %d · kendaraan %d · genset %d") % [
		GameState.HANSIP_MAKS[lv], GameState.POS_MAKS[lv], GameState.POS_LEVEL_MAKS[lv], GameState.LAMPU_MAKS[lv],
		GameState.CCTV_MAKS[lv], GameState.KENDARAAN_MAKS[lv], GameState.GENSET_MAKS[lv]]


func _buka(lv: int) -> String:
	match lv:
		2:
			return tr("usaha kecil, healing pijat, pos kedua")
		3:
			return tr("CCTV analog + DVR & Jaga Monitor, motor bebek, genset kecil, usaha menengah, mancing & voli, pangkat Senior")
		4:
			return tr("CCTV IP HD + NVR Posko, motor trail, genset sedang & panel surya, lampu surya, usaha besar, nonton bola")
	return tr("plafon lebih besar")


func _kartu_rt(i: int) -> void:
	var r: RT = GameState.rt[i]
	var kol: VBoxContainer = _kolom_kartu()
	var cctv_rt: int = 0
	for c in GameState.cctv:
		if GameState.rt_di(c["pos"]) == i:
			cctv_rt += 1
	kol.add_child(label(tr("%s · Bar %d · %d rumah · %d lampu (+%d surya) · %d CCTV") % [r.nama(), int(r.bar), r.jumlah_rumah,
		r.lampu.size(), r.lampu_surya.size(), cctv_rt], 15))
	var baris: HBoxContainer = HBoxContainer.new()
	if r.ada_pos:
		kol.add_child(label(tr("Pos Kamling Lv%d · kapasitas jaga %d (terisi %d) · efek Jaga Pos +%d%%") % [r.level_pos,
			GameState.kapasitas_pos(r), GameState.jumlah_jaga_pos(i), int(GameState.BONUS_LEVEL_POS * float(r.level_pos - 1) * 100.0)], 13))
		kol.add_child(baris)
		if r.level_pos < GameState.POS_LEVEL_MAKS[GameState.level_balai]:
			var harga: int = GameState.biaya(GameState.BIAYA_UPGRADE_POS[r.level_pos + 1])
			var up: Button = tombol(tr("Upgrade pos Lv%d (%s)") % [r.level_pos + 1, rupiah(harga)], func() -> void: GameState.upgrade_pos(i))
			up.disabled = GameState.anggaran_pembangunan < harga
			baris.add_child(up)
	else:
		kol.add_child(label(tr("Belum ada pos: titik buta! Bar naik +%d/jam lebih cepat, Jaga Pos tidak bisa.") % int(GameState.PENALTI_TANPA_POS), 13, WARNA_BAHAYA))
		kol.add_child(baris)
		var penuh: bool = GameState.jumlah_pos() >= GameState.POS_MAKS[GameState.level_balai]
		var harga_pos: int = GameState.biaya(GameState.BIAYA_POS_BARU)
		var bangun: Button = tombol(tr("Bangun Pos (%s)") % rupiah(harga_pos), func() -> void: GameState.bangun_pos(i))
		bangun.disabled = penuh or GameState.anggaran_pembangunan < harga_pos
		bangun.tooltip_text = tr("Pos maks %d di Balai Lv%d.") % [GameState.POS_MAKS[GameState.level_balai], GameState.level_balai] if penuh else ""
		baris.add_child(bangun)
	var lampu_penuh: bool = GameState.jumlah_lampu() >= GameState.LAMPU_MAKS[GameState.level_balai]
	var harga_lampu: int = GameState.biaya(GameState.BIAYA_LAMPU)
	var lampu: Button = tombol(tr("Lampu (%s)") % rupiah(harga_lampu), func() -> void: GameState.pasang_lampu(i))
	lampu.disabled = lampu_penuh or GameState.anggaran_pembangunan < harga_lampu
	lampu.tooltip_text = tr("Memperlambat kenaikan Bar Maling RT ini (maks −40%%). Listrik %s/hari.") % rupiah(GameState.LISTRIK_PER_LAMPU)
	baris.add_child(lampu)
	if GameState.level_balai >= GameState.LEVEL_LAMPU_SURYA:
		var harga_surya: int = GameState.biaya(GameState.BIAYA_LAMPU_SURYA)
		var surya: Button = tombol(tr("Lampu surya (%s)") % rupiah(harga_surya), func() -> void: GameState.pasang_lampu(i, true))
		surya.disabled = lampu_penuh or GameState.anggaran_pembangunan < harga_surya
		surya.tooltip_text = tr("Tetap menyala saat mati listrik, tanpa biaya listrik.")
		baris.add_child(surya)


func _kartu_cctv() -> void:
	var lv: int = GameState.level_balai
	isi.add_child(label(tr("CCTV & Pemantauan"), 17))
	var kol: VBoxContainer = _kolom_kartu()
	if GameState.CCTV_MAKS[lv] == 0:
		kol.add_child(label(tr("Terbuka di Balai Lv3."), 13, WARNA_REDUP))
		return
	var ops: int = GameState.operator_monitor().size()
	kol.add_child(label(tr("CCTV %d/%d · terpantau %d kamera (%d operator Jaga Monitor) · jeda laporan %d mnt") % [GameState.cctv.size(),
		GameState.CCTV_MAKS[lv], mini(GameState.kapasitas_pantau(), GameState.cctv.size()), ops, int(GameState.jeda_pemantauan())], 13))
	var info: Label = label(tr("Kamera tanpa operator & perangkat hanya merekam (maling ketahuan pagi). DVR: 4 kamera/operator, jeda 15 mnt. NVR Posko: 12 kamera/operator, jeda 5 mnt."), 12, WARNA_REDUP)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	kol.add_child(info)
	var baris_rt: HBoxContainer = HBoxContainer.new()
	kol.add_child(baris_rt)
	baris_rt.add_child(label(tr("Pasang di titik buta:"), 13))
	var pilih: OptionButton = OptionButton.new()
	pilih.focus_mode = Control.FOCUS_NONE
	for r in GameState.rt:
		pilih.add_item(r.nama())
	pilih.select(_rt_cctv)
	pilih.item_selected.connect(func(x: int) -> void: _rt_cctv = x)
	baris_rt.add_child(pilih)
	var baris: HBoxContainer = HBoxContainer.new()
	kol.add_child(baris)
	for kualitas: String in GameState.KUALITAS_CCTV:
		var q: Dictionary = GameState.KUALITAS_CCTV[kualitas]
		var harga: int = GameState.biaya(int(q["harga"]))
		var b: Button = tombol("%s (%s)" % [tr(kualitas), rupiah(harga)], func() -> void: GameState.beli_cctv(kualitas, _rt_cctv))
		b.tooltip_text = tr("Jangkauan %d tile · akurasi %d%% · gelap ×%.1f · rawat %s/hari") % [int(q["jangkauan"]), int(float(q["akurasi"]) * 100.0), float(q["gelap"]), rupiah(int(q["rawat"]))]
		b.disabled = lv < int(q["level"]) or GameState.cctv.size() >= GameState.CCTV_MAKS[lv] or GameState.anggaran_pembangunan < harga
		baris.add_child(b)
	var baris2: HBoxContainer = HBoxContainer.new()
	kol.add_child(baris2)
	var dvr: Button = tombol(tr("DVR di pos (%s) · %d/%d") % [rupiah(GameState.biaya(GameState.BIAYA_DVR)), GameState.jumlah_dvr, GameState.jumlah_pos()],
		func() -> void: GameState.beli_perangkat("DVR"))
	dvr.disabled = lv < GameState.LEVEL_DVR or GameState.jumlah_dvr >= GameState.jumlah_pos()
	baris2.add_child(dvr)
	var nvr: Button = tombol(tr("NVR Posko Induk (%s)%s") % [rupiah(GameState.biaya(GameState.BIAYA_NVR)), " · " + tr("terpasang") if GameState.punya_nvr else ""],
		func() -> void: GameState.beli_perangkat("NVR"))
	nvr.disabled = lv < GameState.LEVEL_NVR or GameState.punya_nvr
	baris2.add_child(nvr)


func _kartu_genset() -> void:
	var lv: int = GameState.level_balai
	isi.add_child(label(tr("Genset & Panel Surya"), 17))
	var kol: VBoxContainer = _kolom_kartu()
	if GameState.GENSET_MAKS[lv] == 0:
		kol.add_child(label(tr("Terbuka di Balai Lv3. Saat mati listrik, RT yang kebagian daya tidak terkunci."), 13, WARNA_REDUP))
		return
	var nama: PackedStringArray = PackedStringArray()
	for g in GameState.genset:
		nama.append(tr(String(g["jenis"])))
	kol.add_child(label(tr("Terpasang %d/%d: %s") % [GameState.genset.size(), GameState.GENSET_MAKS[lv], ", ".join(nama) if not nama.is_empty() else "-"], 13))
	var info: Label = label(tr("Daya: pos 2 titik, CCTV 1, lampu (setengahnya) 1. Genset manual harus dinyalakan hansip (kartu di Dispatch); panel surya otomatis."), 12, WARNA_REDUP)
	info.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	kol.add_child(info)
	var baris: HBoxContainer = HBoxContainer.new()
	kol.add_child(baris)
	for jenis: String in GameState.JENIS_GENSET:
		var g: Dictionary = GameState.JENIS_GENSET[jenis]
		var harga: int = GameState.biaya(int(g["harga"]))
		var b: Button = tombol(tr("%s %d titik (%s)") % [tr(jenis), int(g["titik"]), rupiah(harga)], func() -> void: GameState.beli_genset(jenis))
		b.disabled = lv < int(g["level"]) or GameState.genset.size() >= GameState.GENSET_MAKS[lv] or GameState.anggaran_pembangunan < harga
		baris.add_child(b)


func _kolom_kartu() -> VBoxContainer:
	var k: PanelContainer = kartu()
	isi.add_child(k)
	var kol: VBoxContainer = VBoxContainer.new()
	k.add_child(kol)
	return kol
