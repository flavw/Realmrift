extends Control

const UiTheme = preload("res://scripts/ui/ui_theme.gd")
const CardSkin = preload("res://scripts/ui/card_skin.gd")
const FactionNames = preload("res://scripts/core/faction_names.gd")
const ArtViewer = preload("res://scripts/ui/art_viewer.gd")
const Match = preload("res://scripts/core/match.gd")
const TitleFont = preload("res://assets/fonts/title_font.tres")

var root_shell: VBoxContainer
var tabs_row: HBoxContainer
var scroll: ScrollContainer
var body: VBoxContainer
var close_button: Button
var active_tab := 0

func _ready() -> void:
	name = "LoreDialog"
	theme = UiTheme.build()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	visible = false
	z_index = 80
	refresh_content()

func _unhandled_key_input(event: InputEvent) -> void:
	if not visible or ArtViewer.is_open(self):
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		close()

func enable_lore_preview(art: TextureRect, caption: String) -> void:
	art.mouse_filter = Control.MOUSE_FILTER_PASS
	art.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	art.tooltip_text = GameLocale.text("Right-click to view full artwork")
	art.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT and event.pressed:
			art.accept_event()
			ArtViewer.open_event(self, art.texture, caption)
	)

func open() -> void:
	refresh_content()
	visible = true
	if is_instance_valid(close_button):
		close_button.grab_focus()

func close() -> void:
	visible = false

func refresh_content() -> void:
	for child in get_children():
		remove_child(child)
		child.queue_free()

	var backdrop := ColorRect.new()
	backdrop.color = Color("070f19")
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	backdrop.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(backdrop)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 48)
	margin.add_theme_constant_override("margin_right", 48)
	margin.add_theme_constant_override("margin_top", 28)
	margin.add_theme_constant_override("margin_bottom", 28)
	add_child(margin)

	root_shell = VBoxContainer.new()
	root_shell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	root_shell.size_flags_vertical = Control.SIZE_EXPAND_FILL
	root_shell.add_theme_constant_override("separation", 18)
	margin.add_child(root_shell)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 18)
	root_shell.add_child(header)

	var title_lbl := Label.new()
	title_lbl.text = GameLocale.text("Chronicles of the Rift — Realmrift")
	title_lbl.add_theme_font_override("font", TitleFont)
	title_lbl.add_theme_font_size_override("font_size", 32)
	title_lbl.add_theme_color_override("font_color", Color("f2da9f"))
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title_lbl)

	close_button = Button.new()
	close_button.name = "LoreCloseButton"
	close_button.text = GameLocale.text("Exit")
	close_button.custom_minimum_size = Vector2(150, 48)
	close_button.add_theme_font_size_override("font_size", 18)
	close_button.pressed.connect(close)
	header.add_child(close_button)

	tabs_row = HBoxContainer.new()
	tabs_row.add_theme_constant_override("separation", 12)
	root_shell.add_child(tabs_row)
	var tab_labels := [
		GameLocale.text("The World & Rifts"),
		GameLocale.text("Factions & Rebels"),
		GameLocale.text("Adventures"),
	]
	for i in range(tab_labels.size()):
		var btn := Button.new()
		btn.name = "LoreTab_%d" % i
		btn.text = tab_labels[i]
		btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn.custom_minimum_size.y = 48
		btn.add_theme_font_size_override("font_size", 18)
		if i == active_tab:
			UiTheme.primary(btn)
		btn.pressed.connect(func():
			active_tab = i
			refresh_content()
		)
		tabs_row.add_child(btn)

	root_shell.add_child(UiTheme.gold_divider(0.55))

	scroll = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root_shell.add_child(scroll)

	var center_wrap := CenterContainer.new()
	center_wrap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(center_wrap)

	body = VBoxContainer.new()
	body.custom_minimum_size.x = 1280
	body.add_theme_constant_override("separation", 26)
	center_wrap.add_child(body)

	match active_tab:
		0:
			build_world_tab()
		1:
			build_factions_tab()
		_:
			build_adventures_tab()

