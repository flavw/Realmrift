extends Control

signal closed
signal play_requested
const CardSkin=preload("res://scripts/ui/card_skin.gd")
const Match = preload("res://scripts/core/match.gd")
const CardScene = preload("res://scenes/card_model.tscn")
const UiTheme = preload("res://scripts/ui/ui_theme.gd")
@export var return_label := "Voltar ao duelo"
var screen := "library"
var library_selected := 0
var library_scroll_position := 0
var draft_cache: Dictionary={}
var personal_slot := 0
var personal_name := ""
var personal_cover := ""
var store: DeckStore
var slot := 0
var draft: Array = []
var draft_name := ""
var draft_cover := ""
var draft_base: int=-1
var addition_layer: CanvasLayer
var body: MarginContainer
var message := "Escolha cartas para montar seu deck."
var limit_notice_id := 0
var scroll_position := 0
var collection_scroll: ScrollContainer
var faction_filter: int=-1
var type_filter: int=-1
var mana_filter: int=-1
var search_query: String=""
var focused_card: String=""
var pending_remove_key: String=""
var pending_open_slot: int=-1
var collection_tiles: Dictionary={}
const FactionNames=preload("res://scripts/core/faction_names.gd")
var collection_dialog: AcceptDialog
var name_edit: LineEdit
var collection_return_to_menu := false
var collection_dragging := false
var collection_drag_start_y := 0.0
var collection_drag_start_scroll := 0

func configure(value: DeckStore) -> void:
 store = value
 load_slot(store.active)
 library_selected=store.active
 screen="library"
 message=GameLocale.text("%d slots to play, build and customize decks.") % DeckStore.SLOT_COUNT
 render()

func _ready() -> void:
 if not theme:
  theme = UiTheme.build()
 if not store:
  configure(DeckStore.new())
 else:
  render()

func load_slot(index: int) -> void:
 pending_remove_key=""
 slot = index
 draft = store.slots[slot].cards.duplicate()
 draft_name = store.slots[slot].name
 draft_cover = String(store.slots[slot].get("cover",""))
 draft_base=store.base_for(slot)
 if draft_cache.has(slot):
  draft=draft_cache[slot].cards.duplicate()
  draft_name=draft_cache[slot].name
  draft_cover=String(draft_cache[slot].get("cover",draft_cover))
  draft_base=int(draft_cache[slot].get("base_faction",draft_base))
 message = GameLocale.text("Choose this deck\'s base faction.") if draft_base<0 else GameLocale.text("Collection: add cards. List: locate cards or use − to remove a copy. Save before leaving.")

func choose_slot(index: int) -> void:
 library_selected=index
 load_slot(index)
 screen="choose_faction" if draft_base<0 else "edit"
 focused_card=""
 reset_collection_scroll()
 render()

func text_label(value: String, font_size: int = 18) -> Label:
 var label := Label.new()
 label.text = value
 label.add_theme_font_size_override("font_size", font_size)
 return label

func action_button(value: String, callback: Callable, enabled: bool = true) -> Button:
 var button := Button.new()
 button.text = value
 button.custom_minimum_size = Vector2(44, 40)
 button.disabled = not enabled
 button.pressed.connect(callback)
 if value == "Jogar com este deck":
  UiTheme.primary(button)
 return button

