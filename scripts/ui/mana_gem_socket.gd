extends Control

# Lightweight socket & crystal aura drawn behind each ManaGem in the 5x2 tray.
# state: 0 = locked, 1 = spent, 2 = available, 3 = temporary
var state: int = 0:
	set(value):
		if state != value:
			state = value
			queue_redraw()

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)

func _draw() -> void:
	var center := size * 0.5
	var r := minf(size.x, size.y) * 0.46
	if r < 3.0:
		return
	# Recessed dark socket well
	draw_circle(center + Vector2(0, 1.0), r, Color(0.02, 0.04, 0.08, 0.82))
	match state:
		0: # Locked slot: carved slate socket with subtle bronze rim
			draw_arc(center, r * 0.92, 0.0, TAU, 24, Color(0.32, 0.38, 0.48, 0.34), 1.3, true)
		1: # Spent slot: empty arcane well with faint sapphire rim trace
			draw_circle(center, r * 0.72, Color(0.10, 0.24, 0.38, 0.32))
			draw_arc(center, r * 0.94, 0.0, TAU, 28, Color(0.38, 0.68, 0.92, 0.48), 1.6, true)
		2: # Available crystal: luminous sapphire-cyan halo + crisp rim
			draw_circle(center, r * 1.08, Color(0.20, 0.72, 1.0, 0.24))
			draw_circle(center, r * 0.76, Color(0.45, 0.90, 1.0, 0.22))
			draw_arc(center, r * 0.98, 0.0, TAU, 28, Color(0.62, 0.92, 1.0, 0.78), 1.7, true)
		3: # Temporary crystal: molten-gold halo + warm amber rim
			draw_circle(center, r * 1.10, Color(1.0, 0.76, 0.22, 0.28))
			draw_circle(center, r * 0.76, Color(1.0, 0.92, 0.52, 0.24))
			draw_arc(center, r * 0.98, 0.0, TAU, 28, Color(1.0, 0.88, 0.46, 0.88), 1.8, true)
