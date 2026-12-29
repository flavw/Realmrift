extends Control

const UiTheme = preload("res://scripts/ui/ui_theme.gd")
const Match = preload("res://scripts/core/match.gd")
const DeckScene = preload("res://scenes/deck_editor.tscn")
const TitleFont = preload("res://assets/fonts/title_font.tres")
const Music = preload("res://scripts/core/game_music.gd")
const MatchSetup=preload("res://scripts/core/match_setup.gd")
const Identity=preload("res://scripts/ui/player_identity.gd")
const AdventureView=preload("res://scripts/adventure/adventure_view.gd")
const AVATAR_COLUMNS := 6
const AVATAR_TILE_SIZE := 148
const AVATAR_TILE_GAP := 10
var avatar_dialog: AcceptDialog
var menu_avatar: TextureRect
var store := DeckStore.new()
var deck_layer: CanvasLayer
var rules_dialog: AcceptDialog
var options_dialog: AcceptDialog
var play_button: Button
var menu_ui: Control
var credits_dialog: AcceptDialog
var extras_dialog: AcceptDialog
var lore_dialog: Control
var deck_selector: AcceptDialog
var enemy_deck_picker: OptionButton

func _unhandled_key_input(event: InputEvent) -> void:
 if is_instance_valid(deck_layer):return
 if AdventureView.is_dragon_shortcut(event):
  get_viewport().set_input_as_handled()
  AdventureView.open_dragon_playtest(get_tree())
  return
 if not AdventureView.is_chinjorin_shortcut(event):return
 get_viewport().set_input_as_handled()
 AdventureView.open_chinjorin_playtest(get_tree(),"res://scenes/start_menu.tscn")

func _ready() -> void:
 if DuelNetwork.active or DuelNetwork.in_match:DuelNetwork.close()
 theme = UiTheme.build()
 Music.ensure(get_tree()).play_menu()
 build_menu()

