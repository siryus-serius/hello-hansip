extends Node2D
## Hello Hansip — prototipe top-down ronda malam (Godot 4).
## Jaga kampung dari jam 22:00 sampai subuh (05:00). Tangkap maling,
## pukul kentongan di pos ronda, jangan sampai 3 rumah kecurian.

const PlayerScript := preload("res://scripts/player.gd")
const MalingScript := preload("res://scripts/maling.gd")
const IndicatorScript := preload("res://scripts/indicator.gd")

const MAP_SIZE := Vector2(2400, 1600)
const ROAD_W := 80.0
const ROADS_X := [400.0, 1200.0, 2000.0]
const ROADS_Y := [400.0, 800.0, 1200.0]
const HOUSE_SIZE := Vector2(140, 100)
const HOUSE_XS := [120.0, 600.0, 900.0, 1450.0, 1750.0, 2150.0]
const HOUSE_YS := [180.0, 600.0, 1000.0, 1400.0]
const POS_RONDA := Rect2(1250, 850, 120, 90)

const START_HOUR := 22
const NIGHT_MINUTES := 420.0          # 22:00 -> 05:00
const REAL_SECONDS_PER_MINUTE := 0.5  # 1 malam = 3,5 menit nyata
const MAX_ROBBED := 3
const MAX_MALING := 6
const CATCH_RADIUS := 70.0
const KENTONGAN_RADIUS := 140.0
const KENTONGAN_COOLDOWN := 20.0

var houses: Array[Rect2] = []
var robbed_houses: Array[bool] = []
var player: CharacterBody2D
var maling_layer: Node2D
var hud_label: Label
var msg_label: Label
var center_label: Label

var game_minutes := 0.0
var caught := 0
var robbed := 0
var spawn_timer := 4.0
var kentongan_cd := 0.0
var msg_time := 0.0
var game_over := false
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	rng.randomize()
	_setup_input()
	_build_houses()
	_build_world()
	_build_hud()
	_show_msg("Jam 22:00. Selamat bertugas, Pak Hansip! Jaga kampung sampai subuh.", 4.0)


# ---------------------------------------------------------------- setup

func _setup_input() -> void:
	_add_keys("gerak_kiri", [KEY_A, KEY_LEFT])
	_add_keys("gerak_kanan", [KEY_D, KEY_RIGHT])
	_add_keys("gerak_atas", [KEY_W, KEY_UP])
	_add_keys("gerak_bawah", [KEY_S, KEY_DOWN])
	_add_keys("lari", [KEY_SHIFT])
	_add_keys("tangkap", [KEY_SPACE])
	_add_keys("kentongan", [KEY_E])
	_add_keys("ulang", [KEY_R])


func _add_keys(action: String, keys: Array) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action)
	for k in keys:
		var ev := InputEventKey.new()
		ev.physical_keycode = k
		InputMap.action_add_event(action, ev)


func _build_houses() -> void:
	for y in HOUSE_YS:
		for x in HOUSE_XS:
			var r := Rect2(Vector2(x, y) - HOUSE_SIZE / 2, HOUSE_SIZE)
			houses.append(r)
			robbed_houses.append(false)
			var body := StaticBody2D.new()
			var col := CollisionShape2D.new()
			var shape := RectangleShape2D.new()
			shape.size = HOUSE_SIZE
			col.shape = shape
			body.position = r.get_center()
			body.add_child(col)
			add_child(body)


func _build_world() -> void:
	var night := CanvasModulate.new()
	night.color = Color(0.12, 0.13, 0.28)
	add_child(night)

	# Lampu jalan di setiap perempatan
	var lamp_tex := make_light_texture(256)
	for x in ROADS_X:
		for y in ROADS_Y:
			var lamp := PointLight2D.new()
			lamp.texture = lamp_tex
			lamp.position = Vector2(x, y)
			lamp.color = Color(1.0, 0.85, 0.55)
			lamp.energy = 0.9
			add_child(lamp)

	# Lampu petromaks di pos ronda
	var pos_lamp := PointLight2D.new()
	pos_lamp.texture = make_light_texture(320)
	pos_lamp.position = POS_RONDA.get_center()
	pos_lamp.color = Color(1.0, 0.75, 0.4)
	add_child(pos_lamp)

	maling_layer = Node2D.new()
	add_child(maling_layer)

	player = PlayerScript.new()
	player.position = POS_RONDA.get_center() + Vector2(0, 80)
	player.bounds = Rect2(Vector2.ZERO, MAP_SIZE)
	add_child(player)

	var senter := PointLight2D.new()
	senter.texture = make_light_texture(512)
	senter.color = Color(1.0, 1.0, 0.85)
	senter.energy = 1.1
	player.add_child(senter)

	var cam := Camera2D.new()
	cam.limit_left = 0
	cam.limit_top = 0
	cam.limit_right = int(MAP_SIZE.x)
	cam.limit_bottom = int(MAP_SIZE.y)
	cam.position_smoothing_enabled = true
	player.add_child(cam)
	cam.make_current()


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var indicator := IndicatorScript.new()
	indicator.main = self
	layer.add_child(indicator)

	hud_label = _make_label(20)
	hud_label.position = Vector2(16, 12)
	layer.add_child(hud_label)

	msg_label = _make_label(22)
	msg_label.position = Vector2(0, 650)
	msg_label.size = Vector2(1280, 40)
	msg_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layer.add_child(msg_label)

	var help := _make_label(15)
	help.text = "WASD/Panah: jalan  |  Shift: lari  |  Spasi: tangkap  |  E: kentongan (di pos ronda)"
	help.position = Vector2(0, 694)
	help.size = Vector2(1270, 24)
	help.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	help.modulate = Color(1, 1, 1, 0.7)
	layer.add_child(help)

	center_label = _make_label(34)
	center_label.position = Vector2.ZERO
	center_label.size = Vector2(1280, 720)
	center_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	center_label.visible = false
	layer.add_child(center_label)


