extends SceneTree
## Uji simpan/muat: godot --headless --path . -s res://tools/uji_simpan.gd
## Bangun desa → ubah state → simpan slot uji → muat → bandingkan. Slot uji dihapus setelahnya.

const SLOT_UJI: int = 9
var _tahap: int = 0
var _frame: int = 0
var _desa: Node
var _harap: Dictionary = {}


func _process(_d: float) -> bool:
	_frame += 1
	var gs: Node = root.get_node("GameState")
	match _tahap:
		0:
			gs.mulai_baru("Desa Uji Coba")
			_desa = (load("res://scenes/desa.tscn") as PackedScene).instantiate()
			root.add_child(_desa)
			_tahap = 1
			_frame = 0
		1:
			if _frame < 5:
				return false
			gs.anggaran_pembangunan = 2000000
			gs.kas_operasional = 123456
			gs.hari = 7
			gs.massa_protes = 4.5
			gs.upgrade_balai()
			var ok_pos: bool = gs.bangun_pos(1)
			var ok_lampu: bool = gs.pasang_lampu(1)
			gs.rekrut(gs.calon[0])
			gs.hansip[0].stres = 42.0
			gs.ganti_tugas(gs.hansip[1], 2)
			gs.angkat_kepala(gs.hansip[0])
			gs.beli_upgrade("ht")
			gs.korupsi_total = 7000
			gs.mode_santai = true
			_harap = _ringkas(gs)
			print("pos RT02 dibangun: ", ok_pos, " · lampu dibeli: ", ok_lampu)
			print("simpan: ", gs.simpan_ke_slot(SLOT_UJI))
			_desa.queue_free()
			_tahap = 2
			_frame = 0
		2:
			if _frame < 3:
				return false
			gs.mulai_baru("Desa Lain")   # pastikan state benar-benar berubah sebelum muat
			print("muat: ", gs.muat_dari_slot(SLOT_UJI))
			_desa = (load("res://scenes/desa.tscn") as PackedScene).instantiate()
			root.add_child(_desa)
			_tahap = 3
			_frame = 0
		3:
			if _frame < 5:
				return false
			var hasil: Dictionary = _ringkas(gs)
			var gagal: int = 0
			for k: String in _harap:
				var sama: bool = str(_harap[k]) == str(hasil[k])
				if not sama:
					gagal += 1
				print("%-12s %s  simpan=%s  muat=%s" % [k, "OK " if sama else "BEDA", str(_harap[k]), str(hasil[k])])
			print("HASIL: %s" % ("LULUS" if gagal == 0 else "%d BEDA" % gagal))
			DirAccess.remove_absolute(ProjectSettings.globalize_path(Simpanan.PATH_SLOT % SLOT_UJI))
			_desa.queue_free()
			_tahap = 4
		4:
			quit()
	return false


func _ringkas(gs: Node) -> Dictionary:
	return {"nama": gs.nama_desa, "seed": gs.biji_dunia, "kas": gs.kas_operasional, "hari": gs.hari,
		"balai": gs.level_balai, "hansip": gs.hansip.size(), "stres0": gs.hansip[0].stres, "tugas1": gs.hansip[1].tugas,
		"pos_rt2": gs.rt[1].ada_pos, "posisi_pos2": gs.rt[1].posisi_pos, "lampu": gs.jumlah_lampu(), "rumah": gs.lokasi_rumah.size(),
		"massa": gs.jumlah_massa(),
		# data Kepala Hansip, korupsi, peralatan dispatch, pengaturan
		"kepala": gs.kepala.nama if gs.kepala else "-", "stat_kepala": gs.kepala.stat if gs.kepala else {},
		"trait_kepala": gs.kepala.trait_kepala if gs.kepala else [], "kejujuran": gs.kepala.kejujuran if gs.kepala else -1,
		"ht": gs.upgrade["ht"], "korupsi": gs.korupsi_total, "santai": gs.mode_santai}