func build_world_tab() -> void:
	var epigraph := RichTextLabel.new()
	epigraph.name = "LoreEpigraph"
	epigraph.bbcode_enabled = true
	epigraph.fit_content = true
	epigraph.scroll_active = false
	epigraph.add_theme_font_override("italics_font", TitleFont)
	epigraph.add_theme_font_size_override("italics_font_size", 24)
	epigraph.add_theme_color_override("default_color", Color("f3dfad"))
	epigraph.text = "[center][i]" + GameLocale.text("“When the sky tore asunder between sun and moon, day bled into night, stone forgot its oath, and the forgotten rose from the deep. That night, the world did not end—it fractured.”") + "[/i][/center]"
	var epi_panel := PanelContainer.new()
	var epi_style := UiTheme.panel(Color(0.04, 0.075, 0.125, 0.85), Color("b7995b"), 26)
	epi_style.set_border_width_all(1)
	epi_style.border_width_top = 2
	epi_style.border_width_bottom = 2
	epi_panel.add_theme_stylebox_override("panel", epi_style)
	epi_panel.add_child(epigraph)
	body.add_child(epi_panel)
	add_banner(
		"res://assets/ui/realmrift-menu-background.webp",
		GameLocale.text("I. The Shattered World: The Realmrift"),
		GameLocale.text("For centuries, the realms lived apart behind natural borders, ancient pacts, and quiet distrust. At the center of the continental trade roads rose Skarten—the greatest human city, famed for its colossal bridges, terraced walls, and merchant houses linking valley villages to desert trails.\n\nEverything shattered on the night the Realmrift—the Rift of Realms—tore open across the horizon. Beyond a luminous scar between day and night, waves of unstable energy swept across the land, broke arcane seals, awakened sleeping monsters in the depths, and pushed isolated peoples into conflict over shelter and supplies."),
		460,
		false,
		GameLocale.text("A luminous tear suspended between sun and moon—the wound that split the realms.")
	)
	add_banner(
		"res://assets/ui/lore-skarten.webp",
		GameLocale.text("II. Skarten and the Fractured Orders"),
		GameLocale.text("Confronted by roaming beasts and failing harvests, even Skarten sealed its outer gates and rationed steel and grain. Groups that had long avoided one another forged nine great factions simply to endure.\n\nYet no banner speaks for all its children. The Rift's instability fractured old orders from within: deserters from Skarten's garrisons, rogue mages who rejected the Tower, splintered clans, and opportunist cults scattered rebels across every faction. On distant roads and expeditions, travelers are never safe even among familiar crests—and crossing blades with dissidents of your own faction is part of survival."),
		460,
		false,
		GameLocale.text("Twin stone bridges span the roaring gorge of Skarten, joining market terraces to the high citadel.")
	)
	add_banner(
		"res://assets/ui/lore-minor-rifts.webp",
		GameLocale.text("III. The Lesser Rifts"),
		GameLocale.text("Like aftershocks of the main cataclysm, lesser rifts began opening and vanishing without warning across the corners of the world. Beyond the mountains of Dawnvale Village, one breach stayed open long enough for the Black Dragon to cross and terrorize the old road.\n\nFar away, across the Wastes' burning sands, another rift tore open and sealed shut in moments—yet the tremor beneath the dunes was enough to shatter the ancient slumber of Nadir, the Buried King, raising his undead guard behind sunken gates."),
		460,
		false,
		GameLocale.text("Brief cracks in the air flare without warning, spilling beasts and tremors across distant borders.")
	)

