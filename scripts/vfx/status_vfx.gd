extends Control

const SpellVfx = preload("res://scripts/vfx/spell_vfx.gd")

var kind: String = ""
var amount: int = 0
var _glow: Control
var progress: float = 0.0:
	set(value):
		progress = clampf(value, 0.0, 1.0)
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

func configure(effect: String, rect: Rect2, value: int = 0) -> void:
	kind = effect
	amount = value
	position = rect.position
	size = rect.size
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	var fade: float = sin(progress * PI)
	if fade < 0.01 and kind != "destroy":
		return
	var center := size * 0.5
	var radius: float = minf(size.x, size.y) * 0.40

	match kind:
		"block":
			draw_rect(Rect2(Vector2.ZERO, size), Color(1.0, 0.85, 0.3, fade * 0.16))
			var c := center + Vector2(0, -10)
			var shield := PackedVector2Array([
				c + Vector2(-21, -24), c + Vector2(21, -24),
				c + Vector2(19, 9), c + Vector2(0, 27),
				c + Vector2(-19, 9), c + Vector2(-21, -24)
			])
			draw_colored_polygon(shield, Color(0.11, 0.18, 0.28, fade * 0.86))
		"roots":
			_draw_roots_base(fade)
		"shadow":
			_draw_shadow_base(fade, center, radius)
		"fortify":
			_draw_fortify_base(fade, center)
		"reconstruct":
			_draw_reconstruct_base(fade)
		"necrotic":
			draw_circle(center, radius * (0.65 + progress * 0.35), Color(0.06, 0.02, 0.11, fade * 0.46))
		"poison_apply", "poison_tick":
			for i in range(7):
				var ang := TAU * float(i) / 7.0 + float(i % 2) * 0.4
				var bpos := center + Vector2(cos(ang) * radius * 0.62, sin(ang) * radius * 0.36 - progress * 42.0)
				draw_circle(bpos, 6.5, Color(0.06, 0.16, 0.05, fade * 0.55))
		"bleed":
			for i in range(6):
				var dx := (float(i) / 5.0 - 0.5) * size.x * 0.55
				var dy := -18.0 + progress * (34.0 + float(i % 3) * 14.0)
				draw_circle(center + Vector2(dx, dy), 5.0, Color(0.28, 0.02, 0.05, fade * 0.65))
		"scythe":
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.22, 0.04, 0.05, fade * 0.24))
		"apple_pop":
			draw_circle(center, radius * (0.45 + progress * 0.45), Color(0.95, 0.28, 0.22, fade * 0.22))
		"whip_crack":
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.28, 0.08, 0.04, fade * 0.20))
		"bounce_return":
			draw_circle(center, radius * (0.65 - progress * 0.25), Color(0.25, 0.72, 0.92, fade * 0.24))
		"zombie_rise":
			draw_circle(center, radius * (0.6 + progress * 0.4), Color(0.16, 0.06, 0.22, fade * 0.34))
		"crypt_chains":
			draw_rect(Rect2(Vector2.ZERO, size), Color(0.05, 0.16, 0.18, fade * 0.30))

	_draw_amount_label(fade, center)

func _draw_roots_base(fade: float) -> void:
	var reach := minf(1.0, progress / 0.45)
	var bark := Color(0.17, 0.10, 0.05, fade * 0.92)
	var bark_light := Color(0.34, 0.21, 0.10, fade * 0.88)
	for v in range(4):
		var start_x := size.x * (0.14 + 0.24 * float(v))
		var pts := PackedVector2Array()
		for step in range(8):
			var u := (float(step) / 7.0) * reach
			var sway := sin(u * 6.5 + float(v) * 1.8) * (16.0 if v % 2 == 0 else -16.0)
			pts.append(Vector2(start_x + sway, size.y * (0.98 - u * 0.82)))
		if pts.size() >= 2:
			draw_polyline(pts, bark, 7.5, true)
			draw_polyline(pts, bark_light, 3.0, true)

func _draw_shadow_base(fade: float, center: Vector2, radius: float) -> void:
	for i in range(8):
		var ang := TAU * float(i) / 8.0 + progress * 3.4
		var p := center + Vector2(cos(ang), sin(ang) * 0.72) * radius * (0.45 + progress * 0.55)
		draw_circle(p, 20.0 * (1.1 - progress * 0.4), Color(0.04, 0.03, 0.09, fade * 0.55))

func _draw_fortify_base(fade: float, center: Vector2) -> void:
	var lock := ease(minf(1.0, progress / 0.35), 0.5)
	var inset := lerpf(-14.0, 5.0, lock)
	var iron := Color(0.16, 0.22, 0.30, fade * 0.88)
	for corner in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var cx := inset if corner.x < 0 else size.x - inset
		var cy := inset if corner.y < 0 else size.y - inset
		var p := Vector2(cx, cy)
		draw_line(p, p - Vector2(corner.x * 28.0, 0), iron, 7.0, true)
		draw_line(p, p - Vector2(0, corner.y * 28.0), iron, 7.0, true)
	var c := center + Vector2(0, -4)
	var crest := PackedVector2Array([
		c + Vector2(-18, -20), c + Vector2(18, -20),
		c + Vector2(16, 7), c + Vector2(0, 23),
		c + Vector2(-16, 7), c + Vector2(-18, -20)
	])
	draw_colored_polygon(crest, Color(0.15, 0.21, 0.29, fade * 0.78))

