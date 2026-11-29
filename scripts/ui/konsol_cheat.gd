extends CanvasLayer
## Konsol cheat untuk uji (ikut ke beta). Buka/tutup: tombol ` (backtick) atau F1. Dipasang HUD.
## Tombol cepat + kolom perintah. Ketik "bantuan" untuk daftar perintah.

const LAYER_KONSOL: int = 30
const LANGKAH_UANG: int = 100000
const LANGKAH_PERCAYA: float = 10.0
const BANTUAN: String = """Perintah:
  uang <n>        tambah Kas & Anggaran (negatif = kurangi)
  kas <n>         tambah/kurangi Kas Operasional
  anggaran <n>    tambah/kurangi Anggaran Pembangunan
  percaya <n>     tambah/kurangi kepercayaan
  balai           naik 1 level Balai Desa (gratis)
  kalah           langsung Game Over
  misi <jenis>    selokan|maling|gaduh|atap|makan|kebakaran
  massa <n>       tambah warga protes
  jam <0-23>      lompat ke jam tertentu"""

var _panel: PanelContainer
var _isian: LineEdit
var _log: Label


func _ready() -> void:
	layer = LAYER_KONSOL
	_panel = PanelContainer.new()
	var g: StyleBoxFlat = StyleBoxFlat.new()
	g.bg_color = Color(0.06, 0.05, 0.08, 0.92)
	g.border_color = Color("ffd27a")
	g.set_border_width_all(2)
	g.set_content_margin_all(10)
	_panel.add_theme_stylebox_override("panel", g)
	_panel.position = Vector2(16, 160)
	_panel.custom_minimum_size = Vector2(430, 0)
	_panel.visible = false
	add_child(_panel)
	var kol: VBoxContainer = VBoxContainer.new()
	kol.add_theme_constant_override("separation", 6)
	_panel.add_child(kol)
	kol.add_child(_label("CHEAT (` / F1)", 14, Color("ffd27a")))
	var tombol: Array = [
		["+100rb", func() -> void: GameState.cheat_uang(LANGKAH_UANG, LANGKAH_UANG)],
		["−100rb", func() -> void: GameState.cheat_uang(-LANGKAH_UANG, -LANGKAH_UANG)],
		["+10 Percaya", func() -> void: GameState.cheat_kepercayaan(LANGKAH_PERCAYA)],
		["−10 Percaya", func() -> void: GameState.cheat_kepercayaan(-LANGKAH_PERCAYA)],
		["Naik Balai", func() -> void: GameState.cheat_naik_balai()],
		["Kalah", func() -> void: GameState.kalah(tr("[Cheat] Kalah dipaksa dari konsol."))],
	]
	var grid: GridContainer = GridContainer.new()
	grid.columns = 3
	kol.add_child(grid)
	for t: Array in tombol:
		var b: Button = Button.new()
		b.text = t[0]
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(134, 30)
		b.pressed.connect(t[1])
		grid.add_child(b)
	_isian = LineEdit.new()
	_isian.placeholder_text = "bantuan"
	_isian.text_submitted.connect(_jalankan)
	kol.add_child(_isian)
	_log = _label("", 12, Color(0.85, 0.95, 0.8))
	_log.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	kol.add_child(_log)


func _input(event: InputEvent) -> void:
	var k: InputEventKey = event as InputEventKey
	if not k or not k.pressed or k.echo:
		return
	if k.physical_keycode == KEY_QUOTELEFT or k.physical_keycode == KEY_F1:
		_panel.visible = not _panel.visible
		if _panel.visible:
			_isian.grab_focus.call_deferred()
		else:
			_isian.release_focus()
		get_viewport().set_input_as_handled()


func _jalankan(teks: String) -> void:
	_isian.clear()
	var bagian: PackedStringArray = teks.strip_edges().to_lower().split(" ", false)
	if bagian.is_empty():
		return
	var arg: String = bagian[1] if bagian.size() > 1 else ""
	match bagian[0]:
		"bantuan", "help":
			_log.text = BANTUAN
			return
		"uang":
			GameState.cheat_uang(int(arg), int(arg))
		"kas":
			GameState.cheat_uang(int(arg), 0)
		"anggaran":
			GameState.cheat_uang(0, int(arg))
		"percaya":
			GameState.cheat_kepercayaan(float(arg))
		"balai":
			GameState.cheat_naik_balai()
		"kalah", "lose":
			GameState.kalah(tr("[Cheat] Kalah dipaksa dari konsol."))
		"misi":
			if GameState.buat_misi(arg) == null:
				_log.text = "Jenis misi tidak dikenal: %s" % arg
				return
		"massa":
			GameState._ubah_massa(float(arg))
		"jam":
			GameState.menit = clampf(float(arg), 0.0, 23.0) * 60.0
			GameState.waktu_berubah.emit()
		_:
			_log.text = "Perintah tidak dikenal. Ketik: bantuan"
			return
	_log.text = "OK: %s" % teks


func _label(teks: String, ukuran: int, warna: Color) -> Label:
	var l: Label = Label.new()
	l.text = teks
	l.add_theme_font_size_override("font_size", ukuran)
	l.add_theme_color_override("font_color", warna)
	return l
