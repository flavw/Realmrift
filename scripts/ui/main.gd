extends Control

@export var enable_opening := true
@export_range(-1,1) var starting_player := -1
const MulliganView = preload("res://scripts/ui/mulligan_view.gd")
var mulligan_layer: CanvasLayer
var mulligan_view: Control
var discovery_layer: CanvasLayer

const ArtViewer = preload("res://scripts/ui/art_viewer.gd")
var preview_ticket := 0
var pending_preview_owner: Control
const Match = preload("res://scripts/core/match.gd")
const Adventure=preload("res://scripts/adventure/adventure_state.gd")
const AdventureSave=preload("res://scripts/adventure/adventure_save.gd")
const MatchSetup=preload("res://scripts/core/match_setup.gd")
const BattleBoard=preload("res://scripts/ui/board.gd")
const DeckStoreScript = preload("res://scripts/core/deck_store.gd")
const DeckEditorScene = preload("res://scenes/deck_editor.tscn")
var enemy_deck_style := 1
var combat_menu_layer: CanvasLayer
var deck_store = DeckStoreScript.new()
var enemy_deck: Array=Match.default_deck(enemy_deck_style)
var duel: DuelMatch = Match.new(deck_store.active_cards(), enemy_deck)
var deck_editor: Control
var deck_editor_layer: CanvasLayer
var rogue_choice_dialog: AcceptDialog
var summoning := -1
var needs_deck_fix := false
var casting := -1
var spell_targets: Array=[]
var arcane_cursor_active:=false
var physical_cursor_active:=false
var heal_cursor_active:=false
var cursor_damage_badge: Label
var log_dialog: AcceptDialog
var log_text: RichTextLabel
var log_card_dialog: PopupPanel
var log_card_view: Control
var mana_preview_owner: Control
var log_count: int=-1
var network_mode:=false
var network_queue: Array=[]
var network_animating:=false
const NetworkRules=preload("res://scripts/network/network_duel.gd")

func _process(_delta: float) -> void:
	if is_instance_valid(log_dialog) and log_dialog.visible and log_count!=duel.history.size():
		refresh_match_log()
	var necrotic_heal_aim: bool=can_act() and necrotic_aim_heals()
	var heal_aiming: bool=necrotic_heal_aim or (can_act() and (healing or (casting>=0 and casting<duel.players[0].hand.size() and Match.CARD_DATA[duel.players[0].hand[casting]].spell_effect in [CardData.SpellEffect.RESTORE,CardData.SpellEffect.RECONSTRUCT])))
	var shot_available: bool=can_act() and magic and selected>=0 and selected<duel.players[0].board.size() and duel.has_magic_target(0,selected)
	var spell_available: bool=can_act() and casting>=0 and casting<duel.players[0].hand.size() and duel.has_spell_target(0,casting) and (Match.CARD_DATA[duel.players[0].hand[casting]].faction==CardData.Faction.MAGE or aimed_magic_damage()>=0)
	var aiming:bool=can_act() and not ArtViewer.is_open(self) and not heal_aiming and (shot_available or spell_available)
	var physical:bool=can_act() and not ArtViewer.is_open(self) and not magic and not healing and casting<0 and summoning<0 and selected>=0 and selected<duel.players[0].board.size() and duel.players[0].board[selected].ready and Match.physical_attack(duel.players[0].board[selected])>0 and not duel.players[0].board[selected].get("wall",false) and not duel.players[0].board[selected].get("end_random_attack",false) and is_enemy_target_hovered()
	update_cursor_damage(aiming or necrotic_heal_aim)
	if aiming==arcane_cursor_active and physical==physical_cursor_active and heal_aiming==heal_cursor_active:return
	arcane_cursor_active=aiming
	physical_cursor_active=physical
	heal_cursor_active=heal_aiming
	var cursor:Texture2D=preload("res://assets/ui/heal-cursor.svg") if heal_aiming else preload("res://assets/ui/arcane-cursor.svg") if aiming else preload("res://assets/ui/attack-cursor.svg") if physical else null
	for shape in [Input.CURSOR_ARROW,Input.CURSOR_POINTING_HAND]:Input.set_custom_mouse_cursor(cursor,shape,Vector2(24,24) if aiming or physical or heal_aiming else Vector2.ZERO)

func aimed_magic_damage(target_side: int=1,target_index: int=-2) -> int:
	var victim: Dictionary={}
	if target_side in [0,1] and target_index>=0 and target_index<duel.players[target_side].board.size():victim=duel.players[target_side].board[target_index]
	var amount: int=-1
	if casting>=0 and casting<duel.players[0].hand.size():
		var card: Dictionary=Match.CARDS[duel.players[0].hand[casting]]
		if int(card.spell_effect) in [CardData.SpellEffect.ARCANE,CardData.SpellEffect.CONDUCTIVE,CardData.SpellEffect.AREA_ARCANE,CardData.SpellEffect.MAGIC_MISSILES,CardData.SpellEffect.ROOTS]:
			amount=duel.spell_damage(0,card,victim)
	elif magic and not healing and selected>=0 and selected<duel.players[0].board.size():
		var unit: Dictionary=duel.players[0].board[selected]
		if unit.ready and int(unit.get("necrotic_damage",0))>0:
			amount=int(unit.necrotic_damage)+duel.magic_bonus(0)
			if not victim.is_empty():
				if Match.has_type(victim,CardData.CreatureType.ARTIFACT) or victim.get("spell_immune",false):return 0
				if Match.is_undead(victim):return mini(amount,maxi(0,int(victim.get("max_health",victim.health))-int(victim.health)))
		elif unit.ready and int(unit.get("magic_damage",0))>0 and not unit.get("root_power",false):amount=int(unit.magic_damage)+duel.magic_bonus(0)
	if amount>=0 and not victim.is_empty() and (victim.get("spell_immune",false) or int(victim.get("antimagic",0))>0):return 0
	return amount

func aimed_cursor_target() -> Dictionary:
	var hovered: Node=get_viewport().gui_get_hovered_control()
	while is_instance_valid(hovered):
		if hovered.has_meta("target_index"):
			return {"side":int(hovered.get_meta("ability_context",{}).get("side",1)),"index":int(hovered.get_meta("target_index"))}
		if hovered.name=="EnemyCastle":return {"side":1,"index":-1}
		hovered=hovered.get_parent()
	return {"side":1,"index":-2}

func necrotic_aim_heals() -> bool:
	if not magic or selected<0 or selected>=duel.players[0].board.size() or int(duel.players[0].board[selected].get("necrotic_damage",0))<=0:return false
	var target: Dictionary=aimed_cursor_target()
	return target.side in [0,1] and target.index>=0 and target.index<duel.players[target.side].board.size() and Match.is_undead(duel.players[target.side].board[target.index])

func update_cursor_damage(aiming: bool) -> void:
	var target: Dictionary=aimed_cursor_target() if aiming else {}
	var amount: int=aimed_magic_damage(int(target.get("side",1)),int(target.get("index",-2))) if aiming else -1
	if amount<0:
		if is_instance_valid(cursor_damage_badge):cursor_damage_badge.hide()
		return
	if not is_instance_valid(cursor_damage_badge):
		var layer:=CanvasLayer.new();layer.name="AimCursorLayer";layer.layer=120;add_child(layer)
		cursor_damage_badge=Label.new();cursor_damage_badge.name="CursorMagicDamage"
		cursor_damage_badge.mouse_filter=Control.MOUSE_FILTER_IGNORE
		cursor_damage_badge.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		cursor_damage_badge.add_theme_font_size_override("font_size",20)
		cursor_damage_badge.add_theme_stylebox_override("normal",UiTheme.panel(Color("11233b"),Color("aa9cde"),4))
		cursor_damage_badge.add_theme_color_override("font_outline_color",Color("071525"))
		cursor_damage_badge.add_theme_constant_override("outline_size",3)
		layer.add_child(cursor_damage_badge)
	var restoring: bool=necrotic_aim_heals()
	cursor_damage_badge.text=("+" if restoring else "")+str(amount)
	cursor_damage_badge.add_theme_color_override("font_color",Color("7bf2b0") if restoring else Color("ffaca5") if amount==0 else Color("c6edff"))
	cursor_damage_badge.reset_size()
	var mouse: Vector2=get_viewport().get_mouse_position()+Vector2(14,14)
	var limit: Vector2=get_viewport_rect().size-cursor_damage_badge.size-Vector2(4,4)
	cursor_damage_badge.position=mouse.clamp(Vector2(4,4),limit.max(Vector2(4,4)))
	cursor_damage_badge.show()

func is_enemy_target_hovered() -> bool:
	var hovered: Node=get_viewport().gui_get_hovered_control()
	while is_instance_valid(hovered):
		if hovered.get_meta("enemy_attack_target",false):return true
		hovered=hovered.get_parent()
	return false

func _exit_tree() -> void:
	for shape in [Input.CURSOR_ARROW,Input.CURSOR_POINTING_HAND]:Input.set_custom_mouse_cursor(null,shape)
	for player in sounds.values():
		if is_instance_valid(player):
			player.stop()
			player.stream=null
var selected := -1
var magic := false
var healing := false
var quick_healing := false
var busy := false
var root: VBoxContainer
const CardScene = preload("res://scenes/card_model.tscn")
const FieldScene = preload("res://scenes/field_card.tscn")
const CardVfxSkin = preload("res://scripts/ui/card_skin.gd")
const UiTheme = preload("res://scripts/ui/ui_theme.gd")
const GameDisplaySettings=preload("res://scripts/core/game_display.gd")
const ResultScene = preload("res://scenes/result_overlay.tscn")
var forecast_panel: PanelContainer
var forecast_owner: Control
var preview: Control
var preview_owner: Control
var field_nodes: Array = [{}, {}]
var visual_dead_cards: Array = [[], []]
var board_background: Control
var input_shield: Control
var sounds: Dictionary = {}
const Music=preload("res://scripts/core/game_music.gd")
var music: Node
const StatusVfx=preload("res://scripts/vfx/status_vfx.gd")
const SpellVfx=preload("res://scripts/vfx/spell_vfx.gd")
const HolyNovaVfx=preload("res://scripts/vfx/holy_nova_vfx.gd")
const SummonVfx=preload("res://scripts/vfx/summon_vfx.gd")
const ManaGemSocket=preload("res://scripts/ui/mana_gem_socket.gd")
const CombatLethalTexture=preload("res://assets/ui/combat-lethal-sigil.webp")
var forecast_sigils: Array[Control]=[]
var forecast_stat_nodes: Array[Control]=[]
var ai_speed_multiplier := 1.0
var last_entered_ids: Array[int] = []
var deal_opening_hand: bool = false
var last_rendered_hand_size: int = -1
const TitleFont=preload("res://assets/fonts/title_font.tres")
var block_feedback_until: int=0
var vfx_layer: CanvasLayer
var targeting_arrow: Control
var muted := false
var result_shown := false
var result_layer: CanvasLayer
var result_overlay: Control
var sound_counts: Dictionary = {}
var rules_dialog: AcceptDialog
var options_dialog: AcceptDialog
var playtest_duel: DuelMatch
var playtest_turns: Array[Dictionary]=[]
var pending_rewind := -1

func _input(event: InputEvent) -> void:
	if ArtViewer.is_open(self):
		return
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if event.keycode in [KEY_F9,KEY_F10] and event.ctrl_pressed and event.shift_pressed and not event.alt_pressed and not event.meta_pressed:
		get_viewport().set_input_as_handled()
		if event.keycode==KEY_F9:playtest_rewind()
		else:playtest_win()
		return
	if event.ctrl_pressed or event.alt_pressed or event.meta_pressed or event.shift_pressed:
		return
	if event.keycode==KEY_ESCAPE:
		if is_instance_valid(options_dialog) and options_dialog.visible:
			options_dialog.hide()
		elif is_instance_valid(log_card_dialog) and log_card_dialog.visible:
			log_card_dialog.hide()
		elif is_instance_valid(log_dialog) and log_dialog.visible:
			log_dialog.hide()
		elif is_instance_valid(rules_dialog) and rules_dialog.visible:
			rules_dialog.hide()
		elif is_instance_valid(deck_editor):return
		elif is_instance_valid(combat_menu_layer):close_combat_menu()
		else:open_combat_menu()
		get_viewport().set_input_as_handled()
		return
	var turn_key: bool = event.keycode in [KEY_ENTER, KEY_KP_ENTER, KEY_KP_0] or event.physical_keycode == KEY_KP_0
	if not turn_key or not can_act():
		return
	if is_instance_valid(rules_dialog) and rules_dialog.visible:
		return
	var focus := get_viewport().gui_get_focus_owner()
	if focus is LineEdit or focus is TextEdit:
		return
	get_viewport().set_input_as_handled()
	end_turn()

func playtest_win() -> bool:
	if network_mode:return false
	if duel==null or duel.winner!=-1 or busy or result_shown or is_instance_valid(deck_editor):return false
	if is_instance_valid(mulligan_layer):
		remove_child(mulligan_layer);mulligan_layer.queue_free();mulligan_layer=null;mulligan_view=null
	duel.opening=false
	duel.last_action={"kind":"playtest_win","side":0,"dead":[]}
	if duel.creature_boss_id>=0:
		for unit in duel.players[1].board:
			if unit.id==duel.creature_boss_id:unit.health=0
		duel.remove_dead();duel.refresh_auras()
	else:duel.players[1].hp=0
	duel.winner=0
	duel.log_event(GameLocale.text("Playtest victory."),0)
	selected=-1;casting=-1;summoning=-1
	redraw()
	return true

func playtest_rewind() -> bool:
	if network_mode or duel.opening or duel!=playtest_duel or is_instance_valid(deck_editor) or pending_rewind>=0:return false
	if Adventure.current!=null and duel.adventure_rules.get("enabled",false) and not adventure_active():return false
	var index:=playtest_turns.size()-1
	if index>=0 and playtest_turns[index].turn_serial==duel.turn_serial:index-=1
	if index<0:return false
	pending_rewind=index
	if not busy:redraw()
	return true

func sync_playtest_turn() -> void:
	if network_mode:return
	if playtest_duel!=duel:
		playtest_duel=duel
		playtest_turns.clear()
		pending_rewind=-1
	if busy:return
	if pending_rewind>=0:
		var snapshot: Dictionary=playtest_turns[pending_rewind].duplicate(true)
		playtest_turns.resize(pending_rewind+1)
		pending_rewind=-1
		AdventureSave.restore_fields(duel,snapshot)
		clear_result()
		result_shown=false
		selected=-1;casting=-1;summoning=-1;magic=false;healing=false;quick_healing=false
		for effect in vfx_layer.get_children():effect.queue_free()
	if duel.opening or duel.turn!=0 or duel.winner!=-1:return
	if playtest_turns.is_empty() or playtest_turns.back().turn_serial!=duel.turn_serial:
		playtest_turns.append(AdventureSave.fields(duel).duplicate(true))

func play_sound(kind: String) -> void:
	if sounds.has(kind) and not muted:
		sound_counts[kind] = int(sound_counts.get(kind, 0)) + 1
		sounds[kind].pitch_scale = 1.0 if kind in ["victory"] else randf_range(0.96, 1.04)
		sounds[kind].play()

func toggle_sound() -> void:
	muted = not muted
	music.set_muted(muted)
	for player in sounds.values():
		player.volume_db = -80 if muted else Music.volume_db(music.effects_volume,-10.0)
	redraw()

func update_effect_volume() -> void:
	for player in sounds.values():player.volume_db=-80.0 if muted else Music.volume_db(music.effects_volume,-10.0)

func set_busy(value: bool) -> void:
	busy = value
	input_shield.visible = value
	if value:
		if is_instance_valid(cursor_damage_badge):cursor_damage_badge.hide()
		hide_preview()
		get_viewport().gui_release_focus()

func _ready() -> void:
	network_mode=DuelNetwork.in_match
	music=Music.ensure(get_tree())
	music.play_combat()
	muted=muted or music.muted
	music.set_muted(muted)
	board_background = BattleBoard.new()
	board_background.name="BattleBoard"
	board_background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(board_background)
	var vignette:=preload("res://scripts/vfx/ambient_fx.gd").create_vignette(0.46)
	add_child(vignette)
	theme = UiTheme.build()
	var overlay := CanvasLayer.new()
	overlay.layer = 20
	add_child(overlay)
	preview = CardScene.instantiate()
	preview.custom_minimum_size = Vector2.ZERO
	preview.size = Vector2(396, 528)
	preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	preview.hide()
	overlay.add_child(preview)
	var lock_layer := CanvasLayer.new()
	lock_layer.layer = 12
	add_child(lock_layer)
	vfx_layer = CanvasLayer.new()
	vfx_layer.layer = 11
	add_child(vfx_layer)
	targeting_arrow = preload("res://scripts/vfx/targeting_arrow.gd").new()
	targeting_arrow.name = "TargetingArrow"
	vfx_layer.add_child(targeting_arrow)
	input_shield = Control.new()
	input_shield.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	input_shield.mouse_filter = Control.MOUSE_FILTER_STOP
	input_shield.hide()
	lock_layer.add_child(input_shield)
	for kind in ["summon","summon_vanguard","summon_vanguard_2","summon_arcane","summon_arcane_2","summon_village","summon_village_2","summon_underworld","summon_underworld_2","summon_luminaries","summon_luminaries_2","summon_ruin","summon_ruin_2","summon_wilds","summon_wilds_2","summon_necropolis","summon_necropolis_2","summon_wastes","summon_wastes_2","attack","death","magic","victory","castle","block","heal","poison_apply","poison_tick","fury","draw","devotion","regeneration","poison_throw","buff","resonance","fire","trap_arrow","holy_nova","radiant_cure","necrotic_shot","scythe","apple_toss","herald_horn","trample_slam","bleed_slash","cultivate","pride_boost","quick_strike","pack_howl","whip_crack","bounce_whoosh","zombie_rise","zombie_transform","card_draw","mulligan_swap","illusion_shatter","astral","lightning","fireball","sandstorm","necrotic","roots","holy_beam","shadow","fortify","roar","antimagic","acid"]:
		var player := AudioStreamPlayer.new()
		player.stream = load("res://assets/audio/%s.ogg" % kind)
		player.volume_db = Music.volume_db(music.effects_volume,-10.0)
		player.max_polyphony = 6
		add_child(player)
		sounds[kind] = player
	music.audio_settings_changed.connect(update_effect_volume)
	enemy_deck=MatchSetup.choose_enemy(deck_store)
	if enable_opening:
		duel = Match.new(deck_store.active_cards(),enemy_deck,randi_range(0,1) if starting_player<0 else starting_player,true)
	else:
		duel = Match.new(deck_store.active_cards(),enemy_deck)
	if not network_mode and Adventure.current!=null and Adventure.current.in_combat:
		enemy_deck=Adventure.current.enemy
		if Adventure.current.step==Adventure.current.current_stage_count()-1 and Adventure.current.encounter=="":Adventure.current.encounter=Adventure.current.boss_encounter()
		if Adventure.current.saved_duel!=null:
			duel=Adventure.current.saved_duel
		else:
			duel=Match.new(Adventure.current.deck,enemy_deck,randi_range(0,1) if starting_player<0 else starting_player,true,Adventure.current.rules())
	if network_mode:
		NetworkRules.apply_view(duel,DuelNetwork.latest_state)
		DuelNetwork.state_received.connect(network_receive)
		DuelNetwork.connection_lost.connect(network_disconnected)
		DuelNetwork.command_rejected.connect(network_rejected)
	apply_battle_board()
	redraw()
	if network_mode:
		if duel.opening:network_mulligan()
		return
	if not adventure_active() and not Match.valid_deck(deck_store.active_cards()):
		needs_deck_fix=true
		open_decks()
	elif duel.opening:show_mulligan()
	elif adventure_active() and Adventure.current.saved_duel!=null and duel.turn==1:call_deferred("run_ai_turn")

func label_text(value: String, size: int = 18) -> Label:
	var l := Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size", size)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l

func button(value: String, callback: Callable, enabled: bool = true) -> Button:
	var b := Button.new()
	b.text = value
	b.disabled = not enabled
	b.custom_minimum_size.y = 38
	b.pressed.connect(callback)
	return b

func ability_button(symbol: String, value: String, callback: Callable, enabled: bool = true, active: bool = false) -> Button:
	var control := button("", callback, enabled)
	mark_action_mode(control,active)
	control.name="Ability_"+symbol
	control.tooltip_text=value
	var font: Font=get_theme_font("font","Button")
	control.custom_minimum_size=Vector2(font.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+64,44)
	var content:=HBoxContainer.new()
	content.name="AbilityContents"
	content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	content.offset_left=12;content.offset_right=-12;content.offset_top=6;content.offset_bottom=-6
	content.add_theme_constant_override("separation",8)
	content.mouse_filter=Control.MOUSE_FILTER_IGNORE
	control.add_child(content)
	var icon:=TextureRect.new()
	icon.name="AbilitySymbol"
	icon.texture=CardVfxSkin.texture(symbol)
	icon.custom_minimum_size=Vector2(32,32)
	icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
	content.add_child(icon)
	var caption:=Label.new()
	caption.text=value
	if active:caption.add_theme_color_override("font_color",Color("a5fff0"))
	caption.add_theme_font_size_override("font_size",18)
	caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	caption.mouse_filter=Control.MOUSE_FILTER_IGNORE
	content.add_child(caption)
	if not enabled:content.modulate=Color(0.55,0.6,0.65)
	return control

func mark_action_mode(control: Button,active: bool) -> void:
	control.toggle_mode=true
	control.button_pressed=active
	control.set_meta("active_mode",active)
	if not active:return
	var style:=UiTheme.panel(Color("234951"),Color("74f0d8"),8)
	style.set_border_width_all(3)
	control.add_theme_stylebox_override("normal",style)
	control.add_theme_stylebox_override("pressed",style)
	control.add_theme_color_override("font_color",Color("a5fff0"))

func latest_enemy_action() -> String:
	for index in range(duel.history.size()-1,-1,-1):
		if index>=duel.history_sides.size() or duel.history_sides[index]!=1:continue
		var entry: String=duel.history[index]
		if entry.begins_with(GameLocale.text("AI turn")) or entry.begins_with(GameLocale.text("AI: Drew")) or entry.begins_with(GameLocale.text("Your turn")) or entry.begins_with(GameLocale.text("You: Drew")):continue
		return (GameLocale.text("Opponent\'s last action: ") if network_mode else GameLocale.text("AI\'s last action: "))+entry
	return ""

