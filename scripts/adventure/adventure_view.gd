extends Control
const Music=preload("res://scripts/core/game_music.gd")
const Profile=preload("res://scripts/adventure/adventure_profile.gd")
const State=preload("res://scripts/adventure/adventure_state.gd")
const Match=preload("res://scripts/core/match.gd")
const CardScene=preload("res://scenes/card_model.tscn")
const ArtViewer=preload("res://scripts/ui/art_viewer.gd")
const TitleFont=preload("res://assets/fonts/card_title_font.tres")
const Names=preload("res://scripts/core/faction_names.gd")
const Save=preload("res://scripts/adventure/adventure_save.gd")
const WASTES_RAIDERS_ART="res://assets/ui/adventure-wastes-raiders.webp"
const WASTES_SALVAGE_ART="res://assets/ui/adventure-wastes-salvage.webp"
const WASTES_GAMBLER_ART="res://assets/ui/adventure-wastes-gambler.webp"
const WASTES_SANDSTORM_ART="res://assets/ui/adventure-wastes-sandstorm.webp"
const WASTES_ALTAR_ART="res://assets/ui/adventure-wastes-altar.webp"
const ChinjorinBowl=preload("res://scripts/core/chinjorin_bowl.gd")
const Chinjorin=State.Chinjorin
const CHINJORIN_DICE_SOUND=preload("res://assets/audio/chinjorin_dice.ogg")
const CHINJORIN_GOOD_SOUND=preload("res://assets/audio/chinjorin_good.ogg")
const CHINJORIN_BAD_SOUND=preload("res://assets/audio/chinjorin_bad.ogg")
const CHINJORIN_ROUND_WIN_SOUND=preload("res://assets/audio/chinjorin_round_win.ogg")
const CHINJORIN_ROUND_LOSS_SOUND=preload("res://assets/audio/chinjorin_round_loss.ogg")
const CHINJORIN_WIN_SOUND=preload("res://assets/audio/victory.ogg")
const CHINJORIN_LOSS_SOUND=preload("res://assets/audio/death.ogg")
var xp_payout_shown := false
var run
var body: VBoxContainer
var selection_busy := false
var recent_level_reward := ""
var level_notice_serial := 0
var flight_target_key := ""
const DECK_CHOICE_PHASES=["draft","reward","farm_recruit","river_recruit","spell_clearing","wastes_salvage_recruit","item","equip"]
var deck_open := false
var deck_tween: Tween
var progress_dialog: AcceptDialog
var rendered_phase := ""
var intro_characters := 0
var intro_label: Label
var intro_button: Button
var intro_tween: Tween
var intro_overlay: VBoxContainer
var intro_fade: Tween
var intro_hidden := false
var chinjorin_playtest_return := ""

static func is_dragon_shortcut(event: InputEvent) -> bool:
	return event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_F7 and event.ctrl_pressed and event.shift_pressed and not event.alt_pressed and not event.meta_pressed

static func open_dragon_playtest(tree: SceneTree,current_run: RefCounted=null) -> void:
	var target=current_run if current_run!=null else State.new(Profile.new())
	if target.deck.is_empty():target.deck.assign(Match.default_deck(0))
	target.step=maxi(0,target.current_stage_count()-1)
	target.enemy_faction=5
	target.enemy=Match.default_deck(5)
	target.encounter="black_dragon"
	target.saved_duel=null
	target.in_combat=true
	target.phase="combat"
	target.current_life=maxi(1,target.current_life)
	State.current=target
	if current_run!=null:
		target.remove_meta("skip_save")
		target.save_checkpoint()
	else:
		target.set_meta("skip_save",true)
	tree.change_scene_to_file("res://scenes/main.tscn")

static func is_chinjorin_shortcut(event: InputEvent) -> bool:
	return event is InputEventKey and event.pressed and not event.echo and event.keycode==KEY_F8 and event.ctrl_pressed and event.shift_pressed and not event.alt_pressed and not event.meta_pressed

static func open_chinjorin_playtest(tree: SceneTree,return_scene: String) -> void:
	var practice=load("res://scenes/adventure.tscn").instantiate()
	practice.chinjorin_playtest_return=return_scene
	tree.change_scene_to_node(practice)

func _ready() -> void:
	theme=preload("res://scripts/ui/ui_theme.gd").build()
	Music.ensure(get_tree()).play_adventure()
	if chinjorin_playtest_return.is_empty():
		if State.current==null:State.current=Save.load_run()
		if State.current==null:State.current=State.new(Profile.new())
		run=State.current
	else:
		run=State.new(null,State.WASTES_ADVENTURE)
		run.faction=CardData.Faction.WASTES
		run.deck.assign(Match.default_deck(Match.WASTES_DECK_STYLE).slice(0,15))
		run.phase="chinjorin"
		run.gold=10
	render()
	if run.victory_sound_pending:
		run.victory_sound_pending=false
		call_deferred("play_victory_sound")

func _unhandled_key_input(event: InputEvent) -> void:
	if run!=null and is_dragon_shortcut(event):
		get_viewport().set_input_as_handled()
		open_dragon_playtest(get_tree(),run)
		return
	if run!=null and run.phase=="map" and is_chinjorin_shortcut(event):
		get_viewport().set_input_as_handled()
		open_chinjorin_playtest(get_tree(),"res://scenes/adventure.tscn")
		return
	if run==null or run.phase!="shop" or selection_busy:return
	if not event is InputEventKey or not event.pressed or event.echo:return
	if event.keycode!=KEY_F9 or not event.ctrl_pressed or not event.shift_pressed or event.alt_pressed or event.meta_pressed:return
	get_viewport().set_input_as_handled()
	run.gold+=5
	refresh_market()

func text(value: String,size: int=22,parent: Control=null) -> void:
	var label=Label.new()
	label.text=value
	label.add_theme_font_size_override("font_size",size)
	if size>=26:
		label.add_theme_font_override("font",TitleFont)
		label.add_theme_color_override("font_color",Color("ead09a"))
		label.add_theme_color_override("font_shadow_color",Color("050b12"))
		label.add_theme_constant_override("shadow_offset_y",2)
	label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	(body if parent==null else parent).add_child(label)
func action(value: String,callback: Callable,icon_name: String="",parent: Control=null) -> Button:
	var b=Button.new()
	b.text=value
	b.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size.y=62
	if not icon_name.is_empty():
		b.icon=preload("res://scripts/ui/card_skin.gd").texture(icon_name);b.expand_icon=true;b.add_theme_constant_override("icon_max_width",28);b.add_theme_constant_override("h_separation",12)
	b.pressed.connect(callback)
	(body if parent==null else parent).add_child(b)
	return b
func card_label(key: String) -> String:
	var c=Match.CARD_DATA[key]
	var rules: String=" · ".join(c.ability_entries().map(func(entry):return entry.get("summary",entry.name)))
	return "%s · %s · Mana %d · %d/%d\n%s%s" % [c.display_title(),Names.name_for(c.faction),c.cost,c.attack,c.health,GameLocale.text("No abilities") if rules.is_empty() else rules,GameLocale.text("\nAdventure exclusive") if c.adventure_only else ""]
