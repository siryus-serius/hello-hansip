extends PanelDasar
## Panel Kendaraan (nav 3, GDD §11): beli kendaraan ronda (Anggaran Pembangunan), daftar unit.
## Kendaraan dipakai otomatis saat dispatch (unit tercepat yang bebas).


func _bangun() -> void:
	judul.text = tr("Kendaraan Ronda")
	GameState.bangunan_berubah.connect(_jika_terlihat)
	GameState.uang_berubah.connect(_jika_terlihat)
	GameState.hansip_berubah.connect(_jika_terlihat)


func _jika_terlihat() -> void:
	if visible:
		segarkan()


func segarkan() -> void:
	for c in isi.get_children():
		c.queue_free()
	var lv: int = GameState.level_balai
	isi.add_child(label(tr("Unit %d/%d (Balai Lv%d) · Anggaran Pembangunan %s · perawatan harian dari Kas Operasional%s") % [
		GameState.kendaraan.size(), GameState.KENDARAAN_MAKS[lv], lv, rupiah(GameState.anggaran_pembangunan),
		" (%s −50%%)" % tr("Bengkel Motor") if GameState.punya_usaha("Bengkel Motor") else ""], 13, WARNA_REDUP))
	for jenis: String in GameState.JENIS_KENDARAAN:
		var d: Dictionary = GameState.JENIS_KENDARAAN[jenis]
		var k: PanelContainer = kartu()
		isi.add_child(k)
		var baris: HBoxContainer = HBoxContainer.new()
		baris.add_theme_constant_override("separation", 10)
		k.add_child(baris)
		var gambar: TextureRect = TextureRect.new()
		gambar.texture = load("res://assets/kendaraan/%s.png" % jenis.to_lower().replace(" ", "_"))
		gambar.custom_minimum_size = Vector2(48, 32)
		gambar.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		gambar.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		baris.add_child(gambar)
		var terbuka: bool = lv >= int(d["level"])
		var teks: Label = label(tr("%s · kecepatan +%d%% · %s · rawat %s/hari%s") % [tr(jenis), int(float(d["bonus"]) * 100.0),
			rupiah(int(d["harga"])), rupiah(int(d["rawat"])), "" if terbuka else " · " + tr("terkunci (Balai Lv%d)") % int(d["level"])],
			14, Color(1, 0.96, 0.86) if terbuka else WARNA_REDUP)
		teks.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		baris.add_child(teks)
		var b: Button = tombol(tr("Beli"), func() -> void: GameState.beli_kendaraan(jenis))
		b.disabled = not terbuka or GameState.kendaraan.size() >= GameState.KENDARAAN_MAKS[lv] or GameState.anggaran_pembangunan < int(d["harga"])
		baris.add_child(b)
	isi.add_child(label(tr("Unit desa"), 17))
	if GameState.kendaraan.is_empty():
		isi.add_child(label(tr("Belum punya kendaraan. Hansip jalan kaki."), 13, WARNA_REDUP))
	for i in GameState.kendaraan.size():
		var u: Dictionary = GameState.kendaraan[i]
		var pemakai: String = tr("siap")
		for h in GameState.hansip:
			if h.kendaraan == i:
				pemakai = tr("dipakai %s") % h.nama
		isi.add_child(label("• %s #%d · %s" % [tr(String(u["jenis"])), i + 1, pemakai], 14))
	var catatan: Label = label(tr("Saat dispatch, hansip otomatis memakai kendaraan tercepat yang bebas dan melaju lewat jalan. Warga di jalan akan menepi."), 12, WARNA_REDUP)
	catatan.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	isi.add_child(catatan)
