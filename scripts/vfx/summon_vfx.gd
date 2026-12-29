extends RefCounted
## Lightweight 2D procedural VFX helpers for Chamados, creature entry, and turn banner.
## Extracted from main.gd so combat animations remain easy to maintain and run at 60fps.

const TURN_BANNER_PATH := "res://assets/ui/turn-banner.webp"
const TitleFont := preload("res://assets/fonts/title_font.tres")

static func create_apple_token() -> Control:
	var apple := Control.new()
	apple.name = "AppleProjectile"
	apple.custom_minimum_size = Vector2(30, 30)
	apple.size = Vector2(30, 30)
	apple.pivot_offset = Vector2(15, 15)
	apple.mouse_filter = Control.MOUSE_FILTER_IGNORE
	apple.draw.connect(func():
		var c := Vector2(15, 17)
		apple.draw_circle(c, 10.5, Color("d92d26"))
		apple.draw_circle(c + Vector2(-3.2, -3.2), 3.2, Color(1.0, 0.68, 0.58, 0.65))
		apple.draw_line(Vector2(15, 8), Vector2(16.5, 2.5), Color("5c3a21"), 2.6, true)
		var leaf := PackedVector2Array([Vector2(16, 6), Vector2(23, 2.5), Vector2(24.5, 7.5), Vector2(18, 8.5)])
		apple.draw_colored_polygon(leaf, Color("4fb848"))
	)
	return apple

static func animate_generous_peasant_apples(host: Node, action: Dictionary, snapshot: Array) -> void:
	if action.get("card", "") != "generous_peasant":
		return
	var targets: Array = action.get("buff_targets", [])
	if targets.is_empty():
		return
	var side: int = int(action.get("side", 0))
	var source: Control = snapshot[side].get(action.get("attacker", -1))
	if not is_instance_valid(source):
		return
	var origin: Vector2 = source.get_global_rect().get_center()
	var atk_b: int = int(action.get("buff_attack", 0))
	var hp_b: int = int(action.get("buff_health", 0))
	var text_b: String = ("+%d/+%d" % [atk_b, hp_b]) if atk_b > 0 and hp_b > 0 else ((GameLocale.text("+%d health") % hp_b) if hp_b > 0 else (GameLocale.text("+%d attack") % atk_b))
	var flights: Array[Tween] = []
	for idx in range(targets.size()):
		var target: Control = snapshot[side].get(targets[idx])
		if not is_instance_valid(target):
			continue
		var dest: Vector2 = target.get_global_rect().get_center()
		var apple := create_apple_token()
		host.vfx_layer.add_child(apple)
		apple.global_position = origin - apple.size * 0.5
		apple.queue_redraw()
		var tween := apple.create_tween()
		var delay: float = float(idx) * 0.09
		if delay > 0.0:
			tween.tween_interval(delay)
		tween.tween_method(func(u: float):
			if not is_instance_valid(apple):
				return
			var p := origin.lerp(dest, u)
			p.y -= sin(u * PI) * 84.0
			apple.global_position = p - apple.size * 0.5
			apple.rotation = u * TAU * 0.85
		, 0.0, 1.0, 0.34).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		tween.tween_callback(func():
			if is_instance_valid(apple):
				apple.queue_free()
			host.play_sound("apple_toss")
			if is_instance_valid(target):
				host.status_effect("apple_pop", target)
				host.float_result(target, text_b, Color("a8f08c"))
		)
		flights.append(tween)
	if not flights.is_empty():
		await flights.back().finished
		await host.get_tree().create_timer(0.18).timeout

static func animate_extra_chamados(host: Node, action: Dictionary, snapshot: Array) -> void:
	if action.has("whip_target"):
		var wt: Dictionary = action.whip_target
		var victim: Control = snapshot[int(wt.side)].get(wt.id)
		if is_instance_valid(victim):
			host.play_sound("whip_crack")
			host.pulse_hit_card(victim, Color(1.0, 0.42, 0.18), 6.0)
			await host.status_effect("whip_crack", victim).finished
	if action.has("returned"):
		var rt: Dictionary = action.returned
		var target: Control = snapshot[int(rt.side)].get(rt.id)
		if is_instance_valid(target):
			host.play_sound("bounce_whoosh")
			host.float_result(target, GameLocale.text("Devolvido"), Color("8ee8ff"))
			await host.status_effect("bounce_return", target).finished
	var zt: Array = action.get("zombie_transforms", [])
	if not zt.is_empty():
		host.play_sound("zombie_transform")
		var last_tween: Tween = null
		for entry in zt:
			var target: Control = snapshot[int(entry.side)].get(entry.id)
			if not is_instance_valid(target):
				continue
			spawn_zombie_transform_burst(host, target)
			host.pulse_hit_card(target, Color(0.62, 1.35, 0.56), 5.0)
			host.float_result(target, GameLocale.text("Zumbi 2/2"), Color("a9f084"))
			last_tween = host.status_effect("zombie_rise", target)
		if last_tween != null:
			await last_tween.finished

