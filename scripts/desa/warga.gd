extends Node2D
## Warga hiasan: berjalan menyusuri jalan (Curve2D), kadang berhenti. Sprite Tiny Neighbours:
## frame 16x16, baris judul 16 px, kolom 0-3 diam / 4-7 jalan, baris = 4 arah x 3 warna kulit.

const UKURAN_FRAME: int = 16
const TINGGI_JUDUL: int = 16
const KOLOM: int = 8
const BARIS: int = 12
const FPS_ANIMASI: float = 8.0
const SKALA: float = 2.0
const KEC_MIN: float = 16.0
const KEC_MAX: float = 26.0
const PELUANG_BERHENTI_PER_DETIK: float = 0.08
const LAMA_BERHENTI_MIN: float = 1.5
const LAMA_BERHENTI_MAX: float = 5.0
const LAMA_MUNCUL: float = 0.6
# Menepi saat kendaraan lewat
const LAMA_MENEPI: float = 1.5
const KEC_MENEPI: float = 60.0           # px per detik game ke pinggir jalan
const POSISI_TEPI: float = 0.5           # × lebar jalan dari tengah (bahu jalan)
const NAIK_SAAT_BERKENDARA: float = 7.0
const SKALA_KENDARAAN: float = 1.5
const SHADER_GARIS: Shader = preload("res://assets/shader/outline.gdshader")
const WARNA_GARIS_HANSIP: Color = Color(0.35, 0.95, 0.35)
const WARNA_GARIS_SOROT: Color = Color(1.0, 0.9, 0.3)

enum Arah { BAWAH, KIRI, ATAS, KANAN }   # baris 0..3; baris 1 menghadap kiri, kanan = baris 1 dibalik

var jalur: Curve2D
var jarak: float = 0.0
var geser_samping: float = 0.0
var pulang: bool = false   # true = menghilang lalu dihapus
var dikendalikan: bool = false   # posisi diatur dari luar lewat ikuti() (hansip dispatch)

var _sprite: Sprite2D
var _kulit: int = 0
var _arah_jalan: float = 1.0
var _kecepatan: float = 20.0
var _sisa_diam: float = 0.0
var _waktu_anim: float = 0.0
var _arah_hadap: Arah = Arah.BAWAH
var _lebar_jalan: float = 40.0
var _geser_asal: float = 0.0
var _sisa_menepi: float = 0.0
var _kendaraan: Sprite2D
var _bahan_garis: ShaderMaterial


func siapkan(tex: Texture2D, kulit: int, jalur_baru: Curve2D, jarak_awal: float, lebar_jalan: float) -> void:
	jalur = jalur_baru
	jarak = jarak_awal
	_kulit = kulit
	_arah_jalan = 1.0 if randf() < 0.5 else -1.0
	_kecepatan = randf_range(KEC_MIN, KEC_MAX)
	_lebar_jalan = lebar_jalan
	geser_samping = randf_range(-0.3, 0.3) * lebar_jalan
	_geser_asal = geser_samping
	_sprite = Sprite2D.new()
	_sprite.texture = tex
	_sprite.region_enabled = true
	_sprite.region_rect = Rect2(0, TINGGI_JUDUL, KOLOM * UKURAN_FRAME, BARIS * UKURAN_FRAME)
	_sprite.hframes = KOLOM
	_sprite.vframes = BARIS
	_sprite.offset = Vector2(0.0, -UKURAN_FRAME / 2.0)
	_sprite.scale = Vector2.ONE * SKALA
	add_child(_sprite)
	position = _posisi_di(jarak)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, LAMA_MUNCUL)


## Tampil sebagai hansip: topi hijau; diam = berjaga di tempat (Jaga Pos).
func jadikan_hansip(diam: bool) -> void:
	var topi: Polygon2D = Polygon2D.new()
	topi.color = Color("3f6b2a")
	topi.polygon = PackedVector2Array([Vector2(-7, -31), Vector2(7, -31), Vector2(7, -27), Vector2(9, -26), Vector2(-9, -26), Vector2(-7, -27)])
	add_child(topi)
	# Garis tepi hijau: pembeda hansip dari warga (bisa diklik untuk lihat profil).
	_bahan_garis = ShaderMaterial.new()
	_bahan_garis.shader = SHADER_GARIS
	_bahan_garis.set_shader_parameter("warna_garis", WARNA_GARIS_HANSIP)
	_sprite.material = _bahan_garis
	if diam:
		_sisa_diam = INF
		_arah_hadap = Arah.BAWAH


