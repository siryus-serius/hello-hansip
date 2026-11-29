extends PanelDasar
## Panel Warga & Usaha (nav 7, GDD §18, §21): indeks keamanan & kemakmuran, status desa,
## pengajuan warga pindahan & izin usaha (terima/tolak), daftar usaha + kepuasan.

const TANDA_OK: String = "[OK]"
const TANDA_BELUM: String = "[  ]"


func _bangun() -> void:
	judul.text = tr("Warga & Usaha")
	GameState.warga_berubah.connect(_jika_terlihat)
	GameState.uang_berubah.connect(_jika_terlihat)


func _jika_terlihat() -> void:
	if visible:
		segarkan()


func segarkan() -> void:
	for c in isi.get_children():
		c.queue_free()
	var k: PanelContainer = kartu()
	isi.add_child(k)
	var kol: VBoxContainer = VBoxContainer.new()
	k.add_child(kol)
	kol.add_child(label(tr("Status desa: %s · %d KK · %d RT · kepercayaan %d") % [tr(GameState.status_desa()), GameState.jumlah_kk,
		GameState.rt.size(), int(GameState.kepercayaan)], 16))
	kol.add_child(label(tr("Indeks Keamanan %d (rata-rata 7 hari) · Indeks Kemakmuran %d") % [int(GameState.indeks_keamanan()),
		int(GameState.indeks_kemakmuran())], 14, WARNA_BAIK))
	var syarat: Array = GameState.syarat_status_berikutnya()
	if not syarat.is_empty():
		kol.add_child(label(tr("Menuju %s:") % tr(GameState.STATUS_URUT[GameState.indeks_status() + 1]), 13, WARNA_REDUP))
		for s: Array in syarat:
			kol.add_child(label("%s %s" % [TANDA_OK if s[1] else TANDA_BELUM, s[0]], 13, WARNA_BAIK if s[1] else WARNA_BAHAYA))
	kol.add_child(label(tr("Warga pindahan datang kalau Kemakmuran ≥ %d dan Keamanan ≥ %d. Lebih banyak KK = iuran naik, tapi Bar Maling naik lebih cepat.") % [
		int(GameState.KEMAKMURAN_MIN_PINDAH), int(GameState.KEAMANAN_MIN_PINDAH)], 12, WARNA_REDUP))
	(kol.get_child(kol.get_child_count() - 1) as Label).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART

	isi.add_child(label(tr("Pengajuan Pindah"), 17))
	if GameState.pengajuan_pindah.is_empty():
		isi.add_child(label(tr("Belum ada."), 13, WARNA_REDUP))
	for p: Dictionary in GameState.pengajuan_pindah:
		var baris: HBoxContainer = _baris_kartu()
		var teks: Label = label(tr("%d KK ingin pindah ke desa (berlaku s/d hari ke-%d)") % [int(p["kk"]), int(p["sampai"])], 14)
		teks.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		baris.add_child(teks)
		baris.add_child(tombol(tr("Terima"), func() -> void: GameState.terima_pindah(p)))
		baris.add_child(tombol(tr("Tolak"), func() -> void: GameState.tolak_pengajuan("pindah", p)))

	var maks: int = GameState.tingkat_usaha_maks()
	isi.add_child(label(tr("Pengajuan Izin Usaha"), 17))
	if maks < 0:
		isi.add_child(label(tr("Belum ada pelaku usaha yang tertarik. Butuh Balai Desa Lv2."), 13, WARNA_REDUP))
	elif GameState.pengajuan_usaha.is_empty():
		var tingkat: PackedStringArray = PackedStringArray()
		for t: String in GameState.NAMA_TINGKAT_USAHA.slice(0, maks + 1):
			tingkat.append(tr(t))
		isi.add_child(label(tr("Belum ada. Usaha %s bisa datang kalau indeks memenuhi syarat.") % "/".join(tingkat), 13, WARNA_REDUP))
	for p: Dictionary in GameState.pengajuan_usaha:
		var d: Dictionary = GameState.JENIS_USAHA[p["nama"]]
		var baris: HBoxContainer = _baris_kartu()
		var teks: Label = label(tr("%s (%s) · retribusi %s/hari · %s") % [tr(String(p["nama"])), tr(GameState.NAMA_TINGKAT_USAHA[int(p["tingkat"])]),
			rupiah(int(d["retribusi"])), tr(String(d["efek"]))], 13)
		teks.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		teks.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		baris.add_child(teks)
		baris.add_child(tombol(tr("Setujui"), func() -> void: GameState.setujui_usaha(p)))
		baris.add_child(tombol(tr("Tolak"), func() -> void: GameState.tolak_pengajuan("usaha", p)))

	isi.add_child(label(tr("Usaha Berjalan (%d) · retribusi total %s/hari") % [GameState.usaha.size(), rupiah(GameState.retribusi_harian())], 17))
	for u: Dictionary in GameState.usaha:
		var gelisah: bool = float(u["kepuasan"]) < 30.0
		isi.add_child(label(tr("• %s · %s · kepuasan %d%s · %s") % [tr(String(u["nama"])), GameState.rt[int(u["rt"])].nama(), int(u["kepuasan"]),
			" " + tr("(GELISAH)") if gelisah else "", tr(String(GameState.JENIS_USAHA[u["nama"]]["efek"]))], 13, WARNA_BAHAYA if gelisah else Color(1, 0.96, 0.86)))


func _baris_kartu() -> HBoxContainer:
	var k: PanelContainer = kartu()
	isi.add_child(k)
	var baris: HBoxContainer = HBoxContainer.new()
	baris.add_theme_constant_override("separation", 8)
	k.add_child(baris)
	return baris
