extends PanelDasar
## Pengaturan dalam game (nav 9): simpan ke slot 1–3, volume, kembali ke menu utama.
## Slot 0 = simpan otomatis tiap laporan pagi (05:00).

const SCENE_MENU: String = "res://scenes/menu_utama.tscn"


func _bangun() -> void:
	judul.text = tr("Pengaturan")


func segarkan() -> void:
	for c in isi.get_children():
		c.queue_free()
	# Kembali ke menu: paling atas agar mudah ditemukan.
	var atas: HBoxContainer = HBoxContainer.new()
	atas.add_theme_constant_override("separation", 10)
	isi.add_child(atas)
	var kembali: Button = tombol(tr("Kembali ke Menu Utama"), func() -> void:
		get_tree().change_scene_to_file(SCENE_MENU))
	kembali.custom_minimum_size = Vector2(240, 40)
	atas.add_child(kembali)
	atas.add_child(label(tr("Progres sejak simpanan terakhir akan hilang."), 12, WARNA_BAHAYA))
	# Simpan: tiga slot berjajar.
	var k: PanelContainer = kartu()
	isi.add_child(k)
	var kol: VBoxContainer = VBoxContainer.new()
	k.add_child(kol)
	kol.add_child(label(tr("Simpan Game"), 16))
	var slot_baris: HBoxContainer = HBoxContainer.new()
	slot_baris.add_theme_constant_override("separation", 8)
	kol.add_child(slot_baris)
	for slot in range(1, Simpanan.JUMLAH_SLOT):
		var b: Button = tombol(teks_slot_pendek(slot), func() -> void:
			GameState.simpan_ke_slot(slot)
			segarkan())
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.tooltip_text = teks_slot(slot)
		slot_baris.add_child(b)
	kol.add_child(label(tr("Simpanan otomatis dibuat tiap laporan pagi (05:00). Laporan & misi yang sedang berjalan tidak ikut tersimpan."), 12, WARNA_REDUP))
	isi.add_child(FormPengaturan.bangun(false))
	isi.add_child(label(tr("Bahasa bisa diganti di Pengaturan menu utama."), 12, WARNA_REDUP))


## Label tombol simpan: "Slot 1\nDesa X · Hari 5" atau "Slot 1\nKosong".
static func teks_slot_pendek(slot: int) -> String:
	var info: Dictionary = Simpanan.info_slot(slot)
	var nama: String = TranslationServer.translate("Slot %d") % slot
	if info.is_empty():
		return "%s\n%s" % [nama, TranslationServer.translate("Kosong")]
	return "%s\n%s · %s" % [nama, info["nama_desa"], TranslationServer.translate("Hari %d") % int(info["hari"])]


## "Slot 1 · Desa X · Hari 12 · 2026-11-29 22:10" atau "Slot 1 · Kosong".
static func teks_slot(slot: int) -> String:
	var info: Dictionary = Simpanan.info_slot(slot)
	var nama: String = TranslationServer.translate("Otomatis") if slot == 0 else TranslationServer.translate("Slot %d") % slot
	if info.is_empty():
		return "%s · %s" % [nama, TranslationServer.translate("Kosong")]
	return "%s · %s · %s · %s" % [nama, info["nama_desa"], TranslationServer.translate("Hari %d") % int(info["hari"]), info["waktu"]]