func build_menu() -> void:
 if is_instance_valid(menu_ui):
  remove_child(menu_ui)
  menu_ui.queue_free()
 menu_ui=Control.new()
 menu_ui.mouse_filter=Control.MOUSE_FILTER_IGNORE
 menu_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 add_child(menu_ui)
 var background := ColorRect.new()
 background.color = Color("09121d")
 background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 background.mouse_filter = Control.MOUSE_FILTER_IGNORE
 menu_ui.add_child(background)
 var arena := TextureRect.new()
 arena.name="MenuBackground"
 arena.texture = preload("res://assets/ui/realmrift-menu-background.webp")
 arena.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 arena.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
 arena.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 arena.mouse_filter = Control.MOUSE_FILTER_IGNORE
 menu_ui.add_child(arena)
 var ambient_fx:=preload("res://scripts/vfx/ambient_fx.gd")
 menu_ui.add_child(ambient_fx.create_vignette(0.50))
 var sparks:=ambient_fx.new()
 sparks.name="MenuAmbientSparks"
 menu_ui.add_child(sparks)
 var vignette := TextureRect.new()
 vignette.name = "MenuVignette"
 var vig_grad := Gradient.new()
 vig_grad.offsets = PackedFloat32Array([0.0, 0.38, 0.65, 1.0])
 vig_grad.colors = PackedColorArray([Color(0.02, 0.04, 0.08, 0.82), Color(0.03, 0.06, 0.11, 0.52), Color(0.03, 0.06, 0.11, 0.12), Color(0.02, 0.04, 0.08, 0.32)])
 var vig_tex := GradientTexture2D.new()
 vig_tex.gradient = vig_grad
 vig_tex.fill_to = Vector2.RIGHT
 vignette.texture = vig_tex
 vignette.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
 vignette.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
 menu_ui.add_child(vignette)
 var center := CenterContainer.new()
 center.name="MenuComposition"
 center.anchor_bottom=1.0
 center.offset_left=76
 center.offset_right=656
 center.offset_top=64
 center.offset_bottom=-64
 menu_ui.add_child(center)
 var left := VBoxContainer.new()
 left.custom_minimum_size.x=556
 left.add_theme_constant_override("separation",12)
 center.add_child(left)
 var title := TextureRect.new()
 title.name="GameTitle"
 title.texture=preload("res://assets/ui/realmrift-logo.webp")
 title.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 title.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 title.custom_minimum_size=Vector2(556,236)
 title.mouse_filter=Control.MOUSE_FILTER_IGNORE
 left.add_child(title)
 var duel_actions:=HBoxContainer.new();duel_actions.name="DuelModes";duel_actions.add_theme_constant_override("separation",12);left.add_child(duel_actions)
 play_button=menu_button(GameLocale.text("Solo Play"),show_deck_selector,"menu-play")
 play_button.name="PlayAI"
 play_button.custom_minimum_size.y=60
 play_button.custom_minimum_size.x=254
 play_button.add_theme_font_size_override("font_size",19)
 play_button.add_theme_stylebox_override("normal",menu_style(Color("302b22"),Color("bf9a57")))
 play_button.add_theme_stylebox_override("hover",menu_style(Color("493b27"),Color("f4d994")))
 duel_actions.add_child(play_button)
 var multiplayer_button:=menu_button(GameLocale.text("Multiplayer"),func():get_tree().change_scene_to_file("res://scenes/multiplayer_lobby.tscn"),"menu-multiplayer")
 multiplayer_button.name="PlayMultiplayer"
 multiplayer_button.custom_minimum_size.y=60;multiplayer_button.add_theme_font_size_override("font_size",19)
 multiplayer_button.custom_minimum_size.x=254
 multiplayer_button.disabled=OS.has_feature("web")
 multiplayer_button.tooltip_text=GameLocale.text("Direct-IP multiplayer is available on Windows.") if multiplayer_button.disabled else GameLocale.text("Duel another player through a direct IP connection.")
 duel_actions.add_child(multiplayer_button)
 var adventure:=menu_button(GameLocale.text("Adventure Mode"),func(): get_tree().change_scene_to_file("res://scenes/adventure_select.tscn"),"menu-adventure")
 adventure.name="PlayAdventure"
 adventure.custom_minimum_size.y=108
 adventure.alignment=HORIZONTAL_ALIGNMENT_LEFT
 adventure.clip_contents=true
 adventure.add_theme_stylebox_override("normal",menu_style(Color("1a2d30"),Color("b6985d")))
 adventure.add_theme_stylebox_override("hover",menu_style(Color("29443e"),Color("efd59a")))
 left.add_child(adventure)
 add_adventure_banner(adventure)
 var deck_actions:=HBoxContainer.new()
 deck_actions.add_theme_constant_override("separation",12)
 left.add_child(deck_actions)
 var decks:=menu_button(GameLocale.text("My Decks"),open_decks,"menu-decks")
 decks.name="OpenDecks"
 decks.add_theme_font_size_override("font_size",20)
 deck_actions.add_child(decks)
 var collection:=menu_button(GameLocale.text("Collection"),open_collection,"menu-collection")
 collection.name="OpenCollection"
 collection.add_theme_font_size_override("font_size",20)
 deck_actions.add_child(collection)
 var divider:=HSeparator.new()
 var line:=StyleBoxLine.new()
 line.color=Color(0.7,0.56,0.32,0.3)
 line.thickness=1
 divider.add_theme_stylebox_override("separator",line)
 divider.custom_minimum_size.y=1
 left.add_child(divider)
 var utilities:=HBoxContainer.new()
 utilities.add_theme_constant_override("separation",12)
 left.add_child(utilities)
 for entry in [[GameLocale.text("Options"),show_options,"menu-rules"],[GameLocale.text("Extras"),show_extras,"menu-credits"]]:
  var button:=menu_button(entry[0],entry[1],entry[2])
  button.custom_minimum_size=Vector2(0,54)
  button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  button.add_theme_font_size_override("font_size",18)
  utilities.add_child(button)
 var exit_button:=Button.new()
 exit_button.text=GameLocale.text("Quit game")
 exit_button.flat=true
 exit_button.custom_minimum_size.y=42
 exit_button.add_theme_color_override("font_color",Color("a0a8af"))
 exit_button.pressed.connect(func():get_tree().quit())
 left.add_child(exit_button)
 exit_button.visible=not OS.has_feature("web")
 build_avatar_button()
 play_button.grab_focus()

