extends Node2D
## Pemancing di empang: warga atau hansip (healing mancing, GDD §6.2). Joran + senar + pelampung
## bergoyang; sesekali ikan menyambar (pelampung tenggelam) lalu "!" muncul saat dapat ikan.

const UKURAN_FRAME: int = 16
const TINGGI_JUDUL: int = 16
const KOLOM: int = 8
const BARIS: int = 12
const SKALA: float = 2.0
const FPS_ANIMASI: float = 3.0
const PANJANG_JORAN: float = 26.0
const JARAK_PELAMPUNG: float = 26.0
const TINGGI_TANGAN: float = 12.0
const GOYANG_PELAMPUNG: float = 1.0
const JEDA_SAMBAR_MIN: float = 6.0
const JEDA_SAMBAR_MAX: float = 16.0
const LAMA_SAMBAR: float = 1.2
const LAMA_EMOTE: float = 1.6
const PELUANG_DAPAT: float = 0.6
const WARNA_JORAN: Color = Color("5a3a1e")
const WARNA_SENAR: Color = Color(0.9, 0.9, 0.9, 0.6)
const WARNA_TOPI_HANSIP: Color = Color("3f6b2a")
const TEX_PELAMPUNG: Texture2D = preload("res://assets/properti/pelampung.png")
const TEX_EMOTE: Texture2D = preload("res://assets/ui/emote/exclamation.png")

var hansip: bool = false

var _sprite: Sprite2D
var _joran: Line2D
var _senar: Line2D
var _pelampung: Sprite2D
var _emote: Sprite2D
var _kulit: int = 0
var _baris_arah: int = 0
var _arah_air: Vector2 = Vector2.DOWN
var _waktu: float = 0.0
var _sisa_tunggu: float = 8.0
var _sisa_sambar: float = 0.0
var _sisa_emote: float = 0.0
var _ujung_joran: Vector2
var _pos_pelampung: Vector2


func siapkan(tex: Texture2D, kulit: int, arah_air: Vector2, peran_hansip: bool, waktu_awal: float) -> void:
	_kulit = kulit
	_arah_air = arah_air.normalized()
	hansip = peran_hansip
	_waktu = waktu_awal
	_sisa_tunggu = randf_range(JEDA_SAMBAR_MIN, JEDA_SAMBAR_MAX)
	_sprite = Sprite2D.new()
	_sprite.texture = tex
	_sprite.region_enabled = true
	_sprite.region_rect = Rect2(0, TINGGI_JUDUL, KOLOM * UKURAN_FRAME, BARIS * UKURAN_FRAME)
	_sprite.hframes = KOLOM
	_sprite.vframes = BARIS
	_sprite.offset = Vector2(0.0, -UKURAN_FRAME / 2.0)
	_sprite.scale = Vector2.ONE * SKALA
	if absf(_arah_air.x) > absf(_arah_air.y):
		_baris_arah = 1
		_sprite.flip_h = _arah_air.x > 0.0
	else:
		_baris_arah = 0 if _arah_air.y > 0.0 else 2
	add_child(_sprite)
	if hansip:
		_tambah_topi()
	var tangan: Vector2 = Vector2(_arah_air.x * 6.0, -TINGGI_TANGAN)
	_ujung_joran = tangan + _arah_air * PANJANG_JORAN + Vector2(0.0, -10.0)
	_pos_pelampung = tangan + _arah_air * (PANJANG_JORAN + JARAK_PELAMPUNG) + Vector2(0.0, 6.0)
	_joran = _garis([tangan, _ujung_joran], 2.0, WARNA_JORAN)
	_senar = _garis([_ujung_joran, _pos_pelampung], 1.0, WARNA_SENAR)
	_pelampung = Sprite2D.new()
	_pelampung.texture = TEX_PELAMPUNG
	_pelampung.position = _pos_pelampung
	add_child(_pelampung)
	_emote = Sprite2D.new()
	_emote.texture = TEX_EMOTE
	_emote.hframes = 4
	_emote.position = Vector2(0.0, -UKURAN_FRAME * SKALA - 10.0)
	_emote.visible = false
	add_child(_emote)
	# joran digambar di depan badan kalau menghadap ke bawah/samping
	if _baris_arah == 2:
		move_child(_sprite, get_child_count() - 1)


func _garis(titik: Array, lebar: float, warna: Color) -> Line2D:
	var g: Line2D = Line2D.new()
	g.points = PackedVector2Array(titik)
	g.width = lebar
	g.default_color = warna
	add_child(g)
	return g


func _tambah_topi() -> void:
	var topi: Polygon2D = Polygon2D.new()
	topi.color = WARNA_TOPI_HANSIP
	topi.polygon = PackedVector2Array([Vector2(-7, -31), Vector2(7, -31), Vector2(7, -27), Vector2(9, -26), Vector2(-9, -26), Vector2(-7, -27)])
	add_child(topi)


func _process(delta: float) -> void:
	var dt: float = delta * float(GameState.kecepatan)
	if dt <= 0.0 or _sprite == null:
		return
	_waktu += dt
	_sprite.frame = (_kulit * 4 + _baris_arah) * KOLOM + int(_waktu * FPS_ANIMASI) % 4
	var turun: float = sin(_waktu * 3.0) * GOYANG_PELAMPUNG
	if _sisa_sambar > 0.0:
		_sisa_sambar -= dt
		turun = 3.0 + sin(_waktu * 25.0) * 1.5
		if _sisa_sambar <= 0.0:
			if randf() < PELUANG_DAPAT:
				_sisa_emote = LAMA_EMOTE
				_emote.visible = true
			_sisa_tunggu = randf_range(JEDA_SAMBAR_MIN, JEDA_SAMBAR_MAX)
	else:
		_sisa_tunggu -= dt
		if _sisa_tunggu <= 0.0:
			_sisa_sambar = LAMA_SAMBAR
	if _sisa_emote > 0.0:
		_sisa_emote -= dt
		_emote.frame = int(_waktu * 8.0) % 4
		_emote.visible = _sisa_emote > 0.0
	_pelampung.position = (_pos_pelampung + Vector2(0.0, turun)).round()
	_senar.set_point_position(1, _pelampung.position + Vector2(0.0, -3.0))
