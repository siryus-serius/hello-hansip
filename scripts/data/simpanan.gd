class_name Simpanan
extends RefCounted
## Pengaturan pemain yang tersimpan antar sesi (user://pengaturan.cfg): volume, tutorial sudah dilihat, dll.
## Pakai: Simpanan.ambil("tutorial_selesai", false) · Simpanan.simpan("tutorial_selesai", true)

const PATH: String = "user://pengaturan.cfg"
const BAGIAN: String = "pemain"


static func ambil(kunci: String, bawaan: Variant) -> Variant:
	var cfg: ConfigFile = ConfigFile.new()
	if cfg.load(PATH) != OK:
		return bawaan
	return cfg.get_value(BAGIAN, kunci, bawaan)


## ---- slot simpanan game (0 = otomatis, 1..3 manual) ----
const JUMLAH_SLOT: int = 4
const PATH_SLOT: String = "user://simpan_%d.save"


static func simpan_game(slot: int, data: Dictionary) -> bool:
	var f: FileAccess = FileAccess.open(PATH_SLOT % slot, FileAccess.WRITE)
	if f == null:
		return false
	f.store_var(data)
	return true


static func muat_game(slot: int) -> Dictionary:
	if not FileAccess.file_exists(PATH_SLOT % slot):
		return {}
	var f: FileAccess = FileAccess.open(PATH_SLOT % slot, FileAccess.READ)
	if f == null:
		return {}
	var d: Variant = f.get_var()
	return d if d is Dictionary else {}


static func ada_slot(slot: int) -> bool:
	return FileAccess.file_exists(PATH_SLOT % slot)


static func ada_simpanan() -> bool:
	for i in JUMLAH_SLOT:
		if ada_slot(i):
			return true
	return false


## Ringkasan untuk daftar slot: {nama_desa, hari, waktu}. Kosong kalau slot belum ada.
static func info_slot(slot: int) -> Dictionary:
	var d: Dictionary = muat_game(slot)
	if d.is_empty():
		return {}
	return {"nama_desa": d.get("nama_desa", "?"), "hari": int(d.get("hari", 1)), "waktu": String(d.get("waktu", ""))}


static func simpan(kunci: String, nilai: Variant) -> void:
	var cfg: ConfigFile = ConfigFile.new()
	cfg.load(PATH)   # boleh gagal (file belum ada)
	cfg.set_value(BAGIAN, kunci, nilai)
	cfg.save(PATH)
