extends Control

# Lightweight 2D immediate-mode spell VFX renderer designed for gl_compatibility
# and integrated GPUs (locked 60fps: zero fragment shaders, zero per-frame node
# allocations, and a single shared BLEND_MODE_ADD material for HDR-like glow).

static func additive_material() -> CanvasItemMaterial:
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	return mat

var kind: String = "cast_sigil"
var school: String = "arcane"
var origin: Vector2 = Vector2.ZERO
var destination: Vector2 = Vector2.ZERO
var control_point: Vector2 = Vector2.ZERO
var arena_rect: Rect2 = Rect2()
var target_rect: Rect2 = Rect2()
var target_rects: Array = []
var drain_points: Array = []
var heal_points: Array = []
var arc_offset: float = 70.0
var overcharged: bool = false
var offensive: bool = false
var heals_undead: bool = false
var from_side: int = 0
var seed_offset: float = 0.0
var _glow: Control

var progress: float = 0.0:
	set(value):
		progress = clampf(value, 0.0, 1.0)
		queue_redraw()
		if is_instance_valid(_glow):
			_glow.queue_redraw()

func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_glow = Control.new()
	_glow.name = "AdditiveGlow"
	_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_glow.material = additive_material()
	_glow.draw.connect(_draw_glow)
	add_child(_glow)

static func hash01(index: int, salt: float = 0.0) -> float:
	return fposmod(sin(float(index) * 12.9898 + salt * 78.233) * 43758.5453, 1.0)

static func bezier2(a: Vector2, c: Vector2, b: Vector2, t: float) -> Vector2:
	var inv := 1.0 - t
	return a * (inv * inv) + c * (2.0 * inv * t) + b * (t * t)

static func school_colors(key: String) -> Array[Color]:
	match key:
		"fire": return [Color("ff5a14"), Color("ffd97d")]
		"astral": return [Color("b25cff"), Color("ffe596")]
		"lightning": return [Color("39a0ff"), Color("e8fbff")]
		"sand": return [Color("d99b43"), Color("fff0b8")]
		"necrotic": return [Color("8c46d6"), Color("78f0c2")]
		"nature": return [Color("3ec96b"), Color("d8ff9c")]
		"holy": return [Color("f5b942"), Color("fff9d2")]
		"shadow": return [Color("6f4bc4"), Color("8be8ff")]
		"iron": return [Color("7ea4c8"), Color("ffe39e")]
		"war": return [Color("e8452c"), Color("ffc86b")]
		_: return [Color("56b4ff"), Color("e4c6ff")]

func configure_sigil(at: Vector2, spell_school: String = "arcane") -> void:
	kind = "cast_sigil"
	origin = at
	school = spell_school

func configure_missile(source: Vector2, target: Vector2, curve: float = 72.0, spell_school: String = "arcane", salt: float = 0.0) -> void:
	kind = "curved_missile"
	origin = source
	destination = target
	arc_offset = curve
	school = spell_school
	seed_offset = salt
	var mid := (source + target) * 0.5
	var normal := (target - source).normalized().orthogonal()
	control_point = mid + normal * curve

func configure_astral(source: Vector2, target: Vector2) -> void:
	kind = "astral_comet"
	origin = source
	destination = target
	var mid := (source + target) * 0.5
	var normal := (target - source).normalized().orthogonal()
	control_point = mid + normal * 46.0

func configure_lightning(source: Vector2, target: Vector2, boosted: bool = false) -> void:
	kind = "lightning"
	origin = source
	destination = target
	overcharged = boosted

func configure_fireball(source: Vector2, rects: Array, fallback_target: Vector2 = Vector2.ZERO) -> void:
	kind = "fireball"
	origin = source
	target_rects = rects.duplicate()
	if not target_rects.is_empty():
		var merged: Rect2 = target_rects[0]
		var sum := Vector2.ZERO
		for r: Rect2 in target_rects:
			merged = merged.merge(r)
			sum += r.get_center()
		arena_rect = merged
		destination = sum / float(target_rects.size())
	else:
		destination = fallback_target
		arena_rect = Rect2(fallback_target - Vector2(120, 90), Vector2(240, 180))

func configure_sandstorm(viewport_bounds: Rect2, caster_side: int = 0) -> void:
	kind = "sandstorm"
	arena_rect = viewport_bounds
	from_side = caster_side

