extends SceneTree
## Uji fitur: cheat, wilayah meluas, galang dana, BUMDes, laporan warga → tab Laporan, game over.
## godot --headless --path . -s res://tools/uji_fitur.gd

var _f: int = 0
var _desa: Node


func _process(_d: float) -> bool:
	_f += 1
	var gs: Node = root.get_node("GameState")
	if _f == 1:
		gs.mulai_baru("Desa Uji")
		_desa = (load("res://scenes/desa.tscn") as PackedScene).instantiate()
		root.add_child(_desa)
	elif _f == 6:
		var rumah0: int = gs.lokasi_rumah.size()
		gs.cheat_naik_balai()
		var rumah1: int = gs.lokasi_rumah.size()
		gs.cheat_naik_balai()
		gs.cheat_naik_balai()
		print("rumah Lv1=%d Lv2=%d Lv4=%d (harus naik)" % [rumah0, rumah1, gs.lokasi_rumah.size()])
		var kas0: int = gs.kas_operasional
		gs.cheat_uang(100000, 50000)
		print("cheat uang: kas +%d" % (gs.kas_operasional - kas0))
		print("iuran sukarela: ", gs.iuran_sukarela(), " lagi: ", gs.iuran_sukarela(), " (harus true lalu false)")
		print("proposal: ", gs.ajukan_proposal(), " · pinjam: ", gs.pinjam_bank(), " lagi: ", gs.pinjam_bank())
		gs.anggaran_pembangunan = 2000000
		print("BUMDes: ", gs.bangun_bumdes(), " level ", gs.level_bumdes, " hasil/hari ", gs.hasil_bumdes())
		print("evaluasi: ", gs.nilai_evaluasi(), " dana desa berikutnya ", gs.perkiraan_dana_desa())
		var l: Laporan = gs._buat_laporan("Maling Jemuran", gs.lokasi_rumah[3], 70.0, Laporan.Sumber.WARGA, false)
		var hud: Node = _desa.get_node("HUD")
		var p_lapor: Node = hud._panel_nav[7]
		var p_disp: Node = hud._panel_nav[0]
		print("laporan warga di tab Laporan: %s · di Dispatch: %s" % [p_lapor._daftar().has(l), p_disp._daftar().has(l)])
		print("badge Laporan: ", hud._tombol_nav[7]._jumlah)
	elif _f == 10:
		gs.cheat_kepercayaan(-200.0)
		print("sudah_kalah: ", gs.sudah_kalah, " kecepatan: ", gs.kecepatan)
	elif _f == 14:
		var ada: bool = false
		for c in _desa.get_node("HUD").get_children():
			if c.get_script() == load("res://scripts/ui/layar_kalah.gd"):
				ada = true
		print("layar kalah tampil: ", ada)
		_desa.queue_free()
	elif _f == 16:
		quit()
	return false
