extends RefCounted

static func panel(color: Color = Color("0e1c2c"), border: Color = Color("7a653e"), padding: int = 10) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(1)
	style.border_width_top = 2 if border.a > 0.4 else 1
	style.set_corner_radius_all(10)
	style.content_margin_left = padding
	style.content_margin_right = padding
	style.content_margin_top = padding
	style.content_margin_bottom = padding
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.44)
	style.shadow_size = 7
	style.shadow_offset = Vector2(0, 2)
	return style

static func pill(fill: Color = Color(0.05, 0.10, 0.17, 0.86), border: Color = Color(0.75, 0.61, 0.36, 0.55), h_pad: int = 12, v_pad: int = 4, radius: int = 8) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	style.content_margin_left = h_pad
	style.content_margin_right = h_pad
	style.content_margin_top = v_pad
	style.content_margin_bottom = v_pad
	style.shadow_color = Color(0.0, 0.0, 0.0, 0.32)
	style.shadow_size = 4
	style.shadow_offset = Vector2(0, 1)
	return style

static func gold_divider(alpha: float = 0.42) -> HSeparator:
	var divider := HSeparator.new()
	var line := StyleBoxLine.new()
	line.color = Color(0.84, 0.69, 0.42, alpha)
	line.thickness = 1
	divider.add_theme_stylebox_override("separator", line)
	divider.custom_minimum_size.y = 4
	return divider

static func build() -> Theme:
	var theme := Theme.new()
	theme.default_font_size = 18
	theme.set_color("font_color", "Label", Color("eae6dc"))

	# Buttons
	theme.set_color("font_color", "Button", Color("f3ddb0"))
	theme.set_color("font_hover_color", "Button", Color("fff6df"))
	theme.set_color("font_pressed_color", "Button", Color("ffe7ad"))
	theme.set_color("font_focus_color", "Button", Color("fff4d6"))
	theme.set_color("font_disabled_color", "Button", Color("637486"))
	theme.set_stylebox("normal", "Button", panel(Color("152638"), Color("947b4a"), 9))
	theme.set_stylebox("hover", "Button", panel(Color("233b52"), Color("e8c882"), 9))
	theme.set_stylebox("pressed", "Button", panel(Color("0d1826"), Color("f0d596"), 9))
	var disabled_btn := panel(Color("0e1824"), Color("2a3846"), 9)
	disabled_btn.shadow_size = 2
	theme.set_stylebox("disabled", "Button", disabled_btn)
	var focus := panel(Color(0, 0, 0, 0), Color("88d2f2"), 9)
	focus.set_border_width_all(2)
	focus.shadow_size = 0
	theme.set_stylebox("focus", "Button", focus)

	# OptionButton & PopupMenu
	theme.set_stylebox("normal", "OptionButton", panel(Color("122233"), Color("8c7446"), 9))
	theme.set_stylebox("hover", "OptionButton", panel(Color("1e354b"), Color("dfbe78"), 9))
	theme.set_stylebox("pressed", "OptionButton", panel(Color("0b1623"), Color("e8ca86"), 9))
	theme.set_color("font_color", "OptionButton", Color("f0e4ca"))
	theme.set_color("font_hover_color", "OptionButton", Color("fff6df"))
	theme.set_stylebox("panel", "PopupMenu", panel(Color("0c1826"), Color("b89658"), 8))
	var popup_hover := pill(Color("21394f"), Color("d8b774"), 8, 4, 6)
	theme.set_stylebox("hover", "PopupMenu", popup_hover)
	theme.set_color("font_color", "PopupMenu", Color("e8e0cf"))
	theme.set_color("font_hover_color", "PopupMenu", Color("fff5dc"))

	# Panels & Dialogs
	theme.set_stylebox("panel", "PanelContainer", panel(Color("0e1c2c"), Color("7e6840"), 12))
	var dialog_panel := panel(Color("0d1a29"), Color("b39257"), 18)
	dialog_panel.set_border_width_all(2)
	dialog_panel.shadow_size = 18
	theme.set_stylebox("embedded_border", "Window", dialog_panel)

	# LineEdit
	theme.set_stylebox("normal", "LineEdit", panel(Color("09131f"), Color("6e5c3b"), 10))
	theme.set_stylebox("focus", "LineEdit", panel(Color("0f1e30"), Color("9ad4f0"), 10))
	theme.set_color("font_color", "LineEdit", Color("f0e8d9"))

	# Sliders (Options audio controls)
	var slider_track := pill(Color("08111c"), Color("5b4d33"), 4, 5, 5)
	slider_track.shadow_size = 0
	var slider_fill := pill(Color("2c6386"), Color("8cd2f5"), 4, 5, 5)
	slider_fill.shadow_size = 0
	var slider_fill_hi := pill(Color("3b7ca3"), Color("b8e8ff"), 4, 5, 5)
	slider_fill_hi.shadow_size = 0
	theme.set_stylebox("slider", "HSlider", slider_track)
	theme.set_stylebox("grabber_area", "HSlider", slider_fill)
	theme.set_stylebox("grabber_area_highlight", "HSlider", slider_fill_hi)

	# Tooltips
	var tip_box := pill(Color(0.04, 0.08, 0.14, 0.96), Color("c4a162"), 12, 8, 8)
	tip_box.shadow_size = 8
	theme.set_stylebox("panel", "TooltipPanel", tip_box)
	theme.set_color("font_color", "TooltipLabel", Color("f3ecdc"))

	theme.set_constant("separation", "HBoxContainer", 8)
	theme.set_constant("separation", "VBoxContainer", 6)
	return theme

static func primary(button: Button) -> void:
	var normal := panel(Color("224436"), Color("c8b06c"), 9)
	normal.set_border_width_all(2)
	var hover := panel(Color("315e49"), Color("f0da96"), 9)
	hover.set_border_width_all(2)
	var pressed := panel(Color("173026"), Color("e2c982"), 9)
	pressed.set_border_width_all(2)
	button.add_theme_stylebox_override("normal", normal)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", Color("f7ecd0"))
	button.add_theme_color_override("font_hover_color", Color("fffbe8"))
	bind_juice(button)

static func bind_juice(button: Button) -> void:
	if button.get_meta("juice_bound", false):
		return
	button.set_meta("juice_bound", true)
	button.resized.connect(func(): button.pivot_offset = button.size * 0.5)
	button.mouse_entered.connect(func():
		if button.disabled: return
		button.pivot_offset = button.size * 0.5
		var tw := button.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(button, "scale", Vector2(1.03, 1.03), 0.10))
	button.mouse_exited.connect(func():
		button.pivot_offset = button.size * 0.5
		var tw := button.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(button, "scale", Vector2.ONE, 0.12))
	button.button_down.connect(func():
		if button.disabled: return
		button.pivot_offset = button.size * 0.5
		button.scale = Vector2(0.97, 0.97))
	button.button_up.connect(func():
		button.pivot_offset = button.size * 0.5
		button.scale = Vector2(1.03, 1.03) if button.is_hovered() and not button.disabled else Vector2.ONE)
