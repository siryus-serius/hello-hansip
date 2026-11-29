extends SceneTree
## Generator aset pixel art kecil (dijalankan sekali, hasil disimpan ke assets/properti/).
## godot --headless --path . -s res://tools/buat_aset.gd

const KAYU_TERANG: Color = Color("9a6a3f")
const KAYU: Color = Color("825532")
const KAYU_GELAP: Color = Color("4e301b")
const GARIS: Color = Color("3a2414")
const DAUN_GELAP: Color = Color("2f5a2a")
const DAUN: Color = Color("4f8a3a")
const DAUN_TERANG: Color = Color("78b04f")
const BAYANGAN: Color = Color(0.0, 0.0, 0.0, 0.25)


func _init() -> void:
	_dermaga().save_png("res://assets/properti/dermaga.png")
	_pelampung().save_png("res://assets/properti/pelampung.png")
	_semak(16, 14, false).save_png("res://assets/properti/semak_h.png")
	_semak(10, 16, true).save_png("res://assets/properti/semak_v.png")
	_tiang_pagar().save_png("res://assets/properti/pagar_v.png")
	_cctv().save_png("res://assets/properti/cctv.png")
	_karung().save_png("res://assets/properti/karung.png")
	DirAccess.make_dir_recursive_absolute("res://assets/kendaraan")
	_sepeda().save_png("res://assets/kendaraan/onthel.png")
	_motor(Color("c23b32"), false).save_png("res://assets/kendaraan/motor_bebek.png")
	_motor(Color("2f6fb5"), true).save_png("res://assets/kendaraan/motor_trail.png")
	print("aset dibuat")
	quit()


func _kotak(img: Image, x: int, y: int, w: int, h: int, c: Color) -> void:
	for yy in range(y, y + h):
		for xx in range(x, x + w):
			if xx >= 0 and yy >= 0 and xx < img.get_width() and yy < img.get_height():
				img.set_pixel(xx, yy, c)


func _roda(img: Image, cx: int, cy: int, r: int, isi: Color) -> void:
	for yy in range(cy - r, cy + r + 1):
		for xx in range(cx - r, cx + r + 1):
			var d: float = Vector2(xx - cx, yy - cy).length()
			if d <= r + 0.3:
				img.set_pixel(xx, yy, GARIS if d > r - 1.2 else isi)


## Kamera CCTV kecil di braket dinding, 12x10.
func _cctv() -> Image:
	var img: Image = _img(12, 10)
	var badan: Color = Color("e8e6df")
	var gelap: Color = Color("55555c")
	_kotak(img, 1, 1, 9, 5, GARIS)
	_kotak(img, 2, 2, 7, 3, badan)
	_kotak(img, 9, 2, 2, 3, gelap)
	img.set_pixel(10, 3, Color("6fc3ff"))
	_kotak(img, 4, 6, 2, 3, gelap)
	_kotak(img, 2, 8, 6, 2, GARIS)
	img.set_pixel(3, 2, Color("ff4a3a"))   # lampu rekam
	return img


## Karung curian maling, 11x11.
func _karung() -> Image:
	var img: Image = _img(11, 11)
	var isi: Color = Color("b89a62")
	var gelap: Color = Color("8a6f42")
	for y in range(2, 11):
		var lebar: int = 4 if y < 4 else 5
		for x in range(5 - lebar, 6 + lebar):
			var tepi: bool = x == 5 - lebar or x == 5 + lebar or y == 10
			img.set_pixel(x, y, GARIS if tepi else (gelap if (x + y) % 4 == 0 else isi))
	_kotak(img, 4, 0, 3, 2, GARIS)   # ikatan
	img.set_pixel(5, 2, Color("d63a2f"))
	return img


## Sepeda onthel tampak samping (menghadap kanan), 22x14.
func _sepeda() -> Image:
	var img: Image = _img(22, 14)
	var rangka: Color = Color("2f4f2f")
	_roda(img, 5, 9, 4, Color(0, 0, 0, 0))
	_roda(img, 16, 9, 4, Color(0, 0, 0, 0))
	for i in 11:
		img.set_pixel(5 + i, 9 - i / 3, rangka)   # rangka bawah
	_kotak(img, 9, 4, 7, 1, rangka)
	_kotak(img, 8, 3, 3, 1, GARIS)                # sadel
	_kotak(img, 15, 2, 1, 3, rangka)
	_kotak(img, 14, 1, 4, 1, GARIS)               # setang
	_kotak(img, 3, 6, 4, 1, KAYU)                 # boncengan
	return img