func configure_sepulchral(viewport_bounds: Rect2, caster_side: int = 0, drains: Array = [], heals: Array = []) -> void:
	kind = "sepulchral_tide"
	arena_rect = viewport_bounds
	from_side = caster_side
	drain_points = drains.duplicate()
	heal_points = heals.duplicate()

func configure_necrotic_bolt(source: Vector2, target: Vector2, restores_undead: bool = false) -> void:
	kind = "necrotic_bolt"
	origin = source
	destination = target
	heals_undead = restores_undead

func configure_holy_beam(rect: Rect2, is_offensive: bool = false) -> void:
	kind = "holy_beam"
	target_rect = rect
	destination = rect.get_center()
	offensive = is_offensive

# ---------------------------------------------------------------------------
# Base Layer (Normal Alpha Blending: dark contrast, smoke, shadow, dust)
# ---------------------------------------------------------------------------
func _draw() -> void:
	match kind:
		"cast_sigil":
			var fade := sin(progress * PI)
			if fade > 0.01:
				draw_circle(origin, 42.0 + progress * 22.0, Color(0.03, 0.04, 0.09, fade * 0.28))
		"astral_comet":
			_draw_astral_base()
		"fireball":
			_draw_fireball_base()
		"sandstorm":
			_draw_sandstorm_base()
		"sepulchral_tide":
			_draw_sepulchral_base()
		"necrotic_bolt":
			_draw_necrotic_bolt_base()

func _draw_astral_base() -> void:
	if origin.is_equal_approx(destination):
		return
	var split := 0.62
	if progress < split:
		var t := progress / split
		var head := bezier2(origin, control_point, destination, t)
		draw_circle(head, 24.0, Color(0.08, 0.03, 0.16, 0.42))
	else:
		var b := (progress - split) / (1.0 - split)
		draw_circle(destination, 30.0 + b * 68.0, Color(0.10, 0.03, 0.20, (1.0 - b) * 0.34))

func _draw_fireball_base() -> void:
	var split := 0.42
	if progress < split:
		var t := progress / split
		for i in range(6):
			var back := maxf(0.0, t - float(i) * 0.055)
			var pos := origin.lerp(destination, back * back * (3.0 - 2.0 * back))
			var r := (14.0 + float(i) * 4.5) * sin(minf(1.0, t * 1.4) * PI * 0.5)
			if r > 0.8:
				draw_circle(pos, r, Color(0.10, 0.05, 0.03, 0.26 * (1.0 - float(i) / 7.0)))
	else:
		var b := (progress - split) / (1.0 - split)
		var fade := 1.0 - b
		var span := maxf(180.0, arena_rect.size.x * 0.52)
		for i in range(9):
			var lane := (float(i) / 8.0 - 0.5) * 2.0
			var pos := destination + Vector2(lane * span * (0.35 + b * 0.65), sin(float(i) * 2.1) * 26.0 - b * 28.0)
			var r := (30.0 + float(i % 3) * 14.0) * (0.5 + b * 0.8)
			draw_circle(pos, r, Color(0.09, 0.04, 0.03, fade * 0.34))

func _draw_sandstorm_base() -> void:
	var fade := sin(progress * PI)
	if fade < 0.01:
		return
	var w := maxf(1280.0, arena_rect.size.x)
	var h := maxf(720.0, arena_rect.size.y)
	# Subtle warm desert haze so card readability stays crisp
	draw_rect(Rect2(Vector2.ZERO, Vector2(w, h)), Color(0.46, 0.33, 0.16, fade * 0.16))
	var dir_y := -1.0 if from_side == 0 else 1.0
	for band in range(6):
		var y_base := h * (0.16 + 0.13 * float(band)) + dir_y * (progress - 0.5) * 90.0
		var pts := PackedVector2Array()
		for step in range(9):
			var ratio := float(step) / 8.0
			var x := ratio * w
			var wave := sin(ratio * 5.2 + progress * 8.0 + float(band) * 1.3) * 26.0
			pts.append(Vector2(x, y_base + wave))
		draw_polyline(pts, Color(0.58, 0.42, 0.20, fade * 0.22), 38.0, true)

