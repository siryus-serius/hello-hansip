extends Node2D
## HUD: tanda "!" di atas maling yang sedang mencuri,
## atau panah merah di tepi layar kalau malingnya di luar layar.

var main: Node2D


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if main == null or main.maling_layer == null:
		return
	var vp := get_viewport_rect().size
	var center := vp / 2
	var margin := 40.0
	var inside := Rect2(Vector2(margin, margin), vp - Vector2(margin, margin) * 2)
	for m in main.maling_layer.get_children():
		if m.is_caught or not m.is_stealing():
			continue
		var sp: Vector2 = m.get_global_transform_with_canvas().origin
		if inside.has_point(sp):
			draw_string(ThemeDB.fallback_font, sp + Vector2(-6, -32), "!",
				HORIZONTAL_ALIGNMENT_LEFT, -1, 32, Color(1, 0.25, 0.25))
			continue
		var dir := (sp - center).normalized()
		var tx := INF if absf(dir.x) < 0.001 else (center.x - margin) / absf(dir.x)
		var ty := INF if absf(dir.y) < 0.001 else (center.y - margin) / absf(dir.y)
		var p := center + dir * minf(tx, ty)
		var side := dir.orthogonal()
		var pts := PackedVector2Array([p + dir * 18, p + side * 12 - dir * 6, p - side * 12 - dir * 6])
		draw_colored_polygon(pts, Color(1, 0.2, 0.2))
