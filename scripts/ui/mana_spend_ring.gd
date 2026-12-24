extends Control

var phase: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	visibility_changed.connect(_sync_process)
	_sync_process()

func _sync_process() -> void:
	set_process(is_visible_in_tree())
	if is_visible_in_tree():
		queue_redraw()

func _process(delta: float) -> void:
	phase = fmod(phase + delta * 5.2, TAU)
	queue_redraw()

func _draw() -> void:
	var center := size * 0.5
	var pulse := 0.5 + 0.5 * sin(phase)
	var radius := minf(size.x, size.y) * (0.43 + pulse * 0.03)
	if radius < 3.0:
		return
	draw_arc(center, radius, 0.0, TAU, 36, Color(0.72, 0.40, 0.06, 0.55 + pulse * 0.25), 5.0, true)
	draw_arc(center, radius, 0.0, TAU, 36, Color(1.0, 0.90, 0.52, 0.85 + pulse * 0.15), 2.3, true)
	for i in range(4):
		var dir := Vector2.from_angle(TAU * float(i) / 4.0 + phase * 0.25)
		var ortho := dir.orthogonal()
		var p := center + dir * radius
		draw_colored_polygon(
			PackedVector2Array([p + dir * 3.4, p + ortho * 2.2, p - dir * 2.4, p - ortho * 2.2]),
			Color(1.0, 0.96, 0.75, 0.95)
		)