func _make_label(font_size: int) -> Label:
	var l := Label.new()
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 6)
	return l


func make_light_texture(size: int) -> GradientTexture2D:
	var g := Gradient.new()
	g.set_color(0, Color(1, 1, 1, 1))
	g.set_color(1, Color(1, 1, 1, 0))
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(1.0, 0.5)
	t.width = size
	t.height = size
	return t


# ---------------------------------------------------------------- loop

func _process(delta: float) -> void:
	if game_over:
		if Input.is_action_just_pressed("ulang"):
			get_tree().reload_current_scene()
		return

	game_minutes += delta / REAL_SECONDS_PER_MINUTE
	if game_minutes >= NIGHT_MINUTES:
		_end_game(true)
		return

	kentongan_cd = maxf(kentongan_cd - delta, 0.0)
	_update_spawning(delta)

	if Input.is_action_just_pressed("tangkap"):
		_try_catch()
	if Input.is_action_just_pressed("kentongan"):
		_try_kentongan()

	if msg_time > 0.0:
		msg_time -= delta
		if msg_time <= 0.0:
			msg_label.text = ""
	_update_hud()


func _update_spawning(delta: float) -> void:
	spawn_timer -= delta
	if spawn_timer > 0.0:
		return
	var progress := game_minutes / NIGHT_MINUTES
	spawn_timer = lerpf(8.0, 3.0, progress) + rng.randf_range(-1.0, 1.0)
	if maling_layer.get_child_count() >= MAX_MALING:
		return
	var target := _pick_target_house()
	if target < 0:
		return
	var m = MalingScript.new()
	m.position = _random_edge_point()
	m.player = player
	m.map_size = MAP_SIZE
	m.target_index = target
	m.target_pos = _door_pos(target)
	m.speed_walk = lerpf(110.0, 160.0, progress)
	m.escaped_with_loot.connect(_on_maling_escaped)
	maling_layer.add_child(m)


func _pick_target_house() -> int:
	var taken := {}
	for m in maling_layer.get_children():
		taken[m.target_index] = true
	var options: Array[int] = []
	for i in houses.size():
		if not robbed_houses[i] and not taken.has(i):
			options.append(i)
	if options.is_empty():
		return -1
	return options[rng.randi_range(0, options.size() - 1)]


func _door_pos(i: int) -> Vector2:
	var r := houses[i]
	return Vector2(r.get_center().x, r.end.y + 16)


func _random_edge_point() -> Vector2:
	var p := Vector2.ZERO
	match rng.randi_range(0, 3):
		0:
			p = Vector2(rng.randf_range(0, MAP_SIZE.x), -30)
		1:
			p = Vector2(rng.randf_range(0, MAP_SIZE.x), MAP_SIZE.y + 30)
		2:
			p = Vector2(-30, rng.randf_range(0, MAP_SIZE.y))
		_:
			p = Vector2(MAP_SIZE.x + 30, rng.randf_range(0, MAP_SIZE.y))
	return p


# ---------------------------------------------------------------- aksi

func _try_catch() -> void:
	player.shout()
	var got := 0
	var recovered := 0
	for m in maling_layer.get_children():
		if m.is_caught:
			continue
		if m.position.distance_to(player.position) <= CATCH_RADIUS:
			got += 1
			if m.has_loot:
				recovered += 1
			m.tangkap()
	if got == 0:
		return
	caught += got
	var text := "Maling tertangkap! Digiring ke pos ronda."
	if recovered > 0:
		text += " Barang curian kembali ke warga."
	_show_msg(text, 2.5)


