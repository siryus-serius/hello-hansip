extends SceneTree
## Uji misi Balai Desa tanpa grafis: godot --headless --path . -s res://tools/uji_misi.gd
## Tiap jenis misi: buat → kirim hansip saran → jalankan waktu → cek selesai & hadiah. Lalu uji kedaluwarsa & frekuensi.

const LANGKAH: float = 0.25

var _sudah: bool = false


func _process(_delta: float) -> bool:
	if not _sudah:
		_sudah = true
		_jalankan()
	return false


func _jalankan() -> void:
	var gs: Node = root.get_node("GameState")
	for i in 30:
		gs.daftar_rumah(Vector2(randf_range(900, 1300), randf_range(700, 1000)), "Rumah %d" % i)
	for h in gs.hansip:
		h.posisi = Vector2(1100, 880)
	gs.menit = 12.0 * 60.0
	gs.kecepatan = 1
	for k: String in Laporan.MISI:
		var l: Laporan = gs.buat_misi(k)
		var kas0: int = gs.kas_operasional
		var percaya0: float = gs.kepercayaan
		var h: Hansip = gs.saran(l)
		var stres0: float = h.stres
		var tim: Array[Hansip] = [h]
		gs.kirim(l, tim)
		var t: float = 0.0
		while gs.misi_aktif.has(l) and t < 600.0:
			gs._process(LANGKAH)
			t += LANGKAH
		print("%-8s status=%s hasil='%s' kas %+d percaya %+.1f stres %s %+.0f (%.0f dtk)" % [k, Laporan.Status.keys()[l.status], l.hasil,
			gs.kas_operasional - kas0, gs.kepercayaan - percaya0, h.nama, h.stres - stres0, t])
		h.kelelahan = 0.0
		h.tumbang = false
	# kedaluwarsa
	var x: Laporan = gs.buat_misi("gaduh")
	var p0: float = gs.kepercayaan
	var t2: float = 0.0
	while gs.misi_aktif.has(x) and t2 < 600.0:
		gs._process(LANGKAH)
		t2 += LANGKAH
	print("kedaluwarsa: status=%s percaya %+.1f" % [Laporan.Status.keys()[x.status], gs.kepercayaan - p0])
	# massa protes: misi gagal → warga berkumpul, kepercayaan turun tiap jam, reda pelan-pelan
	gs.massa_protes = 0.0
	var api: Laporan = gs.buat_misi("kebakaran")
	gs._tutup_misi(api, false, "uji")
	var p1: float = gs.kepercayaan
	print("massa setelah kebakaran gagal: %d" % gs.jumlah_massa())
	for jam in 4:
		gs._jam_massa()
	print("4 jam kemudian: massa %d, kepercayaan %+.2f" % [gs.jumlah_massa(), gs.kepercayaan - p1])
	var ok: Laporan = gs.buat_misi("selokan")
	gs._tutup_misi(ok, true, "uji")
	print("setelah 1 misi berhasil: massa %d" % gs.jumlah_massa())
	# frekuensi undian: 10.000 cek
	var hitung: Dictionary = {}
	for i in 10000:
		gs.misi_aktif.clear()
		gs._cek_misi(i % 24)
		for m in gs.misi_aktif:
			hitung[m.misi] = hitung.get(m.misi, 0) + 1
	gs.misi_aktif.clear()
	print("muncul per 10.000 cek (30 mnt):", hitung)
	quit()
