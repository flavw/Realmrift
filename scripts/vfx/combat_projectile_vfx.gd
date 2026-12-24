extends Control

const SpellVfx = preload("res://scripts/vfx/spell_vfx.gd")
const SKULL = preload("res://assets/ui/necrotic-icon.svg")

var kind := "cone"
var origin := Vector2.ZERO
var destination := Vector2.ZERO
var half_width := 100.0
var edge_left := Vector2.ZERO
var edge_right := Vector2.ZERO
var palette := "fire"
var _glow: Control
var progress := 0.0:
	set(value):
		progress = value
		queue_redraw()
		if is_instance_valid(_glow):
			_glow.queue_redraw()

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glow = Control.new()
	_glow.name = "AdditiveGlow"
	_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_glow.material = SpellVfx.additive_material()
	_glow.draw.connect(_draw_glow)
	add_child(_glow)

func configure_cone(source: Vector2, targets: Array, style: String) -> void:
	kind = "cone"
	origin = source
	palette = style
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	destination = Vector2.ZERO
	for rect: Rect2 in targets:
		destination += rect.get_center()
	destination /= maxi(1, targets.size())
	var bounds: Rect2 = targets[0]
	for rect: Rect2 in targets:
		bounds = bounds.merge(rect)
	var end_y: float = bounds.end.y if destination.y >= origin.y else bounds.position.y
	var left := INF
	var right := -INF
	for rect: Rect2 in targets:
		var offset_y: float = rect.get_center().y - origin.y
		var ratio: float = (end_y - origin.y) / offset_y if absf(offset_y) > 20.0 else 1.0
		left = minf(left, origin.x + (rect.get_center().x - rect.size.x * 0.4 - origin.x) * ratio)
		right = maxf(right, origin.x + (rect.get_center().x + rect.size.x * 0.4 - origin.x) * ratio)
	edge_left = Vector2(left, end_y)
	edge_right = Vector2(right, end_y)
	destination = (edge_left + edge_right) * 0.5
	half_width = edge_left.distance_to(edge_right) * 0.5
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func configure_arrow(source: Vector2, target: Vector2) -> void:
	kind = "arrow"
	origin = source
	destination = target
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func configure_bolt(source: Vector2, target: Vector2, style: String) -> void:
	kind = "bolt"
	origin = source
	destination = target
	palette = style
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	if kind == "arrow":
		_draw_arrow_base()
		return
	if kind == "bolt":
		_draw_bolt_base()
		return
	if origin.is_equal_approx(destination):
		return
	var fade: float = sin(progress * PI)
	var reach := minf(1.0, progress / 0.44)
	if reach < 0.02 or fade < 0.01:
		return
	var base_col := Color(0.14, 0.05, 0.02) if palette == "fire" else (Color(0.05, 0.14, 0.04) if palette == "acid" else Color(0.08, 0.04, 0.13))
	var left: Vector2 = origin.lerp(edge_left, reach)
	var right: Vector2 = origin.lerp(edge_right, reach)
	if left.distance_to(right) > 2.0 and origin.distance_to(destination) > 2.0:
		draw_polygon(
			PackedVector2Array([origin, left, right]),
			PackedColorArray([Color(base_col, fade * 0.10), Color(base_col, fade * 0.24), Color(base_col, fade * 0.24)])
		)