func _draw_reconstruct_base(fade: float) -> void:
	var build := minf(1.0, progress / 0.5)
	for row in range(3):
		var cols := 3
		for col in range(cols):
			var threshold := float(row * cols + col) / 9.0
			if build <= threshold:
				continue
			var local := clampf((build - threshold) * 4.0, 0.0, 1.0)
			var bw := size.x * 0.22
			var bh := 13.0
			var stagger := (bw * 0.45) if row % 2 == 1 else 0.0
			var bx := size.x * 0.14 + float(col) * (bw + 6.0) + stagger * 0.4
			var by := size.y * 0.78 - float(row) * (bh + 5.0) + (1.0 - local) * 12.0
			draw_rect(Rect2(Vector2(bx, by), Vector2(bw, bh)), Color(0.24, 0.19, 0.13, fade * local * 0.72))

func _draw_amount_label(fade: float, center: Vector2) -> void:
	if amount <= 0:
		return
	var text := ""
	var col := Color.WHITE
	if kind in ["fire", "holy_impact"]:
		text = "−%d" % amount
		col = Color(1.0, 0.93, 0.70, fade)
	elif kind in ["heal", "regeneration", "reconstruct"]:
		text = "+%d" % amount
		col = Color("8affbd")
	elif kind in ["poison_tick", "arcane_area", "necrotic", "bleed"]:
		text = "−%d" % amount
		col = Color("dba8ff") if kind == "necrotic" else (Color("ff7d8a") if kind == "bleed" else Color("ffd089"))
	else:
		text = "+%d" % amount
		col = Color("b6e6ff")
	col.a = fade
	var pos := center + Vector2(-14.0, -progress * 32.0)
	draw_string(ThemeDB.fallback_font, pos + Vector2(2, 2), text, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, Color(0.03, 0.04, 0.08, fade * 0.9))
	draw_string(ThemeDB.fallback_font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, 26, col)

func _draw_glow() -> void:
	var fade: float = sin(progress * PI)
	var center := size * 0.5
	var radius: float = minf(size.x, size.y) * 0.40

	match kind:
		"holy_impact":
			if fade >= 0.01:
				var gold := Color(1.0, 0.82, 0.34)
				var sun := Color(1.0, 0.97, 0.80)
				_glow.draw_circle(center, radius * 0.92, Color(gold, fade * 0.28))
				_glow.draw_arc(center, radius * (0.62 + progress * 0.52), 0.0, TAU, 44, Color(sun, fade * 0.92), 3.4, true)
				for i in range(8):
					var ray := Vector2.from_angle(TAU * float(i) / 8.0 + progress * 0.35)
					_glow.draw_line(center + ray * (radius * 0.3), center + ray * (radius * (0.85 + progress * 0.35)), Color(sun if i % 2 == 0 else gold, fade * 0.88), 2.6, true)
			return
		"block":
			_glow.draw_rect(Rect2(Vector2(2, 2), size - Vector2(4, 4)), Color(1.0, 0.86, 0.36, fade * 0.85), false, 5.0)
			var c := center + Vector2(0, -10)
			var shield := PackedVector2Array([
				c + Vector2(-21, -24), c + Vector2(21, -24),
				c + Vector2(19, 9), c + Vector2(0, 27),
				c + Vector2(-19, 9), c + Vector2(-21, -24)
			])
			_glow.draw_polyline(shield, Color(1.0, 0.92, 0.52, fade), 3.2, true)
			_glow.draw_arc(c, 28.0 + progress * 18.0, 0.0, TAU, 32, Color(1.0, 0.85, 0.38, fade * 0.55), 2.2, true)
			return
		"antimagic":
			_draw_antimagic_glow(center, radius)
			return
		"fire":
			_draw_fire_glow(fade, center)
			return
		"resonance":
			_draw_resonance_glow(fade, center, radius)
			return
		"destroy":
			_draw_destroy_glow(center, radius)
			return
		"scythe":
			_draw_scythe_glow(fade, center, radius)
			return
		"apple_pop":
			_draw_apple_pop_glow(fade, center, radius)
			return
		"whip_crack":
			_draw_whip_crack_glow(fade, center, radius)
			return
		"bounce_return":
			_draw_bounce_return_glow(fade, center, radius)
			return
		"zombie_rise":
			_draw_zombie_rise_glow(fade, center, radius)
			return
		"crypt_chains":
			_draw_crypt_chains_glow(fade, center, radius)
			return
		"devotion":
			_draw_devotion_glow(fade, center, radius)
			return
		"roots":
			_draw_roots_glow(fade, center, radius)
			return
		"regeneration":
			_draw_regeneration_glow(fade, center, radius)
			return
		"shadow":
			_draw_shadow_glow(fade, center, radius)
			return
		"fortify":
			_draw_fortify_glow(fade, center, radius)
			return
		"reconstruct":
			_draw_reconstruct_glow(fade, center, radius)
			return
		"vigor":
			_draw_vigor_glow(fade, center, radius)
			return
		"war_paint", "roar":
			_draw_war_glow(fade, center, radius)
			return
		"pack":
			_draw_pack_glow(fade, center, radius)
			return
		"necrotic":
			_draw_necrotic_glow(fade, center, radius)
			return
		"bleed":
			_draw_bleed_glow(fade, center, radius)
			return
		"heal":
			_draw_heal_glow(fade, center, radius)
			return
		"fury":
			_draw_fury_glow(fade, center, radius)
			return

	if fade < 0.01:
		return
	var tint := Color("9ad9ff") if kind == "spell_buff" else (Color("7bf2b0") if kind == "attack_buff" else (Color("ffc370") if kind == "arcane_area" else Color("a6f244")))
	_glow.draw_circle(center, radius * 0.72, Color(tint, fade * 0.18))
	_glow.draw_arc(center, radius * (0.68 + progress * 0.52), 0.0, TAU, 40, Color(tint, fade * 0.78), 3.0, true)
	_glow.draw_arc(center, radius * (0.45 + progress * 0.35), 0.0, TAU, 32, Color(tint.lightened(0.45), fade * 0.55), 1.8, true)
	for i in range(8):
		var angle: float = TAU * float(i) / 8.0 + progress * 1.4
		var at := center + Vector2(cos(angle) * radius * 0.66, sin(angle) * radius * 0.38 - progress * 44.0)
		var r := 3.5 + sin(progress * PI + float(i)) * 1.5
		_glow.draw_circle(at, r * 1.9, Color(tint, fade * 0.38))
		_glow.draw_circle(at, r, Color(tint.lightened(0.5), fade * 0.92))