func build_factions_tab() -> void:
	var intro := Label.new()
	intro.text = GameLocale.text("Below are the nine major factions shaped by the Realmrift—along with the rogue splinter groups inside each one that explain why travelers may still face foes bearing their own banner.")
	intro.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	intro.add_theme_font_size_override("font_size", 19)
	intro.modulate = Color("d8e6f3")
	body.add_child(intro)

	var factions_data := [
		[
			"vanguard", 0,
			["res://assets/art/valeria_implacavel.webp", "res://assets/art/vanguard_bastion.webp"],
			GameLocale.text("Born from Skarten's battlements and border fortresses, the Vanguard relies on heavy steel, shield walls, and unyielding discipline to hold the continent's fractured frontier roads."),
			GameLocale.text("Rebels: Deserting regiments and mercenary captains who seized isolated keeps to tax travelers and raid nearby settlements.")
		],
		[
			"arcane", 1,
			["res://assets/art/aether_summoner.webp", "res://assets/art/fire_mage.webp"],
			GameLocale.text("Tower scholars and spellweavers determined to study the Rift's raw magic. By mapping its anomalies, they have uncovered wholly new incantations and conductive currents unknown before the cataclysm."),
			GameLocale.text("Rebels: Amoral arcanists who cast aside all restraint, tampering with live breaches and experimenting without regard for collateral lives.")
		],
		[
			"village", 2,
			["res://assets/art/generous_peasant.webp", "res://assets/art/village_leader.webp"],
			GameLocale.text("Farmers, artisans, and caravan traders defending the valleys between Skarten and the frontier. Though modest individually, their strength blossoms through harvest solidarity, trade, and collective resolve."),
			GameLocale.text("Rebels: Radical border militias and desperate highway bands that blockade food convoys to hoard harvests for their own hamlets alone.")
		],
		[
			"underworld", 3,
			["res://assets/art/secrets_dealer.webp", "res://assets/art/venom_stalker.webp"],
			GameLocale.text("Alchemists, smugglers, and rooftop informants thriving in Skarten's lower alleys and shadowed passes. They turn chaos into currency through stealth, poison, and precision strikes."),
			GameLocale.text("Rebels: Rival syndicates and double-crossing cutthroats who betray informants and ambush both city patrols and fellow thieves.")
		],
		[
			"luminaries", 4,
			["res://assets/art/lia_dawn_voice.webp", "res://assets/art/dawn_paladin.webp"],
			GameLocale.text("Sanctuary clerics and paladins who rallied behind Lia—a child born bearing the Goddess's Voice—setting out on a sweeping Sacred March to mend the wounded and cleanse corruption along the roads."),
			GameLocale.text("Rebels: Fanatical zealots who twist her prophecies into an excuse to purge every outsider, attacking even neutral travelers and allies of other factions.")
		],
		[
			"ruin", 5,
			["res://assets/art/minotaur_brute.webp", "res://assets/art/orc_mine_overseer.webp"],
			GameLocale.text("Monsters and fierce warrior races—orcs, trolls, minotaurs, ogres, and subterranean kobolds—united by the tremors of the Rifts, forging an uneasy war pact with the desert tribes of the Wastes."),
			GameLocale.text("Rebels: Frenzied warbands that defy every chieftain and treaty, pillaging blindly wherever smoke rises.")
		],
		[
			"wilds", 6,
			["res://assets/art/wild_elf.webp", "res://assets/art/wild_ancient_ent.webp"],
			GameLocale.text("Elves, druids, and ancient forest beasts rising together as arcane pollution spills into sacred groves, defending the living woods with thorny snares and swift ambushes."),
			GameLocale.text("Rebels: Unforgiving packs and feral circles that reject all parley with Skarten or the villages, hunting anyone who steps beneath the canopy.")
		],
		[
			"necropolis", 7,
			["res://assets/art/silas_undead_apostle.webp", "res://assets/art/ash_necromancer.webp"],
			GameLocale.text("Crypt keepers and death-scholars whose legions stir wherever ancient seals crack. To them, the undead are neither sacred nor cursed—merely tireless instruments of labor, defense, and war sustained by necrotic energy."),
			GameLocale.text("Rebels: Renegade apostles who desecrate even allied tombs to raise private undead hosts and bind unwilling wanderers into undeath.")
		],
		[
			"wastes", 8,
			["res://assets/art/wastes_jackal_leader.webp", "res://assets/art/wastes_caravan_guide.webp"],
			GameLocale.text("Desert nomads, beastmasters, and hardened caravan guides navigating deadly sandstorms. To endure scarce oases and rising undead, their clans struck strategic pacts with Ruin and Necropolis."),
			GameLocale.text("Rebels: Dune raiders and exile packs who prey on their own people's trade caravans whenever the desert storms mask their tracks.")
		],
	]
	for item in factions_data:
		add_faction_lore_card(String(item[0]), int(item[1]), item[2], String(item[3]), String(item[4]))