## Motor tampak samping (menghadap kanan), 24x14. trail = roda besar & spakbor tinggi.
func _motor(warna: Color, trail: bool) -> Image:
	var img: Image = _img(24, 14)
	var r: int = 4 if trail else 3
	_roda(img, 5, 13 - r, r, Color("3a3a3a"))
	_roda(img, 18, 13 - r, r, Color("3a3a3a"))
	_kotak(img, 6, 5, 11, 4, GARIS)
	_kotak(img, 7, 6, 9, 2, warna)
	_kotak(img, 5, 4, 6, 2, Color("2a2a2a"))      # jok
	_kotak(img, 16, 2, 2, 5, Color("6a6a6a"))     # garpu depan
	_kotak(img, 15, 1, 5, 1, GARIS)               # setang
	_kotak(img, 19, 4, 2, 2, Color("ffe27a"))     # lampu depan
	if trail:
		_kotak(img, 15, 3, 6, 1, warna)           # spakbor tinggi
	return img


func _img(w: int, h: int) -> Image:
	return Image.create_empty(w, h, false, Image.FORMAT_RGBA8)


## Dermaga kayu vertikal 28x72: papan melintang, tiang di sisi, ujung bawah masuk ke air.
func _dermaga() -> Image:
	var w: int = 28
	var h: int = 72
	var img: Image = _img(w, h)
	for y in h:
		for x in range(2, w - 2):
			var papan: int = y / 5
			var c: Color = KAYU if papan % 2 == 0 else KAYU_TERANG
			if y % 5 == 4:
				c = KAYU_GELAP
			if (x + papan * 7) % 13 == 0 and y % 5 == 2:
				c = KAYU_GELAP   # serat / paku
			img.set_pixel(x, y, c)
		img.set_pixel(2, y, GARIS)
		img.set_pixel(w - 3, y, GARIS)
	# tiang
	for ty: int in [10, 38, 66]:
		for x: int in [0, 1, w - 2, w - 1]:
			for y in range(ty, mini(ty + 6, h)):
				img.set_pixel(x, y, KAYU_GELAP if x == 0 or x == w - 1 else KAYU)
	for x in range(2, w - 2):
		img.set_pixel(x, 0, GARIS)
		img.set_pixel(x, h - 1, GARIS)
	return img


func _pelampung() -> Image:
	var img: Image = _img(5, 7)
	var merah: Color = Color("d63a2f")
	var putih: Color = Color("f2efe6")
	for y in 7:
		for x in 5:
			var tepi: bool = x == 0 or x == 4 or y == 0 or y == 6
			if tepi and not ((x == 0 or x == 4) and (y == 0 or y == 6)):
				img.set_pixel(x, y, GARIS)
			elif not tepi:
				img.set_pixel(x, y, merah if y < 3 else putih)
	img.set_pixel(2, 0, GARIS)
	return img


## Semak pagar hidup yang bisa diulang (tileable) horizontal atau vertikal.
func _semak(w: int, h: int, vertikal: bool) -> Image:
	var img: Image = _img(w, h)
	for y in h:
		for x in w:
			var atas: int
			if vertikal:
				atas = int(round(0.6 + 0.6 * sin(float(y) * TAU / float(h) * 2.0)))
				if x < atas or x > w - 1 - atas:
					continue
			else:
				atas = 1 + int(round(1.2 + 1.2 * sin(float(x) * TAU / float(w) * 2.0)))
				if y < atas:
					continue
			var c: Color = DAUN
			var batas_bawah: int = h - 3
			if (not vertikal and y <= atas) or (vertikal and (x <= atas or x >= w - atas)):
				c = DAUN_GELAP
			elif y >= batas_bawah:
				c = DAUN_GELAP
			elif (x * 7 + y * 13) % 11 == 0 or (x * 3 + y * 5) % 17 == 0:
				c = DAUN_TERANG
			img.set_pixel(x, y, c)
	return img


## Tiang pagar kayu vertikal 6x16 (diulang ke bawah untuk sisi kiri/kanan pekarangan).
func _tiang_pagar() -> Image:
	var img: Image = _img(6, 16)
	for y in 16:
		img.set_pixel(1, y, GARIS)
		img.set_pixel(2, y, KAYU_TERANG)
		img.set_pixel(3, y, KAYU)
		img.set_pixel(4, y, GARIS)
	for y: int in [3, 4, 10, 11]:
		for x in 6:
			img.set_pixel(x, y, KAYU_GELAP if y % 2 == 0 else KAYU)
	return img