func _draw_antimagic_glow(center: Vector2, radius: float) -> void:
	var cyan := Color("59e3ff")
	var violet := Color("b48cff")
	var white := Color("efffff")
	var hex_r := radius * (0.92 + minf(0.18, progress * 0.4))
	if progress < 0.42:
		var flash := sin((progress / 0.42) * PI)
		var hex := PackedVector2Array()
		for i in range(7):
			var a := TAU * float(i % 6) / 6.0 - PI * 0.5
			hex.append(center + Vector2.from_angle(a) * hex_r)
		_glow.draw_circle(center, hex_r * 0.85, Color(cyan, 0.22 + flash * 0.25))
		_glow.draw_polyline(hex, Color(cyan, 0.85), 5.0, true)
		_glow.draw_polyline(hex, Color(white, 0.95), 2.2, true)
		_glow.draw_arc(center, hex_r * 0.62, 0.0, TAU, 32, Color(violet, 0.78), 2.2, true)
	else:
		var s := (progress - 0.42) / 0.58
		var s_fade := 1.0 - s
		_glow.draw_arc(center, hex_r * (1.0 + s * 0.55), 0.0, TAU, 36, Color(cyan, s_fade * 0.75), 2.6, true)
		for i in range(10):
			var ang := TAU * float(i) / 10.0 + 0.15
			var dir := Vector2.from_angle(ang)
			var p := center + dir * (hex_r * (0.45 + s * 0.95))
			var sz := (9.5 - s * 5.0)
			if sz > 1.0:
				var rot_d := Vector2.from_angle(ang + s * 2.6)
				var rot_o := rot_d.orthogonal()
				var shard := PackedVector2Array([p + rot_d * sz, p - rot_d * (sz * 0.6) + rot_o * (sz * 0.65), p - rot_d * (sz * 0.6) - rot_o * (sz * 0.65)])
				_glow.draw_colored_polygon(shard, Color(white if i % 2 == 0 else cyan, s_fade * 0.92))
				_glow.draw_circle(p, sz * 1.1, Color(violet, s_fade * 0.32))

func _draw_fire_glow(fade: float, center: Vector2) -> void:
	if fade < 0.01:
		return
	_glow.draw_circle(center + Vector2(0, 12), minf(size.x, size.y) * 0.36, Color(1.0, 0.36, 0.08, fade * 0.26))
	for i in range(9):
		var x: float = size.x * (0.14 + 0.09 * float(i))
		var base := Vector2(x, size.y * (0.84 - 0.24 * progress))
		var height: float = (30.0 + 20.0 * sin(float(i) * 1.7 + progress * 13.0)) * (0.6 + fade)
		if height < 4.0:
			continue
		var sway: float = sin(progress * 16.0 + float(i)) * 8.5
		var flame := PackedVector2Array([
			base + Vector2(-13, 0),
			base + Vector2(-10, -height * 0.42),
			base + Vector2(sway, -height),
			base + Vector2(10, -height * 0.45),
			base + Vector2(13, 0)
		])
		_glow.draw_colored_polygon(flame, Color(1.0, 0.26 + 0.08 * float(i % 3), 0.05, fade * 0.72))
		_glow.draw_colored_polygon(
			PackedVector2Array([base + Vector2(-6.5, 0), base + Vector2(sway * 0.5, -height * 0.64), base + Vector2(7.0, 0)]),
			Color(1.0, 0.88, 0.30, fade * 0.92)
		)
	for e in range(8):
		var ex := size.x * (0.18 + 0.09 * float(e)) + sin(progress * 10.0 + float(e) * 2.0) * 10.0
		var ey := size.y * (0.75 - progress * (0.45 + 0.04 * float(e % 3)))
		_glow.draw_circle(Vector2(ex, ey), 2.8, Color(1.0, 0.92, 0.52, fade * 0.88))