func render() -> void:
 if not is_node_ready():
  return
 collection_dragging=false
 if is_instance_valid(body):
  var previous_scroll=body.find_child("DeckLibraryScroll",true,false)
  if is_instance_valid(previous_scroll):library_scroll_position=previous_scroll.scroll_vertical
  if is_instance_valid(collection_scroll):scroll_position = collection_scroll.scroll_vertical
  remove_child(body)
  body.queue_free()
 else:
  var bg := ColorRect.new()
  bg.color = Color("0b1422")
  bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
  add_child(bg)
 collection_scroll=null
 collection_tiles.clear()
 body = MarginContainer.new()
 body.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
 for edge in ["left", "right", "top", "bottom"]:
  body.add_theme_constant_override("margin_" + edge, 24)
 add_child(body)
 var page := VBoxContainer.new()
 page.add_theme_constant_override("separation", 14)
 body.add_child(page)
 if screen=="library":
  render_library(page)
  return
 if screen=="collection":
  render_full_collection(page)
  return
 if screen=="choose_faction":
  render_faction_choice(page)
  return
 if screen=="personalize":
  render_personalize(page)
  return
 var title := HBoxContainer.new()
 page.add_child(title)
 var heading := text_label(GameLocale.text("EDIT CARDS · DECK %d") % (slot+1), 30)
 heading.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 title.add_child(heading)
 title.add_child(action_button(GameLocale.text("My Decks"),show_library))
 var columns := HBoxContainer.new()
 columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
 columns.add_theme_constant_override("separation", 24)
 page.add_child(columns)
 var collection := VBoxContainer.new()
 collection.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 columns.add_child(collection)
 var visible_keys: Array=collection_keys()
 collection.add_child(text_label(GameLocale.text("COLLECTION • %d of %d cards") % [visible_keys.size(),Match.CARD_DATA.size()],19))
 build_collection_filters(collection)
 collection_scroll = ScrollContainer.new()
 collection_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
 collection_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
 collection.add_child(collection_scroll)
 var grid := GridContainer.new()
 grid.name="CollectionGrid"
 grid.columns = 4
 grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 grid.add_theme_constant_override("h_separation", 12)
 grid.add_theme_constant_override("v_separation", 14)
 collection_scroll.add_child(grid)
 var keys: Array=sorted_keys()
 for key in visible_keys:
  var frame:=PanelContainer.new()
  frame.name="CollectionCard_"+String(key)
  frame.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  var tile_style:=collection_style(key)
  frame.add_theme_stylebox_override("panel",tile_style)
  grid.add_child(frame)
  collection_tiles[key]=frame
  var tile:=VBoxContainer.new()
  frame.add_child(tile)
  var card = CardScene.instantiate()
  card.set_card(Match.CARD_DATA[key])
  card.custom_minimum_size = Vector2(214,286)
  card.resized.connect(func():card.custom_minimum_size.y=roundf(card.size.x*4.0/3.0))
  tile.add_child(card)
  card.name="CollectionView_"+String(key)
  card.focus_mode=Control.FOCUS_ALL
  card.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
  card.gui_input.connect(collection_card_input.bind(key))
  var reason:=addition_reason(key)
  card.tooltip_text=""
  if not reason.is_empty() and key!=focused_card:card.modulate=Color(0.7,0.7,0.75)
  var quantity:=text_label("%d / %d" % [draft.count(key),Match.copy_limit(key)],16)
  quantity.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  tile.add_child(quantity)
  var kind: String = FactionNames.name_for(Match.CARD_DATA[key].faction).to_upper()
  kind += " • "+Match.CARD_DATA[key].creature_type_name().to_upper()
  var faction_label := text_label(kind, 14)
  faction_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
  faction_label.modulate = CardSkin.faction_color(Match.CARD_DATA[key].faction).lightened(0.2)
  tile.add_child(faction_label)

 if visible_keys.is_empty():
  var empty:=text_label(GameLocale.text("No cards found. Change your filters or search."),17)
  empty.name="CollectionEmpty"
  grid.add_child(empty)
 collection_scroll.set_deferred("scroll_vertical", scroll_position)
 var deck_column := VBoxContainer.new()
 deck_column.custom_minimum_size.x = 365
 deck_column.add_theme_constant_override("separation", 10)
 columns.add_child(deck_column)
 var deck_heading:=HBoxContainer.new()
 deck_column.add_child(deck_heading)
 var deck_title:=RichTextLabel.new()
 deck_title.name="DeckCountLabel"
 deck_title.bbcode_enabled=true
 deck_title.fit_content=true
 deck_title.scroll_active=false
 deck_title.mouse_filter=Control.MOUSE_FILTER_IGNORE
 deck_title.add_theme_font_size_override("normal_font_size",23)
 deck_title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 var count_str: String = ("[color=#ff5f6d]%d[/color]" % draft.size()) if draft.size()>Match.DECK_SIZE else str(draft.size())
 deck_title.text=GameLocale.text("SEU DECK • %s/%d cartas") % [count_str,Match.DECK_SIZE]
 deck_heading.add_child(deck_title)
 deck_heading.add_child(faction_badge(draft,24,draft_base))
 var faction: int=draft_base
 var rule:=text_label(composition_rule(draft_base),15)
 rule.name="DeckFactionRule"
 rule.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 rule.modulate=Color("a3c7dd")
 deck_column.add_child(rule)
 if draft_base>=0 and draft_base not in [CardData.Faction.VILLAGER,CardData.Faction.WASTES]:
  var comp_count: int=Match.support_card_count(draft,draft_base)
  var comp_name: String=FactionNames.name_for(Match.complement_for(draft_base))
  var comp_lbl:=text_label(GameLocale.text("Complemento (%s): %d/%d") % [comp_name,comp_count,Match.MAX_SUPPORT_CARDS],14)
  comp_lbl.name="SupportLimitLabel"
  comp_lbl.modulate=Color("ff8591") if comp_count>=Match.MAX_SUPPORT_CARDS else Color("9cd8c8")
  deck_column.add_child(comp_lbl)
 var progress:=ProgressBar.new()
 progress.name="DeckProgress"
 progress.max_value=Match.DECK_SIZE;progress.value=mini(draft.size(),Match.DECK_SIZE);progress.show_percentage=false
 progress.custom_minimum_size.y=7
 deck_column.add_child(progress)
 var change:=action_button(GameLocale.text("Change base faction"),begin_faction_choice,draft.is_empty())
 change.name="ChangeDeckBase"
 change.tooltip_text=GameLocale.text("Clear the draft to change its faction.") if not draft.is_empty() else GameLocale.text("Choose another base faction")
 deck_column.add_child(change)
 if not DeckStore.accepts_base(draft_base,draft):
  var hint:=text_label(GameLocale.text("Remove cards outside your base faction from the list."),15)
  hint.modulate=Color("ff8591");hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
  deck_column.add_child(hint)
 name_edit = LineEdit.new()
 name_edit.text = draft_name
 name_edit.max_length = 24
 name_edit.placeholder_text = GameLocale.text("Deck name")
 name_edit.custom_minimum_size.y = 42
 name_edit.text_changed.connect(func(value: String): draft_name = value)
 deck_column.add_child(name_edit)
 var cover_button:=action_button(GameLocale.text("Change cover"),open_personalize.bind(slot))
 cover_button.name="ChangeDeckCover"
 deck_column.add_child(cover_button)
 deck_column.add_child(build_mana_curve())
 var deck_scroll := ScrollContainer.new()
 deck_scroll.name="DeckListScroll"
 deck_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
 deck_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
 deck_column.add_child(deck_scroll)
 var list := VBoxContainer.new()
 list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 list.add_theme_constant_override("separation", 9)
 deck_scroll.add_child(list)
 var total_mana := 0
 for key in keys:
  var count := draft.count(key)
  if count == 0:
   continue
  total_mana += Match.CARD_DATA[key].cost * count
  var item:=Button.new()
  item.name="DeckCard_"+String(key)
  item.custom_minimum_size=Vector2(0,40)
  item.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  var row_faction: int=Match.CARD_DATA[key].faction
  var tint: Color=CardSkin.faction_color(row_faction).lightened(0.18)
  var style:=UiTheme.panel(Color("101c2a"),Color("273a4a") if row_faction==CardData.Faction.VILLAGER else tint.darkened(0.5),6)
  style.border_width_left=1 if row_faction==CardData.Faction.VILLAGER else 3
  if pending_remove_key==key:style.border_color=Color("e5c987")
  item.add_theme_stylebox_override("normal",style)
  item.tooltip_text=GameLocale.text("Click to locate in the collection. Use − to remove a copy.")
  item.pressed.connect(select_deck_card.bind(key))
  item.gui_input.connect(deck_card_input.bind(key))
  list.add_child(item)
  var content:=HBoxContainer.new()
  content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
  content.offset_left=7;content.offset_right=-58;content.offset_top=4;content.offset_bottom=-4
  content.mouse_filter=Control.MOUSE_FILTER_IGNORE
  item.add_child(content)
  content.add_child(mana_badge(Match.CARD_DATA[key].cost,Match.CARD_DATA[key].legendary))
  var caption:=text_label("%s  ×%d" % [Match.CARD_DATA[key].display_title(),count],16)
  caption.name="DeckCardCaption"
  caption.clip_text=true;caption.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
  caption.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  caption.mouse_filter=Control.MOUSE_FILTER_IGNORE
  if row_faction!=CardData.Faction.VILLAGER:caption.add_theme_color_override("font_color",tint)
  else:caption.add_theme_color_override("font_color",Color("f2d9a6"))
  content.add_child(caption)
  var remove:=Button.new()
  remove.name="RemoveDeckCard_"+String(key)
  remove.text="−"
  remove.tooltip_text=GameLocale.text("Remove a copy of %s") % Match.CARD_DATA[key].display_title()
  item.add_child(remove)
  remove.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
  remove.offset_left=-54;remove.offset_right=-2;remove.offset_top=0;remove.offset_bottom=0
  remove.add_theme_font_size_override("font_size",20)
  remove.add_theme_stylebox_override("normal",UiTheme.panel(Color("16273a"),Color("847044"),0))
  remove.add_theme_stylebox_override("hover",UiTheme.panel(Color("263e54"),Color("dfbe77"),0))
  remove.add_theme_stylebox_override("pressed",UiTheme.panel(Color("0c1725"),Color("e7cb8c"),0))
  remove.add_theme_stylebox_override("focus",UiTheme.panel(Color(0,0,0,0),Color("7fc5e6"),0))
  remove.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
  remove.pressed.connect(animate_removal.bind(key,item))
 if draft.is_empty():
  list.add_child(text_label(GameLocale.text("Click collection cards to add them.")))
 var average := float(total_mana) / maxf(1, draft.size())
 var creatures: int=0
 for key in draft:
  if Match.CARD_DATA[key].card_type==CardData.CardType.CREATURE:creatures+=1
 deck_column.add_child(text_label(GameLocale.text("%d creatures · %d spells · Average mana %.1f") % [creatures,draft.size()-creatures,average],15))
 deck_column.add_child(text_label(GameLocale.text("22 cards • 2 copies · Legendary: 1"), 14))
 deck_column.add_child(action_button(GameLocale.text("Clear this draft"), clear_draft))
 var footer := HBoxContainer.new()
 footer.add_theme_constant_override("separation", 14)
 page.add_child(footer)
 var status := text_label(message, 17)
 status.size_flags_horizontal = Control.SIZE_EXPAND_FILL
 status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
 footer.add_child(status)
 var valid := Match.valid_deck(draft) and DeckStore.accepts_base(draft_base,draft)
 footer.add_child(action_button(GameLocale.text("Save deck"), save_deck, valid or draft.is_empty()))
 footer.add_child(action_button(GameLocale.text("Play with this deck"), play_deck, valid))