func _draw_sepulchral_base() -> void:
	var fade := sin(progress * PI)
	if fade < 0.01:
		return
	var w := maxf(1280.0, arena_rect.size.x)
	var h := maxf(720.0, arena_rect.size.y)
	draw_rect(Rect2(Vector2.ZERO, Vector2(w, h)), Color(0.06, 0.02, 0.11, fade * 0.26))
	var start_y := h * (0.76 if from_side == 0 else 0.24)
	var end_y := h * (0.20 if from_side == 0 else 0.80)
	var crest_y := lerpf(start_y, end_y, minf(1.0, progress * 1.15))
	for wave_i in range(4):
		var offset := float(wave_i) * 34.0 * (1.0 if from_side == 0 else -1.0)
		var pts := PackedVector2Array()
		for step in range(11):
			var ratio := float(step) / 10.0
			var undulate := sin(ratio * 6.0 + progress * 9.0 + float(wave_i)) * 20.0
			pts.append(Vector2(ratio * w, crest_y + offset + undulate))
		draw_polyline(pts, Color(0.09, 0.03, 0.16, fade * 0.34), 46.0, true)
	for pt: Vector2 in drain_points:
		draw_circle(pt, 46.0 * (0.6 + progress * 0.5), Color(0.07, 0.02, 0.13, fade * 0.42))

func _draw_necrotic_bolt_base() -> void:
	if origin.is_equal_approx(destination):
		return
	var split := 0.66
	if progress < split:
		var t := progress / split
		var head := origin.lerp(destination, t)
		var tail := origin.lerp(destination, maxf(0.0, t - 0.26))
		draw_line(tail, head, Color(0.07, 0.02, 0.12, 0.65), 18.0, true)
		draw_circle(head, 16.0, Color(0.06, 0.01, 0.10, 0.72))
	else:
		var b := (progress - split) / (1.0 - split)
		draw_circle(destination, 54.0 * (1.0 - b * 0.45), Color(0.06, 0.01, 0.11, (1.0 - b) * 0.52))

# ---------------------------------------------------------------------------
# Glow Layer (Additive Blending: incandescent cores, arcs, runes, embers)
# ---------------------------------------------------------------------------
func _draw_glow() -> void:
	match kind:
		"cast_sigil":
			_draw_sigil_glow()
		"curved_missile":
			_draw_missile_glow()
		"astral_comet":
			_draw_astral_glow()
		"lightning":
			_draw_lightning_glow()
		"fireball":
			_draw_fireball_glow()
		"sandstorm":
			_draw_sandstorm_glow()
		"sepulchral_tide":
			_draw_sepulchral_glow()
		"necrotic_bolt":
			_draw_necrotic_bolt_glow()
		"holy_beam":
			_draw_holy_beam_glow()

func _draw_sigil_glow() -> void:
	var fade := sin(progress * PI)
	if fade < 0.01:
		return
	var cols := school_colors(school)
	var primary := cols[0]
	var core := cols[1]
	var r := 28.0 + progress * 34.0
	var rot := progress * 2.4
	_glow.draw_circle(origin, r * 0.55, Color(primary, fade * 0.24))
	_glow.draw_arc(origin, r, 0.0, TAU, 36, Color(primary, fade * 0.75), 3.0, true)
	_glow.draw_arc(origin, r * 0.72, rot, rot + TAU * 0.78, 28, Color(core, fade * 0.85), 2.0, true)
	for i in range(6):
		var a := rot + TAU * float(i) / 6.0
		var dir := Vector2.from_angle(a)
		var ortho := dir.orthogonal()
		var p := origin + dir * r
		if fade > 0.08:
			var diamond := PackedVector2Array([p + dir * 7.0, p + ortho * 4.0, p - dir * 5.0, p - ortho * 4.0])
			_glow.draw_colored_polygon(diamond, Color(core, fade * 0.85))
		_glow.draw_line(origin + dir * (r * 0.35), origin + dir * (r + 12.0 * progress), Color(primary, fade * 0.45), 2.0, true)

