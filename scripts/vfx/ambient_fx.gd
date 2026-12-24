extends Control
## Lightweight ambient drifting sparks for the start menu (pure 2D _draw(), ~18 particles).
var particles: Array[Dictionary] = []
var t: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var rng := RandomNumberGenerator.new()
	rng.seed = 42077
	for _i in range(18):
		particles.append({
			"x": rng.randf(),
			"y": rng.randf(),
			"speed": rng.randf_range(0.014, 0.032),
			"sway": rng.randf_range(0.008, 0.022),
			"phase": rng.randf_range(0.0, TAU),
			"size": rng.randf_range(1.6, 3.4),
			"warm": rng.randf() > 0.35,
		})

func _process(delta: float) -> void:
	t += delta
	for p in particles:
		p.y -= float(p.speed) * delta
		if float(p.y) < -0.04:
			p.y = 1.04
	queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	if w < 10.0 or h < 10.0:
		return
	for p in particles:
		var px: float = (float(p.x) + sin(t * 0.7 + float(p.phase)) * float(p.sway)) * w
		var py: float = float(p.y) * h
		var pulse: float = 0.45 + 0.55 * sin(t * 1.9 + float(p.phase))
		var alpha: float = sin(clampf(float(p.y), 0.0, 1.0) * PI) * pulse * 0.55
		var col := Color(1.0, 0.84, 0.48, alpha) if bool(p.warm) else Color(0.72, 0.86, 1.0, alpha)
		var r: float = float(p.size)
		draw_circle(Vector2(px, py), r * 2.2, Color(col.r, col.g, col.b, alpha * 0.25))
		draw_circle(Vector2(px, py), r, col)

static func create_vignette(strength: float = 0.52) -> TextureRect:
	var tex := GradientTexture2D.new()
	tex.fill = GradientTexture2D.FILL_RADIAL
	tex.fill_from = Vector2(0.5, 0.5)
	tex.fill_to = Vector2(1.0, 1.0)
	tex.width = 256
	tex.height = 144
	var grad := Gradient.new()
	grad.colors = PackedColorArray([Color(0, 0, 0, 0), Color(0, 0, 0, 0), Color(0.01, 0.02, 0.04, strength)])
	grad.offsets = PackedFloat32Array([0.0, 0.48, 1.0])
	tex.gradient = grad
	var rect := TextureRect.new()
	rect.name = "CinematicVignette"
	rect.texture = tex
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_SCALE
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	return rect