func begin_faction_choice() -> void:
 if not draft.is_empty() and draft_base>=0:
  message=GameLocale.text("Clear the draft to change its base faction.");render();return
 screen="choose_faction"
 render()

func select_base_faction(value: int) -> void:
 if value not in [0,1,2,3,4,5,6,7,8]:return
 if not draft.is_empty() and draft_base>=0 and draft_base!=value:return
 draft_base=value
 faction_filter=-1;type_filter=-1;mana_filter=-1;search_query="";focused_card=""
 screen="edit"
 message=GameLocale.text("Collection: add cards. List: locate cards or use − to remove a copy.")
 reset_collection_scroll();render()

func render_faction_choice(page: VBoxContainer) -> void:
 library_title(page,GameLocale.text("BASE FACTION · DECK %d") % (slot+1),GameLocale.text("My Decks"),show_library)
 var intro:=text_label(GameLocale.text("Choose this deck\'s faction. The collection will show compatible cards only."),20)
 intro.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 page.add_child(intro)
 var center:=CenterContainer.new()
 center.size_flags_vertical=Control.SIZE_EXPAND_FILL
 page.add_child(center)
 var grid:=GridContainer.new()
 grid.name="BaseFactionChoices";grid.columns=3
 grid.add_theme_constant_override("h_separation",20);grid.add_theme_constant_override("v_separation",20)
 center.add_child(grid)
 for value in [0,1,3,4,5,6,7,2,8]:
  var choice:=Button.new()
  choice.name="ChooseBase_%d" % value
  choice.custom_minimum_size=Vector2(330,170)
  choice.pressed.connect(select_base_faction.bind(value))
  grid.add_child(choice)
  var content:=VBoxContainer.new()
  content.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
  content.offset_left=14;content.offset_right=-14;content.offset_top=14;content.offset_bottom=-14
  content.alignment=BoxContainer.ALIGNMENT_CENTER
  content.mouse_filter=Control.MOUSE_FILTER_IGNORE
  choice.add_child(content)
  var icon:=TextureRect.new()
  icon.texture=CardSkin.faction_symbol(value,true)
  icon.custom_minimum_size=Vector2(54,54)
  icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
  icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
  content.add_child(icon)
  var title:=text_label(GameLocale.text("Village") if value==CardData.Faction.VILLAGER else FactionNames.name_for(value),25)
  title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;title.modulate=CardSkin.faction_color(value).lightened(0.2)
  title.mouse_filter=Control.MOUSE_FILTER_IGNORE;content.add_child(title)
  var note:=text_label(composition_rule(value),16)
  note.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;note.mouse_filter=Control.MOUSE_FILTER_IGNORE
  content.add_child(note)
 var hint:=text_label(GameLocale.text("Your choice is saved with the deck. Clear the draft to change your base faction."),16)
 hint.modulate=Color("9eb3c6");page.add_child(hint)

func composition_rule(base: int) -> String:
 var complement: int=Match.complement_for(base)
 if complement<0 or complement==base:return GameLocale.text("%s only") % FactionNames.name_for(maxi(0,base))
 return "%s + %s" % [FactionNames.name_for(maxi(0,base)),FactionNames.name_for(complement)]

func collection_card_input(event: InputEvent,key: String) -> void:
 var clicked: bool=event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
 var confirmed: bool=event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ENTER,KEY_SPACE]
 if clicked or confirmed:
  get_viewport().set_input_as_handled()
  focused_card=key
  add_card(key,true)

func select_deck_card(key: String) -> void:
 pending_remove_key=key
 locate_card(key)

func animate_removal(key: String,item: Control) -> void:
 if not is_instance_valid(item) or item.get_meta("removing",false):return
 item.set_meta("removing",true)
 item.mouse_filter=Control.MOUSE_FILTER_IGNORE
 for child in item.get_children():
  if child is Button:child.disabled=true
 var tween:=create_tween().set_parallel(true)
 tween.tween_property(item,"modulate:a",0.0,0.16)
 tween.tween_property(item,"position:x",item.position.x+24,0.16)
 await tween.finished
 if screen=="edit":remove_card(key)

func deck_card_input(event: InputEvent,key: String) -> void:
 if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT:
  get_viewport().set_input_as_handled()
  pending_remove_key=""
  locate_card(key)

func animate_addition(key: String,source: Rect2) -> void:
 await get_tree().process_frame
 await get_tree().process_frame
 if screen!="edit":return
 var target: Control=find_child("DeckCard_"+key,true,false)
 if not is_instance_valid(target):return
 var scroll: ScrollContainer=find_child("DeckListScroll",true,false)
 if scroll:scroll.ensure_control_visible(target)
 await get_tree().process_frame
 if not is_instance_valid(target) or screen!="edit":return
 if not is_instance_valid(addition_layer):
  addition_layer=CanvasLayer.new();addition_layer.layer=40;add_child(addition_layer)
 preload("res://scripts/ui/card_add_flight.gd").play(addition_layer,Match.CARD_DATA[key],source,target.get_global_rect())

func sorted_keys() -> Array:
 var keys: Array=Match.CARD_DATA.keys()
 keys.sort_custom(func(a,b):
  var ca: CardData=Match.CARD_DATA[a]
  var cb: CardData=Match.CARD_DATA[b]
  return ca.display_title().naturalnocasecmp_to(cb.display_title())<0 if ca.cost==cb.cost else ca.cost<cb.cost)
 return keys

func searchable(value: String) -> String:
 var result:=value.to_lower()
 for pair in [["á","a"],["à","a"],["ã","a"],["â","a"],["é","e"],["ê","e"],["í","i"],["ó","o"],["ô","o"],["õ","o"],["ú","u"],["ç","c"]]:result=result.replace(pair[0],pair[1])
 return result

const EXTRAS_FILTER := 99

func matches_filters(key: String) -> bool:
 var data: CardData=Match.CARD_DATA[key]
 if screen=="collection" and faction_filter==EXTRAS_FILTER:
  if data.collectible:return false
 else:
  if not data.collectible:return false
  if screen!="collection" and (draft_base<0 or not DeckStore.accepts_base(draft_base,[key])):return false
  if faction_filter>=0 and data.faction!=faction_filter:return false
 if mana_filter>=0 and mini(7,data.cost)!=mana_filter:return false
 if type_filter in [0,1] and data.card_type!=type_filter:return false
 if type_filter>=2 and not data.has_creature_type(type_filter-2):return false
 if not search_query.strip_edges().is_empty():
  var content: String=data.display_title()+" "+data.creature_type_name()
  for entry in data.ability_entries():content+=" "+entry.name+" "+String(entry.get("summary",""))
  if not searchable(content).contains(searchable(search_query.strip_edges())):return false
 return true

func collection_keys() -> Array:
 return sorted_keys().filter(func(key):return matches_filters(key))