func render() -> void:
	stop_intro_typing()
	if run.phase in ["victory","defeat","abandoned"] and not run.xp_settled:run.settle_xp(run.phase)
	call_deferred("checkpoint")
	if deck_tween and deck_tween.is_valid():deck_tween.kill()
	if rendered_phase!=run.phase:
		deck_open=run.phase in DECK_CHOICE_PHASES
		rendered_phase=run.phase
	for child in get_children():remove_child(child);child.queue_free()
	var bg=ColorRect.new();bg.color=Color("0d1923");bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(bg)
	if run.phase=="intro":
		body=null
		opening_story()
		return
	var scroll=ScrollContainer.new();scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.name="AdventureContentScroll";scroll.offset_left=40;scroll.offset_right=-470 if deck_open else -40;scroll.offset_top=24;scroll.offset_bottom=-24;add_child(scroll)
	body=VBoxContainer.new();body.size_flags_horizontal=Control.SIZE_EXPAND_FILL;body.size_flags_vertical=Control.SIZE_EXPAND_FILL;body.add_theme_constant_override("separation",12);scroll.add_child(body)
	var header:=HBoxContainer.new();header.name="AdventureHeader";body.add_child(header)
	if run.phase=="shop":
		add_merchant_identity(header,run.expedition_merchant(run.shop_step))
		add_market_wallet(header)
	else:
		var hud=preload("res://scripts/adventure/adventure_hud.gd").new();hud.configure(run);hud.progress_requested.connect(show_progress);header.add_child(hud)
	if run.has_stored_healing_potion():add_stored_potion_button(header)
	var spacer:=Control.new();spacer.size_flags_horizontal=Control.SIZE_EXPAND_FILL;header.add_child(spacer)
	if run.phase!="shop":
		var title:=Label.new();title.text=GameLocale.text(State.ADVENTURES[run.adventure_id].title)
		if not run.is_wastes():title.add_theme_font_override("font",TitleFont)
		title.add_theme_font_size_override("font_size",28);title.modulate=Color("ead09a");header.add_child(title)
	else:add_leave_market(header)
	var deck_button:=Button.new();deck_button.name="AdventureDeckToggle";deck_button.icon=preload("res://assets/ui/deck-toggle-icon.svg");deck_button.expand_icon=true;deck_button.add_theme_constant_override("icon_max_width",36);deck_button.text=str(run.deck.size());deck_button.tooltip_text=GameLocale.text("Hide deck") if deck_open else GameLocale.text("Show deck");deck_button.custom_minimum_size=Vector2(96,54);deck_button.size_flags_vertical=Control.SIZE_SHRINK_CENTER;deck_button.pressed.connect(toggle_deck);header.add_child(deck_button)
	if run.phase=="map":add_expedition_controls(header)
	if not chinjorin_playtest_return.is_empty():
		action(GameLocale.text("Exit playtest"),exit_chinjorin_playtest,"",header).name="ExitChinjorinPlaytest"
	if deck_open:build_sidebar()
	if run.xp_animation_pending and not xp_payout_shown:call_deferred("show_xp_payout")
	if not recent_level_reward.is_empty():
		var receipt:=PanelContainer.new();receipt.name="LevelBonusReceipt";receipt.add_theme_stylebox_override("panel",preload("res://scripts/ui/ui_theme.gd").panel(Color("193b35"),Color("8dbfa4"),12));body.add_child(receipt)
		var message:=Label.new();message.text=recent_level_reward;message.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;message.add_theme_font_size_override("font_size",18);receipt.add_child(message)
	if run.profile!=null:
		if not run.profile.last_error.is_empty():text(run.profile.last_error,16)
		var choice: Dictionary=run.profile.pending_choice()
		if not choice.is_empty():
			text(GameLocale.text("LEVEL %d REACHED — choose a permanent upgrade") % choice.level,26)
			text(GameLocale.text("These bonuses stack for future expeditions. XP is kept after defeat."),18)

			for key in choice.options:action(GameLocale.text(Profile.BONUSES[key].name)+" — "+GameLocale.text(Profile.BONUSES[key].description),choose_level_bonus.bind(key))
			return
	if run.farm_blessing_all_run:text(GameLocale.text("Feast blessing: +1 health to your creatures for the rest of the expedition."),18)
	elif run.farm_blessing_pending:text(GameLocale.text("Blessing ready: +1 health to your creatures in the next battle."),18)
	match run.phase:
		"intro":
			opening_story()
		"farm":
			var choices:=illustrated_encounter("res://assets/ui/adventure-farm.webp",GameLocale.text("Vale Farm"),GameLocale.text("Fresh bread and conversation at the farm gate."))
			text(GameLocale.text("The family welcomes you among the fields. How will you repay their hospitality?"),22,choices)
			var recovery: int=mini(run.max_life()-run.current_life,run.encounter_recovery())
			if recovery>0:text(GameLocale.text("Recover %d life when the visit ends.") % recovery,18,choices)
			action(GameLocale.text("Talk to the villagers"),farm_recruits,"",choices)
			var gift:=action(GameLocale.text("Give a gift · 2 gold"),farm_gift,"adventure-gold-icon",choices)
			gift.disabled=run.gold<2
			var grand:=action(GameLocale.text("Give a large gift · 4 gold"),farm_gift.bind(true),"adventure-gold-icon",choices)
			grand.disabled=run.gold<4
		"farm_recruit":
			text(GameLocale.text("Choose one of these Village creatures for your deck."))
			card_choices(run.options,GameLocale.text("Recruit"),farm_take_card)
		"faction":
			text(GameLocale.text("The caravans await at camp. Choose your origin and gather allies.") if run.is_wastes() else GameLocale.text("A rift threatens the small Vale Village. Choose your origin and gather allies."))
			text(GameLocale.text(State.DECK_RULES),18)
			var factions:=GridContainer.new();factions.columns=3;factions.add_theme_constant_override("h_separation",10);factions.add_theme_constant_override("v_separation",10);body.add_child(factions)
			for f in State.STARTING_FACTIONS:
				var choice:=action(Names.name_for(f),choose_faction.bind(f),"",factions)
				choice.name="AdventureFaction_%d" % f
				choice.size_flags_horizontal=Control.SIZE_EXPAND_FILL
				choice.icon=preload("res://scripts/ui/card_skin.gd").faction_symbol(f)
				choice.expand_icon=true
				choice.add_theme_constant_override("icon_max_width",32)
		"draft":
			text(GameLocale.text("Recruit ally %d/15. Choose a card.") % (run.deck.size()+1))
			text(GameLocale.text("The deck starts at 15 cards and can grow beyond 22, with no limit on copies of each card."),16)
			if run.options.is_empty():run.options=run.draft_options()
			card_choices(run.options, GameLocale.text("Recruit"), pick_card)
			add_reroll_button("DraftReroll",GameLocale.text("Reroll cards · costs 1 die"))
		"power","midpower":
			var choices:=illustrated_encounter("res://assets/art/wastes_sandstorm.webp",GameLocale.text("Obelisk of the Sands"),GameLocale.text("Sand dances around an ancient inscription.")) if run.is_wastes() else illustrated_encounter("res://assets/ui/adventure-power-sanctuary.webp",GameLocale.text("The Traveler\'s Awakening"),GameLocale.text("An ancient light stirs among the sanctuary stones."))
			text(GameLocale.text("Choose a power for this expedition."),22,choices)
			if run.options.is_empty():run.options=run.power_options()
			for p in run.options:
				var power_button:=action("",pick_power.bind(p),"",choices)
				power_button.custom_minimum_size.y=96
				power_button.name="AdventurePower_"+p
				power_button.icon=preload("res://scripts/ui/card_skin.gd").texture(State.POWER_ICONS[p]);power_button.expand_icon=true;power_button.add_theme_constant_override("icon_max_width",38)
				var p_box:=VBoxContainer.new()
				p_box.mouse_filter=Control.MOUSE_FILTER_IGNORE
				p_box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
				p_box.offset_left=64;p_box.offset_right=-16;p_box.offset_top=12;p_box.offset_bottom=-12
				p_box.alignment=BoxContainer.ALIGNMENT_CENTER
				p_box.add_theme_constant_override("separation",4)
				power_button.add_child(p_box)
				var p_title:=Label.new()
				p_title.mouse_filter=Control.MOUSE_FILTER_IGNORE
				p_title.text=GameLocale.text(State.POWERS[p].name)
				p_title.add_theme_font_size_override("font_size",19)
				p_title.add_theme_color_override("font_color",Color("f3dfaa"))
				var bold_font:=FontVariation.new()
				bold_font.base_font=p_title.get_theme_default_font()
				bold_font.variation_embolden=0.65
				p_title.add_theme_font_override("font",bold_font)
				p_box.add_child(p_title)
				var p_desc:=Label.new()
				p_desc.mouse_filter=Control.MOUSE_FILTER_IGNORE
				p_desc.text=GameLocale.text(State.POWERS[p].description)
				p_desc.add_theme_font_size_override("font_size",15)
				p_desc.add_theme_color_override("font_color",Color("d8e3ed"))
				p_desc.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
				p_box.add_child(p_desc)
			add_reroll_button("PowerReroll",GameLocale.text("Reroll powers · costs 1 die"),choices)
		"map":
			var navigation:=HBoxContainer.new();navigation.add_theme_constant_override("separation",20);body.add_child(navigation)
			var instruction: String=GameLocale.text("Drag the map in any direction")
			if not run.is_wastes() and run.step==State.CROSSING_STEP:instruction=GameLocale.text("Crossing required · bridge or river")
			run.ensure_routes()
			var direction:=Label.new();direction.text=instruction+GameLocale.text(" · stage %d/%d") % [run.step+1,run.route_rows.size()];direction.add_theme_font_size_override("font_size",16);direction.modulate=Color("b4c9c1");direction.size_flags_horizontal=Control.SIZE_EXPAND_FILL;navigation.add_child(direction)
			var map_spacer:=Control.new();map_spacer.name="AdventureMapTopSpace";map_spacer.custom_minimum_size.y=4;body.add_child(map_spacer)
			var map_scroll:=preload("res://scripts/adventure/adventure_map_scroll.gd").new();map_scroll.name="AdventureMapScroll";map_scroll.custom_minimum_size.y=740;map_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;map_scroll.configure(run);body.add_child(map_scroll)
			var map=preload("res://scripts/adventure/adventure_map.gd").new();map.configure(run);map.route_selected.connect(choose_map_node);map_scroll.add_child(map)
			var focus:=Button.new();focus.name="LocateAdventureRoute";focus.text=GameLocale.text("Find current route");focus.pressed.connect(func():
				var center:=Vector2.ZERO;var count:=0
				for branch in range(run.route_rows[run.step].size()):
					if run.route_available(branch):center+=map.node_center(run.step,branch);count+=1
				center/=maxi(1,count);map_scroll.follow_stage(center.x,center.y+28.0))
			navigation.add_child(focus)
		"combat":
			text(GameLocale.text("A battle is in progress on this route."))
			action(GameLocale.text("Resume battle"),resume_encounter)
		"healer":
			var healer_info: Dictionary=run.expedition_healer(run.step)
			var choices:=illustrated_encounter(healer_info.art,healer_info.name,healer_info.description)
			text(GameLocale.text("Current life: %d/%d") % [run.current_life,run.max_life()],22,choices)
			if run.preparation_active:
				action(GameLocale.text("Restore all life · free"),heal_at_node.bind(false),"hud-life",choices)
			elif run.current_life>=run.max_life():
				var bonus: int=run.healer_max_life_bonus()
				var cost: int=run.healer_max_life_cost()
				var boost_btn:=action(GameLocale.text("Increase max castle life by +%d · %d gold") % [bonus,cost],upgrade_max_life_at_healer,"item-heart",choices)
				boost_btn.name="HealerMaxLifeBoost"
				boost_btn.disabled=run.gold<cost
				if boost_btn.disabled:boost_btn.tooltip_text=GameLocale.text("Not enough gold (requires %d gold).") % cost
				action(GameLocale.text("Continue"),heal_at_node.bind(false),"",choices).name="HealerLeave"
			else:
				var heal_amount: int=mini(run.max_life()-run.current_life,ceili(run.max_life()*0.25))
				action(GameLocale.text("Restore %d life · free") % heal_amount if heal_amount>0 else GameLocale.text("Continue"),heal_at_node.bind(false),"hud-life",choices)
				var full_heal:=action(GameLocale.text("Restore all life · %d gold") % run.healer_cost(),heal_at_node.bind(true),"adventure-gold-icon",choices)
				full_heal.disabled=run.gold<run.healer_cost()
				full_heal.visible=heal_amount>0 and run.current_life+heal_amount<run.max_life()
		"treasure":
			var choices:=illustrated_encounter("res://assets/ui/adventure-wastes-opening.webp",GameLocale.text("Dune Treasure"),GameLocale.text("The sand reveals what travelers left behind.")) if run.is_wastes() else illustrated_encounter("res://assets/ui/adventure-chest.webp",GameLocale.text("Roadside Treasure"),GameLocale.text("The glint of gold gives away the hiding place."))
			text(GameLocale.text("You found %d gold in the treasure.") % run.treasure_roll,22,choices)
			action(GameLocale.text("Continue"),finish_service_encounter,"",choices)
		"reward":
			text(GameLocale.text("Victory"),32)
			var rewards: Array[String]=["+"+str(run.victory_gold)+GameLocale.text(" gold"),"+"+str(run.last_xp_gained)+GameLocale.text(" expedition XP")]
			if run.victory_recovery>0:rewards.append("+"+str(run.victory_recovery)+GameLocale.text(" life recovered"))
			if run.extra_item_reward:rewards.append("1 item")
			text("  ·  ".join(rewards),20)
			if not run.reward_message.is_empty():text(run.reward_message,22)
			text(GameLocale.text("Choose a card for your deck"),26)
			card_choices(run.options, GameLocale.text("Recruit"), pick_card)
			add_reroll_button("RewardReroll",GameLocale.text("Reroll victory cards · costs 1 die"))
		"shop":
			market_display()
		"upgrade":
			text(GameLocale.text("Encounter reward — choose an upgrade for the expedition."))
			action(GameLocale.text("Vitality · +1 starting life in every duel"),upgrade_life)

			action(GameLocale.text("Supply pouch · +2 gold"),upgrade_gold)
		"healing_potion":
			var choices:=illustrated_encounter("res://assets/ui/adventure-healing-potion.webp",GameLocale.text("Healing Potion"),GameLocale.text("A crimson flask offers a little relief for the journey."))
			text(GameLocale.text("Restores up to %d life to your castle.") % State.POTION_HEALING,22,choices)
			action(GameLocale.text("Drink potion"),drink_healing_potion,"hud-life",choices)
			action(GameLocale.text("Save for later"),stash_healing_potion,"adventure-potion-icon",choices)
			text(GameLocale.text("Use on the map before the next encounter ends. No hoarding until you have 99!"),18,choices)
			add_reroll_button("ItemReroll",GameLocale.text("Reroll item · costs 1 die"),choices)
		"equip","item":
			var spec: Dictionary=State.Items.DEFINITIONS[run.pending_item]
			var icon:=TextureRect.new();icon.texture=load(spec.icon);icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;icon.custom_minimum_size=Vector2(64,64);body.add_child(icon)
			if run.sandstorm_found and not run.sandstorm_log.is_empty():text(run.sandstorm_log,20)
			text(GameLocale.text(spec.name)+" — "+GameLocale.text(spec.description))
			text(GameLocale.text("Choose a card. Every current and future copy receives this item for the expedition."),18)
			card_choices(run.options,GameLocale.text("Upgrade"),equip)
			add_reroll_button("ItemReroll",GameLocale.text("Reroll item · costs 1 die"))
		"bridge":
			var choices:=illustrated_encounter("res://assets/ui/adventure-bridge.webp",GameLocale.text("The bridge is blocked"),GameLocale.text("Bandits watch the bridge over the river."))
			text(GameLocale.text("The bandit leader demands your purse. Downriver, shallow stones offer a crossing."),22,choices)
			var toll:=action(GameLocale.text("Pay %d gold and recover 10%% life") % run.gold,bridge_choice.bind("pay"),"adventure-gold-icon",choices)
			toll.disabled=run.gold<=0
			action(GameLocale.text("Fight · +2 gold and an extra item"),bridge_choice.bind("fight"),"fury-icon",choices)
			action(GameLocale.text("Detour via the river"),show_river_crossing,"",choices)
		"raiders":
			var choices:=illustrated_encounter(WASTES_RAIDERS_ART,GameLocale.text("Dune Raiders"),GameLocale.text("A rope stretches across the narrow pass."))
			text(GameLocale.text("The raiders demand your purse. A rocky trail skirts the ambush, but the ground is unstable."),22,choices)
			var toll:=action(GameLocale.text("Hand over all your gold (%d)") % run.gold,wastes_raider_choice.bind("pay"),"adventure-gold-icon",choices)
			toll.name="RaidersPay"
			toll.disabled=run.gold<=0
			var flee:=action(GameLocale.text("Escape along the side trail"),wastes_raider_choice.bind("flee"),"",choices)
			flee.name="RaidersFlee"
			flee.tooltip_text=GameLocale.text("The detour could cost life or some gold.")
			action(GameLocale.text("Fight the raiders"),wastes_raider_choice.bind("fight"),"fury-icon",choices).name="RaidersFight"
		"wastes_salvage":
			var choices:=illustrated_encounter(WASTES_SALVAGE_ART,GameLocale.text("Buried Caravan"),GameLocale.text("The sand gives way, revealing a wagon wheel."))
			text(GameLocale.text("You help the travelers dig out their wagon. They offer part of their cargo or the company of one of their own."),22,choices)
			action(GameLocale.text("Accept %d gold") % State.WASTES_SALVAGE_GOLD,take_salvage_gold,"adventure-gold-icon",choices)
			action(GameLocale.text("Look for a new ally"),show_salvage_recruits,"",choices)
		"wastes_salvage_recruit":
			text(GameLocale.text("Choose a caravan ally"),30)
			card_choices(run.options,GameLocale.text("Recruit"),take_salvage_recruit)
		"chinjorin":
			chinjorin_panel()
		"sandstorm":
			var choices:=illustrated_encounter(WASTES_SANDSTORM_ART,GameLocale.text("Sandstorm"),GameLocale.text("A wall of sand swallows the dunes before you."))
			var next_chance: int=roundi(run.sandstorm_next_chance()*100.0)
			text(GameLocale.text("You spot a safe cave — but a metallic glint shines in the sand through the gale.\nTurn %d/%d · The storm ends after turn 4.") % [run.sandstorm_turns,State.SANDSTORM_MAX_TURNS],20,choices)
			if not run.sandstorm_log.is_empty():
				var status:=Label.new()
				status.text=run.sandstorm_log
				status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
				status.add_theme_font_size_override("font_size",19)
				status.add_theme_color_override("font_color",Color("f5d28b"))
				choices.add_child(status)
			if run.current_life<=6:
				var warning:=PanelContainer.new()
				warning.name="SandstormDangerAlert"
				var warn_color:=Color("ff7a70") if run.current_life<=3 else Color("f5c56b")
				var warn_style:=preload("res://scripts/ui/ui_theme.gd").pill(Color(0.24,0.06,0.06,0.92) if run.current_life<=3 else Color(0.22,0.14,0.04,0.92),warn_color,14,8)
				warning.add_theme_stylebox_override("panel",warn_style)
				var warn_label:=Label.new()
				warn_label.text=GameLocale.text("MORTAL DANGER: your life is critically low (%d/%d)! Searching further may end the expedition.") % [run.current_life,run.max_life()] if run.current_life<=3 else GameLocale.text("Warning: low life remaining (%d/%d). Each search deals 1–3 damage and can cause defeat.") % [run.current_life,run.max_life()]
				warn_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
				warn_label.add_theme_font_size_override("font_size",18)
				warn_label.add_theme_color_override("font_color",warn_color.lightened(0.25))
				warning.add_child(warn_label)
				choices.add_child(warning)
			var search_btn:=action(GameLocale.text("Search for items in the storm · lose 1–3 life (%d%% chance)") % next_chance,search_sandstorm_action,"fury-icon",choices)
			search_btn.name="SandstormSearch"
			var hide_btn:=action(GameLocale.text("Hide in the cave · safe (items disappear)"),hide_sandstorm_action,"item-shield",choices)
			hide_btn.name="SandstormHide"
		"sun_altar":
			var choices:=illustrated_encounter(WASTES_ALTAR_ART,GameLocale.text("Shattered Sun Altar"),GameLocale.text("Ancient runes pulse between a golden chalice and an obsidian idol."))
			text(GameLocale.text("Desert energy radiates from the cracked stone. Which offering do you choose?"),20,choices)
			var heal_amount: int=ceili(run.max_life()*0.30)
			action(GameLocale.text("Drink from the golden chalice · restore %d life (30%%)") % heal_amount,sun_altar_action.bind("chalice"),"item-heart",choices).name="AltarChalice"
			var idol_btn:=action(GameLocale.text("Touch the obsidian idol · lose 4 life, gain +1 die and +3 gold"),sun_altar_action.bind("idol"),"hud-dice",choices)
			idol_btn.name="AltarIdol"
			idol_btn.disabled=run.current_life<=4
			if idol_btn.disabled:idol_btn.tooltip_text=GameLocale.text("Not enough life to pay the 4 life cost.")
			var crack_btn:=action(GameLocale.text("Break the altar crack · lose 3 life, find 1 new item"),sun_altar_action.bind("crack"),"adventure-gold-icon",choices)
			crack_btn.name="AltarCrack"
			crack_btn.disabled=run.current_life<=3
			if crack_btn.disabled:crack_btn.tooltip_text=GameLocale.text("Not enough life to pay the 3 life cost.")
			action(GameLocale.text("Move on without touching the altar"),sun_altar_action.bind("leave"),"",choices).name="AltarLeave"
		"river":
			var choices:=illustrated_encounter("res://assets/ui/adventure-river.webp",GameLocale.text("The Rushing Ford"),GameLocale.text("Shallow stones mark the way to the far bank."))
			text(GameLocale.text("The water looks shallow, but the riverbed is treacherous."),22,choices)
			text(GameLocale.text("50% setback\n25% chance to find a companion\n25% chance to find treasure"),19,choices)
			action(GameLocale.text("Cross the river"),cross_river,"",choices)
		"river_recruit":
			text(GameLocale.text("An unlikely companion"),27)
			text(run.event_message,18)
			card_choices(run.options,GameLocale.text("Recruit"),river_take_card)
		"spell_clearing":
			text(GameLocale.text("Glade of Whispers"),32)
			text(GameLocale.text("Beyond the bridge, three enchantments wait among the ancient stones. Choose a spell before moving on to the healer."),20)
			card_choices(run.options,GameLocale.text("Recruit"),take_clearing_spell)
		"fortune":
			fortune_panel()
		"chest":
			var choices:=illustrated_encounter("res://assets/ui/adventure-chest.webp",GameLocale.text("Mysterious Chest"),GameLocale.text("Among the roots, an old chest still guards its secret."))
			text(GameLocale.text("A sealed chest. It may hold gold, an item… or a mimic (50%)."),22,choices)
			action(GameLocale.text("Open the chest"),open_chest,"",choices)
			action(GameLocale.text("Leave without opening it"),leave_chest,"",choices)
		"event_result":
			if run.event_art=="fortune":fortune_panel()
			else:
				var choices: Control=body
				if run.event_art=="banquet":choices=illustrated_encounter("res://assets/ui/adventure-farm-banquet.webp",GameLocale.text("A place at the table"),GameLocale.text("The family serves a meal to the travelers."))
				elif run.event_art=="river":choices=illustrated_encounter("res://assets/ui/adventure-river.webp",GameLocale.text("On the Far Bank"),GameLocale.text("The current is behind you and the trail reappears."))
				elif run.event_art=="raiders":choices=illustrated_encounter(WASTES_RAIDERS_ART,GameLocale.text("Way Ahead Cleared"),GameLocale.text("Kharim\'s caravan awaits beyond the ravine."))
				elif run.event_art=="sandstorm":choices=illustrated_encounter(WASTES_SANDSTORM_ART,GameLocale.text("The storm subsided"),GameLocale.text("The wind finally falls silent between the dunes and the cave."))
				elif run.event_art=="sun_altar":choices=illustrated_encounter(WASTES_ALTAR_ART,GameLocale.text("Shattered Sun Altar"),GameLocale.text("The runes slowly fade beneath the desert dust."))
				text(run.event_message,22,choices)
				action(GameLocale.text("Continue"),finish_event,"",choices)
		"retry":
			text(GameLocale.text("Your castle has fallen. Spend an extra life to retry this battle."),26)
			if run.raider_held_gold>0:text(GameLocale.text("The raiders still have %d of your gold.") % run.raider_held_gold,18)
			text(GameLocale.text("Life on retry: %d/%d · extra attempts left: %d") % [run.current_life,run.max_life(),run.retries_left],18)
			action(GameLocale.text("Spend an extra life and retry"),retry_combat)
			action(GameLocale.text("End expedition"),decline_retry)
		"victory","defeat","abandoned":
			if run.phase=="victory":
				var epilogue:=illustrated_encounter("res://assets/ui/adventure-wastes-opening.webp",GameLocale.text("The Road Reopened"),GameLocale.text("Caravans cross the Wastes once again.")) if run.is_wastes() else illustrated_encounter("res://assets/ui/adventure-epilogue.webp",GameLocale.text("The return to Vale Village"),GameLocale.text("Village bells announce the travelers\' return."))
				text(GameLocale.text("With Nadir defeated, his guard returns to its tombs. As dusk falls, the first caravans take the road again.") if run.is_wastes() else GameLocale.text("With the dragon gone, the rift finally closes. When the bells announce the expedition\'s return, the villagers come out to welcome those who reopened the road."),22,epilogue)
				action(GameLocale.text("Play adventure again"),new_run,"",epilogue)
			else:text(GameLocale.text("You abandoned the expedition.") if run.phase=="abandoned" else GameLocale.text("The expedition has ended."),30)
			expedition_summary()
			if run.phase!="victory":action(GameLocale.text("Play adventure again"),new_run)
			action(GameLocale.text("Adventure selection"),return_to_selection)