func add_adventure_banner(button: Button) -> void:
 var adv_state=preload("res://scripts/adventure/adventure_state.gd")
 var adv_save=preload("res://scripts/adventure/adventure_save.gd")
 var adv_id: String=adv_state.current.adventure_id if adv_state.current!=null else adv_save.last_adventure_id()
 if not adv_state.ADVENTURES.has(adv_id):adv_id=adv_state.DEFAULT_ADVENTURE
 var art:=TextureRect.new()
 art.name="AdventureBannerArt"
 art.texture=load(String(adv_state.ADVENTURES[adv_id].art))
 art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
 art.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var fade:=ShaderMaterial.new()
 fade.shader=preload("res://scripts/shaders/horizontal_fade.gdshader")
 fade.set_shader_parameter("fade_start",0.0)
 fade.set_shader_parameter("fade_end",0.52)
 art.material=fade
 button.add_child(art)
 art.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
 art.offset_left=-290
 art.offset_right=-2
 art.offset_top=2
 art.offset_bottom=-2

func menu_style(fill: Color,border: Color) -> StyleBoxFlat:
 var style:=StyleBoxFlat.new()
 style.bg_color=fill
 style.border_color=border
 style.set_border_width_all(1)
 style.border_width_top=2
 style.set_corner_radius_all(8)
 style.content_margin_left=28
 style.content_margin_right=28
 style.content_margin_top=10
 style.content_margin_bottom=10
 style.shadow_color=Color(0,0,0,0.48)
 style.shadow_size=12
 style.shadow_offset=Vector2(0,3)
 return style

func text_label(value: String, font_size: int, color: Color) -> Label:
 var label := Label.new()
 label.text = value
 label.add_theme_font_size_override("font_size", font_size)
 label.add_theme_color_override("font_color", color)
 return label

func menu_button(value: String, callback: Callable,icon_name: String="") -> Button:
 var button := Button.new()
 button.set_script(preload("res://scripts/ui/menu_button.gd"))
 button.text=value
 button.custom_minimum_size=Vector2(0,66)
 button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 button.add_theme_font_size_override("font_size",23)
 button.add_theme_font_override("font",TitleFont)
 button.add_theme_color_override("font_color",Color("e9ddc4"))
 button.add_theme_color_override("font_hover_color",Color("fff2cd"))
 button.add_theme_color_override("font_focus_color",Color("fff2cd"))
 button.add_theme_stylebox_override("normal",menu_style(Color(0.055,0.075,0.095,0.88),Color("72644c")))
 button.add_theme_stylebox_override("hover",menu_style(Color("24303a"),Color("d2b375")))
 button.add_theme_stylebox_override("pressed",menu_style(Color("121d27"),Color("f2d99e")))
 var focus:=StyleBoxFlat.new()
 focus.bg_color=Color.TRANSPARENT
 focus.border_color=Color(0.91,0.79,0.52,0.6)
 focus.set_border_width_all(2)
 focus.expand_margin_left=4;focus.expand_margin_right=4
 focus.expand_margin_top=4;focus.expand_margin_bottom=4
 button.add_theme_stylebox_override("focus",focus)
 if icon_name!="":
  button.icon=load("res://assets/ui/%s.svg" % icon_name)
  button.expand_icon=true
  button.add_theme_constant_override("icon_max_width",27)
  button.add_theme_constant_override("h_separation",16)
 button.pressed.connect(callback)
 return button

func start_game() -> void:
 var adventure_state=preload("res://scripts/adventure/adventure_state.gd")
 if adventure_state.current!=null:adventure_state.current.in_combat=false
 get_tree().change_scene_to_file("res://scenes/main.tscn")

