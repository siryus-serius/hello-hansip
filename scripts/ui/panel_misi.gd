extends "res://scripts/ui/panel_dispatch.gd"
## Tab Misi (nav 6): permintaan dari Balai Desa (Laporan.MISI). Kartu & kirim hansip sama dengan Dispatch.


func _judul() -> String:
	return tr("Misi Balai Desa")


func _daftar() -> Array[Laporan]:
	return GameState.misi_aktif


func _ada_peralatan() -> bool:
	return false


func _teks_kosong() -> String:
	return tr("Belum ada misi dari Balai Desa.\n\nMisi datang sewaktu-waktu: selokan mampet, maling di rumah warga, kegaduhan, atap bocor, sampai undangan makan-makan (langka banget!). Kirim hansip sebelum waktunya habis untuk dapat kas & kepercayaan warga.")