func chinjorin_panel() -> void:
	if run.chinjorin_stake==0:
		var column:=illustrated_encounter(WASTES_GAMBLER_ART,GameLocale.text("Mei, the Gambler"),GameLocale.text("Mei taps three bone dice against the rim of the red bowl."))
		text(GameLocale.text("“Chinjorin. Three dice at a time, three rounds. Roll a pair and the odd die decides. Triples and some runs count too. Highest total wins.”"),22,column)
		text(GameLocale.text("A win pays double the stake. In a tie, you get your stake back."),18,column)
		chinjorin_bet_actions(column,true)
		return
	var count: int=run.chinjorin_rounds.size()
	var finished: bool=count==State.Chinjorin.ROUNDS
	var totals: Vector2i=run.chinjorin_totals()
	text("Chinjorin",34)
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",28)
	row.size_flags_vertical=Control.SIZE_EXPAND_FILL
	body.add_child(row)
	var table:=VBoxContainer.new()
	table.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	table.alignment=BoxContainer.ALIGNMENT_CENTER
	row.add_child(table)
	var thrower:=Label.new()
	thrower.name="ChinjorinThrower"
	thrower.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	thrower.add_theme_font_size_override("font_size",23)
	thrower.text=GameLocale.text("Waiting for the first roll") if count==0 else GameLocale.text("Mei\'s last roll")
	table.add_child(thrower)
	var bowl:=ChinjorinBowl.new()
	bowl.name="ChinjorinBowl"
	if count>0:bowl.dice=run.chinjorin_rounds.back().gambler
	table.add_child(bowl)
	var sidebar:=VBoxContainer.new()
	sidebar.name="ChinjorinSidebar"
	sidebar.custom_minimum_size.x=455
	row.add_child(sidebar)
	add_mei_speech(sidebar,mei_round_comment())
	var details:=VBoxContainer.new()
	details.size_flags_vertical=Control.SIZE_EXPAND_FILL
	details.alignment=BoxContainer.ALIGNMENT_CENTER
	details.add_theme_constant_override("separation",16)
	sidebar.add_child(details)
	text(GameLocale.text("You %d  ·  %d Mei") % [totals.x,totals.y],32,details)
	var item_bet: bool=run.chinjorin_bet==Chinjorin.Bet.ITEM
	text(GameLocale.text("%d gold for a piece of equipment") % run.chinjorin_stake if item_bet else GameLocale.text("Stake · %d gold") % run.chinjorin_stake,20,details)
	for index in range(count):
		var roll: Dictionary=run.chinjorin_rounds[index]
		text(GameLocale.text("Round %d  ·  You %s (%d)  ·  Mei %s (%d)") % [index+1,dice_faces(roll.player),State.Chinjorin.score(roll.player),dice_faces(roll.gambler),State.Chinjorin.score(roll.gambler)],17,details)
	if finished:
		var result: String=GameLocale.text("Victory · +%d gold") % run.chinjorin_stake if totals.x>totals.y else GameLocale.text("Defeat · −%d gold") % run.chinjorin_stake
		if item_bet and totals.x>totals.y:result=GameLocale.text("Victory · 1 item")
		if totals.x==totals.y:result=GameLocale.text("Tie · stake returned")
		text(result,20,details)
		if run.chinjorin_item_won():
			action(GameLocale.text("Collect the item"),claim_chinjorin_item,"",details).name="ChinjorinClaimItem"
		else:chinjorin_bet_actions(details,false)
	else:
		var roll_button:=action(GameLocale.text("Roll the dice · round %d of %d") % [count+1,State.Chinjorin.ROUNDS],roll_chinjorin,"",details)
		roll_button.name="ChinjorinRoll"
		roll_button.grab_focus()