func redraw() -> void:
	sync_playtest_turn()
	if adventure_active() and duel.winner==-1 and not Adventure.current.get_meta("skip_save",false):
		Adventure.current.saved_duel=duel
		Adventure.current.save_checkpoint()
	if casting<0:spell_targets.clear()
	duel.refresh_auras()
	hide_preview()
	field_nodes = [{}, {}]
	if is_instance_valid(root):
		remove_child(root)
		root.queue_free()
	root = VBoxContainer.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.offset_left = 28
	root.offset_right = -28
	root.offset_top = 16
	root.offset_bottom = -8
	root.add_theme_constant_override("separation", 6)
	add_child(root)
	var compact_boss_header: bool=duel.creature_boss_id>=0
	var header:=Control.new()
	header.name="EnemyCitadel"
	header.custom_minimum_size.y=36 if compact_boss_header else 104
	header.z_index=2 if compact_boss_header else 0
	root.add_child(header)
	var center:=CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter=Control.MOUSE_FILTER_IGNORE
	header.add_child(center)
	var enemy_identity:=VBoxContainer.new()
	enemy_identity.alignment=BoxContainer.ALIGNMENT_BEGIN if compact_boss_header else BoxContainer.ALIGNMENT_CENTER
	enemy_identity.add_theme_constant_override("separation",3)
	center.add_child(enemy_identity)
	var enemy_hud_plate:=PanelContainer.new()
	enemy_hud_plate.name="EnemyHudBackdrop"
	enemy_hud_plate.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var enemy_plate_style:=UiTheme.pill(Color(0.04,0.08,0.14,0.74),Color(0.76,0.46,0.52,0.45),10,6,9)
	enemy_plate_style.border_width_left=3
	enemy_hud_plate.add_theme_stylebox_override("panel",enemy_plate_style)
	enemy_hud_plate.position=Vector2(0,2)
	enemy_hud_plate.size=Vector2(540,94)
	header.add_child(enemy_hud_plate)
	var enemy_name:=label_text(opponent_label(),21)
	enemy_name.name="EnemyDeckName"
	enemy_name.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
	enemy_name.modulate=Color("f3d8e2")
	enemy_name.add_theme_color_override("font_outline_color",Color("060d16"))
	enemy_name.add_theme_constant_override("outline_size",3)
	header.add_child(enemy_name)
	enemy_name.position=Vector2(12,6)
	var enemy_counts:=label_text(GameLocale.text("Hand %d · Deck %d") % [duel.players[1].hand.size(),duel.players[1].deck.size()],14)
	enemy_counts.name="EnemyCardCounts"
	enemy_counts.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
	enemy_counts.modulate=Color("b8cce0")
	header.add_child(enemy_counts)
	enemy_counts.position=Vector2(12,36)
	var last_enemy_action:=label_text(latest_enemy_action(),15)
	last_enemy_action.name="LastEnemyAction"
	last_enemy_action.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
	last_enemy_action.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	last_enemy_action.modulate=Color("d4e8f2")
	last_enemy_action.tooltip_text=last_enemy_action.text+GameLocale.text("\nUse the eye to open the full match log.")
	header.add_child(last_enemy_action)
	last_enemy_action.position=Vector2(12,62)
	last_enemy_action.size=Vector2(516,28)
	var enemy_mana:=label_text("%d / %d%s" % [int(duel.players[1].mana)-int(duel.players[1].get("temporary_mana",0)),duel.players[1].max_mana," +%d" % duel.players[1].temporary_mana if int(duel.players[1].get("temporary_mana",0))>0 else ""],19)
	enemy_mana.name="EnemyMana"
	enemy_mana.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	enemy_mana.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	enemy_mana.add_theme_stylebox_override("normal",UiTheme.pill(Color(0.05,0.11,0.19,0.84),Color(0.45,0.72,0.92,0.58),10,2,8))
	header.add_child(enemy_mana)
	enemy_mana.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	enemy_mana.offset_left=-212;enemy_mana.offset_right=-48;enemy_mana.offset_top=2;enemy_mana.offset_bottom=36
	enemy_mana.modulate=Color("bce4ff")
	enemy_mana.tooltip_text=GameLocale.text("Opponent\'s available / maximum mana")
	if duel.creature_boss_id>=0:
		var objective_text: String=GameLocale.text("WIN CONDITION: DEFEAT NADIR") if duel.is_buried_king() else GameLocale.text("WIN CONDITION: DEFEAT THE DRAGON") if duel.is_dragon_boss() else GameLocale.text("WIN CONDITION: DEFEAT THE MIMIC")
		var objective:=label_text(objective_text,22)
		objective.name="CreatureBossObjective"
		objective.modulate=Color("f4d891")
		enemy_identity.add_child(objective)
		if not duel.castle_traps[1].is_empty():
			var traps:=HBoxContainer.new();traps.alignment=BoxContainer.ALIGNMENT_CENTER;enemy_identity.add_child(traps);add_trap_indicators(1,traps)
		var reserve:=Control.new();reserve.name="KingManaReserve" if duel.is_buried_king() else "DragonManaReserve" if duel.is_dragon_boss() else "MimicManaReserve"
		header.add_child(reserve)
		reserve.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
		reserve.offset_left=-250;reserve.offset_right=-50;reserve.offset_top=35;reserve.offset_bottom=103
		add_mana(1,reserve,200 if duel.boss_mana_cap()==5 else 190 if duel.boss_mana_cap()==4 else 150)
		enemy_mana.text="%d / %d" % [duel.players[1].mana,duel.boss_mana_cap()]
	else:add_hero(1,enemy_identity)
	var settings:=button("",open_combat_menu)
	settings.name="CombatSettings"
	settings.icon=CardVfxSkin.texture("settings-icon")
	settings.expand_icon=true
	settings.add_theme_constant_override("icon_max_width",24)
	settings.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	settings.offset_left=-36;settings.offset_right=0;settings.offset_top=0;settings.offset_bottom=36
	settings.tooltip_text=GameLocale.text("Combat menu · Esc")
	header.add_child(settings)
	var history_button:=button("",show_match_log)
	history_button.name="MatchLogButton"
	history_button.icon=preload("res://assets/ui/eye-icon.svg")
	history_button.expand_icon=true
	history_button.add_theme_constant_override("icon_max_width",25)
	header.add_child(history_button)
	history_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	history_button.offset_left=-36;history_button.offset_right=0;history_button.offset_top=44;history_button.offset_bottom=80
	history_button.tooltip_text=GameLocale.text("Full match log")
	add_board(1)
	var status:=selection_hint()
	var status_panel := PanelContainer.new()
	var active_aim: bool = casting>=0 or summoning>=0
	var hint_style: StyleBox = UiTheme.pill(Color(0.07,0.20,0.25,0.92),Color("64e3d6"),14,6,8) if active_aim else (UiTheme.pill(Color(0.04,0.08,0.14,0.74),Color(0.55,0.68,0.82,0.36),14,6,8) if not status.is_empty() else StyleBoxEmpty.new())
	status_panel.add_theme_stylebox_override("panel",hint_style)
	var command_bar:=HBoxContainer.new()
	command_bar.name="BattleCommands"
	command_bar.custom_minimum_size.y=48
	command_bar.add_theme_constant_override("separation",12)
	root.add_child(command_bar)
	status_panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	command_bar.add_child(status_panel)
	var status_text := label_text(status, 18)
	status_text.horizontal_alignment=HORIZONTAL_ALIGNMENT_LEFT
	status_text.custom_minimum_size.x=120
	status_text.name="BattleHint"
	status_text.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	status_text.modulate = Color("aad7ec") if duel.turn == 0 else Color("cbb9dd")
	status_panel.add_child(status_text)
	var actions := HBoxContainer.new()
	actions.alignment = BoxContainer.ALIGNMENT_END
	actions.name="BattleActions"
	actions.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	command_bar.add_child(actions)
	var all_attack:=button(GameLocale.text("Attack with all"),attack_all,can_act() and can_attack_all())
	all_attack.name="AttackAll"
	all_attack.tooltip_text=GameLocale.text("Makes physical attacks in battlefield order. Prioritizes the castle and respects Block and Flying. Uses no abilities or mana.")
	var has_selection: bool = selected >= 0 and selected < duel.players[0].board.size()
	if has_selection and not duel.players[0].board[selected].get("wall",false) and not duel.players[0].board[selected].get("end_random_attack",false) and Match.physical_attack(duel.players[0].board[selected]) > 0:
		var physical_button:=button(GameLocale.text("Physical attack"), func(): magic = false; healing = false; redraw(), can_act() and duel.players[0].board[selected].ready)
		physical_button.name="PhysicalAttackMode"
		mark_action_mode(physical_button,not magic and not healing)
		actions.add_child(physical_button)
	var spell: Dictionary = duel.players[0].board[selected] if has_selection else {}
	var spell_damage: int = spell.get("magic_damage", 0)
	if spell_damage > 0 and not spell.get("arrow_shot",false):
		spell_damage += duel.magic_bonus(0)
	var spell_cost: int = spell.get("magic_cost", 1)
	if spell_damage > 0:
		var fiery: bool=int(spell.get("magic_splash",0))>0
		var storm: bool=bool(spell.get("call_lightning",false))
		var arrow: bool=bool(spell.get("arrow_shot",false))
		var icon_key: String="flame-icon" if fiery else ("lightning-icon" if storm else ("arrow-shot-icon" if arrow else "arcane-icon"))
		var label_tpl: String=GameLocale.text("Burning Hands %d • %d mana + exhaust") if fiery else (GameLocale.text("Call Lightning %d • %d mana + exhaust") if storm else (GameLocale.text("Longshot %d • %d mana + exhaust") if arrow else GameLocale.text("Arcane Shot %d • %d mana + exhaust")))
		actions.add_child(ability_button(icon_key, label_tpl % [spell_damage, spell_cost], func(): magic = true; healing = false; redraw(), can_act() and spell.get("ready", false) and duel.players[0].mana >= spell_cost and duel.has_magic_target(0,selected),magic and not healing))
	var necrotic_power: int = int(spell.get("necrotic_damage", 0))
	if necrotic_power > 0:
		necrotic_power += duel.magic_bonus(0)
		actions.add_child(ability_button("necrotic-icon", GameLocale.text("Necrotic Shot %d • %d mana + exhaust") % [necrotic_power, spell_cost], func(): magic = true; healing = false; redraw(), can_act() and spell.get("ready", false) and duel.players[0].mana >= spell_cost and duel.has_magic_target(0,selected),magic and not healing))
	if spell.get("root_power",false):
		actions.add_child(ability_button("growth-icon", GameLocale.text("Entangle • 1 mana + exhaust"), func(): magic=true;healing=false;redraw(), can_act() and spell.get("ready",false) and duel.players[0].mana>=1 and duel.has_magic_target(0,selected),magic and not healing))
	if spell.get("heal_amount", 0) > 0:
		actions.add_child(ability_button("heal-icon", GameLocale.text("Heal %d • %d mana + exhaust") % [spell.heal_amount, spell.heal_cost], select_heal, can_act() and spell.get("ready", false) and duel.players[0].mana >= spell.heal_cost and context_for(spell,0).heal_target,healing and not quick_healing))
	if spell.get("quick_heal_amount",0)>0:
		actions.add_child(ability_button("heal-icon", GameLocale.text("Quick Heal %d • %d mana") % [spell.quick_heal_amount,spell.quick_heal_cost], select_heal.bind(true), can_act() and context_for(spell,0).quick_heal_target,healing and quick_healing))
	var fury_amount: int = spell.get("fury", 0)
	if fury_amount > 0:
		actions.add_child(ability_button("fury-icon", GameLocale.text("Fury +%d • 1 mana") % fury_amount, use_fury, can_act() and not spell.get("fury_used",false) and duel.players[0].mana >= 1))
	if has_selection or casting >= 0 or summoning>=0:
		actions.add_child(button(GameLocale.text("Cancel"), func(): selected = -1; casting = -1; summoning = -1; magic = false; healing = false; redraw()))
	var pass_turn := button(GameLocale.text("End turn"), end_turn, can_act())
	pass_turn.name="EndTurn"
	pass_turn.custom_minimum_size.x=168
	pass_turn.icon = preload("res://assets/ui/end-turn-arrow-icon.svg")
	pass_turn.icon_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	pass_turn.expand_icon = false
	pass_turn.add_theme_constant_override("icon_max_width", 18)
	pass_turn.add_theme_constant_override("h_separation", 8)
	pass_turn.tooltip_text = GameLocale.text("End turn: Enter or numpad 0")
	UiTheme.primary(pass_turn)
	var remaining:=remaining_actions()
	pass_turn.set_meta("actions_remaining",not remaining.is_empty())
	if not remaining.is_empty():
		var warn_normal:=UiTheme.panel(Color("574014"),Color("ecc362"),9)
		warn_normal.set_border_width_all(2)
		var warn_hover:=UiTheme.panel(Color("73551c"),Color("ffe59c"),9)
		warn_hover.set_border_width_all(2)
		pass_turn.add_theme_stylebox_override("normal",warn_normal)
		pass_turn.add_theme_stylebox_override("hover",warn_hover)
		pass_turn.add_theme_color_override("font_color",Color("ffebb0"))
		pass_turn.tooltip_text=GameLocale.text("You can still %s.\nPress Enter or numpad 0 to end the turn.") % ", ".join(remaining)
	elif can_act():
		var done_normal:=UiTheme.panel(Color("163d2d"),Color("6de09f"),9)
		done_normal.set_border_width_all(2)
		var done_hover:=UiTheme.panel(Color("1f543e"),Color("9ff5c4"),9)
		done_hover.set_border_width_all(2)
		pass_turn.add_theme_stylebox_override("normal",done_normal)
		pass_turn.add_theme_stylebox_override("hover",done_hover)
		pass_turn.add_theme_color_override("font_color",Color("d7ffe6"))
		pass_turn.tooltip_text=GameLocale.text("No actions left · Press Enter or Numpad 0 to end turn.")
	actions.add_child(all_attack)
	actions.add_child(pass_turn)
	add_board(0)
	var p: Dictionary = duel.players[0]
	var footer:=HBoxContainer.new()
	footer.name="BattleFooter"
	footer.add_theme_constant_override("separation",12)
	root.add_child(footer)
	var life_panel:=PanelContainer.new()
	life_panel.name="CastleVitals"
	life_panel.custom_minimum_size.x=312
	life_panel.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	footer.add_child(life_panel)
	var life_column:=VBoxContainer.new()
	life_column.alignment=BoxContainer.ALIGNMENT_CENTER
	life_panel.add_child(life_column)
	var life_caption:=label_text(GameLocale.text("YOUR CASTLE"),15)
	life_caption.add_theme_font_override("font",TitleFont)
	life_caption.modulate=Color("dec896")
	life_caption.add_theme_color_override("font_outline_color",Color("060c14"))
	life_caption.add_theme_constant_override("outline_size",3)
	life_column.add_child(life_caption)
	add_hero(0,life_column)
	if duel.is_raider_encounter():
		var wallet:=HBoxContainer.new()
		wallet.name="RaidWallet"
		wallet.alignment=BoxContainer.ALIGNMENT_CENTER
		var coin:=TextureRect.new()
		coin.texture=preload("res://assets/ui/adventure-gold-icon.svg")
		coin.custom_minimum_size=Vector2(22,22)
		coin.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		coin.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		wallet.add_child(coin)
		wallet.add_child(label_text(str(duel.raid_gold_available()),18))
		life_column.add_child(wallet)
	var hand_area:=Control.new()
	hand_area.name="HandArea"
	hand_area.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	hand_area.custom_minimum_size.y=289
	hand_area.mouse_filter=Control.MOUSE_FILTER_IGNORE
	footer.add_child(hand_area)
	var mana_panel:=Control.new()
	mana_panel.name="ManaReserves"
	mana_panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hand_area.add_child(mana_panel)
	mana_panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	mana_panel.offset_left=-242;mana_panel.offset_right=0
	mana_panel.offset_top=-132;mana_panel.offset_bottom=-4
	var mana_column:=VBoxContainer.new()
	mana_column.mouse_filter=Control.MOUSE_FILTER_IGNORE
	mana_column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mana_column.alignment=BoxContainer.ALIGNMENT_END
	mana_column.add_theme_constant_override("separation",4)
	mana_panel.add_child(mana_column)
	add_mana(0,mana_column,242.0)
	var counts_plate:=PanelContainer.new()
	counts_plate.name="PlayerCardCountsPlate"
	counts_plate.mouse_filter=Control.MOUSE_FILTER_IGNORE
	counts_plate.add_theme_stylebox_override("panel",UiTheme.pill(Color(0.04,0.09,0.15,0.78),Color(0.62,0.52,0.34,0.42),10,2,7))
	hand_area.add_child(counts_plate)
	counts_plate.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	counts_plate.offset_left=-242;counts_plate.offset_right=0;counts_plate.offset_top=-172;counts_plate.offset_bottom=-138
	var counts:=HBoxContainer.new()
	counts.name="PlayerCardCounts"
	counts.alignment=BoxContainer.ALIGNMENT_CENTER
	counts.add_theme_constant_override("separation",18)
	hand_area.add_child(counts)
	counts.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	counts.offset_left=-242;counts.offset_right=0;counts.offset_top=-172;counts.offset_bottom=-138
	for kind in ["hand","deck"]:
		var counter:=HBoxContainer.new()
		counter.name="PlayerDeckCount" if kind=="deck" else "PlayerHandCount"
		counter.add_theme_constant_override("separation",6)
		counts.add_child(counter)
		var icon:=TextureRect.new()
		icon.texture=CardVfxSkin.texture("deck-count-icon" if kind=="deck" else "hand-count-icon")
		icon.custom_minimum_size=Vector2(24,28)
		icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		counter.add_child(icon)
		var caption:=label_text(GameLocale.text("Deck %d") % p.deck.size() if kind=="deck" else GameLocale.text("Hand %d") % p.hand.size(),16)
		caption.name="DeckCountText" if kind=="deck" else "HandCountText"
		caption.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		caption.modulate=Color("c7dce6")
		caption.add_theme_color_override("font_outline_color",Color("071525"));caption.add_theme_constant_override("outline_size",3)
		counter.add_child(caption)
		counter.tooltip_text=GameLocale.text("Cards remaining in your deck") if kind=="deck" else GameLocale.text("Cards in your hand")
	var hand_panel := PanelContainer.new()
	hand_panel.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
	hand_panel.name="PlayerHandPanel"
	hand_panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hand_area.add_child(hand_panel)
	hand_panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hand_panel.offset_left=-(life_panel.custom_minimum_size.x+footer.get_theme_constant("separation"))
	if p.hand.size()>=7:hand_panel.offset_right=-80
	var hand_content := VBoxContainer.new()
	hand_panel.add_child(hand_content)
	var caption_space:=Control.new()
	caption_space.custom_minimum_size.y=20
	hand_content.add_child(caption_space)
	var hand := HBoxContainer.new()
	hand.alignment = BoxContainer.ALIGNMENT_CENTER
	hand.custom_minimum_size.y = 256
	hand.add_theme_constant_override("separation",4)
	hand_content.add_child(hand)
	if p.hand.is_empty():
		var empty_hand := label_text(GameLocale.text("You draw a new card next turn."), 17)
		empty_hand.modulate = Color("8393a5")
		hand.add_child(empty_hand)
	for i in range(p.hand.size()):
		var key: String = p.hand[i]
		var box := VBoxContainer.new()
		box.custom_minimum_size.x=204
		hand.add_child(box)
		var art = CardScene.instantiate()
		art.set_card(Match.CARD_DATA[key])
		art.set_meta("preview_managed", true)
		art.ability_context = context_for(Match.CARDS[key],0,false)
		art.ability_context["castable"] = duel.has_spell_target(0,i)
		var eff_cost: int = duel.effective_spell_cost(0, Match.CARDS[key])
		if eff_cost != Match.CARD_DATA[key].cost:
			art.get_node("CardCanvas/Cost").text = str(eff_cost)
			art.get_node("CardCanvas/Cost").modulate = Color("8dffb5")
		if duel.adventure_rules.get("farm_blessing",false) and Match.CARD_DATA[key].card_type==CardData.CardType.CREATURE:
			art.current_health=Match.CARD_DATA[key].health+1
			art.ability_context["max_health"]=art.current_health
			art.ability_context["farm_blessing"]=true
			art.ability_context["farm_blessing_persistent"]=duel.adventure_rules.get("farm_blessing_persistent",false)
		art.set_meta("ability_context",art.ability_context)
		art.custom_minimum_size = Vector2(192, 256)
		art.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
		art.pivot_offset=Vector2(96,256)
		art.resized.connect(func():art.pivot_offset=Vector2(art.size.x*0.5,art.size.y))
		art.name="HandCard_%d" % i
		art.mouse_filter = Control.MOUSE_FILTER_STOP
		art.gui_input.connect(hand_card_input.bind(i))
		var playable: bool=hand_card_can_play(i)
		art.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND if playable else Control.CURSOR_ARROW
		art.modulate=Color.WHITE
		art.mouse_entered.connect(hover_hand_card.bind(art,true))
		art.mouse_exited.connect(hover_hand_card.bind(art,false))
		box.add_child(art)
		settle_hand_card_scale(art)
		var hand_frame: StyleBoxFlat=art.get_node("CardCanvas/Frame").get_theme_stylebox("panel").duplicate()
		hand_frame.shadow_color=Color(0.5,0.8,0.9,0.42) if playable else Color(0.0,0.0,0.0,0.48)
		hand_frame.shadow_size=9 if playable else 6
		if casting==i or summoning==i:
			hand_frame.border_color=Color("ffe09b")
			hand_frame.set_border_width_all(3)
		art.get_node("CardCanvas/Frame").add_theme_stylebox_override("panel",hand_frame)
		art.set_meta("base_faction_color",CardVfxSkin.faction_color(Match.CARD_DATA[key].faction))
		art.set_meta("hand_playable",playable)
		if playable and hand_bonus_ready(Match.CARD_DATA[key]):
			add_hand_bonus_glow(art)
		if deal_opening_hand or (i==p.hand.size()-1 and duel.turn==0 and not duel.draw_events.is_empty()):
			var should_animate_draw: bool=deal_opening_hand
			if not should_animate_draw:
				var last_ev: Dictionary=duel.draw_events.back()
				should_animate_draw=int(last_ev.get("side",-1))==0 and not last_ev.get("destroyed",false)
			if should_animate_draw:
				var draw_delay: float=float(i)*0.075 if deal_opening_hand else 0.0
				if i==0 or not deal_opening_hand:play_sound("card_draw")
				var base_pos: Vector2=art.position
				art.modulate.a=0.0
				art.scale=Vector2(0.64,0.64)
				art.rotation=0.16 if not deal_opening_hand else (float(i)-float(p.hand.size()-1)*0.5)*0.06
				art.position=base_pos+Vector2(140.0 if not deal_opening_hand else 70.0, 54.0)
				var slide_tw:=art.create_tween().set_parallel(true)
				slide_tw.tween_property(art,"modulate:a",1.0,0.22).set_delay(draw_delay).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
				slide_tw.tween_property(art,"position",base_pos,0.34).set_delay(draw_delay).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
				slide_tw.tween_property(art,"scale",Vector2.ONE,0.36).set_delay(draw_delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				slide_tw.tween_property(art,"rotation",0.0,0.32).set_delay(draw_delay).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	deal_opening_hand=false
	last_rendered_hand_size=p.hand.size()
	var log_label := label_text(duel.history[-1] if not duel.history.is_empty() else "", 12)
	log_label.name="BattleHistory"
	log_label.hide()
	log_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
	log_label.modulate = Color("a8b8c8")
	root.add_child(log_label)
	finish_if_needed()
	update_targeting_arrow.call_deferred()
	if duel != null and not duel.pending_boss_speech.is_empty():
		var speech: String = duel.pending_boss_speech
		duel.pending_boss_speech = ""
		show_boss_speech(speech)
	update_discovery()
	if not duel.opening and not duel.draw_events.is_empty():
		var events: Array=duel.draw_events.duplicate(true)
		duel.draw_events.clear()
		animate_draws.call_deferred(events)

func animate_draws(events: Array) -> void:
	await get_tree().process_frame
	for event in events:
		if event.get("destroyed",false):
			await animate_destroyed_draw(event)
			continue
		play_sound("draw")
		var node: Control
		if int(event.side)==0:
			var index: int=duel.players[0].hand.rfind(event.key)
			node=find_child("HandCard_%d" % index,true,false) if index>=0 else null
		else:node=find_child("EnemyCardCounts",true,false)
		if not is_instance_valid(node):continue
		if int(event.side)==0 and Match.CARD_DATA.has(event.key):
			var ghost: Control=CardScene.instantiate()
			ghost.card_data=Match.CARD_DATA[event.key]
			ghost.mouse_filter=Control.MOUSE_FILTER_IGNORE
			ghost.custom_minimum_size=Vector2.ZERO
			ghost.size=node.get_global_rect().size
			var origin: Control=find_child("PlayerDeckCount",true,false)
			ghost.position=origin.get_global_rect().get_center() if is_instance_valid(origin) else node.global_position
			ghost.scale=Vector2(0.4,0.4)
			ghost.modulate.a=0.7
			vfx_layer.add_child(ghost)
			node.modulate.a=0.0
			var flight:=create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			flight.tween_property(ghost,"position",node.get_global_rect().position,0.25)
			flight.tween_property(ghost,"scale",Vector2.ONE,0.25)
			flight.tween_property(ghost,"modulate:a",1.0,0.25)
			flight.finished.connect(finish_draw_flight.bind(weakref(node),weakref(ghost)))
			continue
		node.pivot_offset=node.size*0.5
		node.scale=Vector2(0.82,0.82)
		var tween:=create_tween()
		tween.tween_property(node,"scale",Vector2.ONE,0.23).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func finish_draw_flight(card_ref: WeakRef,ghost_ref: WeakRef) -> void:
	var card=card_ref.get_ref()
	var ghost=ghost_ref.get_ref()
	if is_instance_valid(card):card.modulate.a=1.0
	if is_instance_valid(ghost):ghost.queue_free()

func animate_destroyed_draw(event: Dictionary) -> void:
	var ghost: Control
	if int(event.side)==0:
		ghost=CardScene.instantiate()
		ghost.card_data=Match.CARD_DATA[event.key]
	else:
		var back:=PanelContainer.new()
		back.add_theme_stylebox_override("panel",UiTheme.panel(Color("20293e"),Color("bc9364"),18))
		var symbol:=label_text("+",64)
		symbol.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		back.add_child(symbol)
		ghost=back
	ghost.name="DestroyedDraw"
	ghost.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ghost.custom_minimum_size=Vector2.ZERO
	ghost.size=Vector2(192,256)
	ghost.position=Vector2(get_viewport_rect().size.x-220,135 if int(event.side)==1 else get_viewport_rect().size.y-380)
	ghost.pivot_offset=ghost.size*0.5
	vfx_layer.add_child(ghost)
	var warning:=label_text(GameLocale.text("HAND FULL"),18)
	warning.name="OverflowNotice"
	warning.position=ghost.position+Vector2(0,-30)
	warning.modulate=Color("ffb07b")
	warning.mouse_filter=Control.MOUSE_FILTER_IGNORE
	vfx_layer.add_child(warning)
	play_sound("death")
	var tween:=create_tween()
	tween.tween_property(ghost,"modulate",Color(1.5,0.65,0.3),0.15)
	status_effect("destroy",ghost)
	tween.set_parallel(true)
	tween.tween_property(ghost,"scale",Vector2(0.65,0.65),0.45).set_delay(0.2)
	tween.tween_property(ghost,"rotation",0.12,0.45).set_delay(0.2)
	tween.tween_property(ghost,"modulate:a",0.0,0.45).set_delay(0.2)
	await tween.finished
	ghost.queue_free()
	warning.queue_free()

func opponent_label() -> String:
	if network_mode:return "%s · %s" % [DuelNetwork.opponent_name,DuelNetwork.opponent_deck_name]
	if duel.creature_boss_id>=0:return duel.creature_boss_name()+GameLocale.text(" · defeat the creature to win")
	if duel.adventure_rules.get("encounter","")=="fortune_ambush":return GameLocale.text("Sanctuary Guardians · Necropolis")
	if duel.adventure_rules.get("encounter","")=="wastes_raiders":return GameLocale.text("Dune Raiders · Underworld")
	var faction: int=Match.deck_faction(enemy_deck)
	return GameLocale.text("AI — ")+preload("res://scripts/core/faction_names.gd").name_for(faction)

func has_allied_wall() -> bool:
	return duel.players[0].board.any(func(unit):return unit.health>0 and unit.get("wall",false))

func hand_bonus_ready(card: CardData) -> bool:
	if card.entry_effect==CardData.EntryEffect.SUMMON_AFTER_HUMAN_DEATH:return duel.human_has_died()
	if card.spell_effect==CardData.SpellEffect.RECONSTRUCT:return duel.neutral_field(0)
	return false

func add_hand_bonus_glow(card: Control) -> void:
	var glow:=Panel.new()
	glow.name="HandBonusGlow"
	glow.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var style:=StyleBoxFlat.new()
	style.draw_center=false
	style.border_color=Color("91fdb0")
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	style.shadow_color=Color(0.25,0.95,0.49,0.78)
	style.shadow_size=13
	glow.add_theme_stylebox_override("panel",style)
	card.add_child(glow)
	card.move_child(glow,0)
	glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	glow.offset_left=-3
	glow.offset_top=-3
	glow.offset_right=3
	glow.offset_bottom=3

func hand_card_can_play(index: int) -> bool:
	if not can_act() or index<0 or index>=duel.players[0].hand.size():return false
	var card: CardData=Match.CARD_DATA[duel.players[0].hand[index]]
	if card.card_type==CardData.CardType.SPELL:return duel.has_spell_target(0,index)
	var targets: Array=duel.entry_target_options(0,card.combat_data())
	return duel.can_play(0,index) if targets.is_empty() else duel.can_play(0,index,targets[0].index,targets[0].side)

func hand_card_input(event: InputEvent,index: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT and hand_card_can_play(index):
		get_viewport().set_input_as_handled()
		play(index)

func remaining_actions() -> PackedStringArray:
	var found:=PackedStringArray()
	if not can_act():return found
	for index in range(duel.players[0].hand.size()):
		if hand_card_can_play(index):
			found.append(GameLocale.text("play cards"))
			break
	for index in range(duel.players[0].board.size()):
		var unit: Dictionary=duel.players[0].board[index]
		for target_index in range(-1,duel.players[1].board.size()):
			if duel.can_target(0,index,target_index,false) and not GameLocale.text("attack") in found:found.append(GameLocale.text("attack"))
			if duel.can_target(0,index,target_index,true) and not GameLocale.text("use abilities") in found:found.append(GameLocale.text("use abilities"))
			if duel.can_heal(0,index,target_index,1) and not GameLocale.text("use abilities") in found:found.append(GameLocale.text("use abilities"))
			if duel.can_heal(0,index,target_index,1,true) and not GameLocale.text("use abilities") in found:found.append(GameLocale.text("use abilities"))
		for target_index in range(-1,duel.players[0].board.size()):
			if duel.can_heal(0,index,target_index) and not GameLocale.text("use abilities") in found:found.append(GameLocale.text("use abilities"))
			if duel.can_heal(0,index,target_index,0,true) and not GameLocale.text("use abilities") in found:found.append(GameLocale.text("use abilities"))
		if unit.get("fury",0)>0 and not unit.get("fury_used",false) and duel.players[0].mana>=1 and not GameLocale.text("use abilities") in found:found.append(GameLocale.text("use abilities"))
	return found

func open_combat_menu() -> void:
	if is_instance_valid(combat_menu_layer) or is_instance_valid(deck_editor) or ArtViewer.is_open(self):return
	hide_preview()
	get_viewport().gui_release_focus()
	combat_menu_layer=CanvasLayer.new()
	combat_menu_layer.name="CombatMenuLayer"
	combat_menu_layer.layer=60
	add_child(combat_menu_layer)
	var surface:=Control.new()
	surface.theme=theme
	surface.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	combat_menu_layer.add_child(surface)
	var shade:=ColorRect.new()
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color=Color(0.02,0.035,0.06,0.86)
	shade.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:close_combat_menu())
	surface.add_child(shade)
	var center:=CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter=Control.MOUSE_FILTER_IGNORE
	surface.add_child(center)
	var panel:=PanelContainer.new()
	panel.custom_minimum_size.x=380
	var pause_style:=UiTheme.panel(Color("0d1a29"),Color("c4a162"),24)
	pause_style.set_border_width_all(2)
	pause_style.shadow_size=22
	panel.add_theme_stylebox_override("panel",pause_style)
	center.add_child(panel)
	var content:=VBoxContainer.new()
	content.add_theme_constant_override("separation",11)
	panel.add_child(content)
	var menu_heading:=label_text(GameLocale.text("MENU"),25)
	menu_heading.add_theme_font_override("font",TitleFont)
	menu_heading.modulate=Color("f0d89e")
	content.add_child(menu_heading)
	content.add_child(UiTheme.gold_divider())
	var resume:=button(GameLocale.text("Resume · Esc"),close_combat_menu)
	resume.name="ResumeCombat"
	resume.custom_minimum_size.y=44
	UiTheme.primary(resume)
	content.add_child(resume)
	for item in [
		[GameLocale.text("Main menu"),combat_menu_action.bind("start"),not busy,""],
		[GameLocale.text("New match"),combat_menu_action.bind("restart"),not busy and not adventure_active() and not network_mode,""],
		[GameLocale.text("My Decks"),combat_menu_action.bind("decks"),not busy and not adventure_active() and not network_mode,""]
	]:
		var btn:=button(item[0],item[1],item[2])
		btn.custom_minimum_size.y=42
		content.add_child(btn)
	if network_mode and duel.winner==-1:
		var surrender_btn:=button(GameLocale.text("Surrender duel"),network_surrender,not busy and DuelNetwork.connected)
		surrender_btn.custom_minimum_size.y=42
		content.add_child(surrender_btn)
	if not network_mode:
		var speed_btn:=button(GameLocale.text("Velocidade da IA: %s") % ("1,5×" if ai_speed_multiplier>1.2 else "1×"),func():
			ai_speed_multiplier=1.5 if ai_speed_multiplier<1.2 else 1.0
			close_combat_menu()
			open_combat_menu())
		speed_btn.name="AISpeedToggle"
		speed_btn.custom_minimum_size.y=42
		content.add_child(speed_btn)
	var options:=button(GameLocale.text("Options"),show_options)
	options.name="CombatOptions"
	options.custom_minimum_size.y=42
	content.add_child(options)
	resume.grab_focus()

func show_options() -> void:
	if is_instance_valid(options_dialog):
		options_dialog.popup_centered(Vector2i(620,510))
		return
	options_dialog=load("res://scripts/ui/options_dialog.gd").new()
	add_child(options_dialog)
	options_dialog.configure(music,show_rules)
	options_dialog.connect("solo_board_changed",func():
		if not network_mode and not adventure_active():board_background.choose_solo_background())
	options_dialog.connect("language_changed",refresh_combat_language,CONNECT_DEFERRED)
	options_dialog.popup_centered(Vector2i(620,510))

func refresh_combat_language() -> void:
	if is_instance_valid(rules_dialog):
		remove_child(rules_dialog)
		rules_dialog.queue_free()
		rules_dialog=null
	if is_instance_valid(log_dialog):
		log_dialog.title=GameLocale.text("Match log · click names to view the cards")
	if is_instance_valid(mulligan_view):
		mulligan_view.render()
	elif network_mode and duel.opening:
		network_mulligan()
	var menu_open:=is_instance_valid(combat_menu_layer)
	if menu_open:
		close_combat_menu()
		open_combat_menu()
	elif not busy:
		redraw()

func close_combat_menu(redraw_after: bool=true) -> void:
	if is_instance_valid(combat_menu_layer):
		remove_child(combat_menu_layer)
		combat_menu_layer.queue_free()
	combat_menu_layer=null
	if redraw_after and not busy:redraw()

func combat_menu_action(action: String) -> void:
	clear_visual_dead()
	close_combat_menu(action not in ["start","restart"])
	match action:
		"start":
			if network_mode:DuelNetwork.close()
			if adventure_active() and duel.winner==-1:
				Adventure.current.saved_duel=duel;Adventure.current.save_checkpoint()
			get_tree().call_deferred("change_scene_to_file","res://scenes/start_menu.tscn")
		"restart":restart()
		"decks":open_decks()
		"rules":show_rules()

func can_act() -> bool:
	if duel.discovery_side>=0:return false
	if network_mode and (not DuelNetwork.active or not DuelNetwork.connected or DuelNetwork.pending):return false
	if is_instance_valid(log_dialog) and log_dialog.visible:return false
	return (network_mode or adventure_active() or Match.valid_deck(deck_store.active_cards())) and not duel.opening and duel.turn == 0 and duel.winner == -1 and not busy and not is_instance_valid(deck_editor) and not ArtViewer.is_open(self) and not is_instance_valid(combat_menu_layer)

func add_board(side: int) -> void:
	var necrotic_aim: bool=magic and selected>=0 and selected<duel.players[0].board.size() and int(duel.players[0].board[selected].get("necrotic_damage",0))>0
	var boss_field: bool=side==1 and duel.creature_boss_id>=0
	var king_field: bool=boss_field and duel.is_buried_king()
	var boss_size: int=360 if duel.is_dragon_boss() or king_field else 320
	var standard_size: int=200
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.name="EnemyBattlefield" if side==1 else "PlayerBattlefield"
	var boss_pad: int = 2 if boss_field else 6
	row.custom_minimum_size.y=boss_size+boss_pad*2 if boss_field else standard_size+16
	row.size_flags_vertical=Control.SIZE_SHRINK_CENTER if boss_field else Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", 10)
	root.add_child(row)
	var board: Array = duel.players[side].board.duplicate()
	var ghost_ids: Dictionary={}
	var side_ghosts: Array=visual_dead_cards[side]
	for g in side_ghosts:
		var gu: Dictionary=g.unit
		var gid: int=int(gu.get("id",-1))
		if gid>=0 and not board.any(func(existing):return int(existing.get("id",-1))==gid):
			board.insert(clampi(int(g.index),0,board.size()),gu)
			ghost_ids[gid]=true
	for i in range(board.size() if king_field else 1 if boss_field else Match.MAX_BOARD):
		var slot := PanelContainer.new()
		var unit_size: int=standard_size
		if boss_field:unit_size=156 if king_field and board[i].id!=duel.creature_boss_id else boss_size
		slot.custom_minimum_size=Vector2.ONE*(unit_size+(boss_pad*2 if boss_field else 16))
		slot.size_flags_horizontal=Control.SIZE_SHRINK_CENTER if boss_field else Control.SIZE_EXPAND_FILL
		if king_field:slot.size_flags_vertical=Control.SIZE_SHRINK_CENTER
		var style:=StyleBoxEmpty.new()
		style.content_margin_top=boss_pad if boss_field else 6;style.content_margin_bottom=boss_pad if boss_field else 6
		style.content_margin_left=6;style.content_margin_right=6
		slot.add_theme_stylebox_override("panel",style)
		slot.mouse_filter=Control.MOUSE_FILTER_IGNORE
		row.add_child(slot)
		if i >= board.size():continue
		var u: Dictionary = board[i]
		var is_ghost: bool=ghost_ids.has(int(u.get("id",-1)))
		var art = FieldScene.instantiate()
		if side==1 and not is_ghost:art.set_meta("enemy_attack_target",true)
		art.custom_minimum_size=Vector2.ONE*unit_size
		var enabled: bool = false if is_ghost else (duel.can_heal(0,selected,i,side,quick_healing) if healing else (duel.can_target(0, selected, i, magic) if side == 1 else true))
		if not is_ghost and necrotic_aim:enabled=duel.can_necrotic_target(0,selected,side,i)
		if not is_ghost and casting >= 0:
			enabled = duel.can_cast(0,casting,side,i)
		if not is_ghost and summoning>=0:
			enabled=duel.can_play(0,summoning,i,side)
		var selected_unit: bool=not is_ghost and side==0 and selected==i and casting<0 and summoning<0
		var targeting: bool=not is_ghost and can_act() and (casting>=0 or summoning>=0 or selected>=0)
		var valid_target: bool=targeting and enabled and (casting>=0 or summoning>=0 or healing or necrotic_aim or side==1)
		art.set_meta("selection_kind","selected" if selected_unit else "target" if valid_target else "")
		art.set_meta("stealth_active",u.get("stealth",false))
		art.set_meta("rooted",u.get("rooted",false))
		art.set_meta("antimagic",u.get("antimagic",0))
		art.set_meta("summoned_this_turn",u.get("summoned_this_turn",false))
		art.set_card(duel.card_for_unit(u), u.health, can_act() and enabled, selected_unit or valid_target, Match.attack_value(u), u.get("block", 0), not u.ready, u.armor)
		art.set_meta("max_health",u.get("max_health",Match.CARD_DATA[u.key].health))
		art.set_meta("ability_context",context_for(u,side))
		art.set_meta("target_index",i)
		art.set_meta("attacked_this_turn",u.get("attacked_this_turn",false))
		art.set_meta("exhausting_action_taken",u.get("exhausting_action_taken",false))
		art.set_meta("vigor",u.get("vigor",false))
		art.set_meta("poison",u.get("poison",0))
		art.set_meta("antimagic",u.get("antimagic",0))
		art.set_meta("crypt_sentence",u.get("crypt_sentence",false))
		slot.add_child(art)
		if valid_target and int(u.get("antimagic",0))>0 and is_offensive_magic_target(side,u):
			add_arcane_guard_indicator(art)
		if {"side":side,"index":i} in spell_targets:
			var mark:=label_text(GameLocale.text("Target %d") % (spell_targets.find({"side":side,"index":i})+1),20)
			mark.add_theme_color_override("font_outline_color",Color("071525"))
			mark.add_theme_constant_override("outline_size",5)
			mark.mouse_filter=Control.MOUSE_FILTER_IGNORE
			mark.position=Vector2(8,8)
			mark.modulate=Color("c4a1ff")
			art.add_child(mark)
		field_nodes[side][u.get("id", -1)] = art
		if is_ghost:
			art.mouse_filter=Control.MOUSE_FILTER_IGNORE
			continue
		if u.get("id",-1) in last_entered_ids:
			SummonVfx.animate_entry_pop(art)
		art.activated.connect(summon_target.bind(side,i) if summoning>=0 else (cast_target.bind(side,i) if casting >= 0 else (heal_target.bind(i,side) if healing else (target.bind(i,side) if necrotic_aim else target.bind(i) if side == 1 else select.bind(i)))))
		if side==1:art.activation_rejected.connect(notify_blocked_attack.bind(i))
		art.inspect_requested.connect(request_preview)
		art.inspect_closed.connect(close_preview)

func is_offensive_magic_target(side: int, unit: Dictionary) -> bool:
	if casting>=0 and casting<duel.players[0].hand.size():
		var effect: int=Match.CARD_DATA[duel.players[0].hand[casting]].spell_effect
		if effect in [CardData.SpellEffect.ARCANE,CardData.SpellEffect.CONDUCTIVE,CardData.SpellEffect.MAGIC_MISSILES]:return side==1
		return effect==CardData.SpellEffect.RESTORE and Match.is_undead(unit)
	if healing:return Match.is_undead(unit)
	if magic and selected>=0 and selected<duel.players[0].board.size() and int(duel.players[0].board[selected].get("necrotic_damage",0))>0:return side==1 and not Match.is_undead(unit)
	return selected>=0 and magic and side==1

func add_arcane_guard_indicator(card: Control) -> void:
	var symbol:=TextureRect.new()
	symbol.name="ArcaneGuardTargetIndicator"
	symbol.texture=CardVfxSkin.texture("antimagic-icon")
	symbol.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	symbol.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	symbol.mouse_filter=Control.MOUSE_FILTER_IGNORE
	symbol.set_anchors_preset(Control.PRESET_CENTER)
	symbol.offset_left=-38;symbol.offset_top=-38
	symbol.offset_right=38;symbol.offset_bottom=38
	symbol.modulate=Color(0.72,0.92,1.0,0.0)
	card.add_child(symbol)
	var tween:=symbol.create_tween().set_loops()
	tween.tween_property(symbol,"modulate:a",0.95,0.38).set_trans(Tween.TRANS_SINE)
	tween.tween_interval(0.25)
	tween.tween_property(symbol,"modulate:a",0.15,0.45).set_trans(Tween.TRANS_SINE)
	tween.tween_interval(0.15)

func request_preview(data: CardData, health: int, owner: Control) -> void:
	hide_preview()
	pending_preview_owner = owner
	var ticket := preview_ticket
	await get_tree().create_timer(0.25).timeout
	if ticket != preview_ticket or not is_instance_valid(owner) or pending_preview_owner != owner:
		return
	var hovered := get_viewport().gui_get_hovered_control()
	if ArtViewer.is_open(self) or not owner.is_visible_in_tree():
		return
	if hovered != owner and (not is_instance_valid(hovered) or not owner.is_ancestor_of(hovered)):
		return
	pending_preview_owner = null
	if owner.get_meta("enemy_attack_target",false) and show_combat_forecast(int(owner.get_meta("target_index",-1)),owner):return
	show_preview(data,health,owner)

func context_for(unit: Dictionary, side: int, on_board: bool = true) -> Dictionary:
	var heal_target: bool = duel.players[side].hp<int(duel.players[side].get("max_hp",20))
	for ally in duel.players[side].board:
		heal_target = heal_target or Match.is_undead(ally) or (not ally.get("wall",false) and (ally.health < ally.get("max_health",ally.health) or ally.get("poison",0)>0 or ally.get("bleeding",0)>0))
	for enemy in duel.players[1-side].board:heal_target=heal_target or Match.is_undead(enemy)
	var quick_target:=false
	if on_board:
		var actor_index: int=duel.players[side].board.find(unit)
		for target_side in [side,1-side]:
			for i in range(duel.players[target_side].board.size()):
				if duel.can_heal(side,actor_index,i,target_side,true):quick_target=true
	return {"weaken_attack":int(unit.get("weaken_attack",0)),"weaken_turns":int(unit.get("weaken_turns",0)),"crypt_sentence":unit.get("crypt_sentence",false),"mimic_sleeping":unit.get("mimic_sleeping",false),"farm_blessing_persistent":unit.get("farm_blessing_persistent",false),"farm_blessing":unit.get("farm_blessing",false),"iron_discipline_bonus":int(unit.get("iron_discipline_bonus",0)),"side":side,"on_board":on_board,"turn":duel.turn,"ready":unit.get("ready",false),"mana":duel.players[side].mana,"busy":busy,"winner":duel.winner,"max_health":unit.get("max_health",unit.get("health",1)),"magic_target":duel.has_magic_target(side,duel.players[side].board.find(unit)) if on_board else true,"heal_target":heal_target,"quick_heal_target":quick_target,"quick_heal_used":unit.get("quick_heal_used",false),"magic_bonus":duel.magic_bonus(side),"armor":unit.get("armor",0),"vigor":unit.get("vigor",false),"poison":unit.get("poison",0),"persistent_poison":unit.get("persistent_poison",0),"rooted":unit.get("rooted",false),"bleeding":unit.get("bleeding",0),"aura_attack":unit.get("aura_attack",0),"turn_attack":unit.get("turn_attack",0),"turn_flying":unit.get("turn_flying",false),"turn_first_strike":unit.get("turn_first_strike",false),"turn_swift":unit.get("turn_swift",false),"turn_impulsive":unit.get("turn_impulsive",false),"granted_impulsive":unit.get("granted_impulsive",false),"antimagic":unit.get("antimagic",0),"fury_used":unit.get("fury_used",false)}

func show_preview(data: CardData, health: int, owner: Control) -> void:
	if busy or is_instance_valid(deck_editor) or not is_instance_valid(preview):
		return
	preview_owner = owner
	preview.ability_context = owner.get_meta("ability_context",{})
	preview.set_card(data, health, owner.get_meta("attack", -1), owner.get_meta("block", -1))
	preview.tooltip_text = ""
	var bounds := owner.get_global_rect()
	var viewport := get_viewport_rect().size
	var x := bounds.end.x + 16
	if x + preview.size.x > viewport.x - 16:
		x = bounds.position.x - preview.size.x - 16
	preview.position = Vector2(clampf(x, 16, viewport.x - preview.size.x - 16), clampf(bounds.position.y - 110, 16, viewport.y - preview.size.y - 16))
	preview.show()
	preview.set_hint_forced(true,true)

func close_preview(owner: Control) -> void:
	if forecast_owner==owner:hide_forecast()
	if pending_preview_owner == owner:
		preview_ticket += 1
		pending_preview_owner = null
	if preview_owner == owner:
		hide_preview()

func hide_preview() -> void:
	hide_forecast()
	preview_ticket += 1
	pending_preview_owner = null
	preview_owner = null
	if is_instance_valid(preview):
		preview.set_hint_forced(false)
		preview.hide()

func add_hero(side: int, parent: Node = null) -> void:
	var p: Dictionary = duel.players[side]
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 6)
	(root if parent==null else parent).add_child(row)
	var castle := Button.new()
	castle.name = "EnemyCastle" if side == 1 else "PlayerCastle"
	if side==1:castle.set_meta("enemy_attack_target",true)
	var castle_texture: Texture2D=preload("res://assets/art/castle_enemy_wide.webp") if side==1 else preload("res://assets/art/castle_player_wide.webp")
	castle.custom_minimum_size = Vector2(288,104)
	castle.text=""
	castle.add_theme_font_size_override("font_size",36)
	castle.add_theme_color_override("font_disabled_color",Color("f28e82") if p.hp<=5 else Color("fff1d5"))
	castle.add_theme_color_override("font_color",Color("f28e82") if p.hp<=5 else Color("fff1d5"))
	for state in ["normal","hover","pressed","focus","disabled"]:castle.add_theme_color_override("icon_"+state+"_color",Color.WHITE)
	var castle_bg: Color=Color("2e1722") if side==1 else Color("10253b")
	var castle_edge: Color=Color("d6828e") if side==1 else Color("82c5f0")
	var castle_normal:=UiTheme.panel(castle_bg,castle_edge,6)
	castle_normal.set_border_width_all(2)
	var castle_disabled:=UiTheme.panel(castle_bg,castle_edge.darkened(0.28),6)
	castle_disabled.set_border_width_all(2)
	castle.add_theme_stylebox_override("normal",castle_normal)
	castle.add_theme_stylebox_override("disabled",castle_disabled)
	castle.tooltip_text = GameLocale.text("Attack the enemy castle directly") if side == 1 else (GameLocale.text("Heal your castle") if healing else GameLocale.text("Your castle"))
	var castle_allowed: bool = (healing and duel.can_heal(0, selected, -1,0,quick_healing)) if side == 0 else (not healing and duel.can_target(0, selected, -1, magic))
	if casting >= 0:
		castle_allowed = duel.can_cast(0,casting,side,-1)
		castle.tooltip_text = GameLocale.text("Valid target for the spell") if castle_allowed else GameLocale.text("This spell cannot target this castle")
	if summoning>=0:castle_allowed=false
	castle.disabled = not can_act() or not castle_allowed
	if not castle.disabled and (selected>=0 or casting>=0):
		var selected_unit: Dictionary = duel.players[0].board[selected] if selected>=0 and selected<duel.players[0].board.size() else {}
		var magic_hit_value: int = (int(selected_unit.get("necrotic_damage",0)) if int(selected_unit.get("necrotic_damage",0))>0 else int(selected_unit.get("magic_damage",0)))+duel.magic_bonus(0)
		var is_lethal: bool = side==1 and casting<0 and not selected_unit.is_empty() and (magic_hit_value if magic else Match.physical_attack(selected_unit)) >= duel.players[1].hp
		var target_style:=UiTheme.panel(castle_bg,Color("ffd863") if is_lethal else Color("72ead6"),6)
		target_style.set_border_width_all(5 if is_lethal else 4)
		target_style.shadow_color=Color(1.0,0.82,0.28,0.72) if is_lethal else Color(0.3,0.95,0.8,0.55)
		target_style.shadow_size=14 if is_lethal else 9
		castle.add_theme_stylebox_override("normal",target_style)
		if is_lethal:
			castle.tooltip_text=GameLocale.text("LETHAL BLOW! Attacking destroys the enemy castle.")
	castle.pressed.connect(cast_target.bind(side,-1) if casting >= 0 else (heal_target.bind(-1) if side == 0 else target.bind(-1)))
	row.add_child(castle)
	if side==1:
		castle.mouse_entered.connect(func():show_combat_forecast(-1,castle))
		castle.mouse_exited.connect(func():
			if forecast_owner==castle:hide_forecast())
	var art:=TextureRect.new()
	art.name="CastleArtwork"
	art.texture=castle_texture
	art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
	art.clip_contents=true
	art.mouse_filter=Control.MOUSE_FILTER_IGNORE
	art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	art.offset_left=6;art.offset_right=-66;art.offset_top=6;art.offset_bottom=-6
	castle.add_child(art)
	var life_plate:=PanelContainer.new()
	life_plate.name="CastleLifePlate"
	life_plate.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var plate_col:=Color(0.14,0.06,0.10,0.92) if side==1 else Color(0.05,0.11,0.19,0.92)
	var plate_border:=Color(0.84,0.52,0.58,0.55) if side==1 else Color(0.52,0.78,0.96,0.55)
	life_plate.add_theme_stylebox_override("panel",UiTheme.pill(plate_col,plate_border,2,2,6))
	life_plate.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	life_plate.anchor_left=1.0
	life_plate.offset_left=-63;life_plate.offset_right=-5;life_plate.offset_top=6;life_plate.offset_bottom=-6
	castle.add_child(life_plate)
	var life:=label_text(str(p.hp),36)
	life.name="CastleLife"
	life.mouse_filter=Control.MOUSE_FILTER_IGNORE
	life.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	life.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	life.anchor_left=1.0
	life.offset_left=-64;life.offset_right=-4
	life.add_theme_color_override("font_color",Color("ff9085") if p.hp<=5 else Color("fff4dc"))
	life.add_theme_color_override("font_outline_color",Color("060b12"))
	life.add_theme_constant_override("outline_size",4)
	castle.add_child(life)
	if int(p.get("armor",0))>0:
		var badge:=HBoxContainer.new();badge.name="CastleArmor";badge.position=Vector2(8,8);badge.mouse_filter=Control.MOUSE_FILTER_IGNORE;castle.add_child(badge)
		var symbol:=TextureRect.new();symbol.texture=preload("res://assets/ui/armor-icon.svg");symbol.custom_minimum_size=Vector2(24,24);symbol.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;symbol.mouse_filter=Control.MOUSE_FILTER_IGNORE;badge.add_child(symbol)
		var rank:=label_text(str(p.armor),20);rank.add_theme_color_override("font_outline_color",Color.BLACK);rank.add_theme_constant_override("outline_size",4);rank.mouse_filter=Control.MOUSE_FILTER_IGNORE;badge.add_child(rank)
		castle.tooltip_text+=GameLocale.text("\nArmor %d: reduces physical damage taken by %d per hit. Does not reduce magic or fatigue damage.") % [p.armor,p.armor]
	add_trap_indicators(side,row)
	if {"side":side,"index":-1} in spell_targets:
		var mark:=label_text(GameLocale.text("Target %d") % (spell_targets.find({"side":side,"index":-1})+1),20)
		mark.name="CastleSpellTargetMark"
		mark.position=Vector2(8,8)
		mark.modulate=Color("c4a1ff")
		mark.mouse_filter=Control.MOUSE_FILTER_IGNORE
		castle.add_child(mark)
	if side==1 and duel.creature_boss_id>=0:
		life.text="—"
		art.texture=preload("res://assets/art/adventure_mimic.webp")
		castle.tooltip_text=GameLocale.text("The castle is irrelevant in this encounter. Defeat the Devouring Mimic.")
	if side==1 and can_act() and not magic and not healing and casting<0 and summoning<0 and (selected_attacker_is_rooted() or not duel.attack_blockers(0,selected,-1).is_empty()):
		var blocked:=Control.new()
		blocked.name="BlockedCastleTarget"
		blocked.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		blocked.mouse_filter=Control.MOUSE_FILTER_STOP
		blocked.tooltip_text=GameLocale.text("Rooted · cannot attack") if selected_attacker_is_rooted() else GameLocale.text("Block: attack a creature with Block charges.")
		blocked.gui_input.connect(blocked_castle_input)
		castle.add_child(blocked)

