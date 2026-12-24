@tool
extends Control
## Subtle animated antimagic ward field hugging the card rim (pure 2D _draw(), lightweight 60fps).
var t: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = Vector2(-5, -5)
	size = Vector2(210, 210)

func _process(delta: float) -> void:
	if not visible or Engine.is_editor_hint():
		return
	t += delta
	queue_redraw()

func _draw() -> void:
	var pulse: float = 0.5 + 0.5 * sin(t * 2.4)
	var a_outer: float = 0.22 + pulse * 0.22
	var a_inner: float = 0.34 + pulse * 0.26
	var outer := Rect2(Vector2(2, 2), size - Vector2(4, 4))
	var inner := Rect2(Vector2(5, 5), size - Vector2(10, 10))
	draw_rect(outer, Color(0.46, 0.78, 1.0, a_outer), false, 3.0)
	draw_rect(inner, Color(0.76, 0.94, 1.0, a_inner), false, 1.5)
	# Subtle drifting arcane corner glints
	var pts := [
		Vector2(5, 5), Vector2(size.x - 5, 5),
		Vector2(size.x - 5, size.y - 5), Vector2(5, size.y - 5),
	]
	for i in range(4):
		var p_glow: float = 0.4 + 0.6 * sin(t * 2.8 + float(i) * 1.57)
		draw_circle(pts[i], 3.2, Color(0.78, 0.94, 1.0, p_glow * 0.65))
	# Tiny orbiting ward shimmer dot along top/bottom rim
	var scan: float = fposmod(t * 0.28, 1.0)
	var bx: float = lerpf(16.0, size.x - 16.0, scan)
	draw_circle(Vector2(bx, 4.0), 2.4, Color(0.86, 0.98, 1.0, 0.55 * sin(scan * PI)))
	draw_circle(Vector2(size.x - bx, size.y - 4.0), 2.4, Color(0.86, 0.98, 1.0, 0.55 * sin(scan * PI)))