static func spawn_zombie_transform_burst(host: Node, target: Control) -> void:
	var layer: Control = host.root if host.get("root") != null else host
	var center: Vector2 = target.global_position + target.size * 0.5
	var ring := Panel.new()
	ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ring.top_level = true
	ring.z_index = 40
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.28, 0.72, 0.24, 0.28)
	style.border_color = Color(0.68, 1.0, 0.52, 0.92)
	style.set_border_width_all(4)
	style.set_corner_radius_all(90)
	ring.add_theme_stylebox_override("panel", style)
	ring.size = Vector2(56, 56)
	ring.position = center - ring.size * 0.5
	ring.pivot_offset = ring.size * 0.5
	layer.add_child(ring)
	var tw := ring.create_tween()
	tw.set_parallel(true)
	tw.tween_property(ring, "scale", Vector2(2.6, 2.6), 0.48).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(ring, "modulate:a", 0.0, 0.48).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(ring.queue_free)
	for i in range(8):
		var angle := (TAU * float(i)) / 8.0
		var wisp := ColorRect.new()
		wisp.mouse_filter = Control.MOUSE_FILTER_IGNORE
		wisp.top_level = true
		wisp.z_index = 41
		wisp.color = Color(0.62, 0.98, 0.50, 0.92) if i % 2 == 0 else Color(0.26, 0.62, 0.28, 0.85)
		wisp.size = Vector2(10, 10)
		wisp.position = center + Vector2(cos(angle), sin(angle)) * 18.0 - wisp.size * 0.5
		wisp.rotation = angle + 0.785
		layer.add_child(wisp)
		var dest := center + Vector2(cos(angle) * 58.0, sin(angle) * 42.0 - 46.0)
		var wt := wisp.create_tween()
		wt.set_parallel(true)
		wt.tween_property(wisp, "position", dest, 0.52).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		wt.tween_property(wisp, "scale", Vector2(0.25, 0.25), 0.52)
		wt.tween_property(wisp, "modulate:a", 0.0, 0.52).set_delay(0.10)
		wt.chain().tween_callback(wisp.queue_free)

static func animate_bento_scythe(host: Node, action: Dictionary, snapshot: Array) -> void:
	var targets: Array = action.get("bento_targets", [])
	if targets.is_empty():
		return
	for entry in targets:
		var victim: Control = snapshot[int(entry.side)].get(entry.id)
		if not is_instance_valid(victim):
			continue
		host.play_sound("scythe")
		host.pulse_hit_card(victim, Color(1.0, 0.28, 0.22), 7.0)
		host.jolt_arena(5.0)
		var label: String = ("−%d" % int(entry.damage)) if entry.has("damage") else GameLocale.text("Ceifado")
		host.float_result(victim, label, Color("ff8d86"))
		await host.status_effect("scythe", victim).finished
		await host.get_tree().create_timer(0.12).timeout