func add_mana(side: int, parent: Node = null, bar_width: float = 242.0) -> void:
	var p: Dictionary=duel.players[side]
	var box:=VBoxContainer.new()
	box.name="EnemyMana" if side==1 else "PlayerMana"
	box.add_theme_constant_override("separation",4)
	(root if parent==null else parent).add_child(box)
	var temporary: int=int(p.get("temporary_mana",0))
	var capacity: int=duel.boss_mana_cap() if side==1 and duel.creature_boss_id>=0 else 10
	var base_mana: int=maxi(0,int(p.mana)-temporary)
	if side==0:
		var amount:=label_text("Mana %d/%d%s" % [base_mana,int(p.max_mana),GameLocale.text(" + %d temporary") % temporary if temporary>0 else ""],17)
		amount.name="ManaAmount"
		amount.add_theme_stylebox_override("normal",UiTheme.pill(Color(0.05,0.12,0.20,0.88),Color(0.84,0.68,0.40,0.68) if temporary>0 else Color(0.46,0.74,0.95,0.58),10,2,7))
		amount.modulate=Color("ffe9a8") if temporary>0 else Color("c9eeff")
		amount.add_theme_color_override("font_outline_color",Color("050c15"))
		amount.add_theme_constant_override("outline_size",3)
		amount.tooltip_text=GameLocale.text("Available / maximum mana. Temporary mana is spent first.")
		box.add_child(amount)
	var bar:=Control.new()
	bar.name="ManaBar"
	bar.custom_minimum_size=Vector2(bar_width,maxf(94,ceilf(maxi(capacity,int(p.max_mana)+temporary)/5.0)*36+22))
	box.add_child(bar)
	var frame_art:=TextureRect.new()
	frame_art.name="ManaBarArtwork"
	frame_art.texture=CardVfxSkin.texture("mana-compact-frame")
	frame_art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	frame_art.stretch_mode=TextureRect.STRETCH_SCALE
	frame_art.mouse_filter=Control.MOUSE_FILTER_IGNORE
	frame_art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bar.add_child(frame_art)
	var gems:=GridContainer.new()
	gems.name="ManaGems"
	gems.columns=mini(capacity,5)
	gems.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	gems.offset_left=20;gems.offset_right=-20;gems.offset_top=11;gems.offset_bottom=-11
	gems.add_theme_constant_override("h_separation",6)
	gems.add_theme_constant_override("v_separation",6)
	bar.add_child(gems)
	for i in range(maxi(capacity,int(p.max_mana)+temporary)):
		var gem:=TextureRect.new()
		gem.name="ManaGem%d" % i
		var is_temporary: bool=i>=int(p.max_mana) and i<int(p.max_mana)+temporary
		var gem_state: int = 3 if is_temporary else (2 if i<base_mana else (1 if i<int(p.max_mana) else 0))
		gem.set_meta("temporary",is_temporary)
		gem.texture=CardVfxSkin.texture("mana-crystal-gold" if is_temporary else "mana-crystal-blue")
		gem.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		gem.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		gem.custom_minimum_size=Vector2(32,32)
		gem.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		gem.size_flags_vertical=Control.SIZE_EXPAND_FILL
		gem.self_modulate=Color(1.08,1.08,1.12,1.0) if gem_state>=2 else (Color(0.32,0.42,0.54,0.52) if gem_state==1 else Color(0.15,0.20,0.28,0.28))
		gem.tooltip_text=GameLocale.text("Temporary mana · spent first and lost at end of turn") if is_temporary else GameLocale.text("Available") if i<base_mana else GameLocale.text("Spent this turn") if i<p.max_mana else GameLocale.text("Still blocked")
		var socket:=Control.new()
		socket.name="ManaSocket"
		socket.set_script(ManaGemSocket)
		socket.show_behind_parent=true
		socket.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		socket.set("state",gem_state)
		gem.add_child(socket)
		gems.add_child(gem)
		add_mana_spend_ring(gem)

