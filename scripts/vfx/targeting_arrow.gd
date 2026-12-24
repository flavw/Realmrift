extends Control
## Curved glowing Bezier targeting arrow drawn from attacker/origin to mouse cursor (pure 2D _draw()).
var active: bool = false
var start_pos: Vector2 = Vector2.ZERO
var arrow_color: Color = Color("ffe08a")

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = false

func show_from(origin: Vector2, color: Color = Color("ffe08a")) -> void:
	start_pos = origin
	arrow_color = color
	active = true
	visible = true
	queue_redraw()

func hide_arrow() -> void:
	active = false
	visible = false

func _process(_delta: float) -> void:
	if active:
		queue_redraw()

func _draw() -> void:
	if not active:
		return
	var end_pos: Vector2 = get_global_mouse_position()
	if start_pos.distance_to(end_pos) < 28.0:
		return
	var mid: Vector2 = (start_pos + end_pos) * 0.5
	var ctrl: Vector2 = mid + Vector2(0.0, -clampf(start_pos.distance_to(end_pos) * 0.28, 40.0, 140.0))
	var pts := PackedVector2Array()
	var steps: int = 20
	for i in range(steps + 1):
		var t: float = float(i) / float(steps)
		var omt: float = 1.0 - t
		var p: Vector2 = omt * omt * start_pos + 2.0 * omt * t * ctrl + t * t * end_pos
		pts.append(p)
	# Outer soft glow + crisp inner line
	draw_polyline(pts, Color(arrow_color.r, arrow_color.g, arrow_color.b, 0.34), 10.0, true)
	draw_polyline(pts, Color(arrow_color.r, arrow_color.g, arrow_color.b, 0.92), 3.6, true)
	# Crisp arrowhead aligned to final curve tangent
	var dir: Vector2 = (pts[steps] - pts[steps - 1]).normalized()
	var perp := Vector2(-dir.y, dir.x)
	var head := PackedVector2Array([
		end_pos + dir * 6.0,
		end_pos - dir * 16.0 + perp * 11.0,
		end_pos - dir * 11.0,
		end_pos - dir * 16.0 - perp * 11.0,
	])
	draw_colored_polygon(head, Color(arrow_color.r, arrow_color.g, arrow_color.b, 0.96))
	draw_circle(start_pos, 6.0, Color(arrow_color.r, arrow_color.g, arrow_color.b, 0.85))