func _draw_missile_glow() -> void:
	if origin.is_equal_approx(destination):
		return
	var cols := school_colors(school)
	var primary := cols[0]
	var core := cols[1]
	var split := 0.70
	if progress < split:
		var t := ease(progress / split, 1.35)
		var steps := 11
		var span := 0.26
		for i in range(steps):
			var u0 := maxf(0.0, t - span * float(i + 1) / float(steps))
			var u1 := maxf(0.0, t - span * float(i) / float(steps))
			if u1 <= u0:
				continue
			var p0 := bezier2(origin, control_point, destination, u0)
			var p1 := bezier2(origin, control_point, destination, u1)
			var falloff := 1.0 - float(i) / float(steps)
			_glow.draw_line(p0, p1, Color(primary, falloff * 0.55), 14.0 * falloff + 2.0, true)
			_glow.draw_line(p0, p1, Color(core, falloff * 0.85), 5.5 * falloff + 1.0, true)
		var head := bezier2(origin, control_point, destination, t)
		var prev := bezier2(origin, control_point, destination, maxf(0.0, t - 0.04))
		var dir := (head - prev).normalized()
		if dir.is_zero_approx():
			dir = (destination - origin).normalized()
		var ortho := dir.orthogonal()
		_glow.draw_circle(head, 18.0, Color(primary, 0.42))
		_glow.draw_colored_polygon(PackedVector2Array([head + dir * 18.0, head + ortho * 8.0, head - dir * 12.0, head - ortho * 8.0]), Color(core, 0.95))
		for m in range(5):
			var mu := maxf(0.0, t - 0.045 * float(m + 1))
			var mp := bezier2(origin, control_point, destination, mu) + ortho * sin(progress * 26.0 + float(m) * 2.1 + seed_offset) * 8.0
			_glow.draw_circle(mp, 3.0, Color(core, 0.65 * (1.0 - float(m) / 5.0)))
	if progress >= split - 0.05:
		var b := clampf((progress - (split - 0.05)) / (1.0 - (split - 0.05)), 0.0, 1.0)
		var fade := 1.0 - b
		_glow.draw_circle(destination, 18.0 + b * 36.0, Color(primary, fade * 0.35))
		_glow.draw_arc(destination, 12.0 + b * 54.0, 0.0, TAU, 32, Color(core, fade * 0.85), 3.0, true)
		for i in range(8):
			var ray := Vector2.from_angle(TAU * float(i) / 8.0 + seed_offset + b * 0.35)
			var len_inner := b * 14.0
			var len_outer := 14.0 + b * (44.0 if i % 2 == 0 else 28.0)
			_glow.draw_line(destination + ray * len_inner, destination + ray * len_outer, Color(core if i % 2 == 0 else primary, fade * 0.9), 3.0, true)

func _draw_astral_glow() -> void:
	if origin.is_equal_approx(destination):
		return
	var violet := Color("b45cff")
	var flame := Color("ff7b3a")
	var star := Color("fff2b2")
	var split := 0.62
	if progress < split:
		var t := ease(progress / split, 1.4)
		for i in range(14):
			var u0 := maxf(0.0, t - 0.32 * float(i + 1) / 14.0)
			var u1 := maxf(0.0, t - 0.32 * float(i) / 14.0)
			if u1 <= u0:
				continue
			var p0 := bezier2(origin, control_point, destination, u0)
			var p1 := bezier2(origin, control_point, destination, u1)
			var w := 1.0 - float(i) / 14.0
			_glow.draw_line(p0, p1, Color(violet.lerp(flame, w), w * 0.55), 22.0 * w + 3.0, true)
			_glow.draw_line(p0, p1, Color(star, w * 0.9), 7.5 * w + 1.5, true)
		var head := bezier2(origin, control_point, destination, t)
		_glow.draw_circle(head, 26.0, Color(violet, 0.38))
		_glow.draw_circle(head, 15.0, Color(flame, 0.65))
		_glow.draw_circle(head, 8.5, Color(star, 0.98))
		# Orbiting starlight motes
		for s in range(4):
			var ang := progress * 18.0 + TAU * float(s) / 4.0
			var sp := head + Vector2.from_angle(ang) * 18.0
			_glow.draw_line(sp - Vector2(5, 0), sp + Vector2(5, 0), Color(star, 0.85), 2.0, true)
			_glow.draw_line(sp - Vector2(0, 5), sp + Vector2(0, 5), Color(star, 0.85), 2.0, true)
	if progress >= split - 0.04:
		var b := clampf((progress - (split - 0.04)) / (1.0 - (split - 0.04)), 0.0, 1.0)
		var fade := 1.0 - b
		_glow.draw_circle(destination, 26.0 + b * 62.0, Color(violet, fade * 0.35))
		_glow.draw_circle(destination, 16.0 + b * 34.0, Color(flame, fade * 0.48))
		_glow.draw_arc(destination, 16.0 + b * 78.0, 0.0, TAU, 40, Color(star, fade * 0.9), 3.5, true)
		_glow.draw_arc(destination, 8.0 + b * 48.0, 0.0, TAU, 32, Color(violet, fade * 0.8), 2.5, true)
		for i in range(10):
			var ang := TAU * float(i) / 10.0 + b * 0.25
			var ray := Vector2.from_angle(ang)
			var reach := 22.0 + b * (74.0 if i % 2 == 0 else 44.0)
			_glow.draw_line(destination + ray * (b * 12.0), destination + ray * reach, Color(star if i % 2 == 0 else flame, fade * 0.95), 3.5 if i % 2 == 0 else 2.2, true)