func add_mana_spend_ring(gem: Control) -> void:
	var ring:=Control.new()
	ring.name="ManaSpendRing"
	ring.set_script(preload("res://scripts/ui/mana_spend_ring.gd"))
	ring.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ring.mouse_filter=Control.MOUSE_FILTER_IGNORE
	ring.hide()
	gem.add_child(ring)

func select(index: int) -> void:
	if not can_act() or index < 0 or index >= duel.players[0].board.size():
		return
	var unit: Dictionary = duel.players[0].board[index]
	if not bool(unit.get("ready", false)):
		return
	selected = index
	casting = -1
	summoning = -1
	healing = false
	var shot_power: int = 0
	if int(unit.get("necrotic_damage", 0)) > 0:
		shot_power = int(unit.get("necrotic_damage", 0)) + duel.magic_bonus(0)
	elif int(unit.get("magic_damage", 0)) > 0:
		shot_power = int(unit.get("magic_damage", 0)) + duel.magic_bonus(0)
	var prefer_physical: bool = bool(unit.get("arrow_shot",false)) or (shot_power > 0 and not unit.get("wall", false) and not unit.get("rooted", false) and Match.physical_attack(unit) > shot_power)
	magic = false if prefer_physical else duel.has_magic_target(0,index)
	redraw()

func play(index: int) -> void:
	if not can_act() or index < 0 or index >= duel.players[0].hand.size():
		return
	summoning=-1
	spell_targets.clear()
	var data: CardData=Match.CARD_DATA[duel.players[0].hand[index]]
	if CardData.is_castle_trap(data.spell_effect):
		if duel.has_spell_target(0,index):show_castle_trap_choice(index)
		return
	if data.entry_needs_target() and not duel.entry_target_options(0,data.combat_data()).is_empty():
		summoning=index
		casting=-1
		selected=-1
		healing=false
		magic=false
		redraw()
		return
	if Match.CARD_DATA[duel.players[0].hand[index]].card_type == CardData.CardType.SPELL:
		if not duel.has_spell_target(0,index):
			return
		if data.spell_effect in [CardData.SpellEffect.AREA_ARCANE,CardData.SpellEffect.RUIN_ROAR,CardData.SpellEffect.GRANT_PACK,CardData.SpellEffect.SEPULCHRAL_TIDE,CardData.SpellEffect.SANDSTORM] or (data.spell_effect==CardData.SpellEffect.RECONSTRUCT and not has_allied_wall()):
			casting=index
			await cast_target(1 if data.spell_effect==CardData.SpellEffect.AREA_ARCANE else 0,-1)
			return
		summoning=-1
		casting = index
		selected = -1
		healing = false
		magic = false
		redraw()
		return
	var hand_key: String = duel.players[0].hand[index]
	var hand_card: Dictionary = Match.CARDS[hand_key]
	if int(hand_card.get("entry_effect",0))==CardData.EntryEffect.PAY_MANA_OR_DISCARD_SPELL:
		var can_pay_extra: bool = duel.players[0].mana >= duel.effective_spell_cost(0, hand_card) + 1
		var has_spell: bool = not duel.spell_hand_indices(0).is_empty()
		if can_pay_extra and has_spell:
			summoning = index
			show_golem_choice(index)
			return
	if network_mode:network_send({"kind":"play","hand":index});return
	var snapshot := field_nodes.duplicate()
	if not duel.play(0, index):
		return
	var action: Dictionary=duel.last_action.duplicate(true)
	play_faction_summon_sound(action)
	casting = -1
	summoning = -1
	selected = -1
	healing = false
	magic = false
	if not action.get("bento_targets",[]).is_empty():
		set_busy(true)
		await SummonVfx.animate_bento_scythe(self,action,snapshot)
		await animate_deaths(action,snapshot)
		set_busy(false)
		redraw()
		show_summon_feedback.call_deferred(action)
		return
	var summoned_id: int=int(action.get("attacker",-1))
	if summoned_id>=0:last_entered_ids=[summoned_id]
	redraw()
	last_entered_ids.clear()
	show_summon_feedback.call_deferred(action)
	animate_summon_poison(action)

func target(index: int,target_side: int=-1) -> void:
	if can_act() and selected >= 0 and not healing:
		if network_mode:
			if not duel.can_target(0,selected,index,magic,target_side):notify_blocked_attack(index);return
			network_send({"kind":"act","index":selected,"target":index,"magical":magic,"target_side":target_side});return
		var snapshot := field_nodes.duplicate()
		if not duel.act(0, selected, index, magic,target_side):
			notify_blocked_attack(index)
			return
		set_busy(true)
		selected = -1
		magic = false
		await animate_action(duel.last_action, snapshot)
		set_busy(false)
		redraw()

func can_attack_all() -> bool:
	for index in range(duel.players[0].board.size()):
		if duel.preferred_attack_target(0,index)!=-2:return true
	return false

func attack_all() -> void:
	if not can_act() or not can_attack_all():return
	if network_mode:network_send({"kind":"attack_all"});return
	var attackers: Array=[]
	for unit in duel.players[0].board:attackers.append(unit.id)
	selected=-1;casting=-1;summoning=-1;magic=false;healing=false
	set_busy(true)
	for id in attackers:
		if duel.winner!=-1 or duel.turn!=0:break
		var index: int=-1
		for current in range(duel.players[0].board.size()):
			if duel.players[0].board[current].id==id:index=current;break
		if index<0:continue
		var destination: int=duel.preferred_attack_target(0,index)
		if destination==-2:continue
		var snapshot: Array=field_nodes.duplicate()
		if not duel.act(0,index,destination,false):continue
		await animate_action(duel.last_action,snapshot)
		redraw()
		await get_tree().process_frame
		await get_tree().process_frame
	set_busy(false)
	redraw()

func cast_target(target_side: int, index: int,trap_choice: int=0) -> void:
	if not can_act() or casting < 0:
		return
	var snapshot := field_nodes.duplicate()
	if duel.spell_target_count(0,casting)>1:
		if not duel.can_cast(0,casting,target_side,index):return
		var choice:Dictionary={"side":target_side,"index":index}
		if choice in spell_targets:
			spell_targets.erase(choice);redraw();return
		spell_targets.append(choice)
		if spell_targets.size()<duel.spell_target_count(0,casting):redraw();return
		if network_mode:network_send({"kind":"cast_multiple","hand":casting,"targets":spell_targets.duplicate(true)});return
		if not duel.cast_multiple(0,casting,spell_targets):spell_targets.clear();redraw();return
	else:
		if network_mode:
			if duel.can_cast(0,casting,target_side,index):network_send({"kind":"cast","hand":casting,"target_side":target_side,"target":index,"trap_choice":trap_choice})
			return
		if not duel.cast(0,casting,target_side,index,trap_choice):return
	casting = -1
	summoning = -1
	selected = -1
	healing = false
	magic = false
	set_busy(true)
	await animate_action(duel.last_action,snapshot)
	set_busy(false)
	redraw()

func select_heal(quick: bool=false) -> void:
	if not can_act() or selected < 0:
		return
	healing = true
	quick_healing=quick
	magic = false
	redraw()

func heal_target(index: int, target_side: int=0) -> void:
	if not can_act() or not healing:
		return
	if network_mode:
		if duel.can_heal(0,selected,index,target_side,quick_healing):network_send({"kind":"heal","index":selected,"target":index,"target_side":target_side,"quick":quick_healing})
		return
	var snapshot := field_nodes.duplicate()
	if not duel.heal(0, selected, index,target_side,quick_healing):
		return
	set_busy(true)
	selected = -1
	healing = false
	magic = false
	await animate_action(duel.last_action, snapshot)
	set_busy(false)
	redraw()

func use_fury() -> void:
	if network_mode:
		if can_act():network_send({"kind":"fury","index":selected})
		return
	var snapshot:=field_nodes.duplicate()
	if can_act() and duel.fury(0, selected):
		set_busy(true)
		await animate_action(duel.last_action,snapshot)
		set_busy(false)
		selected = -1
		healing = false
		magic = false
		redraw()

func end_turn() -> void:
	if not can_act():
		return
	if network_mode:network_send({"kind":"end_turn"});return
	casting = -1
	summoning = -1
	selected = -1
	healing = false
	magic = false
	set_busy(true)
	await animate_impulsive_attacks(0)
	if duel.winner==-1:await animate_automatic_hunts(0)
	if duel.winner!=-1:
		set_busy(false);redraw();return
	var snapshot := field_nodes.duplicate()
	duel.end_turn(0)
	await animate_action(duel.last_action,snapshot)
	redraw()
	await animate_turn_opening(duel.last_action)
	if duel.turn==1 and duel.winner==-1:
		await run_ai_turn()
	else:
		set_busy(false)
		redraw()

func run_ai_turn() -> void:
	if network_mode:return
	set_busy(true)
	SummonVfx.show_turn_banner(self,false)
	await get_tree().create_timer(0.65/ai_speed_multiplier).timeout
	while duel.turn == 1 and duel.winner == -1 and pending_rewind<0:
		var snapshot := field_nodes.duplicate()
		var boards_before: Array=[duel.players[0].board.duplicate(true),duel.players[1].board.duplicate(true)]
		if not duel.ai_step():break
		if duel.last_action.get("kind","")=="spell":
			await show_enemy_spell(duel.last_action)
		var arrow_target:=entry_arrow_destination(duel.last_action,snapshot)
		if duel.last_action.get("kind","")=="summon":
			capture_visual_dead(boards_before,duel.last_action.get("dead",[]))
			var ai_summon_id: int=int(duel.last_action.get("attacker",-1))
			if ai_summon_id>=0:last_entered_ids=[ai_summon_id]
			redraw()
			last_entered_ids.clear()
			snapshot=field_nodes.duplicate()
		await animate_action(duel.last_action,snapshot,arrow_target)
		clear_visual_dead()
		redraw()
		await get_tree().create_timer(0.25/ai_speed_multiplier).timeout
	if duel.turn==1 and duel.winner==-1 and pending_rewind<0:
		await animate_impulsive_attacks(1)
		if duel.winner==-1 and pending_rewind<0:await animate_automatic_hunts(1)
		var snapshot := field_nodes.duplicate()
		if duel.winner==-1 and pending_rewind<0:
			duel.end_turn(1)
			await animate_action(duel.last_action,snapshot)
	redraw()
	if pending_rewind<0:await animate_turn_opening(duel.last_action)
	set_busy(false)
	if duel.turn==0 and duel.winner==-1:
		SummonVfx.show_turn_banner(self,true)
	redraw()

func network_send(command: Dictionary) -> void:
	if not DuelNetwork.connected or DuelNetwork.pending:return
	selected=-1;casting=-1;summoning=-1;magic=false;healing=false;quick_healing=false
	spell_targets.clear()
	set_busy(true)
	DuelNetwork.submit(command)

func network_receive(state: Dictionary) -> void:
	if not network_mode or not is_inside_tree():return
	network_queue.append(state)
	set_busy(true)
	if not network_animating:network_drain.call_deferred()

func network_drain() -> void:
	if network_animating or not is_inside_tree():return
	network_animating=true
	while not network_queue.is_empty() and is_inside_tree():
		var snapshot: Array=field_nodes.duplicate()
		var was_opening: bool=duel.opening
		NetworkRules.apply_view(duel,network_queue.pop_front())
		var action: Dictionary=duel.last_action.duplicate(true)
		selected=-1;casting=-1;summoning=-1;magic=false;healing=false
		spell_targets.clear()
		if was_opening or duel.opening:
			network_clear_mulligan()
			redraw()
			if duel.opening:network_mulligan()
		else:
			if action.get("kind","")=="spell" and int(action.get("side",0))==1:await show_enemy_spell(action)
			var arrow_target:=entry_arrow_destination(action,snapshot)
			if action.get("kind","")=="summon":
				redraw()
				await get_tree().process_frame
				snapshot=field_nodes.duplicate()
			await animate_action(action,snapshot,arrow_target)
			redraw()
			await animate_turn_opening(action)
		await get_tree().process_frame
	network_animating=false
	set_busy(false)
	redraw()

func network_clear_mulligan() -> void:
	if is_instance_valid(mulligan_layer):
		remove_child(mulligan_layer);mulligan_layer.queue_free()
	mulligan_layer=null;mulligan_view=null

func network_mulligan() -> void:
	network_clear_mulligan()
	if not duel.mulligan_done[0]:show_mulligan();return
	mulligan_layer=CanvasLayer.new();mulligan_layer.layer=50;add_child(mulligan_layer)
	var shade:=ColorRect.new();shade.color=Color(0.025,0.045,0.075,0.96);shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);mulligan_layer.add_child(shade)
	var center:=CenterContainer.new();center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);shade.add_child(center)
	var column:=VBoxContainer.new();column.add_theme_constant_override("separation",22);center.add_child(column)
	column.add_child(label_text(GameLocale.text("Hand confirmed · waiting for the opponent…"),26))
	column.add_child(button(GameLocale.text("Back to multiplayer"),network_leave))

func network_rejected(message: String) -> void:
	if not network_mode:return
	if not network_animating:set_busy(false)
	if duel.opening:network_mulligan()
	var dialog:=AcceptDialog.new();dialog.title=GameLocale.text("Move rejected");dialog.dialog_text=message;add_child(dialog);dialog.popup_centered()
	redraw()

func network_disconnected(message: String) -> void:
	if not network_mode or duel.winner!=-1:return
	network_clear_mulligan()
	var layer:=CanvasLayer.new();layer.layer=100;layer.name="DisconnectedOverlay";add_child(layer)
	var shade:=ColorRect.new();shade.color=Color(0.02,0.035,0.06,0.94);shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);layer.add_child(shade)
	var center:=CenterContainer.new();center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);shade.add_child(center)
	var column:=VBoxContainer.new();column.add_theme_constant_override("separation",22);center.add_child(column)
	column.add_child(label_text(GameLocale.text("DISCONNECTED"),28))
	column.add_child(label_text(message,19))
	column.add_child(button(GameLocale.text("Back to multiplayer"),network_leave))