func show_deck_selector() -> void:
 if is_instance_valid(deck_selector):
  deck_selector.queue_free()
 deck_selector=AcceptDialog.new()
 deck_selector.name="DeckSelector"
 deck_selector.title=GameLocale.text("Choose a deck")
 deck_selector.min_size=Vector2i(620,560)
 var content:=VBoxContainer.new()
 content.custom_minimum_size=Vector2(570,430)
 content.add_theme_constant_override("separation",10)
 deck_selector.add_child(content)
 var opponent_row:=HBoxContainer.new()
 opponent_row.add_theme_constant_override("separation",12)
 content.add_child(opponent_row)
 opponent_row.add_child(text_label(GameLocale.text("AI deck"),17,Color("a8c4d8")))
 enemy_deck_picker=OptionButton.new()
 enemy_deck_picker.name="EnemyDeckPicker"
 enemy_deck_picker.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 enemy_deck_picker.add_item(GameLocale.text("Random"),0)
 for i in range(DeckStore.SLOT_COUNT):
  var candidate: Dictionary=store.slots[i]
  if Match.valid_deck(candidate.cards) and DeckStore.accepts_base(store.base_for(i),candidate.cards):
   enemy_deck_picker.add_item(GameLocale.text(candidate.name),i+1)
 opponent_row.add_child(enemy_deck_picker)
 var intro:=text_label(GameLocale.text("Choose a deck to face the AI."),17,Color("a8c4d8"))
 content.add_child(intro)
 var scroll:=ScrollContainer.new()
 scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 content.add_child(scroll)
 var list:=GridContainer.new()
 list.columns=3
 list.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 list.add_theme_constant_override("h_separation",12)
 list.add_theme_constant_override("v_separation",12)
 scroll.add_child(list)
 var count:=0
 for index in range(DeckStore.SLOT_COUNT):
  var saved: Dictionary=store.slots[index]
  var valid: bool=Match.valid_deck(saved.cards) and DeckStore.accepts_base(store.base_for(index),saved.cards)
  if not valid:
   continue
  count+=1
  var base: int=store.base_for(index)
  var button:=Button.new()
  button.name="SelectDeck_%d" % index
  button.tooltip_text=GameLocale.text("Play against the AI with %s.") % GameLocale.text(saved.name)
  button.custom_minimum_size=Vector2(175,245)
  button.clip_contents=true
  button.pressed.connect(launch_with_deck.bind(index))
  list.add_child(button)
  if index==store.active:deck_selector.about_to_popup.connect(button.grab_focus,CONNECT_DEFERRED)
  var cover_key:String=store.cover_for(index)
  var art:=TextureRect.new()
  art.mouse_filter=Control.MOUSE_FILTER_IGNORE
  art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
  art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED
  if Match.CARD_DATA.has(cover_key):art.texture=Match.CARD_DATA[cover_key].artwork
  button.add_child(art)
  art.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
  var panel:=PanelContainer.new()
  panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
  panel.add_theme_stylebox_override("panel",UiTheme.panel(Color(0.03,0.06,0.1,0.92),Color("a88d5d"),7))
  button.add_child(panel)
  panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
  panel.offset_top=-67
  var caption:=text_label(GameLocale.text(saved.name),16,Color("fff0ce"))
  caption.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
  panel.add_child(caption)
 if count==0:
  var empty:=text_label(GameLocale.text("No complete decks available. Build a 22-card deck first."),17,Color("ff9b9b"))
  empty.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
  list.add_child(empty)
  var edit:=menu_button(GameLocale.text("Open My Decks"),func(): deck_selector.hide();open_decks())
  edit.custom_minimum_size=Vector2(0,44)
  list.add_child(edit)
 add_child(deck_selector)
 deck_selector.get_ok_button().hide()
 deck_selector.popup_centered(Vector2i(660,600))

func launch_with_deck(index: int) -> void:
 if not store.activate(index):
  return
 MatchSetup.enemy_slot=enemy_deck_picker.get_selected_id()-1 if is_instance_valid(enemy_deck_picker) else -1
 if is_instance_valid(deck_selector):
  deck_selector.hide()
 start_game()

func open_decks() -> void:
 if is_instance_valid(deck_layer):
  return
 deck_layer = CanvasLayer.new()
 deck_layer.layer = 30
 add_child(deck_layer)
 var editor = DeckScene.instantiate()
 editor.return_label = GameLocale.text("Back to main menu")
 editor.configure(store)
 deck_layer.add_child(editor)
 editor.closed.connect(close_decks)
 editor.play_requested.connect(func():MatchSetup.enemy_slot=-1;start_game())

func open_collection() -> void:
 open_decks()
 if is_instance_valid(deck_layer):
  var editor=deck_layer.get_child(0)
  editor.collection_return_to_menu=true
  editor.show_full_collection()

func close_decks() -> void:
 if is_instance_valid(deck_layer):
  remove_child(deck_layer)
  deck_layer.queue_free()
 deck_layer = null
 play_button.grab_focus()

func show_options() -> void:
 if not is_instance_valid(options_dialog):
  options_dialog=load("res://scripts/ui/options_dialog.gd").new()
  add_child(options_dialog)
  options_dialog.configure(Music.ensure(get_tree()),show_rules)
  options_dialog.connect("language_changed",refresh_language,CONNECT_DEFERRED)
 options_dialog.popup_centered(Vector2i(620,450))