func build_adventures_tab() -> void:
	add_banner(
		"res://assets/ui/adventure-opening.webp",
		GameLocale.text("Adventure I — From the Village to the Rift"),
		GameLocale.text("The main road to Skarten has gone quiet, and caravans no longer reach Dawnvale Village. Blessed with the rare gift of uniting heroes across rival banners, you lead an expedition through farmlands, river bridges, and haunted woods—gathering allies, items, and powers until you confront the Black Dragon guarding the lesser rift beyond the mountains."),
		460,
		false,
		GameLocale.text("At dawn, the expedition leaves Dawnvale Village behind toward the green scar above the distant peaks.")
	)
	add_banner(
		"res://assets/art/adventure_black_dragon.webp",
		GameLocale.text("The Shadow of the Black Dragon"),
		GameLocale.text("Born from beyond the Realmrift, the Black Dragon slipped through a lesser breach opened in the high peaks above Dawnvale Village. Drawn to the warmth of the valley and the traffic of the old trade road, it nested among the ruined watchtowers—scorching supply convoys and driving beasts into the surrounding woods.\n\nNo village garrison can stand against its breath alone. Reaching its lair and felling the wyrm is the only way to reopen the road to Skarten and restore peace to the valley."),
		500,
		true,
		GameLocale.text("The wyrm that slipped through the mountain breach and claimed the ruined road above Dawnvale.")
	)
	add_banner(
		"res://assets/ui/adventure-wastes-opening.webp",
		GameLocale.text("Adventure II — Under the Wastes' Sands"),
		GameLocale.text("Across the burning Wastes, caravans return empty-handed with tales of dead soldiers marching out of sandstorms. Tracking stone waymarkers from oasis bazaars to sunken temples, you must brave desert raiders, ancient altars, and blinding storms to reach the sealed tomb gates."),
		460,
		false,
		GameLocale.text("Stone waymarkers lead the expedition from the desert camp into the shifting dunes of the Wastes.")
	)
	add_banner(
		"res://assets/art/adventure_buried_king.webp",
		GameLocale.text("Nadir, the Buried King"),
		GameLocale.text("Shaken awake when a brief rift tore open beneath the dunes, Nadir rose from his ancient crypt and unsealed the gates of the sunken necropolis. Commanding a silent legion that swore to serve him in life, he bars the caravan routes across the Wastes—and only those who defeat the king before his throne can reopen the desert roads."),
		500,
		true,
		GameLocale.text("Sovereign of the sunken necropolis, awakened by the tremor beneath the dunes.")
	)

func add_banner(tex_path: String, heading: String, prose: String, art_height: int = 440, portrait_style: bool = false, caption: String = "") -> void:
	var card := PanelContainer.new()
	var style := UiTheme.panel(Color(0.055, 0.095, 0.15, 0.96), Color("7d6840"), 22)
	style.set_border_width_all(2)
	card.add_theme_stylebox_override("panel", style)
	body.add_child(card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 16)
	card.add_child(col)

	var title_lbl := Label.new()
	title_lbl.text = heading
	title_lbl.add_theme_font_override("font", TitleFont)
	title_lbl.add_theme_font_size_override("font_size", 28)
	title_lbl.modulate = Color("f2da9f")
	col.add_child(title_lbl)

	if portrait_style:
		var split := HBoxContainer.new()
		split.add_theme_constant_override("separation", 24)
		col.add_child(split)
		if ResourceLoader.exists(tex_path):
			var pframe := PanelContainer.new()
			var pstyle := UiTheme.panel(Color("050b12"), Color("b7995b"), 3)
			pstyle.set_border_width_all(2)
			pframe.add_theme_stylebox_override("panel", pstyle)
			var part := TextureRect.new()
			part.texture = load(tex_path)
			part.custom_minimum_size = Vector2(360, 480)
			part.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			part.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			enable_lore_preview(part, caption if not caption.is_empty() else heading)
			pframe.add_child(part)
			split.add_child(pframe)
		var text_lbl := Label.new()
		text_lbl.text = prose
		text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		text_lbl.add_theme_font_size_override("font_size", 19)
		text_lbl.add_theme_constant_override("line_spacing", 6)
		text_lbl.modulate = Color("e0ecf6")
		split.add_child(text_lbl)
	else:
		if ResourceLoader.exists(tex_path):
			var frame := PanelContainer.new()
			var fstyle := UiTheme.panel(Color("050b12"), Color("b7995b"), 3)
			fstyle.set_border_width_all(2)
			frame.add_theme_stylebox_override("panel", fstyle)
			var art := TextureRect.new()
			art.texture = load(tex_path)
			art.custom_minimum_size = Vector2(0, art_height)
			art.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			art.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			enable_lore_preview(art, caption if not caption.is_empty() else heading)
			frame.add_child(art)
			col.add_child(frame)
		var text_lbl := Label.new()
		text_lbl.text = prose
		text_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text_lbl.add_theme_font_size_override("font_size", 19)
		text_lbl.add_theme_constant_override("line_spacing", 6)
		text_lbl.modulate = Color("e0ecf6")
		col.add_child(text_lbl)