func build_collection_filters(parent: VBoxContainer) -> void:
 var row:=HBoxContainer.new();parent.add_child(row)
 var picker:=OptionButton.new();picker.name="CollectionFactionFilter"
 var values: Array=[-1]
 var labels: Array=[composition_rule(draft_base)]
 var complement: int=Match.complement_for(draft_base)
 if complement>=0 and complement!=draft_base:
  values=[-1,draft_base,complement]
  labels=[composition_rule(draft_base),GameLocale.text("Only ")+FactionNames.name_for(draft_base),GameLocale.text("Only ")+FactionNames.name_for(complement)]
 if screen=="collection":
  values=[-1,0,1,2,3,4,5,6,7,8,EXTRAS_FILTER]
  var counts: Array[int]=[];counts.resize(FactionNames.PT.size());counts.fill(0)
  var total:=0
  var extras_total:=0
  for data in Match.CARD_DATA.values():
   if not data.collectible:
    extras_total+=1
    continue
   counts[int(data.faction)]+=1
   total+=1
  labels=[GameLocale.text("All factions (%d)") % total]
  for faction in range(FactionNames.PT.size()):
   labels.append("%s (%d)" % [FactionNames.name_for(faction),counts[faction]])
  labels.append(GameLocale.text("Specials (%d)") % extras_total)
 for label in labels:picker.add_item(label)
 picker.select(maxi(0,values.find(faction_filter)))
 picker.item_selected.connect(func(index):faction_filter=values[index];reset_collection_scroll();render())
 row.add_child(picker)
 var types:=OptionButton.new();types.name="CollectionTypeFilter"
 for label in ["Todos os tipos","Criaturas","Magias"]+CardData.CREATURE_TYPE_NAMES:types.add_item(GameLocale.text(label))
 types.select(type_filter+1)
 types.item_selected.connect(func(index):type_filter=index-1;reset_collection_scroll();render())
 row.add_child(types)
 var search_row:=HBoxContainer.new();parent.add_child(search_row)
 var search:=LineEdit.new();search.name="CollectionSearch";search.placeholder_text=GameLocale.text("Search by name, ability or type…");search.text=search_query
 search.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 search.text_changed.connect(func(value):
  var caret: int=search.caret_column
  search_query=value;reset_collection_scroll();render()
  var replacement: LineEdit=find_child("CollectionSearch",true,false)
  replacement.grab_focus();replacement.caret_column=caret)
 search_row.add_child(search)
 search_row.add_child(action_button(GameLocale.text("Clear filters"),clear_collection_filters))

func reset_collection_scroll() -> void:
 scroll_position=0
 if is_instance_valid(collection_scroll):collection_scroll.scroll_vertical=0

func clear_collection_filters() -> void:
 faction_filter=-1;type_filter=-1;mana_filter=-1;search_query=""
 reset_collection_scroll();render()

func collection_style(key: String) -> StyleBoxFlat:
 var style:=UiTheme.panel(Color("44351b") if key==focused_card else Color("0e1a28"),Color("ffe09b") if key==focused_card else Color("273a4a"),6)
 if key==focused_card:
  style.set_border_width_all(4)
  style.shadow_color=Color(1.0,0.75,0.25,0.42)
  style.shadow_size=10
 for edge in ["left","right","top","bottom"]:style.set("content_margin_"+edge,5)
 return style

func _input(event: InputEvent) -> void:
 if screen=="collection":
  handle_collection_drag(event)
  return
 if screen!="edit" or focused_card.is_empty() or not is_instance_valid(collection_scroll):return
 if not event is InputEventMouseButton or not event.pressed:return
 if event.button_index not in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:return
 if not collection_scroll.get_global_rect().has_point(event.position):return
 for key in collection_tiles:
  var tile: Control=collection_tiles[key]
  if key!=focused_card and is_instance_valid(tile) and tile.get_global_rect().has_point(event.position):
   var previous_key:=focused_card
   var previous: Control=collection_tiles.get(focused_card)
   focused_card=""
   pending_remove_key=""
   if is_instance_valid(previous):previous.add_theme_stylebox_override("panel",collection_style(previous_key))
   var old_card: Control=find_child("CollectionView_"+previous_key,true,false)
   if is_instance_valid(old_card):old_card.modulate=Color(0.7,0.7,0.75) if not addition_reason(previous_key).is_empty() else Color.WHITE
   return

func handle_collection_drag(event: InputEvent) -> void:
 if not is_instance_valid(collection_scroll) or not collection_scroll.is_visible_in_tree():
  collection_dragging=false
  return
 if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
  if not event.pressed:
   collection_dragging=false
   return
  var scrollbar:=collection_scroll.get_v_scroll_bar()
  if is_instance_valid(collection_dialog) and collection_dialog.visible:return
  if scrollbar.visible and scrollbar.get_global_rect().has_point(event.position):return
  if collection_scroll.get_global_rect().has_point(event.position):
   collection_dragging=true
   collection_drag_start_y=event.position.y
   collection_drag_start_scroll=collection_scroll.scroll_vertical
 elif event is InputEventMouseMotion and collection_dragging:
  if not event.button_mask & MOUSE_BUTTON_MASK_LEFT:
   collection_dragging=false
   return
  collection_scroll.scroll_vertical=roundi(collection_drag_start_scroll+collection_drag_start_y-event.position.y)
  scroll_position=collection_scroll.scroll_vertical

func locate_card(key: String) -> void:
 if not Match.CARD_DATA.has(key):return
 if not DeckStore.accepts_base(draft_base,[key]):
  message=GameLocale.text("Card outside your base faction. Use − in the list to remove it.");render();return
 if not matches_filters(key):
  faction_filter=-1;type_filter=-1;mana_filter=-1;search_query=""
 focused_card=key
 message=GameLocale.text("%s located in the collection.") % Match.CARD_DATA[key].display_title()
 render()
 reveal_card.call_deferred(key)

func reveal_card(key: String) -> void:
 await get_tree().process_frame
 await get_tree().process_frame
 if screen!="edit" or not is_instance_valid(collection_scroll):return
 var tile: Control=collection_tiles.get(key)
 if not is_instance_valid(tile):return
 collection_scroll.ensure_control_visible(tile)
 scroll_position=collection_scroll.scroll_vertical

func addition_reason(key: String) -> String:
 if not Match.CARD_DATA.has(key):return GameLocale.text("Unknown card.")
 if draft_base<0:return GameLocale.text("Choose a base faction first.")
 if not Match.CARD_DATA[key].collectible:return GameLocale.text("Summoned creature: cannot be added to a deck.")
 if Match.CARD_DATA[key].faction==CardData.Faction.VILLAGER and not Match.villagers_allowed(draft_base):return GameLocale.text("Village cannot complement %s.") % FactionNames.name_for(draft_base)
 if Match.neutral_monster_forbidden(draft_base,key):return GameLocale.text("Village Monsters can only be used in Village decks.")
 if not DeckStore.accepts_base(draft_base,[key]):return GameLocale.text("This card belongs to neither the base faction nor its complement.")
 var comp_faction: int=Match.complement_for(draft_base)
 if draft_base not in [CardData.Faction.VILLAGER,CardData.Faction.WASTES] and Match.CARD_DATA[key].faction==comp_faction:
  if Match.support_card_count(draft,draft_base)>=Match.MAX_SUPPORT_CARDS:
   return GameLocale.text("Limite de %d cartas de complemento (%s) atingido.") % [Match.MAX_SUPPORT_CARDS,FactionNames.name_for(comp_faction)]
  if Match.CARD_DATA[key].legendary and Match.support_legendary_count(draft,draft_base)>=Match.MAX_SUPPORT_LEGENDARIES:
   return GameLocale.text("Limit of %d complement legendary (%s) reached.") % [Match.MAX_SUPPORT_LEGENDARIES,FactionNames.name_for(comp_faction)]
 if not Match.can_add_faction(draft,key):return GameLocale.text("Use one faction and its compatible complement.")
 if draft.size()>=Match.DECK_SIZE:return GameLocale.text("Deck completo (%d/%d): remova uma carta antes de adicionar.") % [Match.DECK_SIZE,Match.DECK_SIZE]
 if draft.count(key)>=Match.copy_limit(key):return GameLocale.text("Legendary: up to 1 copy.") if Match.CARD_DATA[key].legendary else GameLocale.text("Up to 2 copies of this card.")
 return ""