func _draw_resonance_glow(fade: float, center: Vector2, radius: float) -> void:
	if fade < 0.01:
		return
	var tint := Color(0.46, 0.76, 1.0)
	var bright := Color(0.85, 0.96, 1.0)
	_glow.draw_circle(center, radius * 0.65, Color(tint, fade * 0.22))
	for i in range(3):
		var r: float = radius * (0.32 + fmod(progress + float(i) * 0.26, 1.0) * 0.85)
		_glow.draw_arc(center, r, 0.0, TAU, 48, Color(tint, fade * (0.95 - float(i) * 0.2)), 2.8, true)
	for i in range(6):
		var angle: float = TAU * float(i) / 6.0 + progress * 2.8
		var at := center + Vector2.from_angle(angle) * (radius * 0.74)
		_glow.draw_circle(at, 6.5, Color(tint, fade * 0.45))
		_glow.draw_circle(at, 3.2, Color(bright, fade * 0.95))

func _draw_destroy_glow(center: Vector2, radius: float) -> void:
	var life := 1.0 - progress
	if life <= 0.01:
		return
	var ember := Color(1.0, 0.45, 0.14, life * 0.85)
	var hot := Color(1.0, 0.88, 0.48, life * 0.95)
	_glow.draw_circle(center, radius * (0.7 - progress * 0.4), Color(1.0, 0.38, 0.10, life * 0.35))
	for i in range(16):
		var angle: float = TAU * float(i) / 16.0
		var at := center + Vector2.from_angle(angle) * (radius * (0.22 + progress * 1.45))
		at.y -= progress * 36.0
		var shard := PackedVector2Array([at + Vector2(-5.5, 3.5), at + Vector2(2.0, -7.5), at + Vector2(6.5, 4.0)])
		_glow.draw_colored_polygon(shard, hot if i % 3 == 0 else ember)

func _draw_scythe_glow(fade: float, center: Vector2, radius: float) -> void:
	var sweep: float = clampf(progress * 1.25, 0.0, 1.0)
	var trail_fade: float = sin(sweep * PI)
	# Glowing diagonal slash arc sweeping across the card
	var arc_r: float = radius * 1.22
	var start_a: float = -2.25
	var end_a: float = lerpf(start_a, 0.85, sweep)
	var tail_a: float = maxf(start_a, end_a - 1.55)
	if end_a - tail_a > 0.05:
		_glow.draw_arc(center + Vector2(-radius * 0.15, radius * 0.10), arc_r, tail_a, end_a, 24, Color(0.95, 0.25, 0.20, trail_fade * 0.72), 14.0, true)
		_glow.draw_arc(center + Vector2(-radius * 0.15, radius * 0.10), arc_r, tail_a, end_a, 24, Color(1.0, 0.96, 0.88, trail_fade * 0.96), 6.0, true)
	# Rotating scythe handle & curved steel blade
	var angle: float = lerpf(-1.65, 1.35, sweep)
	var pivot := center + Vector2(radius * 0.45, radius * 0.65)
	var dir := Vector2.from_angle(angle - PI * 0.5)
	var perp := Vector2(-dir.y, dir.x)
	var head := pivot + dir * (radius * 1.65)
	var handle_end := pivot - dir * (radius * 0.42)
	var blade_alpha: float = fade * 0.98
	_glow.draw_line(handle_end, head, Color(0.36, 0.22, 0.12, blade_alpha), 8.0, true)
	_glow.draw_line(handle_end, head, Color(0.62, 0.40, 0.22, blade_alpha), 3.0, true)
	var blade := PackedVector2Array([
		head + dir * 4.0,
		head - perp * (radius * 0.52) + dir * (radius * 0.22),
		head - perp * (radius * 1.10) - dir * (radius * 0.12),
		head - perp * (radius * 0.92) - dir * (radius * 0.26),
		head - perp * (radius * 0.36) - dir * (radius * 0.08),
		head - dir * 8.0,
	])
	_glow.draw_colored_polygon(blade, Color(0.84, 0.90, 0.96, blade_alpha))
	_glow.draw_polyline(blade, Color(1.0, 1.0, 1.0, blade_alpha), 2.0, true)
	# Metallic & crimson sparks after blade crosses center
	if progress > 0.32:
		var sp: float = clampf((progress - 0.32) / 0.68, 0.0, 1.0)
		var slife: float = 1.0 - sp
		for i in range(10):
			var sa: float = -2.4 + float(i) * 0.52
			var at := center + Vector2.from_angle(sa) * (radius * (0.15 + sp * 1.15))
			_glow.draw_circle(at, 4.5 * slife, Color(1.0, 0.92, 0.62, slife * 0.92) if i % 2 == 0 else Color(1.0, 0.32, 0.24, slife * 0.85))

