class_name Pengaturan
extends RefCounted
## Pengaturan pemain (disimpan lewat Simpanan) + penerapannya ke engine.
## Pakai: Pengaturan.ambil("layar_penuh") · Pengaturan.atur("layar_penuh", true) · Pengaturan.terapkan_semua()

const BAWAAN: Dictionary = {
	# tampilan
	"layar_penuh": false,
	"vsync": true,
	"batas_fps": 60,          # 0 = tanpa batas
	"tampil_fps": false,
	"skala_ui": 1.0,
	"guncang_layar": true,
	# suara
	"volume_master": 1.0,
	"volume_musik": 1.0,
	"volume_sfx": 1.0,
	"bisu_latar": false,      # bisukan saat jendela game tidak aktif
	# gameplay
	"kec_kamera": 1.0,
	"geser_tepi": false,      # kamera bergeser saat mouse di tepi layar
	"jeda_laporan": true,     # di 1x laporan menjeda game & membuka Dispatch
	"mode_santai": false,     # GDD §24.3: laporan juga menjeda game di kecepatan tinggi (tanpa "prank")
	"notif_misi": true,       # kartu notifikasi misi Balai Desa
}
const PILIHAN_FPS: Array[int] = [30, 60, 120, 144, 0]
const SKRIP_FPS: String = "res://scripts/ui/overlay_fps.gd"


static var _cache: Dictionary = {}   # hindari baca file tiap frame (kamera memanggil tiap frame)


static func ambil(kunci: String) -> Variant:
	if not _cache.has(kunci):
		_cache[kunci] = Simpanan.ambil(kunci, BAWAAN.get(kunci))
	return _cache[kunci]


static func atur(kunci: String, nilai: Variant) -> void:
	_cache[kunci] = nilai
	Simpanan.simpan(kunci, nilai)
	terapkan(kunci)


static func terapkan_semua() -> void:
	for k: String in BAWAAN:
		terapkan(k)


static func terapkan(kunci: String) -> void:
	var nilai: Variant = ambil(kunci)
	var pohon: SceneTree = Engine.get_main_loop() as SceneTree
	match kunci:
		"layar_penuh":
			if DisplayServer.get_name() != "headless":
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN if nilai else DisplayServer.WINDOW_MODE_WINDOWED)
		"vsync":
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if nilai else DisplayServer.VSYNC_DISABLED)
		"batas_fps":
			Engine.max_fps = int(nilai)
		"skala_ui":
			if pohon:
				pohon.root.content_scale_factor = float(nilai)
		"tampil_fps":
			_atur_overlay_fps(pohon, bool(nilai))
		"volume_master":
			_atur_bus("Master", float(nilai))
		"volume_musik":
			_atur_bus("Musik", float(nilai))
		"volume_sfx":
			_atur_bus("SFX", float(nilai))


static func _atur_bus(bus: String, nilai: float) -> void:
	var i: int = AudioServer.get_bus_index(bus)
	if i < 0:
		return
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(nilai, 0.0001)))
	AudioServer.set_bus_mute(i, nilai <= 0.0)


static func _atur_overlay_fps(pohon: SceneTree, nyala: bool) -> void:
	if pohon == null:
		return
	var ada: Node = pohon.root.get_node_or_null("OverlayFPS")
	if nyala and ada == null:
		var lapisan: CanvasLayer = CanvasLayer.new()
		lapisan.name = "OverlayFPS"
		lapisan.layer = 100
		lapisan.set_script(load(SKRIP_FPS))
		pohon.root.add_child.call_deferred(lapisan)
	elif not nyala and ada:
		ada.queue_free()