func refresh_language() -> void:
 for dialog in [rules_dialog,credits_dialog,extras_dialog,lore_dialog]:
  if is_instance_valid(dialog):
   remove_child(dialog)
   dialog.queue_free()
 rules_dialog=null
 credits_dialog=null
 extras_dialog=null
 lore_dialog=null
 build_menu()

func show_extras() -> void:
 if not is_instance_valid(extras_dialog):
  extras_dialog=AcceptDialog.new()
  extras_dialog.name="ExtrasDialog"
  extras_dialog.title=GameLocale.text("Extras — Realmrift")
  extras_dialog.ok_button_text=GameLocale.text("Close")
  var box:=VBoxContainer.new()
  box.custom_minimum_size=Vector2(420,236)
  box.add_theme_constant_override("separation",14)
  extras_dialog.add_child(box)
  var intro:=Label.new()
  intro.text=GameLocale.text("Explore the world story, rules, and credits.")
  intro.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  intro.modulate=Color("c5d6e6")
  box.add_child(intro)
  var lore_btn:=Button.new()
  lore_btn.name="ExtrasLore"
  lore_btn.text=GameLocale.text("World Lore")
  lore_btn.custom_minimum_size.y=52
  UiTheme.primary(lore_btn)
  lore_btn.pressed.connect(func():extras_dialog.hide();show_lore())
  box.add_child(lore_btn)
  var rules_btn:=Button.new()
  rules_btn.name="ExtrasRules"
  rules_btn.text=GameLocale.text("Rules")
  rules_btn.custom_minimum_size.y=50
  rules_btn.pressed.connect(func():extras_dialog.hide();show_rules())
  box.add_child(rules_btn)
  var cred_btn:=Button.new()
  cred_btn.name="ExtrasCredits"
  cred_btn.text=GameLocale.text("Credits")
  cred_btn.custom_minimum_size.y=50
  cred_btn.pressed.connect(func():extras_dialog.hide();show_credits())
  box.add_child(cred_btn)
  add_child(extras_dialog)
 extras_dialog.popup_centered(Vector2i(480,320))

func show_lore() -> void:
 if not is_instance_valid(lore_dialog):
  lore_dialog=load("res://scripts/ui/lore_dialog.gd").new()
  add_child(lore_dialog)
 lore_dialog.open()

func show_rules() -> void:
 if not is_instance_valid(rules_dialog):
  rules_dialog = AcceptDialog.new()
  rules_dialog.title = GameLocale.text("How to Play — Realmrift")
  rules_dialog.ok_button_text = GameLocale.text("Close")
  var margin := MarginContainer.new()
  margin.add_theme_constant_override("margin_left", 16)
  margin.add_theme_constant_override("margin_right", 16)
  margin.add_theme_constant_override("margin_top", 12)
  margin.add_theme_constant_override("margin_bottom", 8)
  rules_dialog.add_child(margin)
  var manual := RichTextLabel.new()
  manual.bbcode_enabled = true
  manual.scroll_active = true
  manual.fit_content = false
  manual.custom_minimum_size = Vector2(900, 580)
  manual.add_theme_font_size_override("normal_font_size", 16)
  manual.add_theme_font_size_override("bold_font_size", 16)
  manual.add_theme_constant_override("line_separation", 4)
  manual.text = GameLocale.manual()
  margin.add_child(manual)
  add_child(rules_dialog)
 rules_dialog.popup_centered(Vector2i(960, 680))

func show_credits() -> void:
 if not is_instance_valid(credits_dialog):
  credits_dialog=AcceptDialog.new()
  credits_dialog.title=GameLocale.text("Credits — Realmrift")
  var content:=RichTextLabel.new()
  content.custom_minimum_size=Vector2(620,440)
  content.bbcode_enabled=true
  content.text=GameLocale.text("[center][font_size=24]REALMRIFT[/font_size]\n\nGame created by\n[b]Flavw[/b]\nWith help from ChatGPT and Antigravity (Google DeepMind)\n\nFont\n[b]Source Serif 4[/b]\nFrank Grießhammer / Adobe · SIL Open Font License\n\nMenu music\n[b]Moonlit Tavern[/b]\nflavioj · made with Suno\n\nCombat music\n[b]Chariots Of War[/b]\nAakash Gandhi\n\nAdventure Mode music\n[b]Village at Dawn[/b] · original Realmrift soundtrack\n\nMade with Godot Engine · MIT license\n\nThanks to the artists and creators credited alongside the assets used in the project.[/center]")
  credits_dialog.add_child(content)
  add_child(credits_dialog)
 credits_dialog.popup_centered(Vector2i(680,540))