func dice_faces(values: Array) -> String:
	return "%d-%d-%d" % values

func chinjorin_bet_actions(parent: Control,first_match: bool) -> void:
	if not run.chinjorin_gold_closed:
		var single:=action(GameLocale.text("Bet 1 gold"),start_chinjorin.bind(Chinjorin.Bet.SINGLE),"adventure-gold-icon",parent)
		single.name="ChinjorinSingleBet"
		single.disabled=not run.can_start_chinjorin(Chinjorin.Bet.SINGLE)
		if run.gold>1:
			action(GameLocale.text("Bet your whole purse · %d gold") % run.gold,start_chinjorin.bind(Chinjorin.Bet.ALL_IN),"adventure-gold-icon",parent).name="ChinjorinBet"
	elif run.chinjorin_bet!=Chinjorin.Bet.ITEM:
		var wager:=action(GameLocale.text("Play for an item · %d gold") % Chinjorin.ITEM_PRICE,start_chinjorin.bind(Chinjorin.Bet.ITEM),"adventure-gold-icon",parent)
		wager.name="ChinjorinItemBet"
		wager.disabled=not run.can_start_chinjorin(Chinjorin.Bet.ITEM)
	action(GameLocale.text("Decline and move on") if first_match else GameLocale.text("Back to the road"),leave_chinjorin,"",parent)

func add_mei_speech(parent: Control,line: String) -> void:
	var row:=HBoxContainer.new()
	row.name="ChinjorinMeiCorner"
	row.add_theme_constant_override("separation",16)
	row.alignment=BoxContainer.ALIGNMENT_CENTER
	parent.add_child(row)
	var portrait:=TextureRect.new()
	var atlas:=AtlasTexture.new()
	atlas.atlas=load(WASTES_GAMBLER_ART)
	atlas.region=Rect2(atlas.atlas.get_size()*Vector2(0.429,0.12),Vector2.ONE*atlas.atlas.get_height()*0.36)
	atlas.filter_clip=true
	portrait.texture=atlas
	portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	portrait.custom_minimum_size=Vector2(84,84)
	portrait.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	row.add_child(portrait)
	var bubble:=PanelContainer.new()
	var fill:=Color.WHITE
	bubble.add_theme_stylebox_override("panel",preload("res://scripts/ui/ui_theme.gd").panel(fill,fill,14))
	bubble.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	bubble.custom_minimum_size=Vector2(300,100)
	row.add_child(bubble)
	var tail:=Polygon2D.new()
	tail.polygon=PackedVector2Array([Vector2(2,28),Vector2(-9,36),Vector2(2,44)])
	tail.color=fill
	bubble.add_child(tail)
	var speech:=Label.new()
	speech.name="ChinjorinMeiSpeech"
	speech.text=line
	speech.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	speech.add_theme_color_override("font_color",Color.BLACK)
	speech.add_theme_font_size_override("font_size",19)
	bubble.add_child(speech)

func mei_round_comment() -> String:
	var count: int=run.chinjorin_rounds.size()
	var totals: Vector2i=run.chinjorin_totals()
	if count<Chinjorin.ROUNDS:
		return mei_roll_tip(0) if count==0 else mei_round_reaction(run.chinjorin_rounds.back(),count-1)
	if totals.x==totals.y:return GameLocale.text("A tie. Here\'s your stake, down to the last coin.")
	if totals.x<totals.y:return GameLocale.text("I won! My red bowl never lets me down for long.")
	if run.chinjorin_bet==Chinjorin.Bet.ITEM:return GameLocale.text("Even my equipment? That stings. Pick who\'ll carry the prize.")
	if run.chinjorin_gold_closed:return GameLocale.text("You doubled your purse? There goes my profit. No more betting gold. For five coins, I\'ll put up an item.")
	return GameLocale.text("That was my favorite coin… Will you give me a chance to win it back?")

func mei_roll_tip(index: int) -> String:
	return [GameLocale.text("The bowl\'s yours. If two dice match, only the odd one counts."),GameLocale.text("Triples count too. If you roll three ones, I\'d rather not look."),GameLocale.text("Three different faces? Only 1-2-3 and 4-5-6 are worth anything.")][index]

func mei_round_reaction(roll: Dictionary,index: int) -> String:
	var player: int=Chinjorin.score(roll.player)
	var mei: int=Chinjorin.score(roll.gambler)
	if mei>player:
		return [GameLocale.text("That one\'s mine! Hear how neatly the dice landed?"),GameLocale.text("Well done, bowl! Let\'s see if you can catch me."),GameLocale.text("The last round is mine! What\'s the total?")][index]
	if mei<player:
		return [GameLocale.text("Oh no. These dice always give me trouble at first."),GameLocale.text("Again? I\'ll have to give these dice a proper shake."),GameLocale.text("On the very last roll? I should\'ve changed bowls.")][index]
	return [GameLocale.text("Exactly the same. The dice must be getting acquainted too."),GameLocale.text("A tie this round. Neither of us pulled ahead."),GameLocale.text("Round tied. Time to add it all up.")][index]

func start_chinjorin(bet: int) -> void:
	if run.start_chinjorin(bet):render()

func claim_chinjorin_item() -> void:
	if run.claim_chinjorin_item():render()

func roll_chinjorin() -> void:
	var button:=find_child("ChinjorinRoll",true,false) as Button
	var bowl:=find_child("ChinjorinBowl",true,false)
	var thrower:=find_child("ChinjorinThrower",true,false) as Label
	var speech:=find_child("ChinjorinMeiSpeech",true,false) as Label
	if not is_instance_valid(button) or button.disabled or not run.roll_chinjorin_round():return
	button.disabled=true
	checkpoint()
	var roll: Dictionary=run.chinjorin_rounds.back()
	var index: int=run.chinjorin_rounds.size()-1
	speech.text=mei_roll_tip(index)
	thrower.text=GameLocale.text("Your roll")
	await throw_chinjorin_dice(bowl,roll.player)
	await get_tree().create_timer(0.65).timeout
	if not is_instance_valid(bowl) or not bowl.is_inside_tree():return
	speech.text=[GameLocale.text("My turn. Let\'s see if the dice remember me."),GameLocale.text("Sixes make the best triple. Come on, bowl, help me out!"),GameLocale.text("Last roll. If the bowl\'s listening, I still have a chance.")][index]
	thrower.text=GameLocale.text("Mei\'s roll")
	await throw_chinjorin_dice(bowl,roll.gambler,true)
	if not is_instance_valid(bowl) or not bowl.is_inside_tree():return
	speech.text=mei_round_reaction(roll,index)
	var round_difference: int=Chinjorin.score(roll.player)-Chinjorin.score(roll.gambler)
	if round_difference!=0:
		var round_sound: AudioStream=CHINJORIN_ROUND_WIN_SOUND if round_difference>0 else CHINJORIN_ROUND_LOSS_SOUND
		Music.ensure(get_tree()).play_effect(round_sound,-15.0)
	var finished: bool=index+1==Chinjorin.ROUNDS
	await get_tree().create_timer(0.8 if finished else 0.45).timeout
	if not is_instance_valid(bowl) or not bowl.is_inside_tree():return
	if finished:play_chinjorin_match_sound()
	render()

