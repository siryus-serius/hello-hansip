extends PanelDasar
## Papan Dispatch (nav 1, GDD §4.4): kartu laporan, pilih hansip, ETA & peluang, kirim/abaikan.

var _ringkas: Label
var _pilihan: Dictionary[Laporan, Array] = {}   # laporan → [Hansip terpilih]
var _label_waktu: Dictionary[Laporan, Label] = {}
var _menit_terakhir: int = -1


func _bangun() -> void:
	judul.text = "Dispatch"
	GameState.laporan_berubah.connect(_jika_terlihat)
	GameState.hansip_berubah.connect(_jika_terlihat)
	GameState.waktu_berubah.connect(_perbarui_waktu)


func _jika_terlihat() -> void:
	if visible:
		segarkan()


func _perbarui_waktu() -> void:
	if not visible or int(GameState.menit) == _menit_terakhir:
		return
	_menit_terakhir = int(GameState.menit)
	for l: Laporan in _label_waktu:
		if is_instance_valid(_label_waktu[l]):
			_label_waktu[l].text = _teks_waktu(l)


func segarkan() -> void:
	for c in isi.get_children():
		c.queue_free()
	_label_waktu.clear()
	for l: Laporan in _pilihan.keys():
		if not GameState.laporan_aktif.has(l):
			_pilihan.erase(l)
	_baris_auto()
	if GameState.laporan_aktif.is_empty():
		var kosong: Label = label("Tidak ada laporan. Kampung tenang.\n\nLaporan datang dari patroli hansip (lokasi pasti, langsung), CCTV, atau warga (terlambat, lokasi perkiraan, kadang salah lapor). Maling yang tidak terlihat siapa pun baru ketahuan di laporan pagi.", 15, WARNA_REDUP)
		kosong.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		isi.add_child(kosong)
	for l in GameState.laporan_aktif:
		_buat_kartu(l)
	_kartu_peralatan()


## Baris Auto Dispatch (butuh Telepon Kabel Aduan Warga, Balai Lv3).
func _baris_auto() -> void:
	var baris: HBoxContainer = HBoxContainer.new()
	isi.add_child(baris)
	var cek: CheckButton = CheckButton.new()
	cek.text = "Auto Dispatch"
	cek.focus_mode = Control.FOCUS_NONE
	cek.button_pressed = GameState.auto_dispatch
	cek.disabled = not GameState.bisa_auto_dispatch()
	cek.toggled.connect(func(n: bool) -> void: GameState.set_auto_dispatch(n))
	baris.add_child(cek)
	var info: String = "Laporan langsung dikirim ke hansip terdekat yang siap." if GameState.bisa_auto_dispatch() \
		else "Butuh Telepon Kabel Aduan Warga (Balai Lv3) di Peralatan Dispatch."
	baris.add_child(label("%s · Waktu tanggap %d mnt" % [info, int(GameState.waktu_tanggap())], 13, WARNA_REDUP))


## Upgrade peralatan dispatch (GDD §4.8): Radio HT, Peta Desa, Kentongan Elektrik, Telepon Kabel.
func _kartu_peralatan() -> void:
	isi.add_child(label("Peralatan Dispatch (Anggaran Pembangunan %s)" % rupiah(GameState.anggaran_pembangunan), 17))
	for id: String in GameState.UPGRADE_DISPATCH:
		var d: Dictionary = GameState.UPGRADE_DISPATCH[id]
		var lv: int = GameState.level_upgrade(id)
		var maks: int = (d["harga"] as Array).size() - 1
		var k: PanelContainer = kartu()
		isi.add_child(k)
		var baris: HBoxContainer = HBoxContainer.new()
		baris.add_theme_constant_override("separation", 8)
		k.add_child(baris)
		var teks: Label = label("%s Lv%d/%d · %s" % [d["nama"], lv, maks, d["efek"][lv]], 13)
		teks.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		teks.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		baris.add_child(teks)
		if lv >= maks:
			baris.add_child(label("MAKS", 13, WARNA_BAIK))
			continue
		var n: int = lv + 1
		var harga: int = GameState.biaya(int(d["harga"][n]))
		var syarat_balai: int = int(d["balai"][n])
		var b: Button = tombol("Lv%d: %s (%s)" % [n, d["efek"][n], rupiah(harga)], func() -> void: GameState.beli_upgrade(id))
		b.disabled = GameState.level_balai < syarat_balai or GameState.anggaran_pembangunan < harga
		b.tooltip_text = "Butuh Balai Lv%d." % syarat_balai if GameState.level_balai < syarat_balai else ""
		b.add_theme_font_size_override("font_size", 12)
		baris.add_child(b)


func _teks_waktu(l: Laporan) -> String:
	var t: String = "Sisa %d mnt sebelum maling kabur" % maxi(int(l.sisa_menit), 0)
	if l.teplok():
		t = "Listrik padam, perkiraan menyala lagi %d mnt" % maxi(int(l.sisa_menit), 0)
	if l.status == Laporan.Status.MENUJU and not l.dikirim.is_empty():
		t += " · tiba dlm %d mnt" % int(GameState.eta(l.dikirim[0], l))
	elif l.status == Laporan.Status.SISIR:
		t += " · menyisir %d mnt" % int(l.sisa_sisir)
	return t


