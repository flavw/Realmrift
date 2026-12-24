extends Button

func _ready() -> void:
	mouse_entered.connect(queue_redraw)
	mouse_exited.connect(queue_redraw)
	focus_entered.connect(queue_redraw)
	focus_exited.connect(queue_redraw)

func _draw() -> void:
	var active := is_hovered() or has_focus()
	var gold := Color("f0d596") if active else Color("998055")
	gold.a = 0.95 if active else 0.58
	if active:
		draw_line(Vector2(14, 2), Vector2(size.x - 14, 2), Color(1.0, 0.93, 0.72, 0.35), 1.5, true)
	var y := size.y * 0.5
	for x: float in [13.0, size.x - 13.0]:
		var d := 4.5 if active else 3.6
		draw_colored_polygon(
			PackedVector2Array([Vector2(x, y - d), Vector2(x + d * 0.8, y), Vector2(x, y + d), Vector2(x - d * 0.8, y)]),
			gold
		)
	var inset := 5.0
	var arm := 11.0
	for corner: Vector2 in [Vector2(inset, inset), Vector2(size.x - inset, inset), Vector2(size.x - inset, size.y - inset), Vector2(inset, size.y - inset)]:
		var dx := arm if corner.x < size.x * 0.5 else -arm
		var dy := arm if corner.y < size.y * 0.5 else -arm
		draw_line(corner, corner + Vector2(dx, 0), gold, 1.2, true)
		draw_line(corner, corner + Vector2(0, dy), gold, 1.2, true)