func _draw_lightning_glow() -> void:
	if origin.is_equal_approx(destination):
		return
	var outer := Color("2d8bff")
	var mid_col := Color("7ce8ff")
	var hot := Color("f2fdff")
	var reach := minf(1.0, progress / 0.22)
	var fade := 1.0 if progress < 0.35 else (1.0 - (progress - 0.35) / 0.65)
	if fade <= 0.01:
		return
	var dir := (destination - origin).normalized()
	var ortho := dir.orthogonal()
	var dist := origin.distance_to(destination)
	var flicker := int(progress * 11.0)
	for strand in range(2 if overcharged else 1):
		var segs := 12
		var pts := PackedVector2Array()
		var max_seg := maxi(2, int(ceil(float(segs) * reach)))
		for i in range(max_seg + 1):
			var u := minf(reach, float(i) / float(segs))
			var base := origin.lerp(destination, u)
			var jag := 0.0
			if i > 0 and u < 0.99:
				var h := hash01(i * 7 + strand * 31 + flicker * 13) - 0.5
				jag = h * minf(52.0, dist * 0.14) * (1.25 if overcharged else 1.0)
			pts.append(base + ortho * jag)
			# Forked branch
			if i in [4, 7, 9] and u < reach and fade > 0.18:
				var sign_dir := 1.0 if (i + flicker + strand) % 2 == 0 else -1.0
				var b1 := pts[pts.size() - 1] + (dir * 28.0 + ortho * sign_dir * 24.0)
				var b2 := b1 + (dir * 24.0 + ortho * sign_dir * 14.0)
				_glow.draw_line(pts[pts.size() - 1], b1, Color(outer, fade * 0.55), 5.0, true)
				_glow.draw_line(pts[pts.size() - 1], b1, Color(hot, fade * 0.75), 1.8, true)
				_glow.draw_line(b1, b2, Color(mid_col, fade * 0.5), 1.4, true)
		var alpha_scale := 1.0 if strand == 0 else 0.72
		_glow.draw_polyline(pts, Color(outer, fade * 0.46 * alpha_scale), 14.0, true)
		_glow.draw_polyline(pts, Color(mid_col, fade * 0.78 * alpha_scale), 5.5, true)
		_glow.draw_polyline(pts, Color(hot, fade * 0.98 * alpha_scale), 2.2, true)
	# Target electrical discharge & overcharged armor cage
	if progress >= 0.16:
		var b := clampf((progress - 0.16) / 0.84, 0.0, 1.0)
		var b_fade := 1.0 - b
		var base_r := 32.0 + b * (76.0 if overcharged else 52.0)
		_glow.draw_circle(destination, base_r * 0.65, Color(outer, b_fade * (0.42 if overcharged else 0.28)))
		_glow.draw_arc(destination, base_r, 0.0, TAU, 36, Color(mid_col, b_fade * 0.88), 3.2 if overcharged else 2.4, true)
		if overcharged:
			_glow.draw_arc(destination, base_r * 0.72, 0.0, TAU, 28, Color(hot, b_fade * 0.85), 2.5, true)
		var arc_count := 12 if overcharged else 7
		for i in range(arc_count):
			var a0 := TAU * float(i) / float(arc_count) + float(flicker) * 0.5
			var r_spark := 18.0 + b * (64.0 if overcharged else 42.0)
			var p0 := destination + Vector2.from_angle(a0) * (r_spark * 0.35)
			var pm := destination + Vector2.from_angle(a0 + 0.18) * (r_spark * 0.72)
			var p1 := destination + Vector2.from_angle(a0 - 0.08) * r_spark
			_glow.draw_line(p0, pm, Color(hot, b_fade * 0.9), 2.2, true)
			_glow.draw_line(pm, p1, Color(mid_col, b_fade * 0.8), 1.8, true)