func _draw_apple_pop_glow(fade: float, center: Vector2, radius: float) -> void:
	_glow.draw_arc(center, radius * (0.45 + progress * 0.55), 0.0, TAU, 32, Color(1.0, 0.82, 0.42, fade * 0.85), 3.0, true)
	for i in range(8):
		var ang: float = TAU * float(i) / 8.0 + progress * 0.6
		var at := center + Vector2.from_angle(ang) * (radius * (0.28 + progress * 0.85))
		var col := Color(0.95, 0.28, 0.22, fade * 0.92) if i % 2 == 0 else Color(0.42, 0.85, 0.36, fade * 0.90)
		_glow.draw_circle(at, 5.0 * (1.0 - progress * 0.5), col)

func _draw_whip_crack_glow(fade: float, center: Vector2, radius: float) -> void:
	var sweep: float = clampf(progress * 1.4, 0.0, 1.0)
	var pts := PackedVector2Array()
	for i in range(12):
		var u: float = float(i) / 11.0 * sweep
		var x: float = lerpf(-radius * 1.05, radius * 1.0, u)
		var y: float = lerpf(-radius * 0.72, radius * 0.55, u) + sin(u * PI * 2.5) * radius * 0.30
		pts.append(center + Vector2(x, y))
	if pts.size() >= 2:
		_glow.draw_polyline(pts, Color(1.0, 0.36, 0.16, fade * 0.88), 8.0, true)
		_glow.draw_polyline(pts, Color(1.0, 0.92, 0.56, fade * 0.98), 3.0, true)
	if progress > 0.35:
		var sp: float = clampf((progress - 0.35) / 0.65, 0.0, 1.0)
		var tip: Vector2 = pts[pts.size() - 1] if not pts.is_empty() else center
		for i in range(6):
			var at := tip + Vector2.from_angle(float(i) * TAU / 6.0) * (sp * radius * 0.55)
			_glow.draw_circle(at, 4.0 * (1.0 - sp), Color(1.0, 0.88, 0.42, 1.0 - sp))

func _draw_bounce_return_glow(fade: float, center: Vector2, radius: float) -> void:
	for i in range(3):
		var lift: float = progress * radius * (0.9 + float(i) * 0.35)
		var r: float = radius * (0.85 - float(i) * 0.18 + progress * 0.25)
		_glow.draw_arc(center + Vector2(0.0, -lift * 0.45), r, 0.2, PI * 1.8, 32, Color(0.55, 0.92, 1.0, fade * (0.9 - float(i) * 0.22)), 3.2, true)
	for i in range(6):
		var ang: float = TAU * float(i) / 6.0 + progress * 3.2
		var at := center + Vector2(cos(ang) * radius * 0.68, -progress * radius * 1.15 + sin(ang) * 14.0)
		_glow.draw_circle(at, 4.2, Color(0.82, 0.97, 1.0, fade * 0.92))

func _draw_zombie_rise_glow(fade: float, center: Vector2, radius: float) -> void:
	_glow.draw_arc(center + Vector2(0.0, radius * 0.25), radius * (0.55 + progress * 0.5), 0.0, TAU, 36, Color(0.58, 0.92, 0.36, fade * 0.85), 3.4, true)
	for i in range(10):
		var ang: float = TAU * float(i) / 10.0 - progress * 2.2
		var at := center + Vector2(cos(ang) * radius * (0.5 + 0.2 * sin(progress * PI)), radius * 0.55 - progress * radius * 1.35)
		var col := Color(0.56, 0.94, 0.38, fade * 0.85) if i % 2 == 0 else Color(0.68, 0.38, 0.92, fade * 0.80)
		_glow.draw_circle(at, 5.5 * (1.0 - progress * 0.4), col)