func play_chinjorin_match_sound() -> void:
	var totals: Vector2i=run.chinjorin_totals()
	if totals.x!=totals.y:
		Music.ensure(get_tree()).play_effect(CHINJORIN_WIN_SOUND if totals.x>totals.y else CHINJORIN_LOSS_SOUND)

func throw_chinjorin_dice(bowl: Control,faces: Array,wait_for_result_sound: bool=false) -> void:
	var music=Music.ensure(get_tree())
	var clatter: AudioStreamPlayer=music.play_effect(CHINJORIN_DICE_SOUND,-12.0)
	if clatter!=null:clatter.pitch_scale=randf_range(0.97,1.05)
	await bowl.throw_dice(faces)
	var result: AudioStreamPlayer
	match Chinjorin.result_sound(faces):
		Chinjorin.ResultSound.GOOD:result=music.play_effect(CHINJORIN_GOOD_SOUND,-12.0)
		Chinjorin.ResultSound.BAD:result=music.play_effect(CHINJORIN_BAD_SOUND,-12.0)
	if wait_for_result_sound and is_instance_valid(result):await result.finished

func leave_chinjorin() -> void:
	if not run.leave_chinjorin():return
	if chinjorin_playtest_return.is_empty():render()
	else:exit_chinjorin_playtest()

func exit_chinjorin_playtest() -> void:
	get_tree().change_scene_to_file(chinjorin_playtest_return)

func take_salvage_gold() -> void:
	if run.take_salvage_gold():render()

func show_salvage_recruits() -> void:
	if run.offer_salvage_recruits():render()

func take_salvage_recruit(key: String) -> void:
	if not run.recruit_from_salvage(key):return
	flight_target_key=run.deck.back()
	render()

func fortune_panel() -> void:
	var ambush: bool=run.phase=="event_result" and run.fortune_outcome=="ambush"
	var path: String="res://assets/ui/adventure-fortune-ambush.webp" if ambush else "res://assets/ui/adventure-fortune.webp"
	var caption: String=GameLocale.text("The guardians rose among the ruins.") if ambush else GameLocale.text("A coin rests between the sun and the storm.")
	var column:=illustrated_encounter(path,GameLocale.text("Sanctuary Guardians") if ambush else GameLocale.text("Fortune or Setback"),caption)
	if run.phase=="fortune":
		text(GameLocale.text("An ancient coin rests at the foot of the sanctuary. Offer 1 gold and fate will reveal what lies ahead."),22,column)
		text(GameLocale.text("50% good fortune\nGold, healing and a die, or an item."),18,column)
		text(GameLocale.text("50% setback\nInjury, loss of a die, or an ambush."),18,column)
		var offering:=action(GameLocale.text("Make the offering · %d gold") % State.FORTUNE_PRICE,reveal_fortune,"adventure-gold-icon",column)
		offering.name="FortuneOffering"
		offering.disabled=run.gold<State.FORTUNE_PRICE
		if offering.disabled:offering.tooltip_text=GameLocale.text("You need 1 gold.")
		action(GameLocale.text("Leave"),leave_fortune,"",column)
	else:
		text(run.event_message,22,column)
		if ambush:action(GameLocale.text("Fight the guardians"),fight_fortune_guardians,"fury-icon",column)
		else:action(GameLocale.text("Continue"),finish_event,"",column)

func expedition_summary() -> void:
	var panel:=PanelContainer.new()
	panel.name="ExpeditionSummary"
	panel.add_theme_stylebox_override("panel",preload("res://scripts/ui/ui_theme.gd").panel(Color("152731"),Color("8f7951"),16))
	body.add_child(panel)
	var row:=HBoxContainer.new()
	panel.add_child(row)
	var stats: Array=[[GameLocale.text("Wins"),run.xp_awarded_steps.size(),"fury-icon"],[GameLocale.text("Cards in deck"),run.deck.size(),"deck-toggle-icon"],[GameLocale.text("Equipment"),run.equipment.size(),"armor-icon"],[GameLocale.text("XP received") if run.xp_settled else GameLocale.text("XP earned"),run.pending_xp,"vigor-icon"]]
	for stat in stats:
		var column:=VBoxContainer.new()
		column.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		row.add_child(column)
		var icon:=TextureRect.new()
		icon.texture=preload("res://scripts/ui/card_skin.gd").texture(stat[2])
		icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		icon.custom_minimum_size.y=34
		column.add_child(icon)
		var value:=Label.new()
		value.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		value.text="%s\n%s" % [stat[1],stat[0]]
		column.add_child(value)

func add_expedition_controls(header: HBoxContainer) -> void:
	var save_button:=Button.new();save_button.name="SaveAndLeaveExpedition";save_button.icon=load("res://assets/ui/adventure-exit.svg");save_button.expand_icon=true;save_button.add_theme_constant_override("icon_max_width",30);save_button.custom_minimum_size=Vector2(54,54);save_button.size_flags_vertical=Control.SIZE_SHRINK_CENTER;save_button.tooltip_text=GameLocale.text("Save and quit");save_button.pressed.connect(return_to_selection);header.add_child(save_button)

func add_reroll_button(node_name: String,hint: String,parent: Control=null) -> void:
	var button:=Button.new();button.name=node_name;button.icon=load("res://assets/ui/adventure-reroll-dice.webp");button.expand_icon=true;button.add_theme_constant_override("icon_max_width",48);button.custom_minimum_size=Vector2(70,60);button.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN;button.tooltip_text=hint;button.disabled=not run.can_reroll_offer();button.pressed.connect(reroll_draft)
	(body if parent==null else parent).add_child(button)

func reroll_draft() -> void:
	if selection_busy:return
	if run.reroll_offer():render()

func choose_faction(f: int) -> void:
	if f not in State.STARTING_FACTIONS:return
	run.faction=f
	run.phase="draft"
	render()
func pick_card(key: String) -> void:
	flight_target_key=run.add_card_to_deck(key);run.options.clear()
	if run.phase=="reward":
		if run.extra_item_reward:
			run.extra_item_reward=false;run.pending_item="";run.prepare_item()
		else:run.advance()
	elif run.deck.size()==15:
		if not run.begin_initial_item():run.phase="power"
	render()
func pick_power(p: String) -> void:
	var previous_max: int=run.max_life()
	run.powers.append(p);run.options.clear()
	run.heal(run.max_life()-previous_max)
	if run.phase=="midpower":run.advance()
	else:run.phase="map"
	render()
func open_midpower() -> void:run.phase="midpower";run.options.clear();render()
func event_reward(amount: int) -> void:
	if run.phase in ["treasure","shop","healer"]:
		finish_service_encounter()
		return
	run.gold+=amount
	if amount==0:run.grant_vitality()
	open_upgrade()
func open_upgrade() -> void:
	if run.phase in ["treasure","shop","healer"]:
		finish_service_encounter()
		return
	run.phase="upgrade";render()
func finish_service_encounter() -> void:
	if run.phase not in ["treasure","shop","healer"]:return
	if run.phase=="shop":run.leave_shop()
	else:run.advance()
	render()
func upgrade_life() -> void:run.grant_vitality();run.advance();render()
func upgrade_gold() -> void:run.gold+=2;run.advance();render()
func choose_equipment() -> void:run.prepare_item();render()
func drink_healing_potion() -> void:
	if run.drink_healing_potion():render()

func stash_healing_potion() -> void:
	if run.stash_healing_potion():render()

func add_stored_potion_button(header: HBoxContainer) -> void:
	var button:=Button.new()
	button.name="StoredHealingPotion"
	button.icon=load("res://assets/ui/adventure-potion-icon.svg")
	button.expand_icon=true
	button.add_theme_constant_override("icon_max_width",36)
	button.custom_minimum_size=Vector2(60,58)
	button.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	button.tooltip_text=GameLocale.text("Healing Potion · expires at the end of the next encounter")
	button.pressed.connect(show_stored_potion)
	header.add_child(button)

func show_stored_potion() -> void:
	if not run.has_stored_healing_potion() or find_child("StoredPotionDialog",true,false):return
	var dialog:=ConfirmationDialog.new()
	dialog.name="StoredPotionDialog"
	dialog.title=GameLocale.text("Stored potion")
	dialog.dialog_text=GameLocale.text("Restores up to %d castle life.\nDrink it on the map before the end of the next encounter.") % State.POTION_HEALING
	dialog.ok_button_text=GameLocale.text("Drink potion")
	dialog.cancel_button_text=GameLocale.text("Back")
	add_child(dialog)
	dialog.get_ok_button().disabled=run.current_life>=run.max_life()
	dialog.canceled.connect(dialog.queue_free)
	dialog.confirmed.connect(func():
		dialog.queue_free()
		if run.drink_stored_healing_potion():render())
	dialog.popup_centered()

func equip(key: String) -> void:
	if run.apply_item(key):
		if not chinjorin_playtest_return.is_empty():
			exit_chinjorin_playtest()
			return
		flight_target_key=run.equipment.back().card
		render()
func open_shop() -> void:
	run.generate_shop();render()
func play_market_buy_sound() -> void:
	var stream: AudioStream = load("res://assets/audio/market_buy.ogg") as AudioStream
	if stream == null:
		return
	var player := AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = -3.0
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()

func purchase(key: String) -> void:
	if run.phase!="shop" or key not in run.options:return
	if run.buy_card(key,run.market_price(key)):
		play_market_buy_sound()
		run.options.erase(key)
		flight_target_key=run.deck.back()
		refresh_market()
func new_run() -> void:
	if not run.xp_settled and run.phase in ["victory","defeat","abandoned"]:run.settle_xp(run.phase)
	if not run.xp_settled:return
	if run.xp_animation_pending:show_xp_payout();return
	intro_characters=0;intro_hidden=false;xp_payout_shown=false;State.current=State.new(run.profile,run.adventure_id);run=State.current;render()