func _draw_fireball_glow() -> void:
	var orange := Color("ff5510")
	var gold := Color("ffbe3b")
	var white := Color("fff7cf")
	var split := 0.42
	if progress < split:
		var t := ease(progress / split, 1.5)
		var head := origin.lerp(destination, t)
		var dir := (destination - origin).normalized()
		if dir.is_zero_approx():
			dir = Vector2.UP
		var ortho := dir.orthogonal()
		for i in range(12):
			var u := maxf(0.0, t - float(i) * 0.032)
			var p := origin.lerp(destination, u) + ortho * sin(progress * 32.0 + float(i) * 0.9) * (4.0 + float(i) * 0.8)
			var w := 1.0 - float(i) / 12.0
			_glow.draw_circle(p, 26.0 * w + 4.0, Color(orange, w * 0.42))
			_glow.draw_circle(p, 13.0 * w + 2.0, Color(gold, w * 0.65))
		_glow.draw_circle(head, 36.0, Color(orange, 0.52))
		_glow.draw_circle(head, 22.0, Color(gold, 0.78))
		_glow.draw_circle(head, 12.0, Color(white, 0.98))
	if progress >= split - 0.03:
		var b := clampf((progress - (split - 0.03)) / (1.0 - (split - 0.03)), 0.0, 1.0)
		var fade := 1.0 - b
		var half_span := maxf(130.0, arena_rect.size.x * 0.52)
		var blast_r := 44.0 + b * maxf(170.0, half_span * 0.85)
		_glow.draw_circle(destination, blast_r * 0.55, Color(orange, fade * 0.42))
		_glow.draw_circle(destination, (1.0 - b * 0.4) * 52.0, Color(white, fade * 0.75))
		_glow.draw_arc(destination, blast_r, 0.0, TAU, 48, Color(gold, fade * 0.88), 5.0 * fade + 1.5, true)
		_glow.draw_arc(destination, blast_r * 0.72, 0.0, TAU, 40, Color(orange, fade * 0.7), 3.5, true)
		# Secondary fiery blooms on each hit target
		for r: Rect2 in target_rects:
			var tc := r.get_center()
			var tr := minf(r.size.x, r.size.y) * (0.28 + b * 0.36)
			_glow.draw_circle(tc, tr, Color(orange, fade * 0.35))
			_glow.draw_arc(tc, tr * 1.05, 0.0, TAU, 28, Color(gold, fade * 0.72), 2.5, true)
		# Flying molten embers
		for i in range(26):
			var ang := TAU * float(i) / 26.0 + hash01(i) * 0.35
			var speed := 0.45 + hash01(i, 2.0) * 0.75
			var ep := destination + Vector2(cos(ang) * blast_r * speed, sin(ang) * blast_r * 0.58 * speed - b * 24.0)
			var er := (3.0 + float(i % 3) * 1.8) * fade
			if er > 0.6:
				_glow.draw_circle(ep, er * 1.8, Color(orange, fade * 0.5))
				_glow.draw_circle(ep, er, Color(white if i % 3 == 0 else gold, fade * 0.95))

