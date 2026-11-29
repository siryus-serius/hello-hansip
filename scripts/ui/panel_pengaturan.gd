extends PanelDasar
## Panel Pengaturan (nav 9 / Esc): simpan, muat simpanan terakhir, menu utama, Mode Santai, keluar.

const SCENE_MENU: String = "res://scenes/menu.tscn"
const SCENE_DESA: String = "res://scenes/desa.tscn"

var _info: Label


func _bangun() -> void:
	judul.text = "Pengaturan"


func segarkan() -> void:
	for c in isi.get_children():
		c.queue_free()
	_info = label("Autosave tiap pagi (05:00). Simpan manual hanya siang hari.", 13, WARNA_REDUP)
	isi.add_child(_info)
	if GameState.ada_simpanan():
		isi.add_child(label("Simpanan: %s" % GameState.info_simpanan(), 13, WARNA_BAIK))
	var simpan: Button = tombol("Simpan sekarang", func() -> void:
		_info.text = "Tersimpan." if GameState.simpan() else "Belum bisa simpan: tunggu siang & laporan selesai.")
	simpan.disabled = GameState.is_malam()
	isi.add_child(simpan)
	var muat: Button = tombol("Muat simpanan terakhir", func() -> void:
		if GameState.siapkan_muat():
			get_tree().change_scene_to_file(SCENE_DESA))
	muat.disabled = not GameState.ada_simpanan()
	isi.add_child(muat)
	var santai: CheckButton = CheckButton.new()
	santai.text = "Mode Santai (laporan tetap menghentikan game di 2x/4x, tanpa 'prank')"
	santai.focus_mode = Control.FOCUS_NONE
	santai.button_pressed = GameState.mode_santai
	santai.toggled.connect(func(n: bool) -> void: GameState.mode_santai = n)
	isi.add_child(santai)
	isi.add_child(tombol("Kembali ke Menu Utama", func() -> void: get_tree().change_scene_to_file(SCENE_MENU)))
	isi.add_child(tombol("Keluar dari game", func() -> void: get_tree().quit()))
	isi.add_child(label("Kontrol: WASD/panah geser kamera · klik kanan seret · scroll zoom · Spasi jeda · 1–9 menu · Esc pengaturan", 12, WARNA_REDUP))