func show_card_warning_toast(key: String, warning_text: String) -> void:
 var target: Control=find_child("CollectionView_"+key,true,false) as Control
 if not is_instance_valid(target):return
 var existing: Node=get_node_or_null("CardWarningToast")
 if existing!=null:existing.queue_free()
 var panel:=PanelContainer.new()
 panel.name="CardWarningToast"
 panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
 panel.z_index=100
 var style:=StyleBoxFlat.new()
 style.bg_color=Color(0.11,0.05,0.07,0.96)
 style.border_color=Color("ff7a84")
 style.set_border_width_all(2)
 style.set_corner_radius_all(10)
 style.content_margin_left=12;style.content_margin_right=12
 style.content_margin_top=8;style.content_margin_bottom=8
 style.shadow_color=Color(0,0,0,0.55);style.shadow_size=8
 panel.add_theme_stylebox_override("panel",style)
 var lbl:=Label.new()
 lbl.text=warning_text
 lbl.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 lbl.custom_minimum_size.x=210
 lbl.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 lbl.add_theme_font_size_override("font_size",15)
 lbl.add_theme_color_override("font_color",Color("ffdce0"))
 lbl.mouse_filter=Control.MOUSE_FILTER_IGNORE
 panel.add_child(lbl)
 add_child(panel)
 var rect:=target.get_global_rect()
 var vp:=get_viewport_rect().size
 panel.reset_size()
 var px: float=clampf(rect.get_center().x-panel.size.x*0.5,12.0,maxf(12.0,vp.x-panel.size.x-12.0))
 var py: float=clampf(rect.get_center().y-panel.size.y*0.5,12.0,maxf(12.0,vp.y-panel.size.y-12.0))
 panel.global_position=Vector2(px,py)
 var tween:=panel.create_tween()
 tween.tween_property(panel,"global_position:y",py-14.0,0.22).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
 tween.tween_interval(1.9)
 tween.tween_property(panel,"modulate:a",0.0,0.35).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
 tween.tween_callback(panel.queue_free)

func add_card(key: String,animate: bool=false) -> bool:
 pending_remove_key=""
 var reason:=addition_reason(key)
 if not reason.is_empty():
  message=reason
  show_card_warning_toast(key,reason)
  if "Limite" in reason or "Deck completo" in reason or "Lendária" in reason or "Máximo" in reason:
   dismiss_limit_notice(reason)
  return false
 var source:=Rect2()
 if animate:
  var card: Control=find_child("CollectionView_"+key,true,false)
  if is_instance_valid(card):source=card.get_global_rect()
 draft.append(key)
 message = GameLocale.text("Draft changed • %d / 22 cards.") % draft.size()
 render()
 if animate and source.size.x>0:animate_addition.call_deferred(key,source)
 return true

func dismiss_limit_notice(notice: String) -> void:
 limit_notice_id+=1
 var notice_id:=limit_notice_id
 await get_tree().create_timer(3.0).timeout
 if notice_id==limit_notice_id and screen=="edit" and message==notice:
  message=""
  render()

func remove_card(key: String) -> bool:
 pending_remove_key=""
 var index := draft.find(key)
 if index < 0:
  return false
 draft.remove_at(index)
 message = GameLocale.text("Draft changed • %d / 22 cards.") % draft.size()
 render()
 return true

func clear_draft() -> void:
 draft.clear()
 message = GameLocale.text("Draft cleared. Your saved deck is still available.")
 render()

func save_deck() -> bool:
 var saved := store.save_slot(slot, draft_name, draft,draft_base,draft_cover)
 if saved:
  draft_cache.erase(slot)
  library_selected=slot
  screen="library"
  message=GameLocale.text("Deck saved. Choose another deck to play, edit or customize.")
 else:
  message=store.error_message
 render()
 return saved

func play_deck() -> void:
 if not Match.valid_deck(draft) or not DeckStore.accepts_base(draft_base,draft):
  message=GameLocale.text("Build a 22-card deck from one faction and compatible complements before playing.")
  render()
  return
 if save_deck() and store.activate(slot):
  play_requested.emit()
 else:
  message = store.error_message
  render()

func build_mana_curve() -> Control:
 var panel:=VBoxContainer.new()
 panel.name="ManaCurve"
 panel.add_theme_constant_override("separation",2)
 var heading:=text_label(GameLocale.text("MANA CURVE"),14)
 heading.modulate=Color("a3c7dd")
 panel.add_child(heading)
 var counts: Array[int]=[0,0,0,0,0,0,0,0]
 for key in draft:
  if Match.CARD_DATA.has(key):counts[mini(7,maxi(0,Match.CARD_DATA[key].cost))]+=1
 var peak: int=1
 for count in counts:peak=maxi(peak,count)
 var bars:=HBoxContainer.new()
 bars.add_theme_constant_override("separation",4)
 panel.add_child(bars)
 for cost in range(8):
  var button:=Button.new()
  button.name="ManaCurveFilter%d" % cost
  button.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  button.custom_minimum_size.y=72
  button.tooltip_text=GameLocale.text("Filter cards by cost %s") % ("7+" if cost==7 else str(cost))
  button.add_theme_stylebox_override("normal",UiTheme.panel(Color("263e54") if mana_filter==cost else Color("122336"),Color("79c7ed") if mana_filter==cost else Color("314558"),3))
  button.pressed.connect(filter_mana.bind(cost))
  bars.add_child(button)
  var column:=VBoxContainer.new()
  column.name="ManaCurve%d" % cost
  column.mouse_filter=Control.MOUSE_FILTER_IGNORE
  column.add_theme_constant_override("separation",1)
  button.add_child(column)
  column.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
  var count_label:=text_label(str(counts[cost]),12)
  count_label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  column.add_child(count_label)
  var well:=VBoxContainer.new()
  well.mouse_filter=Control.MOUSE_FILTER_IGNORE
  well.custom_minimum_size.y=34
  well.alignment=BoxContainer.ALIGNMENT_END
  column.add_child(well)
  var bar:=ColorRect.new()
  bar.color=Color("63b8df") if counts[cost]>0 else Color("273a4a")
  bar.custom_minimum_size.y=maxf(2.0,32.0*counts[cost]/peak)
  bar.mouse_filter=Control.MOUSE_FILTER_IGNORE
  well.add_child(bar)
  var label:=text_label("7+" if cost==7 else str(cost),12)
  label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  column.add_child(label)
 return panel

func filter_mana(cost: int) -> void:
 mana_filter=-1 if mana_filter==cost else cost
 reset_collection_scroll()
 render()