func _draw_crypt_chains_glow(fade: float, center: Vector2, radius: float) -> void:
	var wrap: float = clampf(progress * 1.45, 0.0, 1.0)
	var teal := Color(0.46, 0.86, 0.84, fade * 0.95)
	var core := Color(0.84, 1.0, 0.98, fade * 0.98)
	var chains := [
		[Vector2(-size.x * 0.52, size.y * 0.48), Vector2(size.x * 0.52, -size.y * 0.42)],
		[Vector2(size.x * 0.52, size.y * 0.48), Vector2(-size.x * 0.52, -size.y * 0.42)],
	]
	for pair in chains:
		var a: Vector2 = center + pair[0]
		var b: Vector2 = center + pair[1]
		var cur_end: Vector2 = a.lerp(b, wrap)
		var dir: Vector2 = (b - a).normalized()
		var dist: float = a.distance_to(cur_end)
		var step: float = 22.0
		var n_links: int = int(dist / step)
		for i in range(n_links):
			var p: Vector2 = a + dir * (float(i) * step + 10.0)
			var perp := Vector2(-dir.y, dir.x) * (5.5 if i % 2 == 0 else 2.2)
			var link := PackedVector2Array([
				p - dir * 8.0 + perp, p + dir * 8.0 + perp,
				p + dir * 8.0 - perp, p - dir * 8.0 - perp,
				p - dir * 8.0 + perp,
			])
			_glow.draw_polyline(link, teal, 4.0, true)
			_glow.draw_polyline(link, core, 1.5, true)
	if progress > 0.35:
		var ring_r: float = radius * (0.48 + (1.0 - wrap) * 0.55)
		_glow.draw_arc(center, ring_r, 0.0, TAU, 36, teal, 3.2, true)
		_glow.draw_arc(center, ring_r - 4.0, 0.0, TAU, 36, Color(core, fade * 0.7), 1.4, true)

func _draw_devotion_glow(fade: float, center: Vector2, radius: float) -> void:
	if fade < 0.01:
		return
	var gold := Color(1.0, 0.84, 0.36)
	var ivory := Color(1.0, 0.98, 0.78)
	_glow.draw_circle(center, radius * 1.05, Color(1.0, 0.78, 0.30, fade * 0.22))
	_glow.draw_arc(center, radius * (0.62 + progress * 0.42), 0.0, TAU, 48, Color(gold, fade * 0.92), 3.4, true)
	_glow.draw_arc(center, radius * (0.44 + progress * 0.25), 0.0, TAU, 36, Color(ivory, fade * 0.72), 2.0, true)
	for i in range(8):
		var angle: float = TAU * float(i) / 8.0 + progress * 0.4
		var direction := Vector2.from_angle(angle)
		var at := center + direction * (radius * (0.55 + progress * 0.48))
		_glow.draw_line(at - direction * 10.0, at + direction * 10.0, Color(gold, fade * 0.9), 2.8, true)
		_glow.draw_circle(at, 3.4, Color(ivory, fade))

func _draw_roots_glow(fade: float, center: Vector2, radius: float) -> void:
	if fade < 0.01:
		return
	var emerald := Color("49e67a")
	var leaf_col := Color("d6ff96")
	var reach := minf(1.0, progress / 0.45)
	_glow.draw_arc(center + Vector2(0, size.y * 0.24), radius * 0.85, 0.0, TAU, 32, Color(emerald, fade * 0.55), 2.5, true)
	for v in range(4):
		var start_x := size.x * (0.14 + 0.24 * float(v))
		var pts := PackedVector2Array()
		for step in range(8):
			var u := (float(step) / 7.0) * reach
			var sway := sin(u * 6.5 + float(v) * 1.8) * (16.0 if v % 2 == 0 else -16.0)
			var pt := Vector2(start_x + sway, size.y * (0.98 - u * 0.82))
			pts.append(pt)
			if step in [3, 5, 7] and u > 0.2:
				var side_dir := 1.0 if (v + step) % 2 == 0 else -1.0
				var tip := pt + Vector2(side_dir * 12.0, -7.0)
				var leaf := PackedVector2Array([pt, pt + Vector2(side_dir * 5.0, -8.0), tip, pt + Vector2(side_dir * 7.0, 1.0)])
				_glow.draw_colored_polygon(leaf, Color(leaf_col, fade * 0.82))
		if pts.size() >= 2:
			_glow.draw_polyline(pts, Color(emerald, fade * 0.62), 2.2, true)

func _draw_regeneration_glow(fade: float, center: Vector2, radius: float) -> void:
	if fade < 0.01:
		return
	var green := Color("43e884")
	var bright := Color("dcff9e")
	_glow.draw_circle(center, radius * 0.75, Color(green, fade * 0.20))
	for ring in range(2):
		var start_a := progress * 4.5 + float(ring) * PI
		_glow.draw_arc(center, radius * (0.58 + float(ring) * 0.22 + progress * 0.22), start_a, start_a + PI * 1.35, 28, Color(green, fade * 0.85), 3.0, true)
	for i in range(8):
		var ang := TAU * float(i) / 8.0 + progress * 2.2
		var p := center + Vector2(cos(ang) * radius * 0.65, sin(ang) * radius * 0.36 - progress * 44.0)
		var leaf := PackedVector2Array([p + Vector2(0, -7), p + Vector2(5, 0), p + Vector2(0, 7), p + Vector2(-5, 0)])
		_glow.draw_colored_polygon(leaf, Color(bright if i % 2 == 0 else green, fade * 0.88))

