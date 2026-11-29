extends PanelDasar
## Laporan Pagi (GDD §2, §24): rekap malam, uang, kondisi hansip. Game dijeda sampai "Mulai Hari".

var _teks: Label


func _bangun() -> void:
	judul.text = tr("Laporan Pagi")
	_teks = label("", 15)
	_teks.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	isi.add_child(_teks)
	isi.add_child(tombol(tr("Mulai Hari"), tutup))
	ditutup.connect(func() -> void: GameState.set_kecepatan(1))
	GameState.laporan_pagi.connect(_tampilkan)


func _tampilkan(r: Dictionary) -> void:
	var baris: Array[String] = []
	var kecurian: int = r["kecurian"]
	baris.append(tr("Malam tadi: %d maling datang, %d tertangkap, %d rumah kecurian.") % [r["datang"], r["tertangkap"], kecurian])
	if int(r["tanpa_laporan"]) > 0:
		baris.append(tr("%d kecurian baru ketahuan pagi ini: tidak ada yang melihat. Perbanyak patroli.") % r["tanpa_laporan"])
	if r["padam"]:
		baris.append(tr("Semalam sempat mati listrik."))
	baris.append(tr("Bar Maling sisa: %s") % r["bar_rt"])
	if int(r["palsu"]) > 0:
		baris.append(tr("%d laporan warga ternyata salah (kucing, kambing, dkk).") % r["palsu"])
	if kecurian == 0 and int(r["datang"]) == 0:
		baris.append(tr("Kampung aman, Pak Kades. Hansip bisa ngopi santai."))
	elif kecurian > 0:
		baris.append(tr("Warga mengeluh. Pasang lebih banyak ronda keliling atau ketuk tiang."))
	baris.append("")
	baris.append(tr("Iuran +%s · Retribusi usaha +%s · Gaji −%s · Listrik −%s · Perawatan −%s") % [rupiah(r["iuran"]), rupiah(r["retribusi"]),
		rupiah(r["gaji"]), rupiah(r["listrik"]), rupiah(r["perawatan"])])
	baris.append(tr("Status desa %s · %d KK · Keamanan %d · Kemakmuran %d") % [tr(GameState.status_desa()), GameState.jumlah_kk,
		int(GameState.indeks_keamanan()), int(GameState.indeks_kemakmuran())])
	if int(r.get("bonus", 0)) > 0:
		baris.append(tr("Bonus dispatch semalam: +%s (sudah masuk Kas Operasional).") % rupiah(int(r["bonus"])))
	if int(r.get("bumdes", 0)) > 0:
		baris.append(tr("BUMDes menyetor +%s ke Kas Operasional.") % rupiah(int(r["bumdes"])))
	if int(r["dana_desa"]) > 0:
		baris.append(tr("Dana Desa masuk: +%s ke Anggaran Pembangunan.") % rupiah(r["dana_desa"]))
	baris.append(tr("Kas Operasional sekarang %s · Kepercayaan %d") % [rupiah(r["kas"]), int(r["kepercayaan"])])
	baris.append("")
	for h in GameState.hansip:
		baris.append(tr("%s (%s): %s, %s (lelah %d, stres %d)") % [h.nama, GameState.rt[h.rt].nama(), tr(h.status_lelah()), tr(h.status_stres()), int(h.kelelahan), int(h.stres)])
	for c: String in r["catatan"]:
		baris.append("⚠ " + c)
	_teks.text = "\n".join(baris)
	buka()
