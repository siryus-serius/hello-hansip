extends SceneTree
## Uji simpan → muat: godot --headless --path . -s res://tools/uji_simpan.gd
## Simpanan pemain (kalau ada) dicadangkan dulu lalu dikembalikan.

const CADANGAN: String = "user://simpanan_hansip.cadangan"

var _n: int = 0
var _sebelum: Dictionary = {}


func _process(_d: float) -> bool:
	_n += 1
	var gs: Node = root.get_node("GameState")
	if _n == 2:
		if FileAccess.file_exists(gs.PATH_SIMPAN):
			DirAccess.copy_absolute(gs.PATH_SIMPAN, CADANGAN)
		change_scene_to_file("res://scenes/desa.tscn")
	elif _n == 10:
		gs.menit = 10.0 * 60.0
		gs.hari = 7
		gs.anggaran_pembangunan = 2000000
		gs.kas_operasional = 300000
		gs.jumlah_kk = 140
		gs.upgrade_balai()
		gs.bangun_pos(1)
		gs.pasang_lampu(1)
		gs.beli_upgrade("ht")
		gs.beli_kendaraan("Onthel")
		gs.rekrut(gs.calon[0])
		gs.angkat_kepala(gs.hansip[0])
		gs.hansip[2].stres = 42.0
		_sebelum = _ringkas(gs)
		print("SEBELUM: ", _sebelum)
		print("simpan: ", gs.simpan())
	elif _n == 12:
		print("muat: ", gs.siapkan_muat())
		change_scene_to_file("res://scenes/desa.tscn")
	elif _n == 22:
		var sesudah: Dictionary = _ringkas(gs)
		print("SESUDAH: ", sesudah)
		print("SAMA: ", sesudah == _sebelum)
		DirAccess.remove_absolute(gs.PATH_SIMPAN)
		if FileAccess.file_exists(CADANGAN):
			DirAccess.rename_absolute(CADANGAN, gs.PATH_SIMPAN)
		quit()
	return false


func _ringkas(gs: Node) -> Dictionary:
	var pos: Array = []
	for r in gs.rt:
		pos.append([r.ada_pos, r.posisi_pos.round()])
	return {
		"hari": gs.hari, "balai": gs.level_balai, "kas": gs.kas_operasional, "anggaran": gs.anggaran_pembangunan,
		"kk": gs.jumlah_kk, "hansip": gs.hansip.size(), "kepala": gs.kepala.nama if gs.kepala else "-",
		"stres2": int(gs.hansip[2].stres), "lampu": gs.jumlah_lampu(), "pos": pos, "ht": gs.upgrade["ht"],
		"kendaraan": gs.kendaraan.size(), "stat_kepala": gs.kepala.stat if gs.kepala else {},
	}