func build_avatar_button() -> void:
 var selector:=Button.new();selector.name="PlayerAvatarSelector";selector.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
 selector.offset_left=-206;selector.offset_right=-38;selector.offset_top=28;selector.offset_bottom=196
 selector.tooltip_text=GameLocale.text("Clique para alterar seu avatar")
 selector.add_theme_stylebox_override("normal",UiTheme.panel(Color(0.05,0.09,0.15,0.92),Color("b79a62"),8))
 selector.add_theme_stylebox_override("hover",UiTheme.panel(Color(0.10,0.17,0.26,0.96),Color("f0d596"),8))
 selector.add_theme_stylebox_override("pressed",UiTheme.panel(Color(0.04,0.08,0.13,0.96),Color("dfbe78"),8))
 selector.pressed.connect(show_avatar_selector);menu_ui.add_child(selector)
 var center:=CenterContainer.new();center.mouse_filter=Control.MOUSE_FILTER_IGNORE;center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);selector.add_child(center)
 var frame:=PanelContainer.new();frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
 frame.add_theme_stylebox_override("panel",UiTheme.panel(Color("08111b"),Color("c9ab6e"),3));center.add_child(frame)
 menu_avatar=make_avatar_portrait(Identity.avatar());menu_avatar.name="MenuPlayerAvatar"
 menu_avatar.custom_minimum_size=Vector2(144,144)
 frame.add_child(menu_avatar)

func show_avatar_selector() -> void:
 if is_instance_valid(avatar_dialog):avatar_dialog.queue_free()
 var rows:=ceili(float(Identity.AVATARS.size())/AVATAR_COLUMNS)
 var grid_height:=rows*AVATAR_TILE_SIZE+(rows-1)*AVATAR_TILE_GAP
 avatar_dialog=AcceptDialog.new();avatar_dialog.name="AvatarSelector";avatar_dialog.title=GameLocale.text("Choose your avatar");avatar_dialog.min_size=Vector2i(984,grid_height+66)
 avatar_dialog.add_theme_stylebox_override("panel",UiTheme.panel(Color("101e2b"),Color("ad925f"),20));add_child(avatar_dialog)
 var column:=VBoxContainer.new();column.custom_minimum_size=Vector2(956,grid_height);avatar_dialog.add_child(column)
 var grid:=GridContainer.new();grid.name="AvatarChoices";grid.columns=AVATAR_COLUMNS;grid.size_flags_horizontal=Control.SIZE_SHRINK_CENTER;grid.add_theme_constant_override("h_separation",AVATAR_TILE_GAP);grid.add_theme_constant_override("v_separation",AVATAR_TILE_GAP);column.add_child(grid)
 for key in Identity.AVATARS:
  var option:=Button.new();option.name="AvatarChoice_"+key;option.custom_minimum_size=Vector2(AVATAR_TILE_SIZE,AVATAR_TILE_SIZE);grid.add_child(option)
  var face:=make_avatar_portrait(key)
  option.add_child(face)
  face.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT,Control.PRESET_MODE_MINSIZE,6)
  option.pressed.connect(select_avatar.bind(key))
 avatar_dialog.popup_centered()

func select_avatar(key: String) -> void:
 if key not in Identity.AVATARS:return
 Identity.choose(key)
 menu_avatar.texture=Identity.portrait(key)
 if not Identity.last_error.is_empty():
  var error:=AcceptDialog.new();error.dialog_text=Identity.last_error;add_child(error);error.popup_centered()
 if is_instance_valid(avatar_dialog):avatar_dialog.hide();avatar_dialog.queue_free()

func make_avatar_portrait(key: String) -> TextureRect:
 var portrait:=TextureRect.new()
 portrait.name="AvatarPortrait"
 portrait.texture=Identity.portrait(key)
 portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 portrait.mouse_filter=Control.MOUSE_FILTER_IGNORE
 return portrait