func _draw_shadow_glow(fade: float, center: Vector2, radius: float) -> void:
	if fade < 0.01:
		return
	var violet := Color("9163ff")
	var cyan := Color("84eeff")
	for arc_i in range(3):
		var a := progress * 6.2 + TAU * float(arc_i) / 3.0
		var r := radius * (0.62 + float(arc_i) * 0.14 + progress * 0.28)
		_glow.draw_arc(center, r, a, a + 1.45, 22, Color(violet, fade * 0.82), 5.0, true)
		_glow.draw_arc(center, r, a + 0.12, a + 1.30, 18, Color(cyan, fade * 0.9), 2.0, true)
	for side_s in [-1.0, 1.0]:
		for feather in range(3):
			var base := center + Vector2(side_s * (18.0 + float(feather) * 10.0), 10.0 - progress * 26.0)
			var tip := base + Vector2(side_s * (26.0 + progress * 18.0), -18.0 - float(feather) * 7.0)
			_glow.draw_line(base, tip, Color(cyan if feather == 1 else violet, fade * 0.85), 2.8, true)

func _draw_fortify_glow(fade: float, center: Vector2, radius: float) -> void:
	if fade < 0.01:
		return
	var steel := Color("8cc8ff")
	var gold := Color("ffe18c")
	var lock := ease(minf(1.0, progress / 0.35), 0.5)
	var inset := lerpf(-14.0, 5.0, lock)
	for corner in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]:
		var cx := inset if corner.x < 0 else size.x - inset
		var cy := inset if corner.y < 0 else size.y - inset
		var p := Vector2(cx, cy)
		_glow.draw_line(p, p - Vector2(corner.x * 28.0, 0), Color(gold, fade * 0.92), 3.0, true)
		_glow.draw_line(p, p - Vector2(0, corner.y * 28.0), Color(gold, fade * 0.92), 3.0, true)
	var c := center + Vector2(0, -4)
	var crest := PackedVector2Array([
		c + Vector2(-18, -20), c + Vector2(18, -20),
		c + Vector2(16, 7), c + Vector2(0, 23),
		c + Vector2(-16, 7), c + Vector2(-18, -20)
	])
	_glow.draw_polyline(crest, Color(steel.lerp(gold, 0.5), fade * 0.95), 3.0, true)
	_glow.draw_arc(c, radius * (0.52 + progress * 0.45), 0.0, TAU, 36, Color(steel, fade * 0.65), 2.5, true)
	if progress >= 0.25:
		var sp := (progress - 0.25) / 0.75
		for i in range(8):
			var ray := Vector2.from_angle(TAU * float(i) / 8.0 + 0.3)
			_glow.draw_line(c + ray * (16.0 + sp * 22.0), c + ray * (24.0 + sp * 34.0), Color(gold, (1.0 - sp) * 0.95), 2.4, true)

func _draw_reconstruct_glow(fade: float, center: Vector2, radius: float) -> void:
	if fade < 0.01:
		return
	var gold := Color("ffcf6e")
	var emerald := Color("8ef5b8")
	_glow.draw_rect(Rect2(Vector2(3, 3), size - Vector2(6, 6)), Color(gold, fade * 0.58), false, 3.5)
	_glow.draw_circle(center, radius * 0.8, Color(gold, fade * 0.20))
	_glow.draw_arc(center, radius * (0.6 + progress * 0.4), 0.0, TAU, 36, Color(emerald, fade * 0.75), 2.8, true)
	for i in range(8):
		var ang := TAU * float(i) / 8.0
		var p := center + Vector2(cos(ang) * radius * 0.7, sin(ang) * radius * 0.35 - progress * 34.0)
		_glow.draw_circle(p, 3.2, Color(gold, fade * 0.92))

func _draw_vigor_glow(fade: float, center: Vector2, radius: float) -> void:
	if fade < 0.01:
		return
	var gold := Color("ffbe3d")
	var sun := Color("fff7c2")
	_glow.draw_circle(center, radius * 0.85, Color(gold, fade * 0.28))
	_glow.draw_arc(center, radius * (0.58 + progress * 0.42), 0.0, TAU, 40, Color(sun, fade * 0.9), 3.4, true)
	for i in range(10):
		var ang := TAU * float(i) / 10.0 + progress * 0.45
		var dir := Vector2.from_angle(ang)
		var r0 := radius * 0.42
		var r1 := radius * ((0.95 if i % 2 == 0 else 0.72) + progress * 0.32)
		_glow.draw_line(center + dir * r0, center + dir * r1, Color(sun if i % 2 == 0 else gold, fade * 0.9), 3.0 if i % 2 == 0 else 2.0, true)

func _draw_war_glow(fade: float, center: Vector2, radius: float) -> void:
	if fade < 0.01:
		return
	var crimson := Color("ff3b24")
	var amber := Color("ffc65c")
	_glow.draw_circle(center, radius * 0.82, Color(crimson, fade * 0.28))
	_glow.draw_arc(center, radius * (0.55 + progress * 0.62), 0.0, TAU, 36, Color(crimson, fade * 0.85), 4.0, true)
	var slash_reach := minf(1.0, progress / 0.38)
	for s in range(-1, 2):
		var offset := Vector2(float(s) * 18.0, float(-s) * 6.0)
		var a := center + offset + Vector2(-34.0, -36.0)
		var b := a.lerp(center + offset + Vector2(34.0, 36.0), slash_reach)
		_glow.draw_line(a, b, Color(crimson, fade * 0.75), 8.0, true)
		_glow.draw_line(a, b, Color(amber, fade * 0.95), 2.8, true)