func _draw_sandstorm_glow() -> void:
	var fade := sin(progress * PI)
	if fade < 0.01:
		return
	var amber := Color("e6a243")
	var sand := Color("ffe8a6")
	var w := maxf(1280.0, arena_rect.size.x)
	var h := maxf(720.0, arena_rect.size.y)
	for i in range(14):
		var travel := fposmod(progress * 1.65 + float(i) * 0.13, 1.25) - 0.12
		var y := h * (0.08 + 0.84 * hash01(i, 1.1))
		var x0 := (travel - 0.22) * w
		var x1 := (travel + 0.16) * w
		var mid_x := (x0 + x1) * 0.5
		var sway := sin(progress * 10.0 + float(i)) * 34.0
		var pts := PackedVector2Array()
		for s in range(7):
			var u := float(s) / 6.0
			pts.append(bezier2(Vector2(x0, y + 18.0), Vector2(mid_x, y - sway), Vector2(x1, y - 16.0), u))
		_glow.draw_polyline(pts, Color(amber, fade * 0.34), 6.0, true)
		_glow.draw_polyline(pts, Color(sand, fade * 0.52), 2.0, true)
	for g in range(42):
		var gx := fposmod(hash01(g, 3.7) + progress * (0.9 + hash01(g, 5.1) * 0.8), 1.0) * w
		var gy := fposmod(hash01(g, 7.3) - progress * 0.22 + sin(progress * 9.0 + float(g)) * 0.03, 1.0) * h
		var gr := 2.0 + float(g % 3) * 1.4
		_glow.draw_circle(Vector2(gx, gy), gr * 1.8, Color(amber, fade * 0.32))
		_glow.draw_circle(Vector2(gx, gy), gr, Color(sand, fade * 0.78))

func _draw_sepulchral_glow() -> void:
	var fade := sin(progress * PI)
	if fade < 0.01:
		return
	var violet := Color("9f54f0")
	var soul := Color("66f2c2")
	var w := maxf(1280.0, arena_rect.size.x)
	var h := maxf(720.0, arena_rect.size.y)
	var start_y := h * (0.78 if from_side == 0 else 0.22)
	var end_y := h * (0.18 if from_side == 0 else 0.82)
	var crest_y := lerpf(start_y, end_y, minf(1.0, progress * 1.15))
	for ribbon in range(3):
		var pts := PackedVector2Array()
		for step in range(13):
			var ratio := float(step) / 12.0
			var wave := sin(ratio * 7.5 + progress * 11.0 + float(ribbon) * 1.7) * 22.0
			pts.append(Vector2(ratio * w, crest_y + float(ribbon - 1) * 22.0 + wave))
		var col := violet if ribbon != 1 else soul
		_glow.draw_polyline(pts, Color(col, fade * 0.42), 10.0, true)
		_glow.draw_polyline(pts, Color(col.lightened(0.35), fade * 0.72), 2.6, true)
	for pt: Vector2 in drain_points:
		var r := 26.0 + progress * 36.0
		_glow.draw_arc(pt, r, 0.0, TAU, 32, Color(violet, fade * 0.75), 3.0, true)
		for s in range(5):
			var ang := progress * 7.0 + TAU * float(s) / 5.0
			var wp := pt + Vector2.from_angle(ang) * (r * (1.0 - progress * 0.45))
			_glow.draw_circle(wp, 5.5, Color(violet, fade * 0.55))
			_glow.draw_circle(wp, 2.8, Color(soul, fade * 0.9))
	for pt: Vector2 in heal_points:
		var r := 24.0 + progress * 30.0
		_glow.draw_circle(pt, r * 0.7, Color(soul, fade * 0.25))
		_glow.draw_arc(pt, r, 0.0, TAU, 32, Color(soul, fade * 0.82), 2.8, true)
		for s in range(5):
			var ang := TAU * float(s) / 5.0 - progress * 5.0
			var wp := pt + Vector2(cos(ang) * r * 0.65, sin(ang) * r * 0.4 - progress * 32.0)
			_glow.draw_circle(wp, 4.5, Color(soul, fade * 0.85))