func mana_badge(cost: int, _legendary: bool=false) -> Control:
 var badge:=Control.new()
 badge.name="DeckManaCost"
 badge.custom_minimum_size=Vector2(28,28)
 badge.size_flags_vertical=Control.SIZE_SHRINK_CENTER
 badge.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var gem:=TextureRect.new()
 gem.hide()
 gem.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 gem.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 gem.size=Vector2(28,28)
 gem.mouse_filter=Control.MOUSE_FILTER_IGNORE
 badge.add_child(gem)
 var number:=Label.new()
 number.text=str(cost)
 number.position=Vector2.ZERO
 number.size=Vector2(28,28)
 number.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 number.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 var font:=SystemFont.new()
 font.font_names=PackedStringArray(["Noto Sans","Segoe UI","DejaVu Sans"])
 font.font_weight=800
 number.add_theme_font_override("font",font)
 number.add_theme_font_size_override("font_size",20)
 number.add_theme_color_override("font_color",Color.WHITE)
 number.mouse_filter=Control.MOUSE_FILTER_IGNORE
 badge.add_child(number)
 number.size=Vector2(28,28)
 number.self_modulate.a=0
 var centered:=preload("res://scripts/ui/centered_mana_number.gd").new()
 centered.mouse_filter=Control.MOUSE_FILTER_IGNORE
 centered.outlined=true
 centered.legendary=_legendary
 number.add_child(centered)
 return badge

func show_library() -> void:
 if screen=="collection":
  faction_filter=-1;type_filter=-1;mana_filter=-1;search_query=""
  reset_collection_scroll()
 pending_open_slot=-1
 pending_remove_key=""
 if screen in ["edit","choose_faction"]:
  if draft!=store.slots[slot].cards or draft_name!=store.slots[slot].name or draft_base!=store.base_for(slot) or draft_cover!=String(store.slots[slot].get("cover","")):
   draft_cache[slot]={"cards":draft.duplicate(),"name":draft_name,"base_faction":draft_base,"cover":draft_cover}
  else:draft_cache.erase(slot)
 screen="library"
 message=GameLocale.text("Choose a deck to play, edit or customize.")
 render()

func library_title(page: VBoxContainer,value: String,back_text: String,callback: Callable) -> void:
 var heading:=HBoxContainer.new()
 page.add_child(heading)
 var title:=text_label(value,30)
 title.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 heading.add_child(title)
 heading.add_child(action_button(back_text,callback))

func deck_description(cards: Array) -> String:
 if cards.is_empty():return GameLocale.text("Empty slot")
 return GameLocale.text("%d/22 cards%s") % [cards.size(),GameLocale.text(" · Invalid composition") if Match.deck_faction(cards)==-2 or not Match.restrictions_met(cards) else ""]

func faction_badge(cards: Array,icon_size: int=22,base: int=-3) -> Control:
 if cards.is_empty() and base<0:return Control.new()
 var faction: int=Match.deck_faction(cards) if base==-3 else base
 if faction==-2:
  var error:=text_label("!",icon_size)
  error.tooltip_text=GameLocale.text("Mixed factions")
  error.modulate=Color("ff8591")
  return error
 var icon_faction: int=CardData.Faction.VILLAGER if faction==-1 else faction
 var icon:=TextureRect.new()
 icon.name="DeckFactionSymbol"
 icon.texture=CardSkin.faction_symbol(icon_faction)
 icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
 icon.custom_minimum_size=Vector2(icon_size,icon_size)
 icon.size=Vector2(icon_size,icon_size)
 icon.size_flags_vertical=Control.SIZE_SHRINK_CENTER
 icon.mouse_filter=Control.MOUSE_FILTER_PASS
 icon.tooltip_text=FactionNames.name_for(icon_faction)
 icon.set_meta("faction",icon_faction)
 return icon

func cover_art(key: String,dimensions: Vector2) -> Control:
 var frame:=PanelContainer.new()
 frame.custom_minimum_size=dimensions
 frame.add_theme_stylebox_override("panel",UiTheme.panel(Color("102337"),Color("35485d"),0))
 frame.mouse_filter=Control.MOUSE_FILTER_IGNORE
 if key=="" or not Match.CARD_DATA.has(key) or not Match.CARD_DATA[key].artwork:
  var empty:=text_label(GameLocale.text("+\nBUILD YOUR DECK"),24)
  empty.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  empty.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
  empty.modulate=Color("879eb4")
  frame.add_child(empty)
  return frame
 var art:=TextureRect.new()
 art.name="DeckCoverArtwork"
 art.texture=Match.CARD_DATA[key].artwork
 art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
 art.stretch_mode=TextureRect.STRETCH_SCALE
 art.mouse_filter=Control.MOUSE_FILTER_IGNORE
 var material:=ShaderMaterial.new()
 material.shader=preload("res://scripts/shaders/artwork.gdshader")
 material.set_shader_parameter("source_aspect",float(art.texture.get_width())/art.texture.get_height())
 material.set_shader_parameter("view_aspect",dimensions.x/dimensions.y)
 material.set_shader_parameter("artwork_focus",Vector2(0.5,0.30))
 art.material=material
 art.resized.connect(func():material.set_shader_parameter("view_aspect",art.size.x/maxf(1,art.size.y)))
 frame.add_child(art)
 return frame

