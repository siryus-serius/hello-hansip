extends Camera2D
## Kamera peta: WASD/panah geser, seret klik kanan/tengah, scroll zoom (bilangan bulat agar piksel tajam).

const KECEPATAN_GESER: float = 600.0
const ZOOM_MIN: int = 1
const ZOOM_MAX: int = 4
const ZOOM_AWAL: int = 1
const TEPI_GESER: float = 12.0            # px dari tepi layar untuk geser tepi (Pengaturan)

var ukuran_peta: Vector2 = Vector2(1920, 1152)
var _zoom_level: int = ZOOM_AWAL
var _seret: bool = false


var _sisa_guncang: float = 0.0
var _kuat_guncang: float = 0.0


func _ready() -> void:
	zoom = Vector2.ONE * float(_zoom_level)


## Guncangan layar singkat (bisa dimatikan di Pengaturan).
func guncang(kekuatan: float = 6.0, lama: float = 0.35) -> void:
	if not bool(Pengaturan.ambil("guncang_layar")):
		return
	_kuat_guncang = kekuatan
	_sisa_guncang = lama


func _process(delta: float) -> void:
	if _sisa_guncang > 0.0:
		_sisa_guncang -= delta
		offset = Vector2(randf_range(-1, 1), randf_range(-1, 1)) * _kuat_guncang if _sisa_guncang > 0.0 else Vector2.ZERO
	var arah: Vector2 = Vector2.ZERO
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		arah.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		arah.x += 1.0
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		arah.y -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		arah.y += 1.0
	if bool(Pengaturan.ambil("geser_tepi")) and get_window().has_focus():
		var m: Vector2 = get_viewport().get_mouse_position()
		var layar: Vector2 = get_viewport_rect().size
		if m.x <= TEPI_GESER:
			arah.x -= 1.0
		elif m.x >= layar.x - TEPI_GESER:
			arah.x += 1.0
		if m.y <= TEPI_GESER:
			arah.y -= 1.0
		elif m.y >= layar.y - TEPI_GESER:
			arah.y += 1.0
	if arah != Vector2.ZERO:
		position += arah.normalized() * KECEPATAN_GESER * float(Pengaturan.ambil("kec_kamera")) * delta / zoom.x
		_batasi()


func _unhandled_input(event: InputEvent) -> void:
	var tombol: InputEventMouseButton = event as InputEventMouseButton
	if tombol:
		if tombol.button_index == MOUSE_BUTTON_WHEEL_UP and tombol.pressed:
			_ubah_zoom(1)
		elif tombol.button_index == MOUSE_BUTTON_WHEEL_DOWN and tombol.pressed:
			_ubah_zoom(-1)
		elif tombol.button_index == MOUSE_BUTTON_RIGHT or tombol.button_index == MOUSE_BUTTON_MIDDLE:
			_seret = tombol.pressed
		return
	var gerak: InputEventMouseMotion = event as InputEventMouseMotion
	if gerak and _seret:
		position -= gerak.relative / zoom.x
		_batasi()


func _ubah_zoom(langkah: int) -> void:
	_zoom_level = clampi(_zoom_level + langkah, ZOOM_MIN, ZOOM_MAX)
	zoom = Vector2.ONE * float(_zoom_level)
	_batasi()


func _batasi() -> void:
	var setengah: Vector2 = get_viewport_rect().size / zoom / 2.0
	position.x = clampf(position.x, minf(setengah.x, ukuran_peta.x / 2.0), maxf(ukuran_peta.x - setengah.x, ukuran_peta.x / 2.0))
	position.y = clampf(position.y, minf(setengah.y, ukuran_peta.y / 2.0), maxf(ukuran_peta.y - setengah.y, ukuran_peta.y / 2.0))
