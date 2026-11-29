extends Node2D
## Sosok maling di peta: mengendap & mencuri di pekarangan, lalu tertangkap (diam, emote sedih, hilang)
## atau kabur berlari lewat jalan ke luar desa. Sprite Tiny Neighbours digelapkan + topeng + karung.

enum Fase { MENCURI, TERTANGKAP, KABUR }

const UKURAN_FRAME: int = 16
const TINGGI_JUDUL: int = 16
const KOLOM: int = 8
const BARIS: int = 12
const SKALA: float = 2.0
const WARNA_MALING: Color = Color(0.45, 0.45, 0.55)
const WARNA_TOPENG: Color = Color("15151c")
const FPS_MENCURI: float = 3.0
const FPS_LARI: float = 12.0
const KEC_KABUR: float = 110.0          # px per menit game (lebih cepat dari hansip jalan kaki)
const LAMA_TERTANGKAP: float = 3.0      # detik nyata
const LAMA_PUDAR: float = 0.6
const TEX_KARUNG: Texture2D = preload("res://assets/properti/karung.png")
const TEX_SEDIH: Texture2D = preload("res://assets/ui/emote/sad.png")

var fase: Fase = Fase.MENCURI
var _sprite: Sprite2D
var _karung: Sprite2D
var _emote: Sprite2D
var _kulit: int = 0
var _waktu: float = 0.0
var _rute: PackedVector2Array = []
var _baris_arah: int = 2      # 0 bawah, 1 samping, 2 atas (menghadap rumah)
var _sisa_tertangkap: float = 0.0


func siapkan(tex: Texture2D, kulit: int) -> void:
	_kulit = kulit
	_sprite = Sprite2D.new()
	_sprite.texture = tex
	_sprite.region_enabled = true
	_sprite.region_rect = Rect2(0, TINGGI_JUDUL, KOLOM * UKURAN_FRAME, BARIS * UKURAN_FRAME)
	_sprite.hframes = KOLOM
	_sprite.vframes = BARIS
	_sprite.offset = Vector2(0.0, -UKURAN_FRAME / 2.0)
	_sprite.scale = Vector2.ONE * SKALA
	_sprite.modulate = WARNA_MALING
	add_child(_sprite)
	var topeng: Polygon2D = Polygon2D.new()
	topeng.color = WARNA_TOPENG
	topeng.polygon = PackedVector2Array([Vector2(-8, -22), Vector2(8, -22), Vector2(8, -18), Vector2(-8, -18)])
	add_child(topeng)
	_karung = Sprite2D.new()
	_karung.texture = TEX_KARUNG
	_karung.scale = Vector2.ONE * SKALA
	_karung.position = Vector2(12.0, -8.0)
	add_child(_karung)
	_emote = Sprite2D.new()
	_emote.texture = TEX_SEDIH
	_emote.hframes = 4
	_emote.position = Vector2(0.0, -UKURAN_FRAME * SKALA - 10.0)
	_emote.visible = false
	add_child(_emote)
	modulate.a = 0.0
	create_tween().tween_property(self, "modulate:a", 1.0, LAMA_PUDAR)


func tampilkan(ya: bool) -> void:
	visible = ya


func tertangkap() -> void:
	fase = Fase.TERTANGKAP
	visible = true
	_baris_arah = 0
	_emote.visible = true
	_karung.position = Vector2(-14.0, 0.0)   # karung diletakkan / disita
	_sisa_tertangkap = LAMA_TERTANGKAP


func kabur(rute: PackedVector2Array) -> void:
	fase = Fase.KABUR
	visible = true
	_rute = rute
	if _rute.is_empty():
		_hilang()


func _process(delta: float) -> void:
	if _sprite == null:
		return
	var dt: float = delta * float(GameState.kecepatan)
	match fase:
		Fase.MENCURI:
			if dt <= 0.0:
				return
			_waktu += dt
			_sprite.frame = (_kulit * 4 + _baris_arah) * KOLOM + int(_waktu * FPS_MENCURI) % 4
			_karung.position.y = -8.0 + sin(_waktu * 4.0)
		Fase.TERTANGKAP:
			_waktu += delta
			_sprite.frame = (_kulit * 4) * KOLOM + int(_waktu * FPS_MENCURI) % 4
			_emote.frame = int(_waktu * 6.0) % 4
			_sisa_tertangkap -= delta
			if _sisa_tertangkap <= 0.0:
				_hilang()
		Fase.KABUR:
			if dt <= 0.0:
				return
			_waktu += dt
			var menit: float = dt / (GameState.DETIK_PER_JAM_MALAM / 60.0)
			var jarak: float = KEC_KABUR * menit
			while jarak > 0.0 and not _rute.is_empty():
				var tujuan: Vector2 = _rute[0]
				var gerak: Vector2 = tujuan - position
				_hadap(gerak)
				if gerak.length() <= jarak:
					position = tujuan
					_rute.remove_at(0)
					jarak -= gerak.length()
				else:
					position += gerak.normalized() * jarak
					jarak = 0.0
			var baris: int = _kulit * 4 + _baris_arah
			_sprite.frame = baris * KOLOM + 4 + int(_waktu * FPS_LARI) % 4
			_karung.position = Vector2(-10.0 if _sprite.flip_h else 10.0, -14.0)
			if _rute.is_empty():
				_hilang()


func _hadap(gerak: Vector2) -> void:
	if absf(gerak.x) > absf(gerak.y):
		_baris_arah = 1
		_sprite.flip_h = gerak.x > 0.0
	else:
		_baris_arah = 0 if gerak.y > 0.0 else 2
		_sprite.flip_h = false


func _hilang() -> void:
	set_process(false)
	var tw: Tween = create_tween()
	tw.tween_property(self, "modulate:a", 0.0, LAMA_PUDAR)
	tw.tween_callback(queue_free)