static func animate_entry_pop(node: Control) -> void:
	if not is_instance_valid(node):
		return
	node.pivot_offset = node.size * 0.5
	node.scale = Vector2(0.86, 0.86)
	node.modulate.a = 0.72
	var tween := node.create_tween().set_parallel(true)
	tween.tween_property(node, "scale", Vector2.ONE, 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "modulate:a", 1.0, 0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

static func show_turn_banner(host: Node, is_player_turn: bool, custom_label: String = "") -> void:
	for child in host.vfx_layer.get_children():
		if child.name == "TurnBanner":
			child.queue_free()
	var banner := Control.new()
	banner.name = "TurnBanner"
	banner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.modulate.a = 0.0
	host.vfx_layer.add_child(banner)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	banner.add_child(center)

	var holder := Control.new()
	holder.custom_minimum_size = Vector2(960, 226)
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(holder)

	if ResourceLoader.exists(TURN_BANNER_PATH):
		var art := TextureRect.new()
		art.texture = load(TURN_BANNER_PATH)
		art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		art.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if is_player_turn:
			art.modulate = Color(1.0, 0.96, 0.88, 0.98)
		else:
			art.modulate = Color(0.95, 0.56, 0.62, 0.96)
		holder.add_child(art)
	else:
		var fallback := Panel.new()
		fallback.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		fallback.mouse_filter = Control.MOUSE_FILTER_IGNORE
		holder.add_child(fallback)

	var lbl := Label.new()
	lbl.text = custom_label if not custom_label.is_empty() else (GameLocale.text("YOUR TURN") if is_player_turn else GameLocale.text("AI TURN"))
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.add_theme_font_override("font", TitleFont)
	lbl.add_theme_font_size_override("font_size", 50)
	lbl.add_theme_color_override("font_color", Color("ffe7a6") if is_player_turn else Color("f6bfc8"))
	lbl.add_theme_color_override("font_outline_color", Color("070c14"))
	lbl.add_theme_constant_override("outline_size", 7)
	holder.add_child(lbl)

	holder.pivot_offset = holder.custom_minimum_size * 0.5
	holder.scale = Vector2(0.92, 0.92)
	var tween := banner.create_tween()
	tween.set_parallel(true)
	tween.tween_property(banner, "modulate:a", 1.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(holder, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.chain().tween_interval(0.46)
	tween.chain().tween_property(banner, "modulate:a", 0.0, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.chain().tween_callback(banner.queue_free)

static func animate_moon_herald_horn(host: Control, action: Dictionary, field_nodes: Array) -> void:
	if String(action.get("card", "")) != "moon_herald":
		return
	var side: int = int(action.get("side", 0))
	var src_node: Control = field_nodes[side].get(int(action.get("attacker", -1)))
	var target_node: Control = field_nodes[side].get(int(action.get("buff_target", -1)))
	if not is_instance_valid(src_node):
		return
	host.play_sound("herald_horn")
	var layer := CanvasLayer.new()
	layer.layer = 120
	host.add_child(layer)
	var origin: Vector2 = src_node.get_global_rect().get_center()
	var rings: Array[Panel] = []
	for i in range(3):
		var ring := Panel.new()
		var st := StyleBoxFlat.new()
		st.bg_color = Color(0, 0, 0, 0)
		st.border_color = Color("ffe69e") if i != 1 else Color("b7dcff")
		st.set_border_width_all(5 - i)
		st.set_corner_radius_all(200)
		ring.add_theme_stylebox_override("panel", st)
		ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ring.size = Vector2(44, 44)
		ring.position = origin - ring.size * 0.5
		ring.pivot_offset = ring.size * 0.5
		ring.modulate = Color(1, 1, 1, 0.0)
		layer.add_child(ring)
		rings.append(ring)
		var tw := layer.create_tween()
		tw.tween_interval(i * 0.14)
		tw.tween_callback(func():
			if is_instance_valid(ring):
				ring.modulate.a = 0.95)
		tw.set_parallel(true)
		tw.tween_property(ring, "scale", Vector2(4.2, 4.2), 0.52).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(ring, "modulate:a", 0.0, 0.52).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	if is_instance_valid(target_node):
		host.status_effect("spell_buff", target_node)
		var t_pos: Vector2 = target_node.get_global_rect().get_center()
		var beam := ColorRect.new()
		beam.color = Color("ffe49a")
		beam.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var diff := t_pos - origin
		beam.size = Vector2(maxf(8.0, diff.length()), 5.0)
		beam.position = origin - Vector2(0, 2.5)
		beam.pivot_offset = Vector2(0, 2.5)
		beam.rotation = diff.angle()
		beam.modulate.a = 0.0
		layer.add_child(beam)
		var btw := layer.create_tween()
		btw.tween_interval(0.18)
		btw.tween_property(beam, "modulate:a", 0.85, 0.12)
		btw.tween_property(beam, "modulate:a", 0.0, 0.35)
	await host.get_tree().create_timer(0.75).timeout
	if is_instance_valid(layer):
		layer.queue_free()
