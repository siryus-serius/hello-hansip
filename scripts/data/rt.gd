class_name RT
extends RefCounted
## Satu RT (zona jaga, GDD §25): Bar Maling sendiri, pos kamling, rumah, lampu.

var nomor: int = 1
var wilayah: Rect2
var bar: float = 20.0
var ada_pos: bool = false
var level_pos: int = 0
var posisi_pos: Vector2 = Vector2.ZERO
var jumlah_rumah: int = 0
var lampu: Array[Vector2] = []
var lampu_surya: Array[Vector2] = []   # tetap menyala saat mati listrik
var teplok: bool = false   # lampu teplok terpasang saat mati listrik
var berdaya: bool = false  # mendapat listrik dari genset/panel surya saat padam
var bar_sebelum_padam: float = 0.0


func nama() -> String:
	return "RT %02d" % nomor


func pusat() -> Vector2:
	return posisi_pos if ada_pos else wilayah.get_center()