## Sorot saat kursor di atas hansip / profilnya dibuka.
func sorot(ya: bool) -> void:
	if _bahan_garis:
		_bahan_garis.set_shader_parameter("warna_garis", WARNA_GARIS_SOROT if ya else WARNA_GARIS_HANSIP)


func ikuti(p: Vector2) -> void:
	var gerak: Vector2 = p - position
	_sisa_diam = 0.0 if gerak.length_squared() > 0.01 else 0.2
	_tentukan_hadap(gerak)
	position = p
	if _kendaraan and absf(gerak.x) > 0.01:
		_kendaraan.flip_h = gerak.x < 0.0


## Kendaraan yang lewat: warga minggir ke bahu jalan sebentar (hansip berjaga & dikendalikan tidak).
func menepi() -> void:
	if dikendalikan or is_inf(_sisa_diam) or pulang:
		return
	_sisa_menepi = LAMA_MENEPI


func sedang_berkendara() -> bool:
	return _kendaraan != null


func pakai_kendaraan(tex: Texture2D) -> void:
	if _kendaraan:
		return
	_kendaraan = Sprite2D.new()
	_kendaraan.texture = tex
	_kendaraan.scale = Vector2.ONE * SKALA_KENDARAAN
	_kendaraan.offset = Vector2(0.0, -tex.get_height() / 2.0)
	add_child(_kendaraan)
	_sprite.position.y = -NAIK_SAAT_BERKENDARA


func lepas_kendaraan() -> void:
	if _kendaraan:
		_kendaraan.queue_free()
		_kendaraan = null
		_sprite.position.y = 0.0


func suruh_pulang() -> void:
	if pulang:
		return
	pulang = true
	var tw: Tween = create_tween()
	tw.tween_property(self, "modulate:a", 0.0, LAMA_MUNCUL)
	tw.tween_callback(queue_free)


func _process(delta: float) -> void:
	var dt: float = delta * float(GameState.kecepatan)
	if dt <= 0.0 or jalur == null:
		return
	_waktu_anim += dt
	var berjalan: bool = _sisa_diam <= 0.0 and _kendaraan == null
	if not dikendalikan:
		# Menepi: geser ke bahu jalan (sisi terdekat), berhenti sebentar, lalu kembali.
		var target: float = _geser_asal
		if _sisa_menepi > 0.0:
			_sisa_menepi -= dt
			target = signf(_geser_asal if absf(_geser_asal) > 0.5 else 1.0) * _lebar_jalan * POSISI_TEPI
			berjalan = false
		if not is_equal_approx(geser_samping, target):
			geser_samping = move_toward(geser_samping, target, KEC_MENEPI * dt)
			position = _posisi_di(jarak)
	if dikendalikan:
		_sisa_diam = maxf(_sisa_diam - dt, 0.0) if _sisa_diam > 0.0 else 0.0
	elif _sisa_menepi > 0.0:
		pass
	elif berjalan:
		var panjang: float = jalur.get_baked_length()
		jarak += _arah_jalan * _kecepatan * dt
		if jarak <= 0.0 or jarak >= panjang:
			jarak = clampf(jarak, 0.0, panjang)
			_arah_jalan = -_arah_jalan
		if randf() < PELUANG_BERHENTI_PER_DETIK * dt:
			_sisa_diam = randf_range(LAMA_BERHENTI_MIN, LAMA_BERHENTI_MAX)
		var baru: Vector2 = _posisi_di(jarak)
		_tentukan_hadap(baru - position)
		position = baru
	else:
		_sisa_diam -= dt
	var kolom: int = int(_waktu_anim * FPS_ANIMASI) % 4 + (4 if berjalan else 0)
	var baris: int = _kulit * 4 + (Arah.KIRI if _arah_hadap == Arah.KANAN else _arah_hadap)
	_sprite.flip_h = _arah_hadap == Arah.KANAN
	_sprite.frame = baris * KOLOM + kolom


func _posisi_di(d: float) -> Vector2:
	var p: Vector2 = jalur.sample_baked(d)
	var arah: Vector2 = (jalur.sample_baked(d + 2.0) - jalur.sample_baked(d - 2.0)).normalized()
	return p + Vector2(-arah.y, arah.x) * geser_samping


func _tentukan_hadap(gerak: Vector2) -> void:
	if gerak.length_squared() < 0.0001:
		return
	if absf(gerak.x) > absf(gerak.y):
		_arah_hadap = Arah.KANAN if gerak.x > 0.0 else Arah.KIRI
	else:
		_arah_hadap = Arah.BAWAH if gerak.y > 0.0 else Arah.ATAS
