extends Control
signal confirmed(indices: Array)
const CardScene=preload("res://scenes/card_model.tscn")
const Match=preload("res://scripts/core/match.gd")
const UiTheme=preload("res://scripts/ui/ui_theme.gd")
const TitleFont=preload("res://assets/fonts/title_font.tres")
var game
var selected: Array=[]
var content: Control
var card_views: Array=[]
var confirm_btn: Button
var has_dealt: bool=false
var confirming: bool=false

func configure(value) -> void:
	game=value

func _ready() -> void:
	theme=UiTheme.build()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	render()

func text_label(value: String,font_size: int=20) -> Label:
	var label:=Label.new()
	label.text=value
	label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size",font_size)
	return label

func render() -> void:
	confirming=false
	card_views.clear()
	if is_instance_valid(content):
		remove_child(content)
		content.queue_free()
	content=ColorRect.new()
	content.color=Color(0.025,0.045,0.075,0.98)
	add_child(content)
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center:=CenterContainer.new()
	content.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var page:=VBoxContainer.new()
	page.add_theme_constant_override("separation",18)
	center.add_child(page)
	var heading:=text_label(GameLocale.text("OPENING HAND · FREE MULLIGAN"),30)
	heading.name="MulliganHeading"
	heading.add_theme_font_override("font",TitleFont)
	heading.modulate=Color("f0d89e")
	page.add_child(heading)
	page.add_child(UiTheme.gold_divider(0.45))
	var subtitle:=text_label(GameLocale.text("You start with 3 cards.") if game.first_player==0 else GameLocale.text("You go second: 4 cards and 1 temporary mana on your first turn."),19)
	subtitle.modulate=Color("d5e6f2")
	page.add_child(subtitle)
	var hint_lbl:=text_label(GameLocale.text("Click the cards you want to replace."),16)
	hint_lbl.modulate=Color("9eb4c8")
	page.add_child(hint_lbl)
	var row:=HBoxContainer.new()
	row.alignment=BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation",14)
	page.add_child(row)
	for i in range(game.players[0].hand.size()):
		var tile:=VBoxContainer.new()
		row.add_child(tile)
		var view=CardScene.instantiate()
		view.card_data=Match.CARD_DATA[game.players[0].hand[i]]
		view.custom_minimum_size=Vector2(288,384)
		view.pivot_offset=Vector2(144,192)
		view.gui_input.connect(card_input.bind(i))
		tile.add_child(view)
		card_views.append(view)
		update_selection_visual(view, i in selected, false)
	confirm_btn=Button.new()
	confirm_btn.name="ConfirmMulligan"
	confirm_btn.custom_minimum_size=Vector2(340,52)
	confirm_btn.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	confirm_btn.pressed.connect(animate_and_confirm)
	UiTheme.primary(confirm_btn)
	page.add_child(confirm_btn)
	update_confirm_label()
	var tip:=text_label(GameLocale.text("Normal draws begin after the mulligan."),14)
	tip.modulate=Color("91a7bc")
	page.add_child(tip)
	confirm_btn.grab_focus()
	if not has_dealt:
		has_dealt=true
		play_deal_in(heading, subtitle, confirm_btn)

