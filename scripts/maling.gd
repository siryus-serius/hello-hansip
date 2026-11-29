extends Node2D
## Maling: mendekati rumah, mencuri, lalu kabur ke tepi peta.
## Kabur lebih cepat kalau Pak Hansip mendekat atau kentongan dipukul.

signal escaped_with_loot(house_index: int)

enum State { MENDEKAT, MENCURI, KABUR }

const STEAL_DURATION := 5.0
const FLEE_RADIUS := 110.0

var state := State.MENDEKAT
var target_index := -1
var target_pos := Vector2.ZERO
var exit_pos := Vector2.ZERO
var map_size := Vector2(2400, 1600)
var speed_walk := 130.0
var speed_run := 230.0
var steal_time := 0.0
var has_loot := false
var is_caught := false
var player: Node2D


func is_stealing() -> bool:
	return state == State.MENCURI


func _process(delta: float) -> void:
	var near := player != null and position.distance_to(player.position) < FLEE_RADIUS
	match state:
		State.MENDEKAT:
			position = position.move_toward(target_pos, speed_walk * delta)
			if near:
				kabur()
			elif position.distance_to(target_pos) < 2.0:
				state = State.MENCURI
		State.MENCURI:
			steal_time += delta
			if near:
				kabur()
			elif steal_time >= STEAL_DURATION:
				has_loot = true
				kabur()
		State.KABUR:
			position = position.move_toward(exit_pos, speed_run * delta)
			if position.distance_to(exit_pos) < 2.0:
				if has_loot:
					escaped_with_loot.emit(target_index)
				queue_free()
	queue_redraw()


func kabur() -> void:
	if state == State.KABUR or is_caught:
		return
	state = State.KABUR
	var away := Vector2.ZERO
	if player:
		away = (position - player.position).normalized()
	var edges := [
		Vector2(position.x, -40),
		Vector2(position.x, map_size.y + 40),
		Vector2(-40, position.y),
		Vector2(map_size.x + 40, position.y),
	]
	var best_score := INF
	for e in edges:
		var to_edge: Vector2 = e - position
		var score := to_edge.length() - 500.0 * to_edge.normalized().dot(away)
		if score < best_score:
			best_score = score
			exit_pos = e


func tangkap() -> void:
	is_caught = true
	set_process(false)
	queue_free()


func _draw() -> void:
	draw_circle(Vector2.ZERO, 14, Color("1c1c1c"))
	draw_rect(Rect2(-14, -2, 28, 5), Color("d9d9d9"))   # kaus belang
	draw_circle(Vector2(-5, -7), 2.5, Color.WHITE)
	draw_circle(Vector2(5, -7), 2.5, Color.WHITE)
	if has_loot:
		draw_circle(Vector2(14, 8), 9, Color("8a6d3b"))   # karung curian
	if state == State.MENCURI:
		var w := 36.0
		draw_rect(Rect2(-w / 2, -28, w, 5), Color(0, 0, 0, 0.6))
		draw_rect(Rect2(-w / 2, -28, w * steal_time / STEAL_DURATION, 5), Color.RED)
