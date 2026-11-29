extends "res://scripts/ui/panel_dispatch.gd"
## Tab Laporan (nav 8): laporan dari warga (lokasi perkiraan, kadang salah lapor). Kirim hansip seperti Dispatch.


func _judul() -> String:
	return tr("Laporan Warga")


func _daftar() -> Array[Laporan]:
	var hasil: Array[Laporan] = []
	hasil.assign(GameState.laporan_aktif.filter(func(l: Laporan) -> bool: return adalah_laporan_warga(l)))
	return hasil


func _teks_kosong() -> String:
	return tr("Belum ada laporan dari warga.\n\nWarga melapor kalau melihat orang mencurigakan. Laporannya datang terlambat (30 menit–2 jam) dan lokasinya hanya perkiraan, jadi hansip perlu menyisir area. Kadang ternyata cuma kucing!")


## Auto Dispatch & Peralatan Dispatch hanya ditampilkan di tab Dispatch.
func _ada_peralatan() -> bool:
	return false