func toggle_deck() -> void:
	if selection_busy:return
	if deck_tween and deck_tween.is_valid():deck_tween.kill()
	deck_open=not deck_open
	var panel: Control=find_child("AdventureDeckSidebar",true,false)
	if not is_instance_valid(panel):
		build_sidebar();panel=find_child("AdventureDeckSidebar",true,false)
		panel.offset_left=20;panel.offset_right=420
	panel.show()
	var content: Control=find_child("AdventureContentScroll",true,false)
	var button: Button=find_child("AdventureDeckToggle",true,false)
	if button:button.tooltip_text=GameLocale.text("Hide deck") if deck_open else GameLocale.text("Show deck")
	deck_tween=create_tween().set_parallel(true).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	deck_tween.tween_property(panel,"offset_left",-430.0 if deck_open else 20.0,0.28)
	deck_tween.tween_property(panel,"offset_right",-30.0 if deck_open else 420.0,0.28)
	deck_tween.tween_property(content,"offset_right",-470.0 if deck_open else -40.0,0.28)
	if not deck_open:deck_tween.chain().tween_callback(panel.hide)

func show_progress() -> void:
	if is_instance_valid(progress_dialog) and progress_dialog.is_inside_tree():
		progress_dialog.popup_centered()
		return
	progress_dialog=preload("res://scripts/adventure/adventure_progress_dialog.gd").new()
	progress_dialog.configure(run);add_child(progress_dialog)
	progress_dialog.bonus_selected.connect(func(key: String):
		progress_dialog.hide();progress_dialog.queue_free()
		choose_level_bonus(key))
	progress_dialog.popup_centered()
func fight(f: int) -> void:
	run.enemy_faction=f
	run.enemy=run.enemy_deck_for(f,run.step)
	run.ensure_routes()
	if run.route_rows[run.step][0].kind=="boss":run.encounter=run.boss_encounter()
	run.in_combat=true
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func card_choices(keys: Array, _caption: String, callback: Callable) -> void:
	var grid:=GridContainer.new()
	grid.name="AdventureCardChoices"
	var is_draft: bool=run.phase=="draft"
	var compact_choices: bool=run.phase in ["draft","item","equip"]
	if compact_choices:grid.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	grid.columns=3
	grid.add_theme_constant_override("h_separation",14 if is_draft else 10 if compact_choices else 18)
	grid.add_theme_constant_override("v_separation",18)
	body.add_child(grid)
	for key in keys:
		var column:=VBoxContainer.new()
		column.size_flags_horizontal=Control.SIZE_SHRINK_BEGIN if compact_choices else Control.SIZE_EXPAND_FILL
		grid.add_child(column)
		var card:=choice_card(key,callback)
		card.custom_minimum_size=Vector2(390,520) if is_draft else Vector2(320,427) if compact_choices else Vector2(280,374)
		card.size_flags_horizontal=Control.SIZE_EXPAND_FILL
		column.add_child(card)

func previewable_card(key: String) -> Control:
	var card=CardScene.instantiate()
	card.name="AdventureCard_"+key
	card.set_card(Match.CARD_DATA[key])
	card.focus_mode=Control.FOCUS_ALL
	card.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
	return card

func choice_card(key: String,callback: Callable) -> Control:
	var card:=previewable_card(key)
	card.gui_input.connect(card_choice_input.bind(key,card,callback))
	return card

func card_choice_input(event: InputEvent,key: String,card: Control,callback: Callable) -> void:
	var clicked: bool=event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed
	if event.is_action_pressed("ui_accept") or clicked:
		if selection_busy:return
		card.accept_event()
		commit_card_choice(key,card.get_global_rect(),callback)

func commit_card_choice(key: String,source: Rect2,callback: Callable) -> void:
	selection_busy=true
	flight_target_key=key
	callback.call(key)
	await get_tree().process_frame
	await get_tree().process_frame
	var target: Control=find_child("AdventureDeckCard_"+flight_target_key,true,false)
	if not is_instance_valid(target):target=find_child("AdventureDeckToggle",true,false)
	if is_instance_valid(target):
		var scroll: ScrollContainer=find_child("AdventureDeckListScroll",true,false)
		if is_instance_valid(scroll) and scroll.is_ancestor_of(target):scroll.ensure_control_visible(target)
		await get_tree().process_frame
		var layer:=CanvasLayer.new();layer.layer=40;add_child(layer)
		var tween: Tween=preload("res://scripts/ui/card_add_flight.gd").play(layer,Match.CARD_DATA[flight_target_key],source,target.get_global_rect())
		await tween.finished
		layer.queue_free()
	selection_busy=false
func build_sidebar() -> void:
	var panel:=PanelContainer.new()
	panel.name="AdventureDeckSidebar"
	panel.anchor_left=1.0;panel.anchor_right=1.0;panel.anchor_bottom=1.0
	panel.offset_left=-430;panel.offset_right=-30;panel.offset_top=35;panel.offset_bottom=-30
	add_child(panel)
	var margin:=MarginContainer.new()
	for edge in ["left","right","top","bottom"]:margin.add_theme_constant_override("margin_"+edge,16)
	panel.add_child(margin)
	var column:=VBoxContainer.new()
	column.add_theme_constant_override("separation",12)
	margin.add_child(column)
	var heading:=Label.new()
	heading.text=GameLocale.text("CURRENT DECK · %d cards") % run.deck.size()
	heading.add_theme_font_size_override("font_size",23)
	column.add_child(heading)
	var rules:=Label.new();rules.text=GameLocale.text("No deck size or copy limit for this expedition.");rules.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;rules.add_theme_font_size_override("font_size",15);column.add_child(rules)
	var curve:=VBoxContainer.new();curve.name="AdventureManaCurve";column.add_child(curve)
	var title:=Label.new();title.text=GameLocale.text("MANA CURVE");curve.add_child(title)
	var counts: Array[int]=[0,0,0,0,0,0,0,0]
	for key in run.deck:counts[clampi(Match.CARD_DATA[key].cost,0,7)]+=1
	var peak:=1
	for count in counts:peak=maxi(peak,count)
	var bars:=HBoxContainer.new();curve.add_child(bars)
	for cost in range(8):
		var bar_column:=VBoxContainer.new();bar_column.size_flags_horizontal=Control.SIZE_EXPAND_FILL;bars.add_child(bar_column)
		var number:=Label.new();number.text=str(counts[cost]);number.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;bar_column.add_child(number)
		var well:=VBoxContainer.new();well.custom_minimum_size.y=64;well.alignment=BoxContainer.ALIGNMENT_END;bar_column.add_child(well)
		var bar:=ColorRect.new();bar.color=Color("63b8df");bar.custom_minimum_size.y=maxf(2,60.0*counts[cost]/peak);well.add_child(bar)
		var label:=Label.new();label.text="7+" if cost==7 else str(cost);label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;bar_column.add_child(label)
	var list_scroll:=ScrollContainer.new();list_scroll.name="AdventureDeckListScroll";list_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL;column.add_child(list_scroll)
	var list:=VBoxContainer.new();list.name="AdventureDeckList";list.size_flags_horizontal=Control.SIZE_EXPAND_FILL;list_scroll.add_child(list)
	var keys: Array=[]
	for key in run.deck:
		if key not in keys:keys.append(key)
	keys.sort_custom(func(a,b):return Match.CARD_DATA[a].cost<Match.CARD_DATA[b].cost if Match.CARD_DATA[a].cost!=Match.CARD_DATA[b].cost else Match.CARD_DATA[a].display_title()<Match.CARD_DATA[b].display_title())
	for key in keys:
		var button:=Button.new()
		button.name="AdventureDeckCard_"+key
		button.text="%d   %s  ×%d" % [Match.CARD_DATA[key].cost,Match.CARD_DATA[key].display_title(),run.deck.count(key)]
		button.alignment=HORIZONTAL_ALIGNMENT_LEFT
		var upgrades: Array=Match.CARD_DATA[key].get_meta("adventure_items",[])
		if not upgrades.is_empty():
			button.icon=load(State.Items.DEFINITIONS[upgrades[0]].icon);button.expand_icon=true;button.add_theme_constant_override("icon_max_width",24)
			button.tooltip_text="\n".join(upgrades.map(func(id):return GameLocale.text(State.Items.DEFINITIONS[id].name)+": "+GameLocale.text(State.Items.DEFINITIONS[id].description)))
		button.custom_minimum_size.y=40
		button.add_theme_font_size_override("font_size",16)
		button.pressed.connect(preview_card.bind(key))
		list.add_child(button)

func preview_card(key: String) -> void:
	var dialog:=AcceptDialog.new()
	dialog.title=Match.CARD_DATA[key].display_title()
	dialog.min_size=Vector2i(420,580)
	var card=CardScene.instantiate()
	card.set_card(Match.CARD_DATA[key])
	card.custom_minimum_size=Vector2(360,480)
	dialog.add_child(card)
	add_child(dialog)
	dialog.popup_centered()
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)

func choose_map_node(at: int,index: int) -> void:
	if at==run.step:choose_route(index)
	elif run.reopen_shop(at,index):render()

func choose_route(index: int) -> void:
	if run.phase!="map" or not run.route_available(index):return
	var node: Dictionary=run.route_rows[run.step][index]
	if node.kind=="spell_clearing":
		if run.visit_spell_clearing():render()
		return
	run.chosen_routes[run.step]=index
	run.preparation_active=bool(node.get("preparation",false))
	match node.kind:
		"combat","boss":
			run.enemy_faction=node.faction;run.enemy=node.deck.duplicate();run.in_combat=true;run.encounter=run.boss_encounter() if node.kind=="boss" else String(node.get("encounter",""));run.phase="combat"
			run.save_checkpoint()
			get_tree().change_scene_to_file("res://scenes/main.tscn")
		"farm":run.phase="farm";render()
		"item":run.pending_item="";run.prepare_item();render()
		"bridge":run.phase="bridge";run.event_claimed=false;render()
		"raiders":run.phase="raiders";render()
		"wastes_salvage","chinjorin":run.phase=node.kind;render()
		"sandstorm":run.start_sandstorm();render()
		"sun_altar":run.phase="sun_altar";render()
		"river":run.phase="river";run.event_claimed=false;render()
		"fortune":run.phase="fortune";run.event_claimed=false;render()
		"chest":run.phase="chest";run.chest_result="";render()
		"power_event":open_midpower()
		"shop":open_shop()
		"healer":run.phase="healer";render()
		"treasure":
			run.treasure_roll=run.rng.randi_range(1,6);run.gold+=run.treasure_roll;run.phase="treasure";render()

func heal_at_node(full: bool) -> void:
	if run.phase!="healer":return
	if run.visit_healer(full):run.advance();render()

func upgrade_max_life_at_healer() -> void:
	if run.phase!="healer":return
	if run.upgrade_healer_max_life():run.advance();render()

func bridge_choice(choice: String) -> void:
	if not run.resolve_bridge(choice):return
	if run.in_combat:resume_encounter()
	else:render()

func wastes_raider_choice(choice: String) -> void:
	if not run.resolve_wastes_raiders(choice):return
	if run.in_combat:resume_encounter()
	else:render()

func search_sandstorm_action() -> void:
	if run.search_sandstorm().is_empty():return
	render()

func hide_sandstorm_action() -> void:
	if not run.hide_in_sandstorm_cave():return
	render()

func sun_altar_action(choice: String) -> void:
	if run.resolve_sun_altar(choice).is_empty():return
	render()