func render_library(page: VBoxContainer) -> void:
 library_title(page,GameLocale.text("MY DECKS"),return_label,func():closed.emit())
 var collection_button:=action_button(GameLocale.text("Collection"),show_full_collection)
 collection_button.name="OpenFullCollection"
 page.get_child(0).add_child(collection_button)
 var intro:=text_label(GameLocale.text("Select a deck. Click it again to open it or use the actions on the right."),17)
 intro.modulate=Color("9eb3c6")
 page.add_child(intro)
 var columns:=HBoxContainer.new()
 columns.size_flags_vertical=Control.SIZE_EXPAND_FILL
 columns.add_theme_constant_override("separation",28)
 page.add_child(columns)
 var scroll:=ScrollContainer.new()
 scroll.name="DeckLibraryScroll"
 scroll.follow_focus=true
 scroll.set_deferred("scroll_vertical",library_scroll_position)
 scroll.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 columns.add_child(scroll)
 var center:=CenterContainer.new()
 center.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 center.size_flags_vertical=Control.SIZE_SHRINK_BEGIN
 scroll.add_child(center)
 var grid:=GridContainer.new()
 grid.name="DeckLibrary"
 grid.columns=5 if get_viewport_rect().size.x>=1800 else 3
 grid.add_theme_constant_override("h_separation",24)
 grid.add_theme_constant_override("v_separation",22)
 center.add_child(grid)
 for i in range(DeckStore.SLOT_COUNT):
  var saved: Dictionary=store.slots[i]
  var tile:=PanelContainer.new()
  tile.name="DeckTile%d" % (i+1)
  tile.custom_minimum_size=Vector2(240,320)
  tile.mouse_filter=Control.MOUSE_FILTER_STOP
  tile.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND
  tile.focus_mode=Control.FOCUS_ALL
  tile.gui_input.connect(library_cover_input.bind(i))
  var faction: int=store.base_for(i)
  var border: Color=CardSkin.faction_color(faction) if faction>=0 else CardSkin.faction_color(CardData.Faction.VILLAGER)
  var style:=UiTheme.panel(Color("101e2d"),Color("e4c987") if library_selected==i else border,2)
  style.set_border_width_all(2 if library_selected==i else 1)
  tile.add_theme_stylebox_override("panel",style)
  grid.add_child(tile)
  tile.add_child(cover_art(store.cover_for(i),Vector2(236,316)))
  var overlay:=Control.new()
  overlay.mouse_filter=Control.MOUSE_FILTER_IGNORE
  tile.add_child(overlay)
  var gradient:=Gradient.new()
  gradient.set_color(0,Color(0.015,0.025,0.045,0))
  gradient.set_color(1,Color(0.015,0.025,0.045,0.96))
  var texture:=GradientTexture2D.new()
  texture.gradient=gradient
  texture.width=2;texture.height=96
  texture.fill_from=Vector2(0,0);texture.fill_to=Vector2(0,1)
  var fade:=TextureRect.new()
  fade.texture=texture
  fade.position=Vector2(0,216);fade.size=Vector2(236,100)
  fade.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
  fade.mouse_filter=Control.MOUSE_FILTER_IGNORE
  overlay.add_child(fade)
  var badge:=text_label("%02d" % (i+1),12)
  badge.position=Vector2(10,8)
  badge.add_theme_color_override("font_outline_color",Color("07101c"))
  badge.add_theme_constant_override("outline_size",3)
  badge.mouse_filter=Control.MOUSE_FILTER_IGNORE
  overlay.add_child(badge)
  if not saved.cards.is_empty() or store.base_for(i)>=0:
   var symbol:=faction_badge(saved.cards,22,store.base_for(i))
   symbol.position=Vector2(204,8)
   overlay.add_child(symbol)
  var name_label:=text_label(GameLocale.text(saved.name),18)
  name_label.name="DeckName"
  name_label.position=Vector2(10,263);name_label.size=Vector2(216,26)
  name_label.clip_text=true
  name_label.text_overrun_behavior=TextServer.OVERRUN_TRIM_ELLIPSIS
  name_label.mouse_filter=Control.MOUSE_FILTER_IGNORE
  overlay.add_child(name_label)
  var description:=text_label(deck_description(saved.cards)+( GameLocale.text(" · Draft") if draft_cache.has(i) else ""),13)
  description.position=Vector2(10,291);description.size=Vector2(216,20)
  description.modulate=Color("a6bbce")
  description.mouse_filter=Control.MOUSE_FILTER_IGNORE
  overlay.add_child(description)
 scroll.call_deferred("ensure_control_visible",grid.get_child(library_selected))
 render_library_actions(columns)
 var note:=text_label(message,15)
 note.modulate=Color("9bb1c5")
 page.add_child(note)

func render_library_actions(parent: HBoxContainer) -> void:
 var saved: Dictionary=store.slots[library_selected]
 var panel:=PanelContainer.new()
 panel.name="LibraryActions"
 panel.custom_minimum_size.x=300
 panel.add_theme_stylebox_override("panel",UiTheme.panel(Color("101e2d"),Color("726346"),20))
 parent.add_child(panel)
 var content:=VBoxContainer.new()
 content.add_theme_constant_override("separation",16)
 panel.add_child(content)
 var caption:=text_label(GameLocale.text("SELECTED DECK"),13)
 caption.modulate=Color("9eb1c4")
 content.add_child(caption)
 var title:=text_label(GameLocale.text(saved.name),27)
 title.name="SelectedDeckName"
 title.custom_minimum_size.x=260
 title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 content.add_child(title)
 var meta:=HBoxContainer.new()
 meta.add_theme_constant_override("separation",10)
 content.add_child(meta)
 if not saved.cards.is_empty() or store.base_for(library_selected)>=0:meta.add_child(faction_badge(saved.cards,24,store.base_for(library_selected)))
 meta.add_child(text_label(deck_description(saved.cards),16))
 var spacer:=Control.new()
 spacer.custom_minimum_size.y=18
 content.add_child(spacer)
 var edit:=action_button(GameLocale.text("Create deck") if saved.cards.is_empty() else GameLocale.text("Edit cards"),choose_slot.bind(library_selected))
 edit.name="DeckActionEdit"
 edit.custom_minimum_size.y=48
 content.add_child(edit)
 var play:=action_button(GameLocale.text("Play"),play_saved.bind(library_selected),Match.valid_deck(saved.cards) and DeckStore.accepts_base(store.base_for(library_selected),saved.cards))
 play.name="DeckActionPlay"
 play.custom_minimum_size.y=48
 play.tooltip_text=GameLocale.text("Play with the saved version of this deck")
 UiTheme.primary(play)
 content.add_child(play)
 var delete:=action_button(GameLocale.text("Delete deck"),confirm_delete_deck.bind(library_selected),not saved.cards.is_empty() or draft_cache.has(library_selected))
 delete.name="DeckActionDelete"
 delete.custom_minimum_size.y=48
 content.add_child(delete)
 var hint:=text_label(GameLocale.text("Start by adding cards to this slot.") if saved.cards.is_empty() else (GameLocale.text("A draft is pending. Playing uses the saved deck.") if draft_cache.has(library_selected) else GameLocale.text("Edit the deck to change its cover and name.")),15)
 hint.custom_minimum_size.x=260
 hint.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 hint.modulate=Color("8fa8bd")
 content.add_child(hint)

func confirm_delete_deck(index: int) -> void:
 if index<0 or index>=DeckStore.SLOT_COUNT:return
 var dialog:=ConfirmationDialog.new()
 dialog.name="DeleteDeckConfirmation"
 dialog.title=GameLocale.text("Delete deck")
 dialog.dialog_text=GameLocale.text("Delete ‘%s’ and its draft? This cannot be undone.") % GameLocale.text(store.slots[index].name)
 dialog.ok_button_text=GameLocale.text("Delete")
 dialog.cancel_button_text=GameLocale.text("Cancel")
 add_child(dialog)
 dialog.confirmed.connect(func():
  if store.delete_slot(index):
   draft_cache.erase(index)
   if slot==index:load_slot(index)
   pending_open_slot=-1
   message=GameLocale.text("Deck deleted. The slot is available.")
  else:message=store.error_message
  render()
 )
 dialog.close_requested.connect(dialog.queue_free)
 dialog.canceled.connect(dialog.queue_free)
 dialog.confirmed.connect(dialog.queue_free)
 dialog.popup_centered()

func select_library_deck(index: int) -> void:
 if index<0 or index>=DeckStore.SLOT_COUNT:return
 library_selected=index
 message=GameLocale.text("Deck selected. Use the actions on the right.")
 render()
 var tile=find_child("DeckTile%d" % (index+1),true,false)
 if tile:tile.grab_focus()

func library_cover_input(event: InputEvent,index: int) -> void:
 var mouse: bool=event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT
 var keyboard: bool=event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ENTER,KEY_SPACE]
 if not mouse and not keyboard:return
 get_viewport().set_input_as_handled()
 if (mouse and event.double_click) or (pending_open_slot==index and library_selected==index):
  pending_open_slot=-1
  choose_slot(index)
 else:
  pending_open_slot=index
  select_library_deck(index)

func play_saved(index: int) -> void:
 library_selected=index
 if not store.activate(index):
  message=store.error_message
  render()
  return
 play_requested.emit()

func open_personalize(index: int) -> void:
 library_selected=index
 personal_slot=index
 personal_name=draft_name
 personal_cover=draft_cover if draft_cover in draft else ""
 screen="personalize"
 message=GameLocale.text("Pick a card from the draft for its cover.")
 render()

func choose_cover(key: String) -> void:
 if key!="" and key not in draft:return
 personal_cover=key
 render()