func _draw_glow() -> void:
	if kind == "arrow":
		_draw_arrow_glow()
		return
	if kind == "bolt":
		_draw_bolt_glow()
		return
	if origin.is_equal_approx(destination):
		return
	var color := Color("ff5c16") if palette == "fire" else (Color("8cf22e") if palette == "acid" else Color("4cd484"))
	var core := Color("fff2ad") if palette == "fire" else (Color("e8ff9e") if palette == "acid" else Color("c78cff"))
	var fade: float = sin(progress * PI)
	var reach := minf(1.0, progress / 0.44)
	if reach < 0.02 or fade < 0.01:
		return
	var direction: Vector2 = (destination - origin).normalized()
	var normal := direction.orthogonal()
	_glow.draw_circle(origin, 22.0 * fade + 4.0, Color(core, fade * 0.55))
	for layer in range(5):
		var layer_scale: float = 1.0 - float(layer) * 0.15
		var left: Vector2 = origin.lerp(destination.lerp(edge_left, layer_scale), reach)
		var right: Vector2 = origin.lerp(destination.lerp(edge_right, layer_scale), reach)
		if left.distance_to(right) < 2.0:
			continue
		var points := PackedVector2Array([origin, left, right])
		var tint: Color = color.lerp(core, float(layer) / 5.0)
		var alpha: float = fade * (0.09 + float(layer) * 0.035)
		_glow.draw_polygon(points, PackedColorArray([Color(tint, alpha * 0.35), Color(tint, alpha), Color(tint, alpha)]))
	for i in range(42):
		var travel: float = fmod(progress * 1.85 + float(i) * 0.137, 1.0) * reach
		var lane: float = sin(float(i) * 12.9898)
		var center := origin.lerp(edge_left.lerp(edge_right, (lane + 1.0) * 0.5), travel)
		var radius: float = (5.5 + float(i % 5) * 3.2) * (0.35 + travel) * fade
		if radius < 1.2:
			continue
		if palette == "fire":
			var tongue := PackedVector2Array([
				center - normal * radius,
				center + direction * (radius * 2.8),
				center + normal * radius,
				center - direction * radius
			])
			_glow.draw_colored_polygon(tongue, Color(color.lerp(core, float(i % 3) * 0.38), fade * 0.62))
		else:
			_glow.draw_circle(center, radius, Color(color, fade * 0.30))
			_glow.draw_arc(center, radius, 0.0, TAU, 14, Color(core if i % 3 == 0 else color, fade * 0.72), 1.8, true)

func _draw_bolt_base() -> void:
	if palette == "radiant" or progress >= 0.74:
		return
	var travel := clampf(progress / 0.74, 0.0, 1.0)
	var head := origin.lerp(destination, travel * travel)
	var tail := origin.lerp(destination, maxf(0.0, travel * travel - 0.22))
	if not head.is_equal_approx(tail):
		draw_line(tail, head, Color(0.06, 0.02, 0.11, 0.58), 18.0, true)
	draw_circle(head, 23.0, Color("0b2418"), true, -1.0, true)
	draw_texture_rect(SKULL, Rect2(head - Vector2(36, 39), Vector2(72, 72)), false, Color(0.54, 1.0, 0.62))

func _draw_bolt_glow() -> void:
	var radiant: bool = palette == "radiant"
	var aura := Color("ffcb57") if radiant else Color("9854f5")
	var core := Color("fffbe6") if radiant else Color("6ef5b8")
	var travel := clampf(progress / 0.74, 0.0, 1.0)
	var u := travel * travel
	var head := origin.lerp(destination, u)
	var dir: Vector2 = (destination - origin).normalized()
	if dir.is_zero_approx():
		dir = Vector2.RIGHT
	var ortho := dir.orthogonal()
	if progress < 0.74:
		if radiant:
			for index in range(8, 0, -1):
				var t0 := maxf(0.0, travel - float(index) * 0.035)
				var pos := origin.lerp(destination, t0 * t0)
				var w := 1.0 - float(index) / 9.0
				_glow.draw_circle(pos, 11.0 + w * 14.0, Color(aura, 0.14 + w * 0.22))
			_glow.draw_circle(head, 32.0, Color(aura, 0.36))
			_glow.draw_colored_polygon(
				PackedVector2Array([head + dir * 29.0, head + ortho * 11.5, head - dir * 32.0, head - ortho * 11.5]),
				Color(core, 0.96)
			)
		else:
			# Double-helix necrotic soul ribbons trailing the skull orb
			for strand: float in [-1.0, 1.0]:
				var pts := PackedVector2Array()
				for step in range(9):
					var su := maxf(0.0, u - 0.24 * float(8 - step) / 8.0)
					var wave: float = sin(su * 18.0 + progress * 15.0) * 13.0 * strand
					pts.append(origin.lerp(destination, su) + ortho * wave)
				if pts.size() >= 2:
					var col := aura if strand < 0.0 else core
					_glow.draw_polyline(pts, Color(col, 0.52), 7.5, true)
					_glow.draw_polyline(pts, Color(col.lightened(0.35), 0.88), 2.4, true)
			_glow.draw_circle(head, 30.0, Color(core, 0.28))
	else:
		var burst: float = (progress - 0.74) / 0.26
		var fade := 1.0 - burst
		_glow.draw_circle(destination, 44.0 * fade + 6.0, Color(aura, fade * 0.34))
		_glow.draw_arc(destination, 14.0 + 68.0 * burst, 0.0, TAU, 40, Color(core, fade * 0.9), 3.2, true)
		for index in range(8):
			var ray := Vector2.from_angle(TAU * float(index) / 8.0 + burst * 0.3)
			_glow.draw_line(destination + ray * (16.0 + 24.0 * burst), destination + ray * (34.0 + 54.0 * burst), Color(core if index % 2 == 0 else aura, fade * 0.85), 2.6, true)