func show_river_crossing() -> void:
	if run.phase!="bridge":return
	run.chosen_routes[run.step]=1
	run.phase="river"
	render()

func open_chest() -> void:
	if run.phase!="chest":return
	run.resolve_chest()
	if run.in_combat:resume_encounter()
	else:render()

func finish_event() -> void:
	if run.phase!="event_result":return
	if run.event_art=="fortune" and run.fortune_outcome=="ambush":return
	if run.event_art in ["river","fortune"] and run.extra_item_reward:
		run.extra_item_reward=false;run.pending_item="";run.prepare_item();render();return
	run.advance();render()

func cross_river() -> void:
	if run.resolve_river():render()

func river_take_card(key: String) -> void:
	if run.recruit_from_river(key):render()

func take_clearing_spell(key: String) -> void:
	if run.recruit_clearing_spell(key):render()

func reveal_fortune() -> void:
	if run.resolve_fortune():
		run.save_checkpoint()
		render()

func fight_fortune_guardians() -> void:
	if run.start_fortune_ambush():resume_encounter()

func leave_fortune() -> void:
	if run.leave_fortune():render()


func resume_encounter() -> void:
	run.in_combat=true
	run.save_checkpoint()
	get_tree().change_scene_to_file("res://scenes/main.tscn")





func choose_level_bonus(key: String) -> void:
	if run.profile==null or not run.profile.choose_bonus(key):return
	recent_level_reward=GameLocale.text("Upgrade received · %s\n%s") % [GameLocale.text(Profile.BONUSES[key].name),GameLocale.text(Profile.BONUSES[key].description)]
	if run.phase in ["intro","faction"] and run.deck.is_empty():
		State.current=State.new(run.profile)
		run=State.current
	render()
	level_notice_serial+=1
	get_tree().create_timer(6.0).timeout.connect(clear_level_notice.bind(level_notice_serial))

func clear_level_notice(serial: int) -> void:
	if serial!=level_notice_serial:return
	recent_level_reward=""
	var receipt:=find_child("LevelBonusReceipt",true,false)
	if is_instance_valid(receipt):receipt.queue_free()

func retry_combat() -> void:
	if run.use_extra_life():resume_encounter()

func decline_retry() -> void:
	run.decline_retry();render()




func advance_intro() -> void:
	if run.phase=="intro":run.phase="faction";render()

func skip_intro() -> void:
	if run.phase=="intro":run.phase="faction";render()

func farm_recruits() -> void:
	run.visit_farm_recruits();render()

func farm_take_card(key: String) -> void:
	if run.recruit_from_farm(key):render()

func farm_gift(large: bool=false) -> void:
	if run.gift_farmer(large):render()

func leave_chest() -> void:
	if run.leave_closed_chest():render()

func play_victory_sound() -> void:
	var music=Music.ensure(get_tree())
	if not music.is_inside_tree():await get_tree().process_frame
	music.play_effect(preload("res://assets/audio/victory.ogg"))




func purchase_premium(key: String) -> void:
	if run.buy_premium_card(key):
		play_market_buy_sound()
		flight_target_key=run.deck.back()
		refresh_market()

func add_market_wallet(header: HBoxContainer) -> void:
	var wallet:=market_gold(run.gold,false,27)
	wallet.name="MarketWallet"
	wallet.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	wallet.mouse_filter=Control.MOUSE_FILTER_PASS
	header.add_child(wallet)
	wallet.tooltip_text=GameLocale.text("Available gold: %d") % run.gold

func market_gold(amount: int,unavailable: bool,icon_size: int) -> PanelContainer:
	var badge:=PanelContainer.new()
	badge.add_theme_stylebox_override("panel",preload("res://scripts/ui/ui_theme.gd").panel(Color("121c28"),Color("9c6c65") if unavailable else Color("a6854d"),5))
	badge.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var row:=HBoxContainer.new()
	row.add_theme_constant_override("separation",5)
	row.alignment=BoxContainer.ALIGNMENT_CENTER
	row.mouse_filter=Control.MOUSE_FILTER_IGNORE
	badge.add_child(row)
	var coin:=TextureRect.new()
	coin.texture=load("res://assets/ui/market-coin.svg")
	coin.custom_minimum_size=Vector2(icon_size,icon_size)
	coin.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	coin.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coin.mouse_filter=Control.MOUSE_FILTER_IGNORE
	row.add_child(coin)
	var gold:=Label.new()
	gold.text=str(amount)
	gold.add_theme_font_size_override("font_size",icon_size)
	gold.add_theme_color_override("font_color",Color("d5a3a1") if unavailable else Color("eed39a"))
	row.add_child(gold)
	return badge

const MARKET_CARD_SIZE:=Vector2(228,304)
const MARKET_ASIDE_WIDTH:=420
const MARKET_GAP:=10

func market_card(key: String,price: int,premium: bool=false) -> Control:
	var unavailable: bool=run.gold<price
	var card:=previewable_card(key)
	card.gui_input.connect(func(event: InputEvent):
		var clicked: bool=event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed
		if not selection_busy and (event.is_action_pressed("ui_accept") or clicked):
			card.accept_event()
			show_market_offer(key,price,premium,card.get_global_rect()))
	card.custom_minimum_size=MARKET_CARD_SIZE
	var badge:=market_gold(price,unavailable,20)
	badge.name="MarketPrice"
	card.add_child(badge)
	badge.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	badge.offset_left=-62
	badge.offset_right=-8
	badge.offset_top=36
	badge.offset_bottom=73
	return card

func show_market_offer(key: String,price: int,premium: bool,source: Rect2) -> void:
	if find_child("MarketOfferPreview",true,false)!=null:return
	var dialog:=ConfirmationDialog.new()
	dialog.name="MarketOfferPreview"
	dialog.title=Match.CARD_DATA[key].display_title()
	dialog.ok_button_text=GameLocale.text("Buy")
	dialog.cancel_button_text=GameLocale.text("Back")
	dialog.add_theme_stylebox_override("panel",preload("res://scripts/ui/ui_theme.gd").panel(Color("142431"),Color("8f7951"),16))
	var content:=VBoxContainer.new()
	content.add_theme_constant_override("separation",12)
	dialog.add_child(content)
	var card=CardScene.instantiate()
	card.set_card(Match.CARD_DATA[key])
	card.custom_minimum_size=Vector2(420,560)
	content.add_child(card)
	var price_row:=HBoxContainer.new()
	price_row.alignment=BoxContainer.ALIGNMENT_CENTER
	content.add_child(price_row)
	price_row.add_child(market_gold(price,run.gold<price,22))
	var balance:=Label.new()
	balance.text=GameLocale.text("Insufficient gold") if run.gold<price else GameLocale.text("Balance: %d") % run.gold
	price_row.add_child(balance)
	add_child(dialog)
	dialog.get_ok_button().disabled=run.gold<price
	dialog.canceled.connect(dialog.queue_free)
	dialog.confirmed.connect(func():
		dialog.queue_free()
		if run.phase!="shop" or run.gold<price:return
		if premium and key!=run.shop_premium_key:return
		if not premium and key not in run.options:return
		var callback: Callable=purchase_premium if premium else purchase
		commit_card_choice(key,source,callback))
	dialog.popup_centered()

func refresh_market() -> void:
	var previous:=find_child("AdventureContentScroll",true,false) as ScrollContainer
	var position:=previous.scroll_vertical
	render()
	var next:=find_child("AdventureContentScroll",true,false) as ScrollContainer
	await get_tree().process_frame
	if is_instance_valid(next):next.scroll_vertical=position

func add_merchant_identity(header: HBoxContainer,merchant: Dictionary) -> void:
	var heading_column:=VBoxContainer.new()
	heading_column.add_theme_constant_override("separation",0)
	header.add_child(heading_column)
	var identity:=HBoxContainer.new()
	identity.add_theme_constant_override("separation",10)
	heading_column.add_child(identity)
	var icon:=TextureRect.new()
	icon.texture=preload("res://assets/ui/adventure-merchant-icon.svg")
	icon.custom_minimum_size=Vector2(35,35)
	icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	identity.add_child(icon)
	var merchant_name:=Label.new()
	merchant_name.text=GameLocale.text(merchant.name)
	merchant_name.add_theme_font_override("font",TitleFont)
	merchant_name.add_theme_font_size_override("font_size",28)
	merchant_name.add_theme_color_override("font_color",Color("ead09a"))
	identity.add_child(merchant_name)
	var location:=Label.new()
	location.text=GameLocale.text("Merchant · ")+GameLocale.text(merchant.location)
	location.add_theme_font_size_override("font_size",15)
	heading_column.add_child(location)

func add_leave_market(header: HBoxContainer) -> void:
	var leave:=Button.new()
	leave.name="LeaveMarket"
	leave.text=GameLocale.text("Back to the map")
	leave.tooltip_text=GameLocale.text("You can revisit this merchant until you enter the next encounter.")
	leave.custom_minimum_size=Vector2(205,52)
	leave.size_flags_vertical=Control.SIZE_SHRINK_CENTER
	leave.pressed.connect(finish_service_encounter)
	header.add_child(leave)