func render_personalize(page: VBoxContainer) -> void:
 library_title(page,GameLocale.text("COVER · DECK %d") % (personal_slot+1),GameLocale.text("Back to deck"),return_to_edit)
 var columns:=HBoxContainer.new()
 columns.size_flags_vertical=Control.SIZE_EXPAND_FILL
 columns.add_theme_constant_override("separation",28)
 page.add_child(columns)
 var preview:=PanelContainer.new()
 preview.custom_minimum_size.x=370
 preview.add_theme_stylebox_override("panel",UiTheme.panel(Color("101e2d"),Color("8d7954"),16))
 columns.add_child(preview)
 var preview_content:=VBoxContainer.new()
 preview_content.add_theme_constant_override("separation",14)
 preview.add_child(preview_content)
 var chosen: String=personal_cover if personal_cover!="" else DeckStore.automatic_cover(draft)
 preview_content.add_child(cover_art(chosen,Vector2(338,430)))
 var preview_name:=text_label(store.clean_name(personal_name,personal_slot),25)
 preview_name.name="CoverPreviewName"
 preview_name.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 preview_name.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 preview_content.add_child(preview_name)
 var meta:=text_label(deck_description(draft),16)
 meta.autowrap_mode=TextServer.AUTOWRAP_OFF
 meta.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 meta.modulate=Color("9db2c7")
 var preview_meta:=HBoxContainer.new()
 preview_meta.alignment=BoxContainer.ALIGNMENT_CENTER
 if not draft.is_empty() or draft_base>=0:preview_meta.add_child(faction_badge(draft,22,draft_base))
 preview_meta.add_child(meta)
 preview_content.add_child(preview_meta)
 var fields:=VBoxContainer.new()
 fields.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 fields.add_theme_constant_override("separation",12)
 columns.add_child(fields)
 fields.add_child(text_label(GameLocale.text("COVER · CHOOSE A CARD FROM THE DECK"),15))
 var automatic:=action_button(GameLocale.text("Automatic cover (selected)") if personal_cover=="" else GameLocale.text("Use automatic cover"),choose_cover.bind(""))
 fields.add_child(automatic)
 var scroll:=ScrollContainer.new()
 scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
 scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 fields.add_child(scroll)
 var grid:=GridContainer.new()
 grid.name="CoverChoices"
 grid.columns=4
 grid.add_theme_constant_override("h_separation",12)
 grid.add_theme_constant_override("v_separation",12)
 scroll.add_child(grid)
 var seen: Dictionary={}
 for key in draft:
  if seen.has(key):continue
  seen[key]=true
  var option:=VBoxContainer.new()
  option.custom_minimum_size.x=158
  grid.add_child(option)
  option.add_child(cover_art(key,Vector2(158,150)))
  var title:=text_label(Match.CARD_DATA[key].display_title(),14)
  title.custom_minimum_size.x=158
  title.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
  title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
  option.add_child(title)
  var button:=action_button(GameLocale.text("[Selected]") if key==personal_cover else GameLocale.text("Choose"),choose_cover.bind(key))
  button.name="CoverChoice_"+String(key)
  if key==personal_cover:UiTheme.primary(button)
  option.add_child(button)
 if seen.is_empty():
  var empty:=text_label(GameLocale.text("Add cards to your deck before choosing cover art."),18)
  empty.custom_minimum_size.x=540
  empty.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
  grid.add_child(empty)
 var footer:=HBoxContainer.new()
 page.add_child(footer)
 var note:=text_label(message,16)
 note.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
 note.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 footer.add_child(note)
 var save:=action_button(GameLocale.text("Confirm cover"),save_personalization)
 UiTheme.primary(save)
 footer.add_child(save)

func return_to_edit() -> void:
 screen="edit"
 message=GameLocale.text("Keep editing the deck. Save to confirm your changes.")
 render()

func save_personalization() -> bool:
 draft_cover=personal_cover
 return_to_edit()
 return true

func show_full_collection() -> void:
 screen="collection"
 clear_collection_filters()

func render_full_collection(page: VBoxContainer) -> void:
 if collection_return_to_menu:
  library_title(page,GameLocale.text("CARD COLLECTION"),GameLocale.text("Back to main menu"),func():closed.emit())
 else:
  library_title(page,GameLocale.text("CARD COLLECTION"),GameLocale.text("My Decks"),show_library)
 var keys:=collection_keys()
 var count:=Match.CARD_DATA.values().filter(func(data):return data.collectible).size()
 var note:=text_label(GameLocale.text("%d of %d cards · Drag to browse. Right-click to view the art.") % [keys.size(),count],17)
 note.modulate=Color("9eb3c6")
 page.add_child(note)
 build_collection_filters(page)
 var costs:=HBoxContainer.new()
 costs.add_theme_constant_override("separation",8)
 page.add_child(costs)
 costs.add_child(text_label("Mana",16))
 for cost in range(-1,8):
  var button:=action_button(GameLocale.text("All") if cost<0 else "7+" if cost==7 else str(cost),filter_mana.bind(cost))
  button.toggle_mode=true
  button.button_pressed=cost==mana_filter
  costs.add_child(button)
 collection_scroll=ScrollContainer.new()
 collection_scroll.size_flags_vertical=Control.SIZE_EXPAND_FILL
 collection_scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
 page.add_child(collection_scroll)
 var grid:=GridContainer.new()
 grid.name="FullCollectionGrid"
 grid.columns=4
 grid.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 grid.add_theme_constant_override("h_separation",18)
 grid.add_theme_constant_override("v_separation",18)
 collection_scroll.add_child(grid)
 for key in keys:
  var frame:=PanelContainer.new()
  frame.name="CollectionCard_"+String(key)
  frame.size_flags_horizontal=Control.SIZE_EXPAND_FILL
  frame.add_theme_stylebox_override("panel",UiTheme.panel(Color("101e2c"),CardSkin.faction_color(Match.CARD_DATA[key].faction).darkened(0.3),6))
  grid.add_child(frame)
  var card=CardScene.instantiate()
  card.name="CollectionView_"+String(key)
  card.set_card(Match.CARD_DATA[key])
  card.custom_minimum_size=Vector2(214,286)
  card.resized.connect(func():card.custom_minimum_size.y=roundf(card.size.x*4.0/3.0))
  card.focus_mode=Control.FOCUS_ALL
  card.mouse_default_cursor_shape=Control.CURSOR_ARROW
  card.gui_input.connect(func(event):
   if event is InputEventKey and event.pressed and not event.echo and event.keycode in [KEY_ENTER,KEY_SPACE]:
    get_viewport().set_input_as_handled()
    show_collection_card(key))
  frame.add_child(card)
 if keys.is_empty():grid.add_child(text_label(GameLocale.text("No cards found. Change your filters or search."),18))
 collection_scroll.set_deferred("scroll_vertical",scroll_position)

func show_collection_card(key: String) -> void:
 if is_instance_valid(collection_dialog):collection_dialog.queue_free()
 collection_dialog=AcceptDialog.new()
 collection_dialog.name="CollectionCardDetails"
 collection_dialog.title=Match.CARD_DATA[key].display_title()
 var card=CardScene.instantiate()
 card.set_card(Match.CARD_DATA[key])
 card.custom_minimum_size=Vector2(390,520)
 collection_dialog.add_child(card)
 add_child(collection_dialog)
 collection_dialog.popup_centered(Vector2i(430,590))