func network_surrender() -> void:
	close_combat_menu()
	var dialog:=ConfirmationDialog.new();dialog.title=GameLocale.text("Surrender duel");dialog.dialog_text=GameLocale.text("Surrendering gives your opponent the win.");dialog.ok_button_text=GameLocale.text("Surrender");add_child(dialog)
	dialog.confirmed.connect(func():network_send({"kind":"surrender"}))
	dialog.popup_centered()

func network_leave() -> void:
	DuelNetwork.close()
	get_tree().change_scene_to_file("res://scenes/multiplayer_lobby.tscn")

func animate_impulsive_attacks(side: int) -> void:
	for i in range(Match.MAX_BOARD):
		var snapshot: Array=field_nodes.duplicate()
		if not duel.perform_impulsive_attack(side):return
		await animate_action(duel.last_action,snapshot)
		redraw()
		if duel.winner!=-1:return
		await get_tree().process_frame
		await get_tree().process_frame

func animate_automatic_hunts(side: int) -> void:
	for i in range(Match.MAX_BOARD):
		var snapshot: Array=field_nodes.duplicate()
		if not duel.perform_automatic_hunt(side):return
		await animate_action(duel.last_action,snapshot)
		redraw()
		if duel.winner!=-1:return
		await get_tree().process_frame

func animate_turn_opening(action: Dictionary) -> void:
	await animate_records(action.get("turn_castle_hits",[]),field_nodes,"arcane_area","castle")
	var blessing: Dictionary=action.get("turn_blessing",{})
	if not blessing.is_empty():
		await animate_records(blessing.get("healed",[]),field_nodes,"heal","heal")
		await animate_records(blessing.get("cure_hits",[]),field_nodes,"arcane_area","magic")
		await animate_records(blessing.get("radiant_hits",[]),field_nodes,"holy_impact","devotion")
		await animate_devotion(blessing,field_nodes)
	var id_buff: Dictionary=action.get("iron_discipline",{})
	if not id_buff.is_empty():
		var target_node: Control=field_nodes[int(id_buff.get("side",0))].get(int(id_buff.get("id",-1)))
		if is_instance_valid(target_node):
			play_sound("buff")
			pulse_hit_card(target_node,Color("ffd86b"),4.5)
			float_result(target_node,GameLocale.text("+%d Attack") % int(id_buff.get("amount",1)),Color("ffe08c"))
			await status_effect("spell_buff",target_node,int(id_buff.get("amount",1))).finished
	var pride_evs: Array=action.get("pride_events",[])
	if not pride_evs.is_empty():
		play_sound("pride_boost")
		for ev in pride_evs:
			var pn: Control=field_nodes[int(ev.get("side",0))].get(int(ev.get("id",-1)))
			if is_instance_valid(pn):
				pulse_hit_card(pn,Color("ffe08c"),4.0)
				float_result(pn,GameLocale.text("+%d Attack") % int(ev.get("amount",1)),Color("ffe69e"))
	var cult_evs: Array=action.get("cultivate_events",[])
	if not cult_evs.is_empty():
		play_sound("cultivate")
		for ev in cult_evs:
			var cn: Control=field_nodes[int(ev.get("side",0))].get(int(ev.get("id",-1)))
			if is_instance_valid(cn):
				status_effect("apple_pop",cn)
				pulse_hit_card(cn,Color("8ce68c"),4.0)
				float_result(cn,GameLocale.text("+%d health") % int(ev.get("amount",1)),Color("a8f08c"))
	animate_turn_summons(action)

func animate_turn_summons(action: Dictionary) -> void:
	var summons: Array=action.get("turn_summons",[])
	if summons.is_empty():return
	await get_tree().process_frame
	if not is_inside_tree():return
	play_sound("summon")
	for entry in summons:
		var node: Control=field_nodes[int(entry.side)].get(entry.id)
		if is_instance_valid(node):status_effect("spell_buff",node)

func create_enemy_spell_preview(action: Dictionary) -> CanvasLayer:
	var key: String=String(action.get("card",""))
	if int(action.get("side",-1))!=1 or action.get("kind","")!="spell" or not Match.CARD_DATA.has(key):return null
	var overlay:=CanvasLayer.new()
	overlay.name="EnemySpellPreview"
	overlay.layer=24
	add_child(overlay)
	var margin:=MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	margin.offset_left=-452;margin.offset_right=-24
	margin.offset_top=68;margin.offset_bottom=658
	margin.mouse_filter=Control.MOUSE_FILTER_IGNORE
	overlay.add_child(margin)
	var panel:=PanelContainer.new()
	panel.add_theme_stylebox_override("panel",UiTheme.panel(Color("101b2b"),Color("c7996c"),8))
	panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	margin.add_child(panel)
	var content:=VBoxContainer.new()
	content.add_theme_constant_override("separation",5)
	content.mouse_filter=Control.MOUSE_FILTER_IGNORE
	panel.add_child(content)
	var title:=label_text(GameLocale.text("OPPONENT\'S SPELL") if network_mode else GameLocale.text("AI SPELL"),15)
	title.add_theme_color_override("font_color",Color("f1b3a7"))
	title.mouse_filter=Control.MOUSE_FILTER_IGNORE
	content.add_child(title)
	var card: Control=CardScene.instantiate()
	card.name="EnemySpellCard"
	card.custom_minimum_size=Vector2(396,528)
	card.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var data: CardData=Match.CARD_DATA[key]
	if data.spell_effect==CardData.SpellEffect.CARAVAN_RAID:
		data=data.duplicate()
		data.spell_value=int(action.get("amount",data.spell_value))
	card.set_card(data)
	content.add_child(card)
	return overlay

func show_enemy_spell(action: Dictionary) -> void:
	for child in get_children():
		if child is CanvasLayer and child.name=="EnemySpellPreview":
			child.queue_free()
	var overlay:=create_enemy_spell_preview(action)
	if not is_instance_valid(overlay):return
	# Libera o resto do jogo após 1.5s (mesmo ritmo de antes), mas mantém o card visível por 3.5s no total.
	var margin:=overlay.get_child(0) as Control if overlay.get_child_count()>0 else null
	if is_instance_valid(margin):
		var fade:=overlay.create_tween()
		fade.tween_interval(3.2)
		fade.tween_property(margin,"modulate:a",0.0,0.3)
		fade.tween_callback(overlay.queue_free)
	else:
		get_tree().create_timer(3.5).timeout.connect(func():
			if is_instance_valid(overlay):overlay.queue_free()
		)
	await get_tree().create_timer(1.5/ai_speed_multiplier).timeout

func status_effect(kind: String,node: Control,amount: int=0) -> Tween:
	if not is_instance_valid(node):return null
	var effect=StatusVfx.new()
	effect.name="StatusEffect_"+kind
	effect.configure(kind,node.get_global_rect(),amount)
	vfx_layer.add_child(effect)
	var tween:=effect.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	var dur: float = 0.38 if kind in ["block","apple_pop"] else (0.64 if kind=="crypt_chains" else 0.54 if kind in ["scythe","zombie_rise"] else 0.42 if kind=="whip_crack" else 0.48 if kind=="bounce_return" else 0.50 if kind in ["antimagic","roots","fortify","reconstruct","shadow","vigor","war_paint","roar","pack"] else 0.44)
	tween.tween_property(effect,"progress",1.0,dur)
	tween.finished.connect(effect.queue_free)
	return tween

func spawn_cast_sigil(source: Control,school: String) -> void:
	if not is_instance_valid(source):return
	var sigil=SpellVfx.new()
	sigil.name="CastSigil_"+school
	sigil.configure_sigil(source.get_global_rect().get_center(),school)
	vfx_layer.add_child(sigil)
	var tween:=sigil.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(sigil,"progress",1.0,0.34)
	tween.finished.connect(sigil.queue_free)

func jolt_arena(intensity: float=5.5) -> void:
	if not is_instance_valid(board_background):return
	var tween:=create_tween()
	tween.tween_property(board_background,"position",Vector2(intensity,-intensity*0.7),0.035)
	tween.tween_property(board_background,"position",Vector2(-intensity*0.8,intensity*0.5),0.04)
	tween.tween_property(board_background,"position",Vector2(intensity*0.4,-intensity*0.3),0.04)
	tween.tween_property(board_background,"position",Vector2.ZERO,0.045)

func pulse_hit_card(destination: Control,flash_color: Color,jolt: float=4.0) -> void:
	if not is_instance_valid(destination):return
	var hit: Control=destination.get_node("Canvas") if destination.has_node("Canvas") else destination
	var original:=hit.modulate
	var pulse:=create_tween()
	pulse.tween_property(hit,"modulate",flash_color,0.05)
	pulse.tween_property(hit,"modulate",original,0.13)
	if destination.has_node("Canvas") and jolt>0.0:
		var canvas: Control=destination.get_node("Canvas")
		var start:=canvas.position
		var shake:=create_tween()
		shake.tween_property(canvas,"position",start+Vector2(jolt,-jolt*0.6),0.035)
		shake.tween_property(canvas,"position",start+Vector2(-jolt*0.7,jolt*0.4),0.04)
		shake.tween_property(canvas,"position",start,0.05)

