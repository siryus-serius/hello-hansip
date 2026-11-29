extends SceneTree
## Uji cepat simulasi tanpa grafis: godot --headless --path . -s res://tools/uji_simulasi.gd
## Skenario: upgrade balai, bangun pos RT 02, rekrut 1 hansip, paksa mati listrik malam pertama,
## laporan dikirim otomatis ke hansip saran, laporan pagi dilanjutkan otomatis.

const HARI_UJI: int = 5
const LANGKAH: float = 0.25

var _sudah: bool = false


func _process(_delta: float) -> bool:
	if not _sudah:
		_sudah = true
		_jalankan()
	return false


func _jalankan() -> void:
	var gs: Node = root.get_node("GameState")
	gs.autosave_aktif = false
	for i in 40:
		gs.daftar_rumah(Vector2(randf_range(100, 2300), randf_range(100, 1500)), "Rumah %d" % i)
	gs.rt[0].posisi_pos = Vector2(1100, 880)
	for h in gs.hansip:
		h.posisi = gs.rt[0].posisi_pos
	print("upgrade balai: ", gs.upgrade_balai(), " → Lv", gs.level_balai)
	print("bangun pos RT02: ", gs.bangun_pos(1))
	gs.rt[1].posisi_pos = Vector2(1650, 720)
	print("rekrut: ", gs.rekrut(gs.calon[0]), " → hansip ", gs.hansip.size())
	gs.ganti_rt(gs.hansip[3], 1)
	gs.ganti_tugas(gs.hansip[3], Hansip.Tugas.JAGA_POS)
	gs._jam_padam = 23
	gs._durasi_padam = 120.0
	gs.laporan_baru.connect(func(l: Laporan) -> void:
		var s: Hansip = gs.saran(l)
		if s:
			var d: Array[Hansip] = [s]
			gs.kirim(l, d))
	gs.laporan_pagi.connect(func(r: Dictionary) -> void:
		print("PAGI hari %d | maling %d tangkap %d curi %d (tanpa lapor %d, palsu %d) | kas %d anggaran %d | percaya %d | bar %s" % [
			gs.hari, r["datang"], r["tertangkap"], r["kecurian"], r["tanpa_laporan"], r["palsu"], r["kas"], gs.anggaran_pembangunan, int(r["kepercayaan"]), r["bar_rt"]])
		for h in gs.hansip:
			print("   %s [%s %s] lelah %d stres %d %s/%s" % [h.nama, Hansip.NAMA_TUGAS[h.tugas], gs.rt[h.rt].nama(), int(h.kelelahan), int(h.stres), h.status_lelah(), h.status_stres()])
		for c in r["catatan"]:
			print("   ! ", c)
		gs.set_kecepatan(4))
	gs.kejadian.connect(func(t: String, _b: bool) -> void: print("  ", gs.teks_jam(), " ", t))
	gs.set_kecepatan(4)
	var batas: int = gs.hari + HARI_UJI
	var putaran: int = 0
	while gs.hari < batas and putaran < 200000:
		gs._process(LANGKAH)
		putaran += 1
	print("SELESAI hari %d jam %s" % [gs.hari, gs.teks_jam()])
	quit()