func add_faction_lore_card(art_key: String, faction_id: int, card_arts: Array, desc: String, rebels: String) -> void:
	var accent := CardSkin.faction_color(faction_id)
	var row_panel := PanelContainer.new()
	var style := UiTheme.panel(Color(0.05, 0.088, 0.14, 0.94), accent.darkened(0.24), 18)
	style.set_border_width_all(2)
	row_panel.add_theme_stylebox_override("panel", style)
	body.add_child(row_panel)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	row_panel.add_child(row)

	var gallery := HBoxContainer.new()
	gallery.add_theme_constant_override("separation", 10)
	row.add_child(gallery)
	for path in card_arts:
		if not ResourceLoader.exists(String(path)):
			continue
		var cframe := PanelContainer.new()
		var cstyle := UiTheme.panel(Color("050b12"), accent.darkened(0.15), 2)
		cstyle.set_border_width_all(1)
		cframe.add_theme_stylebox_override("panel", cstyle)
		var cart := TextureRect.new()
		cart.texture = load(String(path))
		cart.custom_minimum_size = Vector2(156, 208)
		cart.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		cart.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		var card_key := String(path).get_file().get_basename()
		var card_caption := FactionNames.name_for(faction_id)
		if Match.CARD_DATA.has(card_key):
			var cdata: CardData = Match.CARD_DATA[card_key]
			card_caption = "%s — “%s”" % [cdata.display_title(), cdata.display_lore()] if not cdata.lore.is_empty() else cdata.display_title()
		enable_lore_preview(cart, card_caption)
		cframe.add_child(cart)
		gallery.add_child(cframe)

	var info := VBoxContainer.new()
	info.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	info.alignment = BoxContainer.ALIGNMENT_CENTER
	info.add_theme_constant_override("separation", 10)
	row.add_child(info)

	var head := HBoxContainer.new()
	head.add_theme_constant_override("separation", 10)
	info.add_child(head)

	var icon_path := "res://assets/ui/faction-small-%s.svg" % art_key
	if ResourceLoader.exists(icon_path):
		var icon := TextureRect.new()
		icon.texture = load(icon_path)
		icon.custom_minimum_size = Vector2(28, 28)
		icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		head.add_child(icon)

	var fname := Label.new()
	fname.text = FactionNames.name_for(faction_id)
	fname.add_theme_font_override("font", TitleFont)
	fname.add_theme_font_size_override("font_size", 26)
	fname.modulate = accent.lightened(0.28)
	head.add_child(fname)

	var d_lbl := Label.new()
	d_lbl.text = desc
	d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d_lbl.add_theme_font_size_override("font_size", 18)
	d_lbl.add_theme_constant_override("line_spacing", 4)
	d_lbl.modulate = Color("e0ecf6")
	info.add_child(d_lbl)

	var r_lbl := Label.new()
	r_lbl.text = rebels
	r_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	r_lbl.add_theme_font_size_override("font_size", 17)
	r_lbl.add_theme_constant_override("line_spacing", 4)
	r_lbl.modulate = Color("f0c98d")
	info.add_child(r_lbl)