func _draw_arrow_base() -> void:
	if origin.is_equal_approx(destination):
		return
	var direction: Vector2 = (destination - origin).normalized()
	var normal := direction.orthogonal()
	var travel := minf(1.0, progress / 0.76)
	var head := origin.lerp(destination, travel)
	var fade := 1.0 if progress < 0.76 else (1.0 - progress) / 0.24
	if fade <= 0.01:
		return
	draw_line(head - direction * 72.0, head - direction * 12.0, Color(0.14, 0.09, 0.06, fade), 7.5, true)
	draw_line(head - direction * 72.0, head - direction * 12.0, Color(0.84, 0.68, 0.40, fade), 3.2, true)
	draw_colored_polygon(
		PackedVector2Array([head, head - direction * 23.0 + normal * 7.5, head - direction * 17.0, head - direction * 23.0 - normal * 7.5]),
		Color(0.88, 0.95, 1.0, fade)
	)
	for sign_value in [-1.0, 1.0]:
		draw_colored_polygon(
			PackedVector2Array([
				head - direction * 58.0,
				head - direction * 74.0 + normal * (sign_value * 9.5),
				head - direction * 82.0 + normal * (sign_value * 7.5),
				head - direction * 70.0
			]),
			Color(0.72, 0.46, 0.82, fade)
		)

func _draw_arrow_glow() -> void:
	if origin.is_equal_approx(destination):
		return
	var direction: Vector2 = (destination - origin).normalized()
	var travel := minf(1.0, progress / 0.76)
	var head := origin.lerp(destination, travel)
	var fade := 1.0 if progress < 0.76 else (1.0 - progress) / 0.24
	if fade > 0.01:
		_glow.draw_line(head - direction * 150.0, head, Color(0.95, 0.80, 0.52, fade * 0.28), 10.0, true)
		_glow.draw_line(head - direction * 95.0, head, Color(1.0, 0.94, 0.76, fade * 0.55), 3.0, true)
		_glow.draw_circle(head - direction * 4.0, 9.0, Color(0.90, 0.96, 1.0, fade * 0.45))
	if progress >= 0.74:
		var burst: float = clampf((progress - 0.74) / 0.26, 0.0, 1.0)
		var b_fade := 1.0 - burst
		_glow.draw_arc(destination, 10.0 + burst * 36.0, 0.0, TAU, 28, Color(1.0, 0.88, 0.58, b_fade * 0.8), 2.5, true)
		for i in range(10):
			var ray := Vector2.from_angle(TAU * float(i) / 10.0)
			_glow.draw_line(destination + ray * (burst * 10.0), destination + ray * (12.0 + burst * 36.0), Color(1.0, 0.90, 0.62, b_fade), 3.0, true)
