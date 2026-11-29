extends PanelDasar
## Pengaturan dalam game (nav 9): simpan ke slot 1–3, volume, kembali ke menu utama.
## Slot 0 = simpan otomatis tiap laporan pagi (05:00).

const SCENE_MENU: String = "res://scenes/menu_utama.tscn"


func _bangun() -> void:
	judul.text = tr("Pengaturan")


func segarkan() -> void:
	for c in isi.get_children():
		c.queue_free()
	isi.add_child(label(tr("Simpan Game"), 18))
	isi.add_child(label(tr("Simpanan otomatis dibuat tiap laporan pagi (05:00). Laporan & misi yang sedang berjalan tidak ikut tersimpan."), 13, WARNA_REDUP))
	for slot in range(1, Simpanan.JUMLAH_SLOT):
		var k: PanelContainer = kartu()
		isi.add_child(k)
		var baris: HBoxContainer = HBoxContainer.new()
		k.add_child(baris)
		baris.add_child(label(teks_slot(slot), 15))
		baris.add_child(tombol(tr("Simpan"), func() -> void:
			GameState.simpan_ke_slot(slot)
			segarkan()))
	isi.add_child(label(tr("Suara"), 18))
	isi.add_child(_baris_volume(tr("Musik"), Audio.BUS_MUSIK, "volume_musik"))
	isi.add_child(_baris_volume(tr("Efek suara"), Audio.BUS_SFX, "volume_sfx"))
	isi.add_child(label(tr("Bahasa bisa diganti di Pengaturan menu utama."), 13, WARNA_REDUP))
	isi.add_child(label(tr("Permainan"), 18))
	var santai: CheckButton = CheckButton.new()
	santai.text = tr("Mode Santai (laporan tetap menghentikan game di 2x/4x, tanpa 'prank')")
	santai.focus_mode = Control.FOCUS_NONE
	santai.button_pressed = GameState.mode_santai
	santai.toggled.connect(func(n: bool) -> void: GameState.mode_santai = n)
	isi.add_child(santai)
	var kembali: Button = tombol(tr("Kembali ke Menu Utama"), func() -> void:
		get_tree().change_scene_to_file(SCENE_MENU))
	isi.add_child(kembali)
	isi.add_child(label(tr("Progres sejak simpanan terakhir akan hilang."), 12, WARNA_BAHAYA))


## "Slot 1 · Desa X · Hari 12 · 2026-11-29 22:10" atau "Slot 1 · Kosong".
static func teks_slot(slot: int) -> String:
	var info: Dictionary = Simpanan.info_slot(slot)
	var nama: String = TranslationServer.translate("Otomatis") if slot == 0 else TranslationServer.translate("Slot %d") % slot
	if info.is_empty():
		return "%s · %s" % [nama, TranslationServer.translate("Kosong")]
	return "%s · %s · %s · %s" % [nama, info["nama_desa"], TranslationServer.translate("Hari %d") % int(info["hari"]), info["waktu"]]


func _baris_volume(teks: String, bus: String, kunci: String) -> HBoxContainer:
	var baris: HBoxContainer = HBoxContainer.new()
	var l: Label = label(teks, 14)
	l.size_flags_horizontal = Control.SIZE_FILL
	l.custom_minimum_size.x = 160
	baris.add_child(l)
	var s: HSlider = HSlider.new()
	s.min_value = 0.0
	s.max_value = 1.0
	s.step = 0.05
	s.value = Audio.get_volume(bus)
	s.focus_mode = Control.FOCUS_NONE
	s.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s.value_changed.connect(func(v: float) -> void:
		Audio.set_volume(bus, v)
		Simpanan.simpan(kunci, v))
	baris.add_child(s)
	return baris