func _draw_pack_glow(fade: float, center: Vector2, radius: float) -> void:
	if fade < 0.01:
		return
	var wild := Color("63e87b")
	var moon := Color("ffe38f")
	_glow.draw_arc(center, radius * (0.55 + progress * 0.5), 0.0, TAU, 36, Color(wild, fade * 0.82), 3.0, true)
	for side_s in [-1.0, 1.0]:
		var a_start := (0.35 if side_s > 0 else PI + 0.35) + progress * 0.4
		_glow.draw_arc(center, radius * 0.68, a_start, a_start + 1.8, 20, Color(moon, fade * 0.9), 3.5, true)
	for i in range(6):
		var ang := TAU * float(i) / 6.0 + progress * 1.8
		var p := center + Vector2.from_angle(ang) * (radius * 0.68)
		_glow.draw_circle(p, 3.5, Color(moon, fade * 0.9))

func _draw_necrotic_glow(fade: float, center: Vector2, radius: float) -> void:
	if fade < 0.01:
		return
	var violet := Color("ae5cff")
	var soul := Color("70f2c4")
	_glow.draw_circle(center, radius * 0.75, Color(violet, fade * 0.28))
	_glow.draw_arc(center, radius * (0.62 + progress * 0.42), 0.0, TAU, 40, Color(violet, fade * 0.85), 3.2, true)
	for i in range(7):
		var ang := TAU * float(i) / 7.0 + progress * 3.0
		var at := center + Vector2(cos(ang) * radius * 0.62, sin(ang) * radius * 0.38 - progress * 38.0)
		_glow.draw_circle(at, 6.5, Color(violet, fade * 0.52))
		_glow.draw_circle(at, 3.0, Color(soul if i % 2 == 0 else violet.lightened(0.4), fade * 0.95))

func _draw_bleed_glow(fade: float, center: Vector2, radius: float) -> void:
	if fade < 0.01:
		return
	var crimson := Color("ff354c")
	var bright := Color("ff9ca8")
	var reach := minf(1.0, progress / 0.32)
	var p0 := center + Vector2(-radius * 0.75, -radius * 0.65)
	var p1 := p0.lerp(center + Vector2(radius * 0.75, radius * 0.65), reach)
	_glow.draw_line(p0, p1, Color(crimson, fade * 0.78), 8.0, true)
	_glow.draw_line(p0, p1, Color(bright, fade * 0.95), 2.5, true)
	_glow.draw_arc(center, radius * (0.55 + progress * 0.35), 0.0, TAU, 32, Color(crimson, fade * 0.55), 2.2, true)

func _draw_heal_glow(fade: float, center: Vector2, radius: float) -> void:
	if fade < 0.01:
		return
	var emerald := Color("5cf2a2")
	var gold := Color("fff6ba")
	_glow.draw_circle(center, radius * 0.8, Color(emerald, fade * 0.22))
	_glow.draw_arc(center, radius * (0.64 + progress * 0.45), 0.0, TAU, 44, Color(emerald, fade * 0.82), 3.0, true)
	for i in range(7):
		var angle: float = TAU * float(i) / 7.0 + progress * 0.6
		var at := center + Vector2(cos(angle) * radius * 0.64, sin(angle) * radius * 0.35 - progress * 46.0)
		var col := gold if i % 2 == 0 else emerald
		_glow.draw_circle(at, 7.0, Color(emerald, fade * 0.32))
		_glow.draw_line(at - Vector2(6, 0), at + Vector2(6, 0), Color(col, fade * 0.95), 3.0, true)
		_glow.draw_line(at - Vector2(0, 6), at + Vector2(0, 6), Color(col, fade * 0.95), 3.0, true)

func _draw_fury_glow(fade: float, center: Vector2, radius: float) -> void:
	if fade < 0.01:
		return
	var orange := Color("ff7a26")
	var gold := Color("ffe17d")
	_glow.draw_circle(center, radius * 0.78, Color(orange, fade * 0.25))
	_glow.draw_arc(center, radius * (0.65 + progress * 0.5), 0.0, TAU, 40, Color(orange, fade * 0.82), 3.2, true)
	for i in range(7):
		var angle: float = TAU * float(i) / 7.0
		var at := center + Vector2(cos(angle) * radius * 0.65, sin(angle) * radius * 0.35 - progress * 46.0)
		_glow.draw_line(at + Vector2(-6, 5), at + Vector2(0, -8), Color(gold, fade * 0.95), 3.2, true)
		_glow.draw_line(at + Vector2(0, -8), at + Vector2(6, 5), Color(gold, fade * 0.95), 3.2, true)