func _draw_necrotic_bolt_glow() -> void:
	if origin.is_equal_approx(destination):
		return
	var violet := Color("a554f7")
	var soul := Color("6ef5c8")
	var split := 0.66
	var dir := (destination - origin).normalized()
	var ortho := dir.orthogonal()
	if progress < split:
		var t := ease(progress / split, 1.3)
		for strand in range(2):
			var sign_s := 1.0 if strand == 0 else -1.0
			var col := violet if strand == 0 else soul
			var pts := PackedVector2Array()
			for i in range(10):
				var u := maxf(0.0, t - 0.28 * float(9 - i) / 9.0)
				var helix := sin(u * 18.0 + progress * 14.0) * 12.0 * sign_s
				pts.append(origin.lerp(destination, u) + ortho * helix)
			if pts.size() >= 2:
				_glow.draw_polyline(pts, Color(col, 0.55), 8.0, true)
				_glow.draw_polyline(pts, Color(col.lightened(0.4), 0.9), 2.6, true)
		var head := origin.lerp(destination, t)
		_glow.draw_circle(head, 19.0, Color(violet, 0.52))
		_glow.draw_circle(head, 8.5, Color(soul, 0.95))
	if progress >= split - 0.04:
		var b := clampf((progress - (split - 0.04)) / (1.0 - (split - 0.04)), 0.0, 1.0)
		var fade := 1.0 - b
		var ring_col := soul if heals_undead else violet
		var r := (20.0 + b * 48.0) if heals_undead else (58.0 - b * 34.0)
		_glow.draw_circle(destination, 30.0 * fade, Color(ring_col, fade * 0.42))
		_glow.draw_arc(destination, maxf(6.0, r), 0.0, TAU, 32, Color(soul if heals_undead else violet.lightened(0.25), fade * 0.9), 3.2, true)
		for i in range(7):
			var ang := TAU * float(i) / 7.0 + b * (3.0 if not heals_undead else -2.5)
			var p := destination + Vector2.from_angle(ang) * maxf(4.0, r * 0.85)
			_glow.draw_circle(p, 4.0 * fade + 1.0, Color(soul, fade * 0.9))

func _draw_holy_beam_glow() -> void:
	var fade := sin(progress * PI)
	if fade < 0.01:
		return
	var outer := Color("ff9d2e") if offensive else Color("5ee6a8")
	var gold := Color("ffd966")
	var white := Color("fffbe0")
	var half_w := maxf(34.0, target_rect.size.x * 0.34) * (1.15 - progress * 0.35)
	var top_y := maxf(-40.0, target_rect.position.y - 290.0)
	var bot_y := target_rect.get_center().y + target_rect.size.y * 0.26
	var reach_y := lerpf(top_y, bot_y, minf(1.0, progress / 0.28))
	if reach_y - top_y > 4.0 and half_w > 2.0:
		var beam_outer := PackedVector2Array([
			Vector2(destination.x - half_w * 0.65, top_y),
			Vector2(destination.x + half_w * 0.65, top_y),
			Vector2(destination.x + half_w, reach_y),
			Vector2(destination.x - half_w, reach_y)
		])
		_glow.draw_polygon(beam_outer, PackedColorArray([
			Color(outer, fade * 0.04),
			Color(outer, fade * 0.04),
			Color(gold, fade * 0.36),
			Color(gold, fade * 0.36)
		]))
		var core_w := half_w * 0.42
		var beam_core := PackedVector2Array([
			Vector2(destination.x - core_w * 0.6, top_y),
			Vector2(destination.x + core_w * 0.6, top_y),
			Vector2(destination.x + core_w, reach_y),
			Vector2(destination.x - core_w, reach_y)
		])
		_glow.draw_polygon(beam_core, PackedColorArray([
			Color(white, fade * 0.06),
			Color(white, fade * 0.06),
			Color(white, fade * 0.65),
			Color(white, fade * 0.65)
		]))
	# Sacred halo at target base
	var halo_r := maxf(36.0, target_rect.size.x * 0.44) * (0.75 + progress * 0.35)
	_glow.draw_circle(destination, halo_r * 0.72, Color(gold, fade * 0.25))
	_glow.draw_arc(destination, halo_r, 0.0, TAU, 36, Color(white, fade * 0.85), 3.0, true)
	if offensive:
		for i in range(8):
			var ray := Vector2.from_angle(TAU * float(i) / 8.0 + progress * 0.4)
			var len_r := 18.0 + progress * (58.0 if i % 2 == 0 else 36.0)
			_glow.draw_line(destination + ray * 8.0, destination + ray * len_r, Color(white if i % 2 == 0 else gold, fade * 0.92), 3.0, true)
	else:
		for i in range(8):
			var ang := TAU * float(i) / 8.0 + progress * 1.6
			var mp := destination + Vector2(cos(ang) * halo_r * 0.68, sin(ang) * halo_r * 0.32 - progress * 56.0)
			_glow.draw_line(mp - Vector2(5, 0), mp + Vector2(5, 0), Color(white, fade * 0.88), 2.2, true)
			_glow.draw_line(mp - Vector2(0, 5), mp + Vector2(0, 5), Color(white, fade * 0.88), 2.2, true)