func _try_kentongan() -> void:
	if player.position.distance_to(POS_RONDA.get_center()) > KENTONGAN_RADIUS:
		_show_msg("Kentongan ada di pos ronda.", 1.5)
		return
	if kentongan_cd > 0.0:
		_show_msg("Tangan masih pegal... tunggu %d detik." % ceili(kentongan_cd), 1.5)
		return
	kentongan_cd = KENTONGAN_COOLDOWN
	spawn_timer += 5.0
	for m in maling_layer.get_children():
		m.kabur()
	player.shout()
	_show_msg("TONG! TONG! TONG! Maling lari tunggang langgang!", 3.0)


func _on_maling_escaped(house_index: int) -> void:
	if game_over:
		return
	robbed += 1
	robbed_houses[house_index] = true
	queue_redraw()
	_show_msg("Waduh! Rumah warga kecurian (%d/%d)." % [robbed, MAX_ROBBED], 3.0)
	if robbed >= MAX_ROBBED:
		_end_game(false)


func _end_game(win: bool) -> void:
	game_over = true
	for m in maling_layer.get_children():
		m.set_process(false)
	player.set_physics_process(false)
	msg_label.text = ""
	if win:
		center_label.text = "SUBUH TIBA!\nKampung aman terkendali.\n\nMaling tertangkap: %d\nRumah kecurian: %d\n\nTekan R untuk ronda lagi" % [caught, robbed]
	else:
		center_label.text = "KAMPUNG KEBOBOLAN!\nPak RT kecewa berat...\n\nMaling tertangkap: %d\n\nTekan R untuk coba lagi" % caught
	center_label.visible = true


func _show_msg(text: String, duration: float) -> void:
	msg_label.text = text
	msg_time = duration


func _update_hud() -> void:
	var total := int(game_minutes)
	var hour := (START_HOUR + total / 60) % 24
	var minute := total % 60
	var kent := "SIAP" if kentongan_cd <= 0.0 else "%ds" % ceili(kentongan_cd)
	hud_label.text = "Jam %02d:%02d   Tertangkap: %d   Kecurian: %d/%d\nStamina: %d%%   Kentongan: %s" % [
		hour, minute, caught, robbed, MAX_ROBBED, int(player.stamina), kent]


# ---------------------------------------------------------------- gambar peta

func _draw() -> void:
	var road := Color("5b5b5b")
	var stripe := Color("d8d8a0")
	draw_rect(Rect2(Vector2.ZERO, MAP_SIZE), Color("2f5a2a"))
	for x in ROADS_X:
		draw_rect(Rect2(x - ROAD_W / 2, 0, ROAD_W, MAP_SIZE.y), road)
	for y in ROADS_Y:
		draw_rect(Rect2(0, y - ROAD_W / 2, MAP_SIZE.x, ROAD_W), road)
	for x in ROADS_X:
		var yy := 0.0
		while yy < MAP_SIZE.y:
			draw_line(Vector2(x, yy), Vector2(x, yy + 30), stripe, 3)
			yy += 60
	for y in ROADS_Y:
		var xx := 0.0
		while xx < MAP_SIZE.x:
			draw_line(Vector2(xx, y), Vector2(xx + 30, y), stripe, 3)
			xx += 60

	for i in houses.size():
		var r := houses[i]
		var wall: Color = Color("6b4a3a") if robbed_houses[i] else Color("c9a27a")
		draw_rect(r, wall)
		draw_rect(r.grow(-12), Color("8b2e1f"))
		var cy := r.get_center().y
		draw_line(Vector2(r.position.x + 12, cy), Vector2(r.end.x - 12, cy), Color("5e1d13"), 3)
		draw_rect(Rect2(r.get_center().x - 12, r.end.y - 8, 24, 8), Color("3d2817"))
		if robbed_houses[i]:
			draw_line(r.position + Vector2(20, 20), r.end - Vector2(20, 20), Color.RED, 5)
			draw_line(Vector2(r.end.x - 20, r.position.y + 20), Vector2(r.position.x + 20, r.end.y - 20), Color.RED, 5)

	draw_rect(POS_RONDA, Color("a07840"))
	draw_rect(POS_RONDA.grow(-10), Color("d4b483"))
	draw_rect(Rect2(POS_RONDA.position + Vector2(POS_RONDA.size.x - 24, 12), Vector2(12, 40)), Color("6b3e1e"))
	draw_string(ThemeDB.fallback_font, POS_RONDA.position + Vector2(10, POS_RONDA.size.y - 14),
		"POS RONDA", HORIZONTAL_ALIGNMENT_LEFT, -1, 16, Color.BLACK)
