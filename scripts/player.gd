extends CharacterBody2D
## Pak Hansip: jalan, lari (pakai stamina), teriak "Hei, berhenti!".

const SPEED := 240.0
const SPRINT_SPEED := 390.0
const SHOUT_DURATION := 0.4

var stamina := 100.0
var facing := Vector2.DOWN
var shout_time := 0.0
var bounds := Rect2(0, 0, 2400, 1600)


func _ready() -> void:
	motion_mode = CharacterBody2D.MOTION_MODE_FLOATING
	var col := CollisionShape2D.new()
	var circle := CircleShape2D.new()
	circle.radius = 14.0
	col.shape = circle
	add_child(col)


func _physics_process(delta: float) -> void:
	var dir := Input.get_vector("gerak_kiri", "gerak_kanan", "gerak_atas", "gerak_bawah")
	var spd := SPEED
	if Input.is_action_pressed("lari") and dir != Vector2.ZERO and stamina > 0.0:
		spd = SPRINT_SPEED
		stamina = maxf(stamina - 30.0 * delta, 0.0)
	else:
		stamina = minf(stamina + 15.0 * delta, 100.0)
	if dir != Vector2.ZERO:
		facing = dir.normalized()
	velocity = dir * spd
	move_and_slide()
	position = position.clamp(bounds.position + Vector2(16, 16), bounds.end - Vector2(16, 16))
	shout_time = maxf(shout_time - delta, 0.0)
	queue_redraw()


func shout() -> void:
	shout_time = SHOUT_DURATION


func _draw() -> void:
	draw_circle(Vector2.ZERO, 16, Color("4b6b2f"))        # seragam hijau hansip
	draw_circle(Vector2.ZERO, 9, Color("2e4220"))         # topi
	draw_line(facing * 10, facing * 26, Color("ffe066"), 5)  # senter
	if shout_time > 0.0:
		var r := 20.0 + 70.0 * (1.0 - shout_time / SHOUT_DURATION)
		draw_arc(Vector2.ZERO, r, 0, TAU, 40, Color(1, 1, 0.4), 3)
