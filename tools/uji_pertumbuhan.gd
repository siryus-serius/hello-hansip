extends SceneTree
## Uji pertumbuhan desa sampai Balai Lv4 dengan "bot" pemain (pakai peta asli):
## godot --headless --path . -s res://tools/uji_pertumbuhan.gd res://scenes/desa.tscn
## Bot: terima pindahan & usaha, upgrade/bangun/beli bila mampu, rotasi libur, healing, dispatch saran.

const HARI_MAKS: int = 80
const LANGKAH: float = 0.25

var _n: int = 0
var gs: Node


func _process(_delta: float) -> bool:
	_n += 1
	if _n == 3:
		_jalankan()
	return false


func _jalankan() -> void:
	gs = root.get_node("GameState")
	gs.autosave_aktif = false
	gs.laporan_baru.connect(_kirim_saran)
	gs.misi_baru.connect(_kirim_saran)   # misi Balai Desa juga dikerjakan (gagal = massa protes)
	gs.laporan_pagi.connect(_pagi)
	gs.set_kecepatan(4)
	var lv_lama: int = gs.level_balai
	var status_lama: String = gs.status_desa()
	while gs.hari < HARI_MAKS and gs.level_balai < 4:
		gs._process(LANGKAH)
		if gs.level_balai != lv_lama or gs.status_desa() != status_lama:
			lv_lama = gs.level_balai
			status_lama = gs.status_desa()
			print(">> hari %d: Balai Lv%d · status %s · %d KK · %d RT · %d usaha" % [gs.hari, gs.level_balai, status_lama, gs.jumlah_kk, gs.rt.size(), gs.usaha.size()])
	print("AKHIR hari %d: Balai Lv%d · %s · KK %d · usaha %d · hansip %d · CCTV %d · kendaraan %d · genset %d · kas %d · anggaran %d · percaya %d · aman %d · makmur %d" % [
		gs.hari, gs.level_balai, gs.status_desa(), gs.jumlah_kk, gs.usaha.size(), gs.hansip.size(), gs.cctv.size(),
		gs.kendaraan.size(), gs.genset.size(), gs.kas_operasional, gs.anggaran_pembangunan, int(gs.kepercayaan),
		int(gs.indeks_keamanan()), int(gs.indeks_kemakmuran())])
	quit()


func _kirim_saran(l: Laporan) -> void:
	var s: Hansip = gs.saran(l)
	if s:
		var d: Array[Hansip] = [s]
		gs.kirim(l, d)


func _pagi(r: Dictionary) -> void:
	if gs.hari % 5 == 0:
		print("hari %d | maling %d tangkap %d curi %d | KK %d usaha %d | kas %d anggaran %d | percaya %d aman %d makmur %d | %s" % [
			gs.hari, r["datang"], r["tertangkap"], r["kecurian"], gs.jumlah_kk, gs.usaha.size(), gs.kas_operasional,
			gs.anggaran_pembangunan, int(gs.kepercayaan), int(gs.indeks_keamanan()), int(gs.indeks_kemakmuran()), r["bar_rt"]])
	for p in gs.pengajuan_pindah.duplicate():
		gs.terima_pindah(p)
	for p in gs.pengajuan_usaha.duplicate():
		gs.setujui_usaha(p)
	while gs.kas_operasional > 250000:
		gs.pindah_dana(gs.JUMLAH_PINDAH_DANA)
	for i in gs.rt.size():
		if not gs.rt[i].ada_pos:
			gs.bangun_pos(i)
	gs.upgrade_balai()
	for i in gs.rt.size():
		if not gs.rt[i].ada_pos:
			gs.bangun_pos(i)
		if gs.rt[i].lampu.size() < 3 and gs.anggaran_pembangunan > 120000:
			gs.pasang_lampu(i)
	while gs.hansip.size() < gs.hansip_maks() and not gs.calon.is_empty() and gs.kas_operasional > 60000:
		gs.rekrut(gs.calon[0])
	if gs.kendaraan.size() < 2 and gs.anggaran_pembangunan > 100000:
		gs.beli_kendaraan("Onthel")
	if gs.level_balai >= 3:
		if gs.jumlah_dvr == 0:
			gs.beli_perangkat("DVR")
		if gs.cctv.size() < 4 and gs.anggaran_pembangunan > 150000:
			gs.beli_cctv("Analog", gs.rt.find(gs.rt_terawan()))
		if gs.genset.is_empty() and gs.anggaran_pembangunan > 200000:
			gs.beli_genset("Genset Kecil")
	for id: String in ["ht", "telepon", "peta", "kentongan"]:
		if gs.anggaran_pembangunan > 300000:
			gs.beli_upgrade(id)
	if gs.bisa_auto_dispatch() and not gs.auto_dispatch:
		gs.set_auto_dispatch(true)
		print("   (auto dispatch aktif hari %d)" % gs.hari)
	if gs.stok_kopi < 4:
		gs.beli_supply("kopi", 5)
	if gs.stok_minyak < 2:
		gs.beli_supply("minyak", 2)
	# Rotasi: yang capek libur, yang segar kembali ronda; sebar per RT; satu operator monitor kalau ada DVR.
	var operator: bool = false
	for i in gs.hansip.size():
		var h: Hansip = gs.hansip[i]
		gs.ganti_rt(h, i % gs.rt.size())
		if h.kelelahan >= 60.0 or h.stres >= 75.0:
			gs.ganti_tugas(h, Hansip.Tugas.LIBUR)
		elif (gs.jumlah_dvr > 0 or gs.punya_nvr) and not operator:
			operator = gs.ganti_tugas(h, Hansip.Tugas.JAGA_MONITOR)
		else:
			gs.ganti_tugas(h, Hansip.Tugas.KETUK_TIANG if i % 2 == 0 else Hansip.Tugas.KELILING)
		if h.stres >= 30.0:
			gs.healing(h, gs.healing_tersedia().back())
	gs.set_kecepatan(4)