func animate_antimagic_ward(node: Control,play_cue: bool=true) -> Tween:
	if not is_instance_valid(node):return null
	if play_cue:play_sound("antimagic")
	var ward:=node.get_node_or_null("Canvas/AntimagicField") as Control
	if is_instance_valid(ward):
		ward.pivot_offset=ward.size*0.5
		var shatter:=ward.create_tween().set_parallel(true)
		shatter.tween_property(ward,"scale",Vector2(1.26,1.26),0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		shatter.tween_property(ward,"modulate:a",0.0,0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		shatter.chain().tween_callback(func():
			if is_instance_valid(ward):
				ward.visible=false
				ward.scale=Vector2.ONE
				ward.modulate.a=1.0
		)
	pulse_hit_card(node,Color(0.55,0.88,1.0),4.5)
	float_result(node,GameLocale.text("Antimagic"),Color("8ceeff"))
	return status_effect("antimagic",node)

func float_result(node: Control, value: String, color: Color, vertical_offset: float=0.0) -> void:
	if not is_instance_valid(node):return
	float_result_at(node.get_global_rect().get_center()+Vector2(0,vertical_offset),value,color)

func float_result_at(center: Vector2,value: String,color: Color) -> void:
	var number:=Label.new()
	number.name="FloatingResult"
	number.text=value
	number.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	number.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
	number.mouse_filter=Control.MOUSE_FILTER_IGNORE
	number.position=center+Vector2(-90,-25)
	number.size=Vector2(180,48)
	number.add_theme_font_size_override("font_size",28)
	number.add_theme_color_override("font_color",color)
	number.add_theme_color_override("font_outline_color",Color("10131b"))
	number.add_theme_constant_override("outline_size",5)
	vfx_layer.add_child(number)
	var tween:=create_tween().set_parallel(true)
	tween.tween_property(number,"position:y",number.position.y-36,0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(number,"modulate:a",0.0,0.8).set_delay(0.35)
	tween.finished.connect(number.queue_free)

func show_armor_from_summon(action: Dictionary, snapshot: Array) -> void:
	var amount: int=int(action.get("buff_armor",0))
	if amount<=0:return
	var node: Control=snapshot[int(action.side)].get(action.get("buff_target",-1))
	float_result(node,GameLocale.text("+%d Armor") % amount,Color("e8d18a"))

func animate_records(records: Array,snapshot: Array,effect: String,sound: String) -> void:
	if records.is_empty():return
	# Wait for freshly redrawn cards to receive their container positions.
	await get_tree().process_frame
	await get_tree().process_frame
	play_sound(sound)
	var last: Tween
	for entry in records:
		var node: Control=find_child("PlayerCastle" if entry.side==0 else "EnemyCastle",true,false) if entry.castle else snapshot[entry.side].get(entry.id)
		if is_instance_valid(node):last=status_effect(effect,node,int(entry.get("amount",0)))
	if last:await last.finished

func entry_arrow_destination(action: Dictionary,snapshot: Array) -> Vector2:
	if not action.get("entry_arrow",false):return Vector2.INF
	var hit: Dictionary=action.entry_damage[0]
	var target_node:=record_target(hit,snapshot)
	return target_node.get_global_rect().get_center() if is_instance_valid(target_node) else Vector2.INF

func animate_summon_impact(action: Dictionary,snapshot: Array,arrow_target: Vector2=Vector2.INF) -> void:
	var healed: Array=action.get("healed",[])
	var damage: Array=action.get("entry_damage",[])
	if action.get("entry_arrow",false):
		await get_tree().process_frame
		var source: Control=snapshot[int(action.side)].get(action.attacker)
		var destination:=entry_arrow_destination(action,snapshot)
		if not destination.is_finite():destination=arrow_target
		if is_instance_valid(source) and destination.is_finite():
			await animate_arrow_between(source.get_global_rect().get_center(),destination)
			float_result_at(destination,"−%d" % int(damage[0].amount),Color("ff8d86"))
		return
	if not action.get("holy_nova",false):
		await animate_records(healed,snapshot,"heal","heal")
		await animate_records(damage,snapshot,"arcane_area","magic")
		return
	await get_tree().process_frame
	var source: Control=snapshot[int(action.side)].get(action.attacker)
	play_sound("holy_nova")
	if is_instance_valid(source):
		var wave=HolyNovaVfx.new()
		wave.name="HolyNova"
		wave.configure(source.get_global_rect().get_center(),get_viewport_rect().size)
		vfx_layer.add_child(wave)
		var sweep:=create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		sweep.tween_property(wave,"progress",1.0,0.65)
		sweep.finished.connect(wave.queue_free)
	await get_tree().create_timer(0.24).timeout
	if damage.is_empty():
		await animate_records(healed,snapshot,"heal","heal")
	else:
		animate_records(healed,snapshot,"heal","heal")
		await animate_records(damage,snapshot,"holy_impact","")

func blocked_castle_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		get_viewport().set_input_as_handled()
		notify_blocked_attack(-1)

func selected_attacker_is_rooted() -> bool:
	return selected>=0 and selected<duel.players[0].board.size() and duel.players[0].board[selected].get("rooted",false)

func notify_blocked_attack(target_index: int) -> void:
	if not can_act() or magic or healing or casting>=0 or summoning>=0:return
	if selected_attacker_is_rooted():
		if Time.get_ticks_msec()<block_feedback_until:return
		block_feedback_until=Time.get_ticks_msec()+600
		var source: Control=field_nodes[0].get(duel.players[0].board[selected].id)
		if is_instance_valid(source):float_result(source,GameLocale.text("Rooted · cannot attack"),Color("c2db94"))
		return
	var guards:=duel.attack_blockers(0,selected,target_index)
	if guards.is_empty() or Time.get_ticks_msec()<block_feedback_until:return
	block_feedback_until=Time.get_ticks_msec()+300
	play_sound("block")
	for index in guards:
		var unit: Dictionary=duel.players[1].board[index]
		var node: Control=field_nodes[1].get(unit.id)
		if is_instance_valid(node):status_effect("block",node)

func animate_action(action: Dictionary, snapshot: Array,arrow_target: Vector2=Vector2.INF) -> void:
	var kind: String = action.get("kind", "")
	if kind=="fury":
		play_sound("fury")
		var fury_source: Control=snapshot[int(action.side)].get(action.attacker)
		if is_instance_valid(fury_source):await status_effect("fury",fury_source).finished
		await animate_records(action.get("bleeding_damage",[]),snapshot,"bleed","bleed_slash")
		await animate_deaths(action,snapshot)
		return
	if kind=="summon":
		play_faction_summon_sound(action)
		show_armor_from_summon(action,snapshot)
		if action.has("granted_ability"):
			play_sound("buff")
			var recipient: Control=snapshot[int(action.side)].get(action.get("buff_target",-1))
			if is_instance_valid(recipient):await status_effect("spell_buff",recipient).finished
		await animate_poison_bottles(action,snapshot)
		await animate_records(action.get("poisoned",[]),snapshot,"poison_apply","poison_apply")
		await SummonVfx.animate_bento_scythe(self,action,snapshot)
		await SummonVfx.animate_generous_peasant_apples(self,action,snapshot)
		await SummonVfx.animate_extra_chamados(self,action,snapshot)
		await animate_summon_impact(action,snapshot,arrow_target)
		await animate_devotion(action,snapshot)
		await animate_deaths(action,snapshot)
		return
	if kind in ["poison","turn_end"]:
		await animate_records(action.get("ticks",[]),snapshot,"poison_tick","poison_tick")
		for tick in action.get("ticks",[]):
			var tnode: Control=record_target(tick,snapshot)
			if is_instance_valid(tnode):pulse_hit_card(tnode,Color(0.38,0.92,0.32),3.5)
		await animate_records(action.get("regenerated",[]),snapshot,"heal","regeneration")
		await animate_records(action.get("end_turn_buffs",[]),snapshot,"fury","buff")
		await animate_devotion(action,snapshot)
		await animate_deaths(action,snapshot)
		return
	if kind not in ["attack", "magic", "heal", "spell"]:
		return
	var side: int = action.side
	var attacker: Control = snapshot[side].get(action.attacker)
	if kind in ["attack","magic"] and is_instance_valid(attacker) and bool(attacker.get_meta("stealth_active",false)):
		var fog_node:=attacker.get_node_or_null("Canvas/StealthFog") as Control
		if is_instance_valid(fog_node) and fog_node.visible:
			var fog_tw:=fog_node.create_tween()
			fog_tw.tween_property(fog_node,"modulate:a",0.0,0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
			fog_tw.tween_callback(func():
				if is_instance_valid(fog_node):
					fog_node.visible=false
					fog_node.modulate.a=1.0
			)
	if not action.get("trap_hits",[]).is_empty():
		for hit in action.trap_hits:
			var victim: Control=snapshot[hit.side].get(hit.id)
			if is_instance_valid(victim):
				await animate_trap_arrow(trap_source(1-int(hit.side)),victim)
				if hit.get("venom",false):
					var venom_text: String=GameLocale.text("Persistent Poison %d") % int(hit.amount) if int(hit.amount)>0 else GameLocale.text("Immune to Poison")
					float_result(victim,venom_text,Color("a5e883"))
				else:
					float_result(victim,GameLocale.text("Trap −%d") % int(hit.amount),Color("e8b7ed"))
		if action.get("trap_stopped",false):
			await animate_deaths(action,snapshot)
			return
	var destination: Control
	if kind == "spell":
		destination = find_child("PlayerCastle" if action.target_side==0 else "EnemyCastle",true,false) if action.castle else snapshot[action.target_side].get(action.target)
	elif action.castle:
		destination = find_child(("PlayerCastle" if side == 0 else "EnemyCastle") if kind == "heal" else ("EnemyCastle" if side == 0 else "PlayerCastle"), true, false)
	else:
		destination = snapshot[int(action.get("target_side",side if kind == "heal" else 1-side))].get(action.target)
	if kind == "spell":
		var source: Control = spell_source(side)
		if int(action.effect)==CardData.SpellEffect.MAGIC_MISSILES:
			spawn_cast_sigil(source,"arcane")
			var hits: Array=action.get("missile_hits",[])
			var last_flight: Tween
			for idx in range(hits.size()):
				var hit: Dictionary=hits[idx]
				var victim: Control=find_child("PlayerCastle" if hit.side==0 else "EnemyCastle",true,false) if hit.get("castle",false) else snapshot[hit.side].get(hit.id)
				if is_instance_valid(source) and is_instance_valid(victim):
					var curve: float=76.0 if idx%2==0 else -76.0
					last_flight=launch_curved_missile(source,victim,curve,hit,idx)
					if idx+1<hits.size():
						await get_tree().create_timer(0.13).timeout
			if last_flight:await last_flight.finished
		elif int(action.effect)==CardData.SpellEffect.RUIN_ROAR:
			spawn_cast_sigil(source,"war")
			jolt_arena(4.5)
			await animate_records(action.get("buffs",[]),snapshot,"roar","roar")
		elif int(action.effect)==CardData.SpellEffect.GRANT_PACK:
			spawn_cast_sigil(source,"nature")
			await animate_records(action.get("buffs",[]),snapshot,"pack","roar")
		elif int(action.effect) in [CardData.SpellEffect.DRAGON_POISON,CardData.SpellEffect.DRAGON_ACID]:
			await animate_cone(source,action.get("cone_targets",action.get("area_hits",[])),snapshot,"poison" if int(action.effect)==CardData.SpellEffect.DRAGON_POISON else "acid")
			if int(action.effect)==CardData.SpellEffect.DRAGON_ACID:
				for hit in action.get("area_hits",[]):
					var victim: Control=record_target(hit,snapshot)
					if is_instance_valid(victim):
						if hit.get("antimagic_blocked",false):animate_antimagic_ward(victim)
						else:float_result(victim,"−%d" % int(hit.amount),Color("d9f58a"))
		elif int(action.effect)==CardData.SpellEffect.AREA_ARCANE:
			await animate_fireball_spell(source,action.get("area_hits",[]),snapshot)
		elif int(action.effect)==CardData.SpellEffect.SANDSTORM:
			await animate_sandstorm_spell(source,side,action.get("area_hits",[]),snapshot)
		elif int(action.effect)==CardData.SpellEffect.DESTROY_HIGHEST_HP:
			var s_info: Dictionary=action.get("sentenced",{})
			var s_node: Control=snapshot[int(s_info.side)].get(s_info.id) if not s_info.is_empty() else null
			if is_instance_valid(s_node):
				play_sound("zombie_rise")
				pulse_hit_card(s_node,Color("76aaa7"),6.0)
				float_result(s_node,GameLocale.text("Sentenciada"),Color("9ff0e8"))
				await status_effect("crypt_chains",s_node).finished
		elif int(action.effect)==CardData.SpellEffect.SEPULCHRAL_TIDE:
			spawn_cast_sigil(source,"necrotic")
			play_sound("necrotic")
			await animate_sepulchral_tide(action,snapshot)
		elif int(action.effect)==CardData.SpellEffect.PROFANE_BLIGHT and is_instance_valid(destination):
			spawn_cast_sigil(source,"necrotic")
			play_sound("necrotic")
			await animate_special_projectile(source,destination,"necrotic","necrotic_shot")
			if action.get("necrotic_healing",false):
				for recovery in action.get("healed",[]):
					var rec_node:=record_target(recovery,snapshot)
					if is_instance_valid(rec_node):status_effect("necrotic",rec_node)
					float_result(rec_node,"+%d" % int(recovery.amount),Color("7bf2b0"))
			elif action.get("antimagic_blocked",false):
				animate_antimagic_ward(destination)
			else:
				status_effect("necrotic",destination)
				float_result(destination,"−%d" % int(action.get("amount",0)),Color("c9ff7a") if action.get("blight_doubled",false) else Color("a4f989"))
		elif int(action.effect)==CardData.SpellEffect.ROOTS and is_instance_valid(destination):
			spawn_cast_sigil(source,"nature")
			play_sound("roots")
			if action.get("antimagic_blocked",false):
				var ward:=animate_antimagic_ward(destination)
				if ward:await ward.finished
			else:
				float_result(destination,"−%d" % int(action.get("amount",0)),Color("c2db94"))
				pulse_hit_card(destination,Color(1.2,1.6,1.15),3.5)
				var vine:=status_effect("roots",destination)
				if vine:await vine.finished
		elif int(action.effect)==CardData.SpellEffect.NATURE_REGEN and is_instance_valid(destination):
			spawn_cast_sigil(source,"nature")
			play_sound("regeneration")
			var sap:=status_effect("regeneration",destination)
			if sap:await sap.finished
		elif int(action.effect)==CardData.SpellEffect.CASTLE_TRAP:
			play_sound("shadow")
			var veil:=status_effect("shadow",source)
			if veil:await veil.finished
		elif int(action.effect)==CardData.SpellEffect.VENOM_TRAP:
			play_sound("roots")
			var snare:=status_effect("roots",source)
			if snare:await snare.finished
		elif int(action.effect)==CardData.SpellEffect.SHADOW_STEP and is_instance_valid(destination):
			spawn_cast_sigil(source,"shadow")
			play_sound("shadow")
			var step_vfx:=status_effect("shadow",destination)
			if step_vfx:await step_vfx.finished
		elif int(action.effect)==CardData.SpellEffect.FORTIFY and is_instance_valid(destination):
			spawn_cast_sigil(source,"iron")
			play_sound("fortify")
			var armor_vfx:=status_effect("fortify",destination)
			if int(action.get("armor_gain",0))>0:float_result(destination,GameLocale.text("+%d Armor") % int(action.armor_gain),Color("ffe294"))
			if armor_vfx:await armor_vfx.finished
		elif int(action.effect)==CardData.SpellEffect.VIGOR and is_instance_valid(destination):
			spawn_cast_sigil(source,"holy")
			play_sound("buff")
			var vow:=status_effect("vigor",destination)
			if vow:await vow.finished
		elif int(action.effect)==CardData.SpellEffect.WAR_PAINT and is_instance_valid(destination):
			spawn_cast_sigil(source,"war")
			play_sound("roar")
			var paint:=status_effect("war_paint",destination)
			if paint:await paint.finished
		elif int(action.effect)==CardData.SpellEffect.RECONSTRUCT:
			spawn_cast_sigil(source,"iron")
			play_sound("fortify")
			if is_instance_valid(destination):status_effect("reconstruct",destination)
			if action.get("healed",[]).is_empty():
				await get_tree().create_timer(0.35).timeout
			else:
				await animate_records(action.healed,snapshot,"heal","heal")
		elif int(action.effect)==CardData.SpellEffect.RESTORE:
			spawn_cast_sigil(source,"holy")
			if action.get("undead_damage",false) and is_instance_valid(destination):
				play_sound("holy_beam")
				spawn_holy_pillar(destination,true)
				await animate_cure_against_undead(source,destination,action)
			elif action.get("healed",[]).is_empty():
				play_sound("heal")
				if is_instance_valid(destination):await spawn_holy_pillar(destination,false).finished
			else:
				if is_instance_valid(destination):spawn_holy_pillar(destination,false)
				await animate_records(action.healed,snapshot,"heal","heal")
		elif int(action.effect)==CardData.SpellEffect.ARCANE and is_instance_valid(destination):
			await animate_astral_flame(source,destination,int(action.get("amount",0)),bool(action.get("antimagic_blocked",false)))
		elif int(action.effect)==CardData.SpellEffect.CONDUCTIVE and is_instance_valid(destination):
			await animate_conductive_bolt(source,destination,int(action.get("amount",0)),bool(action.get("conductive_boosted",false)),bool(action.get("antimagic_blocked",false)))
		elif int(action.effect)==CardData.SpellEffect.CARAVAN_RAID and is_instance_valid(destination):
			spawn_cast_sigil(source,"shadow")
			play_sound("shadow")
			await animate_missile(source,destination)
			float_result(destination,"−%d" % int(action.get("amount",0)),Color("ff8d86"))
			if int(action.get("gold_stolen",0))>0:
				float_result(find_child("RaidWallet",true,false),GameLocale.text("−%d gold") % action.gold_stolen,Color("f5d266"))
		else:
			play_sound("magic")
			if is_instance_valid(destination):
				var fallback:=status_effect("spell_buff",destination)
				if fallback:await fallback.finished
	elif kind=="magic" and action.get("root_power",false):
		spawn_cast_sigil(attacker,"nature")
		play_sound("roots")
		if is_instance_valid(destination):
			if action.get("antimagic_blocked",false):
				var ward:=animate_antimagic_ward(destination)
				if ward:await ward.finished
			else:
				var vine:=status_effect("roots",destination)
				if vine:await vine.finished
	elif kind=="magic" and int(action.get("damage_type",-1))==CardData.DamageType.NECROTIC:
		if is_instance_valid(attacker):spawn_cast_sigil(attacker,"necrotic")
		play_sound("necrotic")
		await animate_special_projectile(attacker,destination,"necrotic","necrotic_shot")
		if action.get("necrotic_healing",false):
			for recovery in action.get("healed",[]):
				var rec_node:=record_target(recovery,snapshot)
				if is_instance_valid(rec_node):status_effect("necrotic",rec_node)
				float_result(rec_node,"+%d" % int(recovery.amount),Color("7bf2b0"))
		elif is_instance_valid(destination):
			if action.get("antimagic_blocked",false):animate_antimagic_ward(destination)
			else:
				status_effect("necrotic",destination)
				float_result(destination,"−%d" % int(action.get("amount",0)),Color("a4f989"))
	elif kind=="magic" and action.get("undead_damage",false):
		if is_instance_valid(attacker):spawn_cast_sigil(attacker,"holy")
		play_sound("holy_beam")
		if is_instance_valid(destination):spawn_holy_pillar(destination,true)
		await animate_cure_against_undead(attacker,destination,action)
	elif kind == "heal":
		if is_instance_valid(attacker):spawn_cast_sigil(attacker,"holy")
		if action.get("undead_damage",false) and is_instance_valid(destination):
			play_sound("holy_beam")
			spawn_holy_pillar(destination,true)
			await animate_cure_against_undead(attacker,destination,action)
		else:
			if is_instance_valid(destination):spawn_holy_pillar(destination,false)
			await animate_records(action.get("healed",[]),snapshot,"heal","heal")
	elif kind=="magic" and action.has("fire_hits"):
		if is_instance_valid(attacker):spawn_cast_sigil(attacker,"fire")
		await animate_cone(attacker,action.fire_hits,snapshot,"fire")
		var ward_played:=false
		for hit in action.fire_hits:
			var victim: Control=record_target(hit,snapshot)
			if is_instance_valid(victim):
				if hit.get("antimagic_blocked",false):
					animate_antimagic_ward(victim,not ward_played)
					ward_played=true
				else:
					pulse_hit_card(victim,Color(1.5,0.95,0.55),3.5)
					float_result(victim,"−%d" % int(hit.amount),Color("ffd393"))
	elif kind == "magic" and action.get("arrow_shot", false) and is_instance_valid(attacker) and is_instance_valid(destination):
		await animate_arrow_between(attacker.get_global_rect().get_center(), destination.get_global_rect().get_center())
		float_result(destination, "−%d" % int(action.get("amount", 0)), Color("ff8d86"))
	elif kind == "magic" and action.get("call_lightning", false) and is_instance_valid(destination):
		await animate_conductive_bolt(attacker, destination, int(action.get("amount", 0)), false, bool(action.get("antimagic_blocked", false)))
	elif kind == "magic" and is_instance_valid(attacker) and is_instance_valid(destination):
		spawn_cast_sigil(attacker,"arcane")
		await animate_missile(attacker, destination)
		if action.get("antimagic_blocked",false):
			var ward:=animate_antimagic_ward(destination)
			if ward:await ward.finished
		else:
			float_result(destination,"−%d" % int(action.get("amount",0)),Color("ff8d86"))
	elif is_instance_valid(attacker) and is_instance_valid(destination):
		var canvas: Control = attacker.get_node("Canvas")
		var start := canvas.position
		var travel := destination.get_global_rect().get_center() - attacker.get_global_rect().get_center()
		attacker.z_index = 10
		var lunge := create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		lunge.tween_property(canvas, "position", start + travel * 0.82, 0.18)
		await lunge.finished
		play_sound("castle" if action.castle else "attack")
		var defender_first: bool=action.get("defender_first",false)
		var attacker_first: bool=action.get("attacker_first",false)
		var attack_stopped: bool=action.get("attack_stopped",false)
		if defender_first:
			play_sound("quick_strike")
			pulse_hit_card(destination,Color("a6ddff"),4.5)
			float_result(destination,GameLocale.text("Readiness"),Color("a6ddff"),38)
			float_result(attacker,"−%d" % int(action.get("received",0)),Color("ff8d86"))
			if not attack_stopped:await get_tree().create_timer(0.12).timeout
		elif attacker_first:
			play_sound("quick_strike")
			pulse_hit_card(attacker,Color("ffe7a3"),4.5)
			float_result(attacker,GameLocale.text("Initiative"),Color("ffe7a3"),38)
		if not attack_stopped:
			float_result(destination,"−%d" % int(action.get("amount",0)),Color("ff8d86"))
			if int(action.get("absorbed",0))>0:
				play_sound("block")
				status_effect("block",destination)
				float_result(destination,GameLocale.text("Armor %d") % int(action.absorbed),Color("e8d18a"),38)
			if int(action.get("amount",0))>=5:
				jolt_arena(7.5)
				await get_tree().create_timer(0.055).timeout
		if not action.castle:
			if not defender_first:float_result(attacker,"−%d" % int(action.get("received",0)),Color("ff8d86"))
			if int(action.get("castle_damage",0))>0:
				var enemy_castle: Control=find_child("PlayerCastle" if side==1 else "EnemyCastle",true,false)
				if is_instance_valid(enemy_castle):
					play_sound("trample_slam")
					jolt_arena(8.5)
					status_effect("spell_damage",enemy_castle)
					pulse_hit_card(enemy_castle,Color("ffb066"),5.0)
					float_result(enemy_castle,"−%d" % int(action.castle_damage),Color("ff8d86"))
			if int(action.get("counter_absorbed",0))>0:
				status_effect("block",attacker)
				float_result(attacker,GameLocale.text("Armor %d") % int(action.counter_absorbed),Color("e8d18a"),38)
		var hit: Control = canvas if attack_stopped else (destination.get_node("Canvas") if destination.has_node("Canvas") else destination)
		var initial_color := hit.modulate
		var recoil := create_tween().set_parallel(true)
		recoil.tween_property(canvas, "position", start, 0.2).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		recoil.tween_property(hit, "modulate", Color(1.6, 0.75, 0.75), 0.06)
		recoil.chain().tween_property(hit, "modulate", initial_color, 0.08)
		await recoil.finished
		attacker.z_index = 0
	else:
		play_sound("magic" if kind == "magic" else ("castle" if action.castle else "attack"))
	await animate_records(action.get("poisoned",[]),snapshot,"poison_apply","poison_apply")
	await animate_records(action.get("bleeding_applied",[]),snapshot,"bleed","bleed_slash")
	await animate_records(action.get("bleeding_damage",[]),snapshot,"bleed","bleed_slash")
	await animate_devotion(action,snapshot)
	await animate_resonance(action,snapshot)
	await animate_deaths(action,snapshot)

func animate_devotion(action: Dictionary,snapshot: Array) -> void:
	var buffs: Array=action.get("devotion_buffs",[])
	if buffs.is_empty():return
	var totals: Dictionary={}
	for entry in buffs:
		var key: String="%d:%d" % [entry.side,entry.id]
		if not totals.has(key):totals[key]={"side":entry.side,"id":entry.id,"amount":0}
		totals[key].amount+=int(entry.amount)
	var tween: Tween
	var played:=false
	for entry in totals.values():
		var node: Control=snapshot[int(entry.side)].get(entry.id)
		if not is_instance_valid(node):continue
		if not played:
			play_sound("devotion")
			played=true
		tween=status_effect("devotion",node)
		float_result(node,"+%d/+%d" % [entry.amount,entry.amount],Color("8ff7a9"))
	if tween:await tween.finished

func animate_resonance(action: Dictionary,snapshot: Array) -> void:
	var buffs: Array=action.get("resonance_buffs",[])
	if buffs.is_empty():return
	var totals: Dictionary={}
	for entry in buffs:
		var key: String="%d:%d" % [entry.side,entry.id]
		if not totals.has(key):totals[key]={"side":entry.side,"id":entry.id,"amount":0}
		totals[key].amount+=int(entry.amount)
	var tween: Tween
	var played:=false
	for entry in totals.values():
		var node: Control=snapshot[int(entry.side)].get(entry.id)
		if not is_instance_valid(node):continue
		if not played:
			play_sound("resonance")
			played=true
		tween=status_effect("resonance",node)
		float_result(node,"+%d/+%d" % [entry.amount,entry.amount],Color("96ceff"))
	if tween:await tween.finished

func animate_deaths(action: Dictionary,snapshot: Array) -> void:
	await animate_records(action.get("carrion_heals",[]),snapshot,"heal","regeneration")
	for buff in action.get("soul_harvest_buffs",[]):
		var observer: Control=snapshot[int(buff.side)].get(buff.id)
		if is_instance_valid(observer):status_effect("spell_buff",observer,int(buff.amount))
	if not action.get("dead",[]).is_empty():
		play_sound("death")
		var fade := create_tween().set_parallel(true)
		var found := false
		for victim in action.dead:
			var node: Control = snapshot[victim.side].get(victim.id)
			if not is_instance_valid(node):
				continue
			found = true
			status_effect("destroy",node)
			var canvas: Control = node.get_node("Canvas")
			canvas.pivot_offset = Vector2(100, 100)
			fade.tween_property(canvas, "modulate:a", 0.0, 0.32)
			fade.tween_property(canvas, "scale", canvas.scale * 0.82, 0.32)
		if found:
			await fade.finished
		else:
			fade.kill()
	if action.has("boss_phase2"):
		await animate_boss_phase2(action)

const FACTION_SUMMON_SOUNDS := [
	["summon_vanguard", "summon_vanguard_2"],
	["summon_arcane", "summon_arcane_2"],
	["summon_village", "summon_village_2"],
	["summon_underworld", "summon_underworld_2"],
	["summon_luminaries", "summon_luminaries_2"],
	["summon_ruin", "summon_ruin_2"],
	["summon_wilds", "summon_wilds_2"],
	["summon_necropolis", "summon_necropolis_2"],
	["summon_wastes", "summon_wastes_2"],
]
var last_summon_variant: Dictionary = {}

func play_faction_summon_sound(action: Dictionary) -> void:
	var key: String = String(action.get("card", ""))
	if Match.CARD_DATA.has(key):
		var faction: int = int(Match.CARD_DATA[key].faction)
		if faction >= 0 and faction < FACTION_SUMMON_SOUNDS.size():
			var variants: Array = FACTION_SUMMON_SOUNDS[faction]
			var prev: int = int(last_summon_variant.get(faction, -1))
			var pick: int = (prev + 1) % variants.size() if prev >= 0 else 0
			last_summon_variant[faction] = pick
			play_sound(variants[pick])
			return
	play_sound("summon")

func show_boss_speech(raw_text: String) -> void:
	var old_bubble := vfx_layer.find_child("BossSpeechBubble", false, false)
	if is_instance_valid(old_bubble):
		old_bubble.queue_free()
	var bubble := PanelContainer.new()
	bubble.name = "BossSpeechBubble"
	bubble.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bubble.custom_minimum_size = Vector2(360, 0)
	bubble.z_index = 95
	var bstyle := UiTheme.panel(Color(0.05, 0.08, 0.13, 0.94), Color("e5c174"), 16)
	bstyle.set_border_width_all(2)
	bstyle.set_corner_radius_all(16)
	bubble.add_theme_stylebox_override("panel", bstyle)
	var lbl := Label.new()
	lbl.text = "“" + GameLocale.text(raw_text) + "”"
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_size_override("font_size", 19)
	lbl.add_theme_color_override("font_color", Color("f7ecd2"))
	bubble.add_child(lbl)
	vfx_layer.add_child(bubble)
	var pos := Vector2(get_viewport_rect().size.x * 0.5 - 180.0, 220.0)
	if duel != null and duel.creature_boss_id >= 0 and field_nodes.size() > 1:
		var boss_node: Control = field_nodes[1].get(duel.creature_boss_id)
		if is_instance_valid(boss_node):
			var br := boss_node.get_global_rect()
			pos = Vector2(clampf(br.end.x + 14.0, 40.0, get_viewport_rect().size.x - 400.0), clampf(br.position.y + 8.0, 40.0, 320.0))
	bubble.global_position = pos
	bubble.modulate.a = 0.0
	bubble.scale = Vector2(0.92, 0.92)
	var tw := bubble.create_tween()
	tw.set_parallel(true)
	tw.tween_property(bubble, "modulate:a", 1.0, 0.22)
	tw.tween_property(bubble, "scale", Vector2.ONE, 0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tw.chain().tween_interval(3.4)
	tw.chain().tween_property(bubble, "modulate:a", 0.0, 0.45)
	tw.chain().tween_callback(bubble.queue_free)

func animate_boss_phase2(action: Dictionary) -> void:
	var info: Dictionary = action.get("boss_phase2", {})
	if info.is_empty():
		return
	play_sound("illusion_shatter")
	var overlay := Control.new()
	overlay.name = "BossPhase2Overlay"
	overlay.top_level = true
	overlay.z_index = 90
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)
	var flash := ColorRect.new()
	flash.color = Color(0.68, 0.42, 0.96, 0.42)
	flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(flash)
	var ftw := flash.create_tween()
	ftw.tween_property(flash, "modulate:a", 0.0, 0.72).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	var center := Vector2(get_viewport_rect().size.x * 0.5, get_viewport_rect().size.y * 0.30)
	for i in range(14):
		var angle := (TAU * float(i)) / 14.0 + randf_range(-0.12, 0.12)
		var shard := ColorRect.new()
		shard.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shard.color = Color("f4dc9a") if i % 3 == 0 else (Color("c89bff") if i % 3 == 1 else Color("9ef5b8"))
		shard.size = Vector2(randf_range(12, 22), randf_range(26, 44))
		shard.position = center - shard.size * 0.5
		shard.pivot_offset = shard.size * 0.5
		shard.rotation = angle
		overlay.add_child(shard)
		var dist := randf_range(140.0, 320.0)
		var stw := shard.create_tween().set_parallel(true)
		stw.tween_property(shard, "position", center + Vector2(cos(angle), sin(angle)) * dist - shard.size * 0.5, 0.68).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		stw.tween_property(shard, "rotation", angle + randf_range(-2.2, 2.2), 0.68)
		stw.tween_property(shard, "modulate:a", 0.0, 0.68).set_delay(0.12)
	var banner := PanelContainer.new()
	banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bstyle := UiTheme.panel(Color(0.06, 0.03, 0.10, 0.92), Color("e5c16a"), 18)
	bstyle.set_border_width_all(3)
	bstyle.shadow_size = 20
	bstyle.shadow_color = Color(0.55, 0.25, 0.85, 0.65)
	banner.add_theme_stylebox_override("panel", bstyle)
	var vbox := VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 6)
	banner.add_child(vbox)
	var k_label := label_text(GameLocale.text("PHASE II"), 22)
	k_label.add_theme_font_override("font", TitleFont)
	k_label.modulate = Color("ffd97d")
	vbox.add_child(k_label)
	var msg_label := label_text(String(info.get("message", GameLocale.text("It was only an illusion! Nadir reveals his true form!"))), 28)
	msg_label.add_theme_font_override("font", TitleFont)
	msg_label.modulate = Color("f6ecff")
	vbox.add_child(msg_label)
	banner.size = Vector2(920, 118)
	banner.position = Vector2((get_viewport_rect().size.x - banner.size.x) * 0.5, (get_viewport_rect().size.y - banner.size.y) * 0.44)
	banner.pivot_offset = banner.size * 0.5
	banner.modulate.a = 0.0
	banner.scale = Vector2(0.86, 0.86)
	overlay.add_child(banner)
	var btw := banner.create_tween()
	btw.set_parallel(true)
	btw.tween_property(banner, "modulate:a", 1.0, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	btw.tween_property(banner, "scale", Vector2.ONE, 0.30).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	await get_tree().create_timer(1.85).timeout
	if is_instance_valid(overlay):
		var out_tw := overlay.create_tween()
		out_tw.tween_property(overlay, "modulate:a", 0.0, 0.32)
		await out_tw.finished
		if is_instance_valid(overlay):
			overlay.queue_free()

func animate_summon_poison(action: Dictionary) -> void:
	var immune: Dictionary=action.get("poison_immune_target",{})
	if not immune.is_empty():
		await get_tree().process_frame
		await get_tree().process_frame
		var immune_node: Control=field_nodes[int(immune.side)].get(int(immune.id))
		if is_instance_valid(immune_node):
			float_result_at(immune_node.get_global_rect().get_center(),GameLocale.text("Immune"),Color("c8d6e5"))
		return
	if action.get("poisoned",[]).is_empty():return
	await get_tree().process_frame
	await get_tree().process_frame
	var snapshot:=field_nodes.duplicate()
	await animate_poison_bottles(action,snapshot)
	await animate_records(action.get("poisoned",[]),snapshot,"poison_apply","poison_apply")

func animate_poison_bottles(action: Dictionary, snapshot: Array) -> void:
	var records: Array=action.get("poisoned",[])
	if records.is_empty():return
	await get_tree().process_frame
	await get_tree().process_frame
	var source: Control=snapshot[int(action.side)].get(action.attacker)
	if not is_instance_valid(source):return
	var flights:=create_tween().set_parallel(true)
	var bottles: Array[Control]=[]
	for entry in records:
		var target: Control=snapshot[int(entry.side)].get(entry.id)
		if not is_instance_valid(target):continue
		var bottle:=TextureRect.new()
		bottle.name="PoisonBottle"
		bottle.texture=load("res://assets/ui/poison-bottle.svg")
		bottle.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		bottle.mouse_filter=Control.MOUSE_FILTER_IGNORE
		bottle.size=Vector2(50,62)
		bottle.pivot_offset=bottle.size/2
		bottle.position=source.get_global_rect().get_center()-bottle.pivot_offset
		vfx_layer.add_child(bottle)
		bottles.append(bottle)
		flights.tween_property(bottle,"position",target.get_global_rect().get_center()-bottle.pivot_offset,0.36).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		flights.tween_property(bottle,"rotation",TAU,0.36)
	if bottles.is_empty():
		flights.kill()
		return
	play_sound("poison_throw")
	await flights.finished
	for bottle in bottles:
		if is_instance_valid(bottle):bottle.queue_free()

func animate_sepulchral_tide(action: Dictionary,snapshot: Array) -> void:
	var allies:=find_child("PlayerBattlefield",true,false) as Control
	var enemies:=find_child("EnemyBattlefield",true,false) as Control
	if not is_instance_valid(allies) or not is_instance_valid(enemies):return
	var bounds:=allies.get_global_rect().merge(enemies.get_global_rect())
	var tide:=preload("res://scripts/vfx/sepulchral_tide_vfx.gd").new()
	tide.name="SepulchralTideWave"
	tide.configure(bounds,int(action.side))
	vfx_layer.add_child(tide)
	play_sound("necrotic_shot")
	const DURATION := 0.86
	var surge:=create_tween().set_parallel(true)
	surge.tween_property(tide,"progress",1.0,DURATION)
	for record in action.get("area_hits",[]):
		var target:=record_target(record,snapshot)
		if not is_instance_valid(target):continue
		var delay: float=tide.crossing(target.get_global_rect().get_center().y)*DURATION
		if record.get("antimagic_blocked",false):
			surge.tween_callback(animate_antimagic_ward.bind(target)).set_delay(delay)
		else:
			surge.tween_callback(status_effect.bind("necrotic",target,int(record.amount))).set_delay(delay)
	for record in action.get("healed",[]):
		var target:=record_target(record,snapshot)
		if not is_instance_valid(target):continue
		var delay: float=tide.crossing(target.get_global_rect().get_center().y)*DURATION
		surge.tween_callback(status_effect.bind("heal",target,int(record.amount))).set_delay(delay)
	surge.chain().tween_interval(0.22)
	await surge.finished
	tide.queue_free()

func animate_cure_against_undead(source: Control,target: Control,action: Dictionary) -> void:
	await animate_special_projectile(source,target,"radiant","radiant_cure")
	if action.get("antimagic_blocked",false):
		animate_antimagic_ward(target)
	else:
		float_result(target,"−%d" % int(action.get("amount",0)),Color("fff4d7"))

func animate_special_projectile(source: Control,target: Control,palette: String,sound: String) -> void:
	if not is_instance_valid(source) or not is_instance_valid(target):return
	var effect=preload("res://scripts/vfx/combat_projectile_vfx.gd").new()
	effect.name="CombatBolt_"+palette
	effect.configure_bolt(source.get_global_rect().get_center(),target.get_global_rect().get_center(),palette)
	vfx_layer.add_child(effect)
	play_sound(sound)
	var flight:=create_tween()
	flight.tween_property(effect,"progress",1.0,0.55)
	await flight.finished
	effect.queue_free()

func animate_missile(attacker: Control, destination: Control) -> void:
	if not is_instance_valid(attacker) or not is_instance_valid(destination):return
	var bolt := SpellVfx.new()
	bolt.name = "MagicMissile"
	bolt.configure_missile(attacker.get_global_rect().get_center(), destination.get_global_rect().get_center(), 46.0, "arcane", 0.0)
	vfx_layer.add_child(bolt)
	play_sound("magic")
	var flight := bolt.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	flight.tween_property(bolt, "progress", 1.0, 0.44)
	get_tree().create_timer(0.30).timeout.connect(func():
		if is_inside_tree() and is_instance_valid(destination):
			pulse_hit_card(destination, Color(1.35, 0.85, 1.9), 4.0))
	await flight.finished
	if is_instance_valid(bolt):bolt.queue_free()

func launch_curved_missile(source: Control, victim: Control, curve: float, hit: Dictionary, idx: int) -> Tween:
	var bolt := SpellVfx.new()
	bolt.name = "MagicMissile_%d" % idx
	bolt.configure_missile(source.get_global_rect().get_center(), victim.get_global_rect().get_center(), curve, "arcane", float(idx) * 1.7)
	vfx_layer.add_child(bolt)
	play_sound("magic")
	var flight := bolt.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	flight.tween_property(bolt, "progress", 1.0, 0.45)
	flight.finished.connect(bolt.queue_free)
	get_tree().create_timer(0.31).timeout.connect(func():
		if not is_inside_tree() or not is_instance_valid(victim):return
		if hit.get("antimagic_blocked", false):
			animate_antimagic_ward(victim)
		else:
			pulse_hit_card(victim, Color(1.35, 0.85, 1.9), 4.5)
			float_result(victim, "−%d" % int(hit.get("amount", 0)), Color("ff8d86")))
	return flight

func animate_astral_flame(source: Control, destination: Control, amount: int, blocked: bool) -> void:
	if is_instance_valid(source):spawn_cast_sigil(source, "astral")
	var src_pt: Vector2 = source.get_global_rect().get_center() if is_instance_valid(source) else destination.get_global_rect().get_center() - Vector2(0, 240)
	var comet := SpellVfx.new()
	comet.name = "AstralFlameVfx"
	comet.configure_astral(src_pt, destination.get_global_rect().get_center())
	vfx_layer.add_child(comet)
	play_sound("astral")
	var tween := comet.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(comet, "progress", 1.0, 0.50)
	get_tree().create_timer(0.31).timeout.connect(func():
		if not is_inside_tree() or not is_instance_valid(destination):return
		if blocked:
			animate_antimagic_ward(destination)
		else:
			pulse_hit_card(destination, Color(1.6, 0.95, 1.5), 5.5)
			float_result(destination, "−%d" % amount, Color("ffbe78")))
	await tween.finished
	if is_instance_valid(comet):comet.queue_free()

func animate_conductive_bolt(source: Control, destination: Control, amount: int, boosted: bool, blocked: bool) -> void:
	if is_instance_valid(source):spawn_cast_sigil(source, "lightning")
	var src_pt: Vector2 = source.get_global_rect().get_center() if is_instance_valid(source) else destination.get_global_rect().get_center() - Vector2(0, 240)
	var bolt := SpellVfx.new()
	bolt.name = "ConductiveBoltVfx"
	bolt.configure_lightning(src_pt, destination.get_global_rect().get_center(), boosted)
	vfx_layer.add_child(bolt)
	play_sound("lightning")
	var tween := bolt.create_tween().set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tween.tween_property(bolt, "progress", 1.0, 0.46)
	get_tree().create_timer(0.10).timeout.connect(func():
		if not is_inside_tree() or not is_instance_valid(destination):return
		if boosted:jolt_arena(5.5)
		if blocked:
			animate_antimagic_ward(destination)
		else:
			pulse_hit_card(destination, Color(1.3, 1.8, 2.3), 7.0 if boosted else 4.5)
			float_result(destination, "−%d" % amount, Color("96f2ff") if boosted else Color("ff8d86")))
	await tween.finished
	if is_instance_valid(bolt):bolt.queue_free()

func animate_fireball_spell(source: Control, hits: Array, snapshot: Array) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(source):spawn_cast_sigil(source, "fire")
	var rects: Array = []
	for hit in hits:
		var victim := record_target(hit, snapshot)
		if is_instance_valid(victim):rects.append(victim.get_global_rect())
	var src_pt: Vector2 = source.get_global_rect().get_center() if is_instance_valid(source) else get_viewport_rect().size * Vector2(0.5, 0.8)
	var fallback_pt := get_viewport_rect().size * Vector2(0.5, 0.32)
	var blast := SpellVfx.new()
	blast.name = "FireballBlastVfx"
	blast.configure_fireball(src_pt, rects, fallback_pt)
	vfx_layer.add_child(blast)
	play_sound("fireball")
	var tween := blast.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(blast, "progress", 1.0, 0.68)
	get_tree().create_timer(0.22).timeout.connect(func():
		if not is_inside_tree():return
		play_sound("fire")
		jolt_arena(6.5)
		var ward_played := false
		for hit in hits:
			var victim := record_target(hit, snapshot)
			if not is_instance_valid(victim):continue
			if hit.get("antimagic_blocked", false):
				animate_antimagic_ward(victim, not ward_played)
				ward_played = true
			else:
				pulse_hit_card(victim, Color(1.7, 0.85, 0.45), 5.0)
				status_effect("fire", victim, int(hit.get("amount", 0))))
	await tween.finished
	if is_instance_valid(blast):blast.queue_free()

func animate_sandstorm_spell(source: Control, side: int, hits: Array, snapshot: Array) -> void:
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(source):spawn_cast_sigil(source, "sand")
	var gale := SpellVfx.new()
	gale.name = "SandstormVfx"
	gale.configure_sandstorm(get_viewport_rect(), side)
	vfx_layer.add_child(gale)
	play_sound("sandstorm")
	var tween := gale.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(gale, "progress", 1.0, 0.72)
	get_tree().create_timer(0.22).timeout.connect(func():
		if not is_inside_tree():return
		jolt_arena(4.0)
		var ward_played := false
		for hit in hits:
			var victim := record_target(hit, snapshot)
			if not is_instance_valid(victim):continue
			if hit.get("antimagic_blocked", false):
				animate_antimagic_ward(victim, not ward_played)
				ward_played = true
			else:
				pulse_hit_card(victim, Color(1.45, 1.2, 0.75), 3.5)
				status_effect("arcane_area", victim, int(hit.get("amount", 0))))
	await tween.finished
	if is_instance_valid(gale):gale.queue_free()

func spawn_holy_pillar(destination: Control, is_offensive: bool) -> Tween:
	var pillar := SpellVfx.new()
	pillar.name = "HolyBeamVfx"
	pillar.configure_holy_beam(destination.get_global_rect(), is_offensive)
	vfx_layer.add_child(pillar)
	var tween := pillar.create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(pillar, "progress", 1.0, 0.50)
	tween.finished.connect(pillar.queue_free)
	return tween

func adventure_active() -> bool:
	return not network_mode and Adventure.current!=null and Adventure.current.in_combat

func apply_battle_board() -> void:
	if network_mode:
		board_background.choose_random_background(BattleBoard.CLASSIC_BOARDS)
	elif adventure_active():
		var id: String=Adventure.current.combat_board()
		if duel.is_dragon_boss():id="dragon"
		elif duel.is_buried_king():id="king"
		board_background.set_background(id)
	else:
		board_background.choose_solo_background()

func restart() -> void:
	if network_mode:network_leave();return
	if adventure_active():return
	# Prevent an outstanding AI coroutine from entering the new match.
	if busy:
		return
	if not Match.valid_deck(deck_store.active_cards()):
		needs_deck_fix=true
		open_decks()
		return
	clear_result()
	result_shown = false
	if is_instance_valid(board_background):apply_battle_board()
	casting = -1
	summoning = -1
	enemy_deck=MatchSetup.choose_enemy(deck_store)
	duel = Match.new(deck_store.active_cards(), enemy_deck,(randi_range(0,1) if starting_player<0 else starting_player) if enable_opening else 0,enable_opening)
	selected = -1
	healing = false
	magic = false
	redraw()
	if duel.opening:show_mulligan()

func open_decks() -> void:
	if adventure_active() or network_mode:return
	if busy or is_instance_valid(deck_editor):
		return
	hide_preview()
	get_viewport().gui_release_focus()
	deck_editor_layer = CanvasLayer.new()
	deck_editor_layer.layer = 30
	add_child(deck_editor_layer)
	deck_editor = DeckEditorScene.instantiate()
	deck_editor.configure(deck_store)
	deck_editor.theme = theme
	deck_editor_layer.add_child(deck_editor)
	deck_editor.closed.connect(close_decks)
	deck_editor.play_requested.connect(play_selected_deck)

func close_decks(restart_fixed: bool=true) -> void:
	if is_instance_valid(deck_editor_layer):
		remove_child(deck_editor_layer)
		deck_editor_layer.queue_free()
	deck_editor = null
	deck_editor_layer = null
	redraw()
	if restart_fixed and needs_deck_fix and Match.valid_deck(deck_store.active_cards()):
		needs_deck_fix=false
		restart()

func play_selected_deck() -> void:
	close_decks(false)
	needs_deck_fix=false
	restart()

func update_targeting_arrow() -> void:
	if not is_instance_valid(targeting_arrow):return
	if not can_act():
		targeting_arrow.hide_arrow()
		return
	if casting>=0 and casting<duel.players[0].hand.size():
		var hcard:=find_child("HandCard_%d" % casting,true,false) as Control
		if is_instance_valid(hcard):
			targeting_arrow.show_from(hcard.get_global_rect().get_center(),Color("b08bd8"))
			return
	if summoning>=0 and summoning<duel.players[0].hand.size():
		var scard:=find_child("HandCard_%d" % summoning,true,false) as Control
		if is_instance_valid(scard):
			targeting_arrow.show_from(scard.get_global_rect().get_center(),Color("8ff0b0"))
			return
	if selected>=0 and selected<duel.players[0].board.size():
		var sel_unit: Dictionary=duel.players[0].board[selected]
		if not bool(sel_unit.get("ready",false)) and not healing:
			targeting_arrow.hide_arrow()
			return
		var anode: Control=field_nodes[0].get(sel_unit.id)
		if is_instance_valid(anode):
			var col:=Color("7ee8a8") if healing else (Color("b08bd8") if magic else Color("ffe08a"))
			targeting_arrow.show_from(anode.get_global_rect().get_center(),col)
			return
	targeting_arrow.hide_arrow()

func finish_if_needed() -> void:
	if duel.winner == -1 or busy or result_shown:
		return
	if adventure_active():
		Adventure.current.finish_combat(duel.winner==0,duel.players[0].hp,duel.raider_gold_stolen)
		Adventure.current.save_checkpoint()
		get_tree().change_scene_to_file("res://scenes/adventure.tscn")
		return
	result_shown = true
	hide_preview()
	result_layer = CanvasLayer.new()
	result_layer.layer = 40
	add_child(result_layer)
	result_overlay = ResultScene.instantiate()
	result_overlay.configure(duel.winner, DuelNetwork.local_profile.deck_name if network_mode else deck_store.slots[deck_store.active].name, duel.players[0].hp)
	result_layer.add_child(result_overlay)
	result_overlay.replay_requested.connect(restart)
	result_overlay.deck_requested.connect(func(): clear_result(); open_decks())
	result_overlay.menu_requested.connect(func():
		if network_mode:DuelNetwork.close()
		get_tree().change_scene_to_file("res://scenes/start_menu.tscn"))
	if network_mode:
		result_overlay.find_child("ReplayButton",true,false).text=GameLocale.text("Back to multiplayer")
	result_overlay.dismissed.connect(clear_result)
	if duel.winner == 0:
		play_sound("victory")
	elif duel.winner == 1:
		play_sound("death")

func clear_result() -> void:
	if is_instance_valid(result_layer):
		remove_child(result_layer)
		result_layer.queue_free()
	result_layer = null
	result_overlay = null

func is_card_name_character(character: String) -> bool:
	return character!="" and (character.to_lower()!=character.to_upper() or character in "0123456789_")

func log_card_segments(message: String) -> Array:
	var result: Array=[]
	var position:=0
	while position<message.length():
		var best_position:=message.length()
		var best_key: String=""
		var best_length:=0
		for key in Match.CARD_DATA:
			var data: CardData=Match.CARD_DATA[key]
			var titles: Array[String]=[data.display_title()]
			if data.title!=titles[0]:titles.append(data.title)
			for title in titles:
				if title.is_empty():continue
				var found:=message.find(title,position)
				while found>=0:
					var after:=found+title.length()
					var before_ok: bool=found==0 or not is_card_name_character(message.substr(found-1,1))
					var after_ok: bool=after>=message.length() or not is_card_name_character(message.substr(after,1))
					if before_ok and after_ok:break
					found=message.find(title,found+1)
				if found>=0 and (found<best_position or (found==best_position and title.length()>best_length)):
					best_position=found;best_key=key;best_length=title.length()
		if best_key.is_empty():
			result.append({"text":message.substr(position),"key":""})
			break
		if best_position>position:result.append({"text":message.substr(position,best_position-position),"key":""})
		result.append({"text":message.substr(best_position,best_length),"key":best_key})
		position=best_position+best_length
	return result

func refresh_match_log() -> void:
	log_count=duel.history.size()
	log_text.clear()
	for index in range(log_count):
		var side: int=duel.history_sides[index] if index<duel.history_sides.size() else -1
		log_text.push_color(Color("bfe3f5") if side==0 else Color("f1b3a7") if side==1 else Color("f2ead9"))
		for segment in log_card_segments(duel.history[index]):
			if not segment.key.is_empty():
				log_text.push_meta(segment.key,RichTextLabel.META_UNDERLINE_ALWAYS,GameLocale.text("View card"))
				log_text.add_text(segment.text)
				log_text.pop()
			else:log_text.add_text(segment.text)
		log_text.pop()
		log_text.add_text("\n\n")

func show_log_card(key: Variant) -> void:
	var card_key:=String(key)
	if not Match.CARD_DATA.has(card_key):return
	if not is_instance_valid(log_card_dialog):
		log_card_dialog=PopupPanel.new()
		log_card_dialog.name="HistoryCardDialog"
		log_card_dialog.add_theme_stylebox_override("panel",StyleBoxEmpty.new())
		log_dialog.add_child(log_card_dialog)
		log_card_view=CardScene.instantiate()
		log_card_view.name="HistoryCard"
		log_card_view.custom_minimum_size=Vector2(400,534)
		log_card_view.set_meta("disable_art_viewer",true)
		log_card_view.set_meta("preview_managed",true)
		log_card_dialog.add_child(log_card_view)
	log_card_view.set_card(Match.CARD_DATA[card_key])
	log_card_dialog.popup_centered(Vector2i(400,534))

func show_match_log() -> void:
	hide_preview()
	if not is_instance_valid(log_dialog):
		log_dialog=AcceptDialog.new()
		log_dialog.title=GameLocale.text("Match log · click names to view the cards")
		log_text=RichTextLabel.new()
		log_text.custom_minimum_size=Vector2(820,540)
		log_text.scroll_following=true
		log_text.selection_enabled=false
		log_text.add_theme_font_size_override("normal_font_size",18)
		log_text.meta_clicked.connect(show_log_card)
		log_dialog.add_child(log_text)
		add_child(log_dialog)
	refresh_match_log()
	log_dialog.popup_centered(Vector2i(880,620))

func show_rules() -> void:
	if is_instance_valid(rules_dialog):
		rules_dialog.popup_centered(Vector2i(960, 680))
		return
	var dialog := AcceptDialog.new()
	rules_dialog = dialog
	dialog.title = GameLocale.text("Duel guide")
	dialog.ok_button_text = GameLocale.text("Close")
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_bottom", 8)
	dialog.add_child(margin)
	var manual := RichTextLabel.new()
	manual.bbcode_enabled = true
	manual.custom_minimum_size = Vector2(900, 580)
	manual.add_theme_font_size_override("normal_font_size", 16)
	manual.add_theme_font_size_override("bold_font_size", 16)
	manual.add_theme_constant_override("line_separation", 4)
	manual.text = GameLocale.manual()
	manual.scroll_active = true
	margin.add_child(manual)
	add_child(dialog)
	dialog.popup_centered(Vector2i(960, 680))
	dialog.confirmed.connect(dialog.queue_free)


func update_discovery() -> void:
	var choosing: bool=duel.winner==-1 and duel.discovery_side==0
	if is_instance_valid(discovery_layer):
		if choosing and discovery_layer.get_meta("options")==duel.discovery_options:return
		remove_child(discovery_layer)
		discovery_layer.queue_free()
		discovery_layer=null
	if not choosing:return
	discovery_layer=CanvasLayer.new()
	discovery_layer.name="SpellDiscovery"
	discovery_layer.layer=49
	discovery_layer.set_meta("options",duel.discovery_options.duplicate())
	add_child(discovery_layer)
	var shade:=ColorRect.new()
	shade.color=Color(0.025,0.045,0.075,0.94)
	shade.theme=theme
	discovery_layer.add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center:=CenterContainer.new()
	shade.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var page:=VBoxContainer.new()
	page.add_theme_constant_override("separation",18)
	center.add_child(page)
	var heading:=label_text(GameLocale.text("Discover an Arcane spell"),32)
	heading.modulate=Color("e5d2a4")
	page.add_child(heading)
	page.add_child(label_text(GameLocale.text("Choose one to add to your hand."),18))
	var row:=HBoxContainer.new()
	row.alignment=BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation",20)
	page.add_child(row)
	for key in duel.discovery_options:
		var data: CardData=Match.CARD_DATA[key]
		var option:=button("",choose_discovery.bind(key))
		option.name="Discover_"+key
		option.flat=true
		option.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
		option.custom_minimum_size=Vector2(252,336)
		option.tooltip_text=data.display_title()
		row.add_child(option)
		var card=CardScene.instantiate()
		card.card_data=data
		card.mouse_filter=Control.MOUSE_FILTER_IGNORE
		option.add_child(card)
		card.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		option.mouse_entered.connect(func():card.modulate=Color(1.1,1.1,1.1))
		option.mouse_exited.connect(func():card.modulate=Color.WHITE)
	if row.get_child_count()>0:row.get_child(0).grab_focus()

func choose_discovery(key: String) -> void:
	if busy or duel.discovery_side!=0:return
	if network_mode:
		network_send({"kind":"discover","card":key})
		return
	if duel.resolve_discovery(0,key):redraw()

func show_mulligan() -> void:
	hide_preview()
	if is_instance_valid(mulligan_layer):
		remove_child(mulligan_layer)
		mulligan_layer.queue_free()
	mulligan_layer=CanvasLayer.new()
	mulligan_layer.layer=50
	add_child(mulligan_layer)
	mulligan_view=Control.new()
	mulligan_view.set_script(MulliganView)
	mulligan_view.configure(duel)
	mulligan_layer.add_child(mulligan_view)
	mulligan_view.confirmed.connect(finish_mulligan)

func finish_mulligan(indices: Array) -> void:
	if network_mode:
		if not DuelNetwork.pending and DuelNetwork.connected and not duel.mulligan_done[0]:network_send({"kind":"mulligan","indices":indices})
		return
	if not duel.mulligan(0,indices):return
	while duel.opening and not duel.mulligan_done[1]:
		var swaps: Array=[]
		var limit: int=duel.mulligan_max_cards(1)
		for i in range(duel.players[1].hand.size()):
			if Match.CARD_DATA[duel.players[1].hand[i]].cost>=4 and swaps.size()<limit:swaps.append(i)
		if not duel.mulligan(1,swaps):break
	if duel.opening:
		show_mulligan()
		return
	hide_preview()
	remove_child(mulligan_layer)
	mulligan_layer.queue_free()
	mulligan_layer=null
	mulligan_view=null
	deal_opening_hand=true
	redraw()
	if duel.turn==1 and duel.winner==-1:await run_ai_turn()

func capture_visual_dead(boards_before: Array,dead_entries: Array) -> bool:
	visual_dead_cards=[[],[]]
	var found:=false
	for entry in dead_entries:
		var dside: int=int(entry.get("side",-1))
		var did: int=int(entry.get("id",-1))
		if dside not in [0,1] or did<0:continue
		if duel.players[dside].board.any(func(u):return int(u.get("id",-1))==did):continue
		var before_board: Array=boards_before[dside]
		for bi in range(before_board.size()):
			var snap: Dictionary=before_board[bi]
			if int(snap.get("id",-1))==did:
				visual_dead_cards[dside].append({"index":bi,"unit":snap.duplicate(true)})
				found=true
				break
	return found

func clear_visual_dead() -> void:
	visual_dead_cards=[[],[]]

func summon_target(side: int,index: int,choice: String="") -> void:
	if not can_act() or summoning<0:return
	if not duel.can_play(0,summoning,index,side):return
	var data: CardData=Match.CARD_DATA[duel.players[0].hand[summoning]]
	if data.entry_effect==CardData.EntryEffect.GRANT_ROGUE_CHOICE and choice.is_empty():
		show_rogue_choice(side,index)
		return
	if data.entry_effect==CardData.EntryEffect.GRANT_SMITH_CHOICE and choice.is_empty():
		show_smith_choice(side,index)
		return
	if network_mode:network_send({"kind":"play","hand":summoning,"target":index,"target_side":side,"choice":choice});return
	var boards_before: Array=[duel.players[0].board.duplicate(true),duel.players[1].board.duplicate(true)]
	if not duel.play(0,summoning,index,choice,side):return
	var action: Dictionary=duel.last_action.duplicate(true)
	var arrow_target:=entry_arrow_destination(action,field_nodes)
	var has_ghosts: bool=capture_visual_dead(boards_before,action.get("dead",[]))
	play_faction_summon_sound(action)
	summoning=-1
	casting=-1
	selected=-1
	healing=false
	magic=false
	redraw()
	if action.get("entry_arrow",false) or has_ghosts:
		set_busy(true)
		await show_summon_feedback(action,arrow_target)
		if has_ghosts:await animate_deaths(action,field_nodes)
		clear_visual_dead()
		set_busy(false)
		redraw()
	else:
		clear_visual_dead()
		show_summon_feedback.call_deferred(action)
		animate_summon_poison(action)

func show_golem_choice(hand_index: int) -> void:
	if is_instance_valid(rogue_choice_dialog):rogue_choice_dialog.queue_free()
	var data: CardData=Match.CARD_DATA[duel.players[0].hand[hand_index]]
	rogue_choice_dialog=AcceptDialog.new()
	rogue_choice_dialog.name="GolemChoiceMenu"
	rogue_choice_dialog.borderless=true
	rogue_choice_dialog.title=GameLocale.text("Call — %s") % data.display_title()
	rogue_choice_dialog.add_theme_stylebox_override("panel",UiTheme.panel(Color("101b24"),Color("b79b64"),24))
	add_child(rogue_choice_dialog)
	rogue_choice_dialog.get_ok_button().hide()
	var content:=VBoxContainer.new()
	content.custom_minimum_size=Vector2(720,310)
	content.add_theme_constant_override("separation",18)
	rogue_choice_dialog.add_child(content)
	var title:=label_text(GameLocale.text("MANA OR SPELL?"),27)
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	title.modulate=Color("ead6a6")
	content.add_child(title)
	var desc:=label_text(GameLocale.text("Pay 1 additional mana or discard a random spell from your hand."),16)
	desc.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	desc.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	content.add_child(desc)
	var buttons:=HBoxContainer.new()
	buttons.alignment=BoxContainer.ALIGNMENT_CENTER
	buttons.add_theme_constant_override("separation",24)
	content.add_child(buttons)
	var pick_choice:=func(choice: String):
		if is_instance_valid(rogue_choice_dialog):rogue_choice_dialog.queue_free()
		if network_mode:network_send({"kind":"play","hand":hand_index,"target":-1,"target_side":-1,"choice":choice});return
		var snapshot := field_nodes.duplicate()
		if not duel.play(0,hand_index,-1,choice,-1):return
		var action: Dictionary=duel.last_action.duplicate(true)
		play_faction_summon_sound(action)
		summoning=-1;casting=-1;selected=-1;healing=false;magic=false
		var summoned_id: int=int(action.get("attacker",-1))
		if summoned_id>=0:last_entered_ids=[summoned_id]
		redraw()
		last_entered_ids.clear()
		show_summon_feedback.call_deferred(action)
	var mana_btn:=button(GameLocale.text("Pay 1 mana"),pick_choice.bind("pay_mana"))
	mana_btn.custom_minimum_size=Vector2(280,58)
	var spell_btn:=button(GameLocale.text("Discard a spell"),pick_choice.bind("discard_spell"))
	spell_btn.custom_minimum_size=Vector2(280,58)
	buttons.add_child(mana_btn)
	buttons.add_child(spell_btn)
	rogue_choice_dialog.canceled.connect(func():
		if is_instance_valid(rogue_choice_dialog):rogue_choice_dialog.queue_free()
		summoning=-1;redraw())
	rogue_choice_dialog.popup_centered()

func show_smith_choice(side: int,index: int) -> void:
	if is_instance_valid(rogue_choice_dialog):rogue_choice_dialog.queue_free()
	var data: CardData=Match.CARD_DATA[duel.players[0].hand[summoning]]
	rogue_choice_dialog=AcceptDialog.new()
	rogue_choice_dialog.name="SmithChoiceMenu"
	rogue_choice_dialog.borderless=true
	rogue_choice_dialog.title=GameLocale.text("Call — Rampart Smith")
	rogue_choice_dialog.add_theme_stylebox_override("panel",UiTheme.panel(Color("101b24"),Color("b79b64"),24))
	add_child(rogue_choice_dialog)
	rogue_choice_dialog.get_ok_button().hide()
	var content:=VBoxContainer.new()
	content.custom_minimum_size=Vector2(720,310)
	content.add_theme_constant_override("separation",18)
	rogue_choice_dialog.add_child(content)
	var title:=label_text(GameLocale.text("ATTACK OR ARMOR?"),27)
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	title.modulate=Color("ead6a6")
	content.add_child(title)
	var target_name:=label_text(GameLocale.text("Grant to %s") % duel.players[side].board[index].name,19)
	target_name.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(target_name)
	var choices:=HBoxContainer.new()
	choices.add_theme_constant_override("separation",20)
	content.add_child(choices)
	choices.add_child(rogue_choice_option("attack",GameLocale.text("+%d Attack") % data.entry_value,GameLocale.text("Permanently grants +%d attack\nto the chosen ally.") % data.entry_value,"item-sword",Color("e6b06b")))
	choices.add_child(rogue_choice_option("armor",GameLocale.text("+%d Armor") % data.entry_secondary,GameLocale.text("Permanently grants +%d Armor\nto the chosen ally.") % data.entry_secondary,"armor-icon",Color("8ec8f2")))
	var note:=label_text(GameLocale.text("Permanent bonus"),15)
	note.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	note.modulate=Color("a4b4bd")
	content.add_child(note)
	rogue_choice_dialog.add_cancel_button(GameLocale.text("Back"))
	rogue_choice_dialog.custom_action.connect(func(choice):
		rogue_choice_dialog.hide()
		summon_target(side,index,choice))
	rogue_choice_dialog.popup_centered(Vector2i(790,420))

func show_rogue_choice(side: int,index: int) -> void:
	if is_instance_valid(rogue_choice_dialog):rogue_choice_dialog.queue_free()
	var data: CardData=Match.CARD_DATA[duel.players[0].hand[summoning]]
	rogue_choice_dialog=AcceptDialog.new()
	rogue_choice_dialog.name="RogueChoiceMenu"
	rogue_choice_dialog.borderless=true
	rogue_choice_dialog.title=GameLocale.text("Call — Secrets Broker")
	rogue_choice_dialog.add_theme_stylebox_override("panel",UiTheme.panel(Color("101b24"),Color("b79b64"),24))
	add_child(rogue_choice_dialog)
	rogue_choice_dialog.get_ok_button().hide()
	var content:=VBoxContainer.new()
	content.custom_minimum_size=Vector2(720,310)
	content.add_theme_constant_override("separation",18)
	rogue_choice_dialog.add_child(content)
	var title:=label_text(GameLocale.text("GOLD OR VENOM?"),27)
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	title.modulate=Color("ead6a6")
	content.add_child(title)
	var target_name:=label_text(GameLocale.text("Give to %s") % duel.players[side].board[index].name,19)
	target_name.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(target_name)
	var choices:=HBoxContainer.new()
	choices.add_theme_constant_override("separation",20)
	content.add_child(choices)
	choices.add_child(rogue_choice_option("loot",GameLocale.text("Pickpocket %d") % data.entry_value,GameLocale.text("When attacking the enemy castle,\ndraw %d card(s).") % data.entry_value,"draw-icon",Color("d8b65e")))
	choices.add_child(rogue_choice_option("envenom",GameLocale.text("Envenom %d") % data.entry_secondary,GameLocale.text("Attacks and counterattacks apply\nPoison %d to creatures.") % data.entry_secondary,"envenom-icon",Color("8cd276")))
	var note:=label_text(GameLocale.text("Permanent bonus · Stacks with existing abilities"),15)
	note.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	note.modulate=Color("a4b4bd")
	content.add_child(note)
	rogue_choice_dialog.add_cancel_button(GameLocale.text("Back"))
	rogue_choice_dialog.custom_action.connect(func(choice):
		rogue_choice_dialog.hide()
		summon_target(side,index,choice))
	rogue_choice_dialog.popup_centered(Vector2i(790,420))

func rogue_choice_option(choice: String,title: String,description: String,icon_name: String,tint: Color) -> Button:
	var option:=Button.new()
	option.name="RogueChoice_"+choice
	option.custom_minimum_size=Vector2(350,205)
	option.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	option.add_theme_stylebox_override("normal",UiTheme.panel(Color("152530"),tint.darkened(0.4),18))
	option.add_theme_stylebox_override("hover",UiTheme.panel(Color("243844"),tint,18))
	option.add_theme_stylebox_override("pressed",UiTheme.panel(Color("0d1922"),tint.lightened(0.2),18))
	var column:=VBoxContainer.new()
	column.mouse_filter=Control.MOUSE_FILTER_IGNORE
	column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	column.offset_left=18;column.offset_right=-18;column.offset_top=18;column.offset_bottom=-18
	column.alignment=BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation",12)
	option.add_child(column)
	var icon:=TextureRect.new()
	icon.texture=CardVfxSkin.texture(icon_name)
	icon.custom_minimum_size=Vector2(56,56)
	icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
	column.add_child(icon)
	var heading:=label_text(title,24)
	heading.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	heading.modulate=tint
	heading.mouse_filter=Control.MOUSE_FILTER_IGNORE
	column.add_child(heading)
	var details:=label_text(description,16)
	details.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	details.mouse_filter=Control.MOUSE_FILTER_IGNORE
	column.add_child(details)
	option.pressed.connect(func():rogue_choice_dialog.custom_action.emit(choice))
	return option

func show_summon_feedback(action: Dictionary,arrow_target: Vector2=Vector2.INF) -> void:
	await get_tree().process_frame
	show_armor_from_summon(action,field_nodes)
	await SummonVfx.animate_generous_peasant_apples(self,action,field_nodes)
	await SummonVfx.animate_moon_herald_horn(self,action,field_nodes)
	await SummonVfx.animate_extra_chamados(self,action,field_nodes)
	await animate_summon_impact(action,field_nodes,arrow_target)
	await animate_devotion(action,field_nodes)
	var pack_evs: Array=action.get("pack_events",[])
	if not pack_evs.is_empty():
		play_sound("pack_howl")
		for ev in pack_evs:
			var pkn: Control=field_nodes[int(ev.get("side",0))].get(int(ev.get("id",-1)))
			if is_instance_valid(pkn):
				status_effect("spell_buff",pkn)
				pulse_hit_card(pkn,Color("ffbe6b"),4.0)
				float_result(pkn,GameLocale.text("+%d Attack") % int(ev.get("amount",1)),Color("ffd27d"))
	if action.has("granted_ability"):
		play_sound("buff")
		status_effect("spell_buff",field_nodes[int(action.side)].get(action.get("buff_target",-1)))


func selection_hint() -> String:
	if duel.winner!=-1:return ""
	if duel.turn==1:return GameLocale.text("%s\'s turn · please wait") % DuelNetwork.opponent_name if network_mode else GameLocale.text("AI turn · please wait")
	if summoning>=0:
		var summoning_card: Dictionary=Match.CARDS[duel.players[0].hand[summoning]]
		if Match.entry_allows_either_side(summoning_card):
			return Match.CARD_DATA[duel.players[0].hand[summoning]].entry_prompt()
		if summoning_card.get("entry_human_only",false):return GameLocale.text("Choose another allied Human")
		return GameLocale.text("Choose another ally") if Match.entry_target_side(0,summoning_card)==0 else GameLocale.text("Choose an enemy")
	if casting>=0:
		var count: int=duel.spell_target_count(0,casting)
		if count>1:
			return GameLocale.text("Choose target %s · %d/%d") % [GameLocale.text("first") if spell_targets.is_empty() else GameLocale.text("second"),spell_targets.size(),count]
		return GameLocale.text("Choose a target")
	if selected>=0 and selected<duel.players[0].board.size():
		var unit: Dictionary=duel.players[0].board[selected]
		if not unit.ready:return GameLocale.text("Just summoned") if unit.get("summoned_this_turn",false) and not unit.get("exhausting_action_taken",false) else GameLocale.text("Already acted")
		if healing:return GameLocale.text("Heal · choose a target")
		return GameLocale.text("Spell · choose a target") if magic else GameLocale.text("Physical attack · choose a target")
	return ""

func settle_hand_card_scale(card: Control) -> void:
	await get_tree().process_frame
	if not is_instance_valid(card) or card.is_queued_for_deletion():return
	card.pivot_offset=Vector2(card.size.x*0.5,card.size.y)
	card.scale=Vector2.ONE*(2.0625 if card.get_meta("hand_hover",false) else 1.0625)

func hover_hand_card(card: Control,active: bool) -> void:
	if not is_instance_valid(card):return
	card.set_meta("hand_hover",active)
	var frame_node:=card.get_node_or_null("CardCanvas/Frame") as Panel
	if is_instance_valid(frame_node):
		var st:=frame_node.get_theme_stylebox("panel").duplicate() as StyleBoxFlat
		if st!=null:
			if active:
				var fcol: Color=card.get_meta("base_faction_color",Color("8fd8ff"))
				st.shadow_color=Color(fcol.r,fcol.g,fcol.b,0.72)
				st.shadow_size=14
			else:
				st.shadow_color=Color(0.5,0.8,0.9,0.42) if bool(card.get_meta("hand_playable",false)) else Color(0.0,0.0,0.0,0.48)
				st.shadow_size=9 if bool(card.get_meta("hand_playable",false)) else 6
			frame_node.add_theme_stylebox_override("panel",st)
	if not active and mana_preview_owner==card:
		mana_preview_owner=null
		update_mana_cost_preview(-1)
	if card.has_meta("hover_tween"):
		var old: Tween=card.get_meta("hover_tween")
		if old and old.is_valid():old.kill()
	if active:
		await get_tree().create_timer(0.12).timeout
		if not is_instance_valid(card) or not card.get_meta("hand_hover",false) or ArtViewer.is_open(self):return
		mana_preview_owner=card
		var preview_cost: int = duel.effective_spell_cost(0, card.card_data.combat_data()) if duel != null else card.card_data.cost
		update_mana_cost_preview(preview_cost)
	card.pivot_offset=Vector2(card.size.x*0.5,card.size.y)
	card.z_index=30 if active else 0
	card.set_hint_forced(active)
	var tween:=create_tween().set_parallel(true).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	card.set_meta("hover_tween",tween)
	tween.tween_property(card,"scale",Vector2.ONE*(2.0625 if active else 1.0625),0.15)
	tween.tween_property(card,"modulate",Color.WHITE,0.15)

func update_mana_cost_preview(cost: int) -> void:
	var mana_bar:=find_child("PlayerMana",true,false)
	if not is_instance_valid(mana_bar):return
	var p: Dictionary=duel.players[0]
	var temporary: int=int(p.get("temporary_mana",0))
	var capacity: int=10
	var max_m: int=int(p.max_mana)
	var available: int=maxi(0,int(p.mana)-temporary)
	var total_gems: int=maxi(capacity,max_m+temporary)
	var paid: int=mini(maxi(cost,0),int(p.mana)) if cost>=0 else 0
	var deficit: int=maxi(0,cost-int(p.mana)) if cost>=0 else 0
	var temporary_paid: int=mini(temporary,paid)
	var normal_paid: int=mini(available,paid-temporary_paid)
	var deficit_remaining: int=deficit
	var missing_indices: Dictionary={}
	if deficit_remaining>0:
		for i in range(total_gems):
			if deficit_remaining<=0:break
			var is_temp: bool=i>=max_m and i<max_m+temporary
			if i<available or is_temp:continue
			missing_indices[i]=true
			deficit_remaining-=1
	for i in range(total_gems):
		var gem:=mana_bar.find_child("ManaGem%d" % i,true,false) as TextureRect
		if not gem:continue
		var is_temp: bool=bool(gem.get_meta("temporary",false))
		var will_spend: bool=(i>=max_m and i<max_m+temporary_paid) if is_temp else (i>=available-normal_paid and i<available)
		var is_missing: bool=missing_indices.has(i)
		var ring:=gem.get_node("ManaSpendRing")
		ring.set("missing",is_missing)
		ring.queue_redraw()
		ring.visible=will_spend or is_missing
func hide_forecast() -> void:
	forecast_owner=null
	clear_forecast_sigils()
	for stat_node in forecast_stat_nodes:
		if is_instance_valid(stat_node) and stat_node.has_method("clear_preview_health"):
			stat_node.clear_preview_health()
	forecast_stat_nodes.clear()
	if is_instance_valid(forecast_panel):
		forecast_panel.hide()
		forecast_panel.queue_free()
	forecast_panel=null

func clear_forecast_sigils() -> void:
	for sigil in forecast_sigils:
		if not is_instance_valid(sigil):continue
		if sigil.has_meta("sigil_tween"):
			var old_tween: Tween=sigil.get_meta("sigil_tween")
			if old_tween and old_tween.is_valid():old_tween.kill()
		var out_tween:=sigil.create_tween()
		out_tween.set_parallel(true)
		out_tween.tween_property(sigil,"scale",Vector2(0.72,0.72),0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		out_tween.tween_property(sigil,"rotation",0.22,0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		out_tween.tween_property(sigil,"modulate:a",0.0,0.14).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		out_tween.chain().tween_callback(sigil.queue_free)
	forecast_sigils.clear()

func spawn_forecast_sigil(node: Control) -> void:
	if not is_instance_valid(node) or not is_instance_valid(vfx_layer):return
	var rect:=node.get_global_rect()
	var sigil_size:=clampf(minf(rect.size.x,rect.size.y)*0.76,82.0,184.0)
	var sigil:=TextureRect.new()
	sigil.name="ForecastLethalSigil"
	sigil.texture=CombatLethalTexture
	sigil.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	sigil.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	sigil.mouse_filter=Control.MOUSE_FILTER_IGNORE
	sigil.size=Vector2(sigil_size,sigil_size)
	sigil.position=rect.get_center()-sigil.size*0.5
	sigil.pivot_offset=sigil.size*0.5
	sigil.scale=Vector2(1.65,1.65)
	sigil.rotation=-0.28
	sigil.modulate=Color(1.0,1.0,1.0,0.0)
	vfx_layer.add_child(sigil)
	var slam:=sigil.create_tween()
	slam.set_parallel(true)
	slam.tween_property(sigil,"modulate:a",0.96,0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	slam.tween_property(sigil,"scale",Vector2.ONE,0.15).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	slam.tween_property(sigil,"rotation",0.0,0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var breath:=slam.chain()
	breath.set_loops()
	breath.tween_property(sigil,"scale",Vector2(1.07,1.07),0.48).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	breath.tween_property(sigil,"scale",Vector2.ONE,0.48).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	sigil.set_meta("sigil_tween",slam)
	forecast_sigils.append(sigil)

func preview_card_health(card: Control, new_hp: int, color: Color = Color("ff5c6a")) -> void:
	if not is_instance_valid(card):return
	var stat_node: Control=card.get_node_or_null("Canvas/Stats")
	if is_instance_valid(stat_node) and stat_node.has_method("set_preview_health"):
		stat_node.set_preview_health(new_hp,color)
		forecast_stat_nodes.append(stat_node)

func show_combat_forecast(target_index: int,owner: Control) -> bool:
	if not can_act() or selected<0 or healing or casting>=0 or summoning>=0:return false
	var target_side: int=int(owner.get_meta("ability_context",{}).get("side",1))
	var result: Dictionary=duel.attack_forecast(0,selected,target_index,magic,target_side)
	if result.is_empty():return false
	hide_forecast()
	forecast_owner=owner
	if not result.castle and target_index>=0 and target_index<duel.players[target_side].board.size():
		var target_unit: Dictionary=duel.players[target_side].board[target_index]
		if result.target_dies:
			spawn_forecast_sigil(owner)
			preview_card_health(owner,0,Color("ff5c6a"))
		elif result.get("necrotic_healing",false) and int(result.get("healing",0))>0:
			var healed_hp: int=mini(int(target_unit.get("max_health",target_unit.health)),int(target_unit.health)+int(result.get("healing",0)))
			preview_card_health(owner,healed_hp,Color("62efa3"))
		elif int(result.damage)>0:
			var rem_hp: int=maxi(0,int(target_unit.health)-int(result.damage))
			preview_card_health(owner,rem_hp,Color("ff5c6a"))
	if selected>=0 and selected<duel.players[0].board.size():
		var attacker_unit: Dictionary=duel.players[0].board[selected]
		var attacker_node: Control=field_nodes[0].get(int(attacker_unit.get("id",-1)))
		if is_instance_valid(attacker_node):
			if result.attacker_dies:
				spawn_forecast_sigil(attacker_node)
				preview_card_health(attacker_node,0,Color("ff5c6a"))
			elif not result.castle and int(result.received)>0:
				var attacker_rem: int=maxi(0,int(attacker_unit.health)-int(result.received))
				preview_card_health(attacker_node,attacker_rem,Color("ff5c6a"))
	return true





func spell_source(side: int) -> Control:
	if side==1 and duel.creature_boss_id>=0:
		return field_nodes[1].get(duel.creature_boss_id)
	return find_child("PlayerCastle" if side==0 else "EnemyCastle",true,false)








func show_castle_trap_choice(hand_index: int) -> void:
	var key: String=duel.players[0].hand[hand_index]
	var card: CardData=Match.CARD_DATA[key]
	var dialog:=AcceptDialog.new();dialog.name="CastleTrapChoice";dialog.title=card.display_title()+GameLocale.text(" · secret choice");dialog.borderless=true
	dialog.add_theme_stylebox_override("panel",UiTheme.panel(Color("101b24"),Color("b79b64"),24))
	dialog.min_size=Vector2i(720,330);add_child(dialog);dialog.get_ok_button().hide()
	var column:=VBoxContainer.new();column.custom_minimum_size=Vector2(680,260);column.add_theme_constant_override("separation",16);dialog.add_child(column)
	var heading:=label_text(dialog.title.to_upper(),23);heading.modulate=Color("ead09a");column.add_child(heading)
	var effect: String=GameLocale.text("Applies persistent Poison %d until removed by Heal.") % card.spell_value if card.spell_effect==CardData.SpellEffect.VENOM_TRAP else GameLocale.text("Deals %d physical damage before the strike.") % card.spell_value
	var description:=Label.new();description.custom_minimum_size.x=660;description.text=GameLocale.text("Which attacker will trigger the trap at your castle?\n%s Shots count too.\nYour choice is hidden from your opponent.") % effect;description.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;column.add_child(description)
	for ordinal in [1,2]:
		var option:=Button.new();option.name="CastleTrapChoice_%d" % ordinal;option.text=GameLocale.text("Attack %d against the castle") % ordinal;option.custom_minimum_size.y=52;column.add_child(option)
		option.pressed.connect(func():
			dialog.hide();dialog.queue_free()
			if not can_act() or hand_index>=duel.players[0].hand.size() or duel.players[0].hand[hand_index]!=key:return
			casting=hand_index
			await cast_target(0,-1,ordinal))
	dialog.add_cancel_button(GameLocale.text("Cancel"))
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered()

func add_trap_indicators(side: int,parent: Control) -> void:
	for at in range(duel.castle_traps[side].size()):
		var indicator:=Button.new();indicator.name="CastleTrapMark" if at==0 else "CastleTrapMark_%d" % at
		indicator.set_meta("trap_owner",side)
		indicator.icon=preload("res://assets/ui/trap-icon.svg");indicator.expand_icon=true;indicator.add_theme_constant_override("icon_max_width",38)
		indicator.custom_minimum_size=Vector2(58,58);indicator.size_flags_vertical=Control.SIZE_SHRINK_CENTER;indicator.focus_mode=Control.FOCUS_NONE
		var style:=UiTheme.panel(Color("302038") if side==1 else Color("193a3d"),Color("d9a2ed") if side==1 else Color("80d6bc"),9)
		style.set_corner_radius_all(29);style.set_border_width_all(2)
		indicator.add_theme_stylebox_override("normal",style);indicator.add_theme_stylebox_override("hover",style)
		var trap: Dictionary=duel.castle_traps[side][at]
		var trap_title: String=GameLocale.text("Thorn Snare") if trap.get("venom",0)>0 else GameLocale.text("Alley Ambush")
		indicator.tooltip_text=GameLocale.text("Enemy trap set. Its trigger is secret.\nRemains until triggered or disarmed by a card.") if side==1 else GameLocale.text("%s · triggers on attack %d against your castle.\nShots count. Remains until triggered or disarmed.") % [trap_title,int(trap.remaining)]
		parent.add_child(indicator)

func record_target(record: Dictionary,snapshot: Array) -> Control:
	if record.get("castle",false):return find_child("PlayerCastle" if int(record.side)==0 else "EnemyCastle",true,false)
	return snapshot[int(record.side)].get(int(record.id))

func create_cone_effect(source: Control,records: Array,snapshot: Array,palette: String) -> Control:
	if not is_instance_valid(source):return null
	var rectangles: Array=[]
	for record in records:
		var target_node:=record_target(record,snapshot)
		if is_instance_valid(target_node):rectangles.append(target_node.get_global_rect())
	if rectangles.is_empty():return null
	var effect=preload("res://scripts/vfx/combat_projectile_vfx.gd").new();effect.name="ConeEffect_"+palette
	effect.configure_cone(source.get_global_rect().get_center(),rectangles,palette);vfx_layer.add_child(effect)
	return effect

func animate_cone(source: Control,records: Array,snapshot: Array,palette: String) -> void:
	var effect:=create_cone_effect(source,records,snapshot,palette)
	if not effect:return
	play_sound("fire" if palette=="fire" else ("acid" if palette=="acid" else "poison_apply"))
	var tween:=effect.create_tween();tween.tween_property(effect,"progress",1.0,0.68)
	await tween.finished
	effect.queue_free()

func animate_trap_arrow(source: Control,target_node: Control) -> void:
	if not is_instance_valid(source) or not is_instance_valid(target_node):return
	await animate_arrow_between(source.get_global_rect().get_center(),target_node.get_global_rect().get_center())

func animate_arrow_between(source: Vector2,target: Vector2) -> void:
	play_sound("trap_arrow")
	var effect=preload("res://scripts/vfx/combat_projectile_vfx.gd").new();effect.name="TrapArrowEffect"
	effect.configure_arrow(source,target);vfx_layer.add_child(effect)
	var tween:=create_tween();tween.tween_property(effect,"progress",1.0,0.48)
	await tween.finished
	effect.queue_free()

func trap_source(side: int) -> Control:
	for indicator in find_children("CastleTrapMark*","Button",true,false):
		if int(indicator.get_meta("trap_owner",-1))==side:return indicator
	return spell_source(side)