func _buat_kartu(l: Laporan) -> void:
	var k: PanelContainer = kartu()
	isi.add_child(k)
	var kol: VBoxContainer = VBoxContainer.new()
	kol.add_theme_constant_override("separation", 3)
	k.add_child(kol)
	var tanda: String = "LOKASI PASTI" if l.pasti() else "AREA PERKIRAAN"
	if l.tugas == "genset":
		tanda = "%d genset menunggu dinyalakan" % GameState.genset.size()
	elif l.teplok():
		tanda = "butuh 1 minyak tanah (stok %d)" % GameState.stok_minyak
	kol.add_child(label("%s · %s · %s" % [l.jenis, l.nama_tempat, tanda], 16, WARNA_BAHAYA))
	var waktu: Label = label(_teks_waktu(l), 13)
	_label_waktu[l] = waktu
	kol.add_child(label("Sumber: %s · Status: %s" % [l.teks_sumber(), l.teks_status()], 13, WARNA_REDUP))
	kol.add_child(waktu)
	if l.status != Laporan.Status.MASUK:
		var nama: PackedStringArray = PackedStringArray()
		for h in l.dikirim:
			nama.append(h.nama + (" (%s)" % GameState.nama_kendaraan(h) if h.kendaraan >= 0 else ""))
		kol.add_child(label("Dikirim: %s · peluang %d%%" % [", ".join(nama), int(GameState.peluang_berhasil(l, l.dikirim) * 100.0)], 14, WARNA_BAIK))
		return
	if _pilihan.has(l):
		_pilihan[l] = _pilihan[l].filter(func(x: Hansip) -> bool: return x.bisa_dikirim())
	if not _pilihan.has(l) or _pilihan[l].is_empty():
		var s: Hansip = GameState.saran(l)
		_pilihan[l] = [s] if s else []
	var siap: int = 0
	for h in GameState.hansip:
		if not h.bisa_dikirim():
			continue
		siap += 1
		var cek: CheckBox = CheckBox.new()
		cek.focus_mode = Control.FOCUS_NONE
		var eta: float = GameState.eta(h, l) + GameState.waktu_kerja(l)
		var telat: bool = eta >= l.sisa_menit
		var r_nama: String = GameState.rt[h.rt].nama()
		if l.teplok():
			cek.text = "%s · %s %s · %d mnt" % [h.nama, Hansip.NAMA_TUGAS[h.tugas], r_nama, int(eta)]
		else:
			cek.text = "%s · %s %s · %d mnt%s · peluang %d%%" % [h.nama, Hansip.NAMA_TUGAS[h.tugas], r_nama, int(eta), " (TELAT)" if telat else "", int(h.peluang_tangkap() * 100.0)]
		cek.add_theme_color_override("font_color", WARNA_BAHAYA if telat else Color(1, 0.96, 0.86))
		cek.add_theme_font_size_override("font_size", 13)
		cek.button_pressed = _pilihan[l].has(h)
		cek.toggled.connect(_pilih.bind(l, h))
		kol.add_child(cek)
	if siap == 0:
		kol.add_child(label("Tidak ada hansip yang siap (tumbang, mogok, libur, atau sedang bertugas).", 13, WARNA_BAHAYA))
	var daftar: Array[Hansip] = []
	daftar.assign(_pilihan[l])
	if l.tugas == "genset":
		kol.add_child(label("Hansip menyalakan genset %d mnt. Daya dibagi ke RT: yang kebagian tidak terkunci, lampu & CCTV menyala." % int(GameState.LAMA_NYALAKAN_GENSET), 13, WARNA_BAIK))
	elif l.teplok():
		kol.add_child(label("Hansip memasang teplok %d mnt di %s. Setelah menyala, Bar Maling RT itu tidak terkunci." % [int(GameState.LAMA_PASANG_TEPLOK), l.nama_tempat], 13, WARNA_BAIK))
	else:
		kol.add_child(label("Peluang tim terpilih: %d%%%s" % [int(GameState.peluang_berhasil(l, daftar) * 100.0),
			"" if l.pasti() else " (−15% karena area perkiraan)"], 14, WARNA_BAIK))
	var tombol_baris: HBoxContainer = HBoxContainer.new()
	kol.add_child(tombol_baris)
	var kirim_btn: Button = tombol("Kirim terpilih", _kirim.bind(l))
	kirim_btn.disabled = daftar.is_empty()
	tombol_baris.add_child(kirim_btn)
	tombol_baris.add_child(tombol("Abaikan", func() -> void: GameState.abaikan(l)))
	if daftar.size() > 1:
		kol.add_child(label("Mengirim lebih dari satu hansip: peluang naik, tapi tugas ronda mereka ditinggal.", 12, WARNA_REDUP))


func _pilih(nyala: bool, l: Laporan, h: Hansip) -> void:
	if nyala and not _pilihan[l].has(h):
		_pilihan[l].append(h)
	elif not nyala:
		_pilihan[l].erase(h)
	segarkan.call_deferred()


func _kirim(l: Laporan) -> void:
	var daftar: Array[Hansip] = []
	daftar.assign(_pilihan[l])
	GameState.kirim(l, daftar)