func market_display() -> void:
	var merchant: Dictionary=run.expedition_merchant(run.shop_step)
	var market:=HBoxContainer.new()
	market.name="AdventureMarket"
	market.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	market.add_theme_constant_override("separation",24)
	body.add_child(market)
	var regular:=GridContainer.new()
	regular.name="MarketOffers"
	regular.columns=4
	regular.add_theme_constant_override("h_separation",MARKET_GAP)
	regular.add_theme_constant_override("v_separation",MARKET_GAP)
	market.add_child(regular)
	var stock: Array=run.options.duplicate()
	if not run.shop_groups.is_empty():
		stock.clear()
		var groups: Array=run.shop_groups
		for row in range(State.SHOP_GROUP_COUNTS.max()):
			for column in range(groups.size()):
				var index: int=(row+column)%groups.size()
				var cards: Array=groups[index].cards
				if row<mini(cards.size(),State.SHOP_GROUP_COUNTS[index]):stock.append(cards[row])
	for key in stock:
		if key in run.options:
			regular.add_child(market_card(key,run.market_price(key)))
		else:
			var sold:=PanelContainer.new()
			sold.custom_minimum_size=MARKET_CARD_SIZE
			sold.add_theme_stylebox_override("panel",preload("res://scripts/ui/ui_theme.gd").panel(Color("14232c"),Color("35414a"),10))
			var label:=Label.new()
			label.text=GameLocale.text("Sold")
			label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
			label.modulate=Color("a0abb2")
			sold.add_child(label)
			regular.add_child(sold)
	var aside:=VBoxContainer.new()
	aside.custom_minimum_size.x=MARKET_ASIDE_WIDTH
	aside.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	aside.add_theme_constant_override("separation",MARKET_GAP)
	market.add_child(aside)
	var introduction:=VBoxContainer.new()
	introduction.add_theme_constant_override("separation",12)
	aside.add_child(introduction)
	var portrait:=TextureRect.new()
	portrait.name="MerchantPortrait"
	portrait.texture=load(merchant.art)
	portrait.size_flags_vertical=Control.SIZE_EXPAND_FILL
	portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	introduction.add_child(portrait)
	enable_art_preview(portrait,GameLocale.text(merchant.get("caption","%s · %s" % [GameLocale.text(merchant.name),GameLocale.text(merchant.location)])))
	var greeting:=Label.new()
	greeting.text=GameLocale.text(merchant.greeting)
	greeting.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	greeting.add_theme_color_override("font_color",Color("ddd4c5"))
	introduction.add_child(greeting)
	var title:=Label.new()
	title.text=GameLocale.text("SPECIAL OFFER")
	title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_color",Color("eed39a"))
	introduction.add_child(title)
	var special: Control
	if not run.shop_premium_key.is_empty():
		special=market_card(run.shop_premium_key,run.market_price(run.shop_premium_key,true),true)
		var outline:=Panel.new()
		outline.mouse_filter=Control.MOUSE_FILTER_IGNORE
		outline.show_behind_parent=true
		var glow:=StyleBoxFlat.new()
		glow.draw_center=false
		glow.set_corner_radius_all(10)
		glow.set_border_width_all(2)
		glow.border_color=Color("f5d284")
		glow.shadow_color=Color(1.0,0.72,0.28,0.42)
		glow.shadow_size=12
		outline.add_theme_stylebox_override("panel",glow)
		special.add_child(outline)
		outline.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		outline.offset_left=-1
		outline.offset_top=-1
		outline.offset_right=1
		outline.offset_bottom=1
	else:
		var sold:=Label.new()
		sold.text=GameLocale.text("Offer sold") if run.shop_premium_sold else GameLocale.text("No eligible offer")
		sold.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		sold.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		special=sold
	special.name="MarketSpecialOffer"
	special.size_flags_horizontal=Control.SIZE_SHRINK_CENTER
	aside.add_child(special)
	var scroll:=find_child("AdventureContentScroll",true,false) as ScrollContainer
	scroll.resized.connect(fit_market_grid.bind(scroll,regular,introduction,special))
	fit_market_grid.call_deferred(scroll,regular,introduction,special)

func fit_market_grid(scroll: ScrollContainer,grid: GridContainer,introduction: Control,special: Control) -> void:
	if not is_instance_valid(grid):return
	var width: float=scroll.size.x-MARKET_ASIDE_WIDTH-24-scroll.get_v_scroll_bar().get_combined_minimum_size().x
	var card_width:=maxf(1.0,floorf((width-(grid.columns-1)*MARKET_GAP)/grid.columns))
	var card_size:=Vector2(card_width,card_width*4.0/3.0)
	for card in grid.get_children():card.custom_minimum_size=card_size
	introduction.custom_minimum_size.y=card_size.y
	special.custom_minimum_size=card_size



func illustrated_encounter(path: String,title: String,caption: String) -> VBoxContainer:
	var row:=HBoxContainer.new()
	row.name="IllustratedEncounter"
	row.size_flags_vertical=Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation",24)
	body.add_child(row)
	var frame:=PanelContainer.new()
	frame.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	frame.add_theme_stylebox_override("panel",preload("res://scripts/ui/ui_theme.gd").panel(Color("0c1721"),Color("534b3d"),8))
	row.add_child(frame)
	var art:=TextureRect.new()
	art.name="EncounterArtwork"
	art.texture=load(path)
	art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	art.custom_minimum_size=Vector2(570,625)
	frame.add_child(art)
	enable_art_preview(art,caption)
	var panel:=PanelContainer.new()
	panel.custom_minimum_size.x=508
	panel.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	panel.size_flags_stretch_ratio=0.26
	panel.add_theme_stylebox_override("panel",preload("res://scripts/ui/ui_theme.gd").panel(Color("182a36"),Color("8f7951"),24))
	row.add_child(panel)
	var column:=VBoxContainer.new()
	column.alignment=BoxContainer.ALIGNMENT_CENTER
	column.add_theme_constant_override("separation",16)
	panel.add_child(column)
	text(title,32,column)
	return column

func enable_art_preview(art: TextureRect,caption: String) -> void:
	art.mouse_filter=Control.MOUSE_FILTER_PASS
	art.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_RIGHT and event.pressed:
			art.accept_event()
			ArtViewer.open_event(self,art.texture,caption))

func stop_intro_typing() -> void:
	if is_instance_valid(intro_label):
		intro_characters=intro_label.get_total_character_count() if intro_label.visible_characters<0 else intro_label.visible_characters
	if intro_tween and intro_tween.is_valid():intro_tween.kill()
	if intro_fade and intro_fade.is_valid():intro_fade.kill()
	intro_label=null
	intro_button=null

func opening_story() -> void:
	var story:=GameLocale.text(State.WASTES_INTRO if run.is_wastes() else State.INTRO_TEXT)
	var frame:=Control.new();frame.name="OpeningArtworkFrame";frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(frame)
	frame.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.pressed:intro_continue()
		elif event.is_action_pressed("ui_accept"):intro_continue())
	frame.focus_mode=Control.FOCUS_ALL
	var art:=TextureRect.new();art.name="StoryArtwork";art.texture=load(State.ADVENTURES[run.adventure_id].art)
	art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED;art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);frame.add_child(art)
	enable_art_preview(art,GameLocale.text("The Wastes stretch beyond the camp.") if run.is_wastes() else GameLocale.text("The expedition leaves Vale Village at dawn."))
	var margin:=MarginContainer.new();margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);margin.mouse_filter=Control.MOUSE_FILTER_IGNORE
	for edge in ["left","right","top","bottom"]:margin.add_theme_constant_override("margin_"+edge,40)
	frame.add_child(margin)
	var layout:=VBoxContainer.new();layout.mouse_filter=Control.MOUSE_FILTER_IGNORE;margin.add_child(layout)
	var space:=Control.new();space.mouse_filter=Control.MOUSE_FILTER_IGNORE;space.size_flags_vertical=Control.SIZE_EXPAND_FILL;layout.add_child(space)
	intro_overlay=VBoxContainer.new();intro_overlay.name="OpeningTextOverlay";intro_overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE;intro_overlay.add_theme_constant_override("separation",14);layout.add_child(intro_overlay)
	var dialogue:=PanelContainer.new();dialogue.name="OpeningDialogue";dialogue.mouse_filter=Control.MOUSE_FILTER_IGNORE;intro_overlay.add_child(dialogue)
	dialogue.add_theme_stylebox_override("panel",preload("res://scripts/ui/ui_theme.gd").panel(Color(0.04,0.08,0.12,0.82),Color("af915c"),20))
	var column:=VBoxContainer.new();column.add_theme_constant_override("separation",10);dialogue.add_child(column)
	var heading:=Label.new();heading.text=GameLocale.text("The gates beneath the sand") if run.is_wastes() else GameLocale.text("A call at dawn");heading.add_theme_font_override("font",TitleFont);heading.add_theme_font_size_override("font_size",26);heading.modulate=Color("ead09a");column.add_child(heading)
	intro_label=Label.new();intro_label.name="ContinuousStory";intro_label.text=story;intro_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;intro_label.add_theme_font_size_override("font_size",20);column.add_child(intro_label)
	var total:=story.length()
	intro_label.visible_characters=mini(intro_characters,total)
	var controls:=HBoxContainer.new();controls.mouse_filter=Control.MOUSE_FILTER_IGNORE;intro_overlay.add_child(controls)
	var back:=Button.new();back.text=GameLocale.text("Adventure selection");back.pressed.connect(return_to_selection);controls.add_child(back)
	intro_button=Button.new();intro_button.text=GameLocale.text("Reveal story") if intro_characters<total else GameLocale.text("Take in the scenery · click again to leave");intro_button.size_flags_horizontal=Control.SIZE_EXPAND_FILL;intro_button.pressed.connect(intro_continue);controls.add_child(intro_button)
	intro_button.name="IntroContinue";intro_button.custom_minimum_size.y=48
	intro_overlay.visible=not intro_hidden
	call_deferred("focus_intro")
	if intro_characters<total:
		intro_tween=create_tween()
		intro_tween.tween_property(intro_label,"visible_characters",total,float(total-intro_characters)/60.0)
		intro_tween.finished.connect(func():
			intro_characters=total
			if is_instance_valid(intro_button):intro_button.text=GameLocale.text("Take in the scenery · click again to leave")
			schedule_intro_fade())
	elif not intro_hidden:schedule_intro_fade()

func schedule_intro_fade() -> void:
	if intro_fade and intro_fade.is_valid():intro_fade.kill()
	intro_fade=create_tween()
	intro_fade.tween_interval(maxf(8.0,intro_label.text.length()/65.0))
	intro_fade.tween_property(intro_overlay,"modulate:a",0.0,1.2)
	intro_fade.tween_callback(hide_intro_text)

func focus_intro() -> void:
	if run.phase!="intro":return
	var frame:=find_child("OpeningArtworkFrame",true,false)
	if is_instance_valid(frame) and frame.is_inside_tree():frame.grab_focus()

func hide_intro_text() -> void:
	intro_hidden=true
	if is_instance_valid(intro_overlay):intro_overlay.hide()
	var frame:=find_child("OpeningArtworkFrame",true,false)
	if frame:frame.grab_focus()

func intro_continue() -> void:
	if run.phase!="intro":return
	if is_instance_valid(intro_label) and intro_label.visible_characters<intro_label.text.length():
		if intro_tween and intro_tween.is_valid():intro_tween.kill()
		intro_characters=intro_label.text.length();intro_label.visible_characters=intro_characters
		intro_button.text=GameLocale.text("Take in the scenery · click again to leave")
		schedule_intro_fade()
	elif not intro_hidden:
		if intro_fade and intro_fade.is_valid():intro_fade.kill()
		intro_fade=create_tween()
		intro_fade.tween_property(intro_overlay,"modulate:a",0.0,0.6)
		intro_fade.tween_callback(hide_intro_text)
	else:advance_intro()

func checkpoint() -> void:
	if is_inside_tree() and chinjorin_playtest_return.is_empty():run.save_checkpoint()

func return_to_selection() -> void:
	if not run.save_checkpoint():
		var warning:=AcceptDialog.new();warning.title=GameLocale.text("Could not save");warning.dialog_text=Save.last_error;add_child(warning);warning.confirmed.connect(warning.queue_free);warning.popup_centered();return
	get_tree().change_scene_to_file("res://scenes/adventure_select.tscn")

func show_xp_payout() -> void:
	if not run.xp_animation_pending or xp_payout_shown:return
	xp_payout_shown=true
	var dialog=preload("res://scripts/adventure/adventure_xp_payout.gd").new();dialog.configure(run);add_child(dialog)
	dialog.acknowledged.connect(func():
		run.xp_animation_pending=false;run.save_checkpoint();dialog.queue_free();render())
	dialog.popup_centered()