func play_deal_in(heading: Control, subtitle: Control, confirm: Control) -> void:
	content.modulate.a=0.0
	var bg_tw:=content.create_tween()
	bg_tw.tween_property(content,"modulate:a",1.0,0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	for node in [heading, subtitle, confirm]:
		node.modulate.a=0.0
		var nt: Tween=node.create_tween()
		nt.tween_property(node,"modulate:a",1.0,0.28).set_delay(0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var count: int=card_views.size()
	for i in range(count):
		var view: Control=card_views[i]
		var target_y: float=view.position.y
		var fan_rot: float=(float(i)-float(count-1)*0.5)*0.075
		view.modulate.a=0.0
		view.scale=Vector2(0.76,0.76)
		view.rotation=fan_rot
		view.position.y=target_y-48.0
		var delay: float=0.06+float(i)*0.07
		var tw:=view.create_tween().set_parallel(true)
		tw.tween_property(view,"modulate:a",1.0,0.24).set_delay(delay).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tw.tween_property(view,"scale",Vector2.ONE,0.34).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tw.tween_property(view,"rotation",0.0,0.32).set_delay(delay).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(view,"position:y",target_y,0.34).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func update_selection_visual(view: Control, is_selected: bool, animate: bool) -> void:
	var existing: Control=view.get_node_or_null("MulliganSelected") as Control
	if is_selected:
		if existing==null:
			var arrow:=Label.new()
			arrow.name="MulliganSelected"
			arrow.text="↻"
			arrow.mouse_filter=Control.MOUSE_FILTER_IGNORE
			arrow.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			arrow.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
			arrow.pivot_offset=Vector2(144,192)
			arrow.add_theme_font_size_override("font_size",112)
			arrow.add_theme_color_override("font_color",Color("ffe098"))
			arrow.add_theme_color_override("font_outline_color",Color("16263c"))
			arrow.add_theme_constant_override("outline_size",8)
			view.add_child(arrow)
			arrow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			existing=arrow
			if animate:
				arrow.scale=Vector2(0.4,0.4)
				arrow.rotation=-0.8
				var at:=arrow.create_tween().set_parallel(true)
				at.tween_property(arrow,"scale",Vector2.ONE,0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				at.tween_property(arrow,"rotation",0.0,0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		if animate:
			var tw:=view.create_tween().set_parallel(true)
			tw.tween_property(view,"scale",Vector2(0.93,0.93),0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			tw.tween_property(view,"modulate",Color(0.84,0.88,0.96,0.92),0.14)
	else:
		if is_instance_valid(existing):
			existing.queue_free()
		if animate:
			var tw:=view.create_tween().set_parallel(true)
			tw.tween_property(view,"scale",Vector2.ONE,0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
			tw.tween_property(view,"modulate",Color.WHITE,0.14)

func update_confirm_label() -> void:
	if not is_instance_valid(confirm_btn):
		return
	confirm_btn.text=(GameLocale.text("Confirm swap · %d card(s)") % selected.size()) if not selected.is_empty() else GameLocale.text("Keep hand and start")

func toggle_card(index: int) -> void:
	if confirming:
		return
	var previous:=selected.duplicate()
	if index in selected:
		selected.erase(index)
	else:
		if game.mulligan_max_cards(0)==1:
			selected.clear()
		selected.append(index)
	selected.sort()
	for i in range(card_views.size()):
		var now_sel: bool=i in selected
		var was_sel: bool=i in previous
		if now_sel!=was_sel:
			update_selection_visual(card_views[i], now_sel, true)
	update_confirm_label()

func play_swap_sound() -> void:
	var stream: AudioStream = load("res://assets/audio/mulligan_swap.ogg") as AudioStream
	if stream == null:
		return
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = -4.0
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

func animate_and_confirm() -> void:
	if confirming:
		return
	confirming=true
	if is_instance_valid(confirm_btn):
		confirm_btn.disabled=true
	var chosen:=selected.duplicate()
	if not chosen.is_empty():
		play_swap_sound()
		var last_tw: Tween=null
		for i in range(chosen.size()):
			var idx: int=int(chosen[i])
			if idx<0 or idx>=card_views.size():
				continue
			var view: Control=card_views[idx]
			if not is_instance_valid(view):
				continue
			var tw:=view.create_tween().set_parallel(true)
			tw.tween_property(view,"scale:x",0.05,0.20).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
			tw.tween_property(view,"position:y",view.position.y-42.0,0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
			tw.tween_property(view,"modulate:a",0.0,0.20)
			last_tw=tw
		if last_tw!=null:
			await last_tw.finished
	if is_instance_valid(content):
		var fade:=content.create_tween()
		fade.tween_property(content,"modulate:a",0.0,0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await fade.finished
	confirmed.emit(chosen)

func card_input(event: InputEvent,index: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		toggle_card(index)
