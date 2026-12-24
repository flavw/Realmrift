@tool
extends Control

signal inspect_requested(data: CardData, health: int, owner: Control)
signal inspect_closed(owner: Control)
signal activated
signal activation_rejected
const ArtViewer = preload("res://scripts/ui/art_viewer.gd")
const CardSkin = preload("res://scripts/ui/card_skin.gd")
@export var card_data: CardData:
 set(value):
  card_data = value
  refresh()
var current_health := -1
var available := false
var selected := false
var exhausted := false
var status_hovered := false
var vine_pulse: Tween

func _ready() -> void:
 mouse_entered.connect(func(): inspect_requested.emit(card_data, current_health, self))
 mouse_exited.connect(func(): inspect_closed.emit(self))
 mouse_entered.connect(func():status_hovered=true;refresh_exhaustion())
 mouse_exited.connect(func():status_hovered=false;refresh_exhaustion())
 resized.connect(layout_card)
 refresh()
 layout_card()
 if not Engine.is_editor_hint():
  if $Canvas.get_node_or_null("FieldDropShadow") == null:
   var sh := Panel.new()
   sh.name = "FieldDropShadow"
   sh.mouse_filter = Control.MOUSE_FILTER_IGNORE
   sh.position = Vector2(4, 7)
   sh.size = Vector2(196, 196)
   sh.show_behind_parent = true
   var sh_style := StyleBoxFlat.new()
   sh_style.bg_color = Color(0.0, 0.0, 0.0, 0.0)
   sh_style.shadow_color = Color(0.0, 0.0, 0.0, 0.56)
   sh_style.shadow_size = 10
   sh_style.set_corner_radius_all(12)
   sh.add_theme_stylebox_override("panel", sh_style)
   $Canvas.add_child(sh)
   $Canvas.move_child(sh, 0)
  var icon: Control = $Canvas/Exhausted
  icon.pivot_offset=icon.size*0.5
  if get_meta("attacked_this_turn",false):
   var pulse:=create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
   pulse.tween_property(icon,"rotation",0.12,0.7)
   pulse.parallel().tween_property(icon,"modulate:a",0.6,0.7)
   pulse.tween_property(icon,"rotation",-0.12,0.7)
   pulse.parallel().tween_property(icon,"modulate:a",1.0,0.7)
   return
  var base := icon.position
  var bob := create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
  bob.tween_property(icon, "position", base - Vector2(0, 6), 0.65)
  bob.parallel().tween_property(icon, "modulate:a", 0.55, 0.65)
  bob.tween_property(icon, "position", base, 0.65)
  bob.parallel().tween_property(icon, "modulate:a", 1.0, 0.65)

func layout_card() -> void:
 var factor := minf(size.x / 200.0, size.y / 200.0)
 $Canvas.scale = Vector2.ONE * factor
 $Canvas.position = (size - Vector2(200, 200) * factor) / 2.0

func refresh() -> void:
 if not is_node_ready() or not card_data:
  return
 # Keep the upper illustration (face) when cropping the portrait to a square.
 var art = card_data.artwork
 if art and not art is AtlasTexture and card_data.field_artwork_focus!=Vector2(0.5,0.5):
  var focused:=AtlasTexture.new()
  focused.atlas=art
  var dimensions:Vector2=art.get_size()
  var crop_size:=Vector2.ONE*minf(dimensions.x,dimensions.y)
  var origin:Vector2=(dimensions*card_data.field_artwork_focus-crop_size*0.5).clamp(Vector2.ZERO,dimensions-crop_size)
  focused.region=Rect2(origin,crop_size)
  focused.filter_clip=true
  art=focused
 if art is AtlasTexture and card_data.field_artwork_focus==Vector2(0.5,0.5):
  var crop := AtlasTexture.new()
  crop.atlas = art.atlas
  crop.region = art.region
  if card_data.faction != CardData.Faction.VILLAGER:
   crop.region.position.y += 35
   crop.region.size.y -= 35
  crop.region.size.y = minf(crop.region.size.y, crop.region.size.x * 0.82)
  crop.filter_clip = true
  art = crop
 $Canvas/Artwork.texture = art
 var attack: int = get_meta("attack",card_data.attack)
 var health: int = card_data.health if current_health<0 else current_health
 var stat_text := "%d/%d" % [attack,health]
 $Canvas/Stats.add_theme_font_size_override("font_size",25 if stat_text.length()<=3 else 19)
 $Canvas/Stats.set_values(attack,health,card_data.attack,card_data.health,int(get_meta("max_health",card_data.health)))
 var style := StyleBoxFlat.new()
 style.bg_color = Color("101822")
 style.draw_center = false
 var selection_kind: String=get_meta("selection_kind","")
 style.set_border_width_all(6 if selection_kind!="" else 3)
 style.border_color = Color("ffd36a") if selection_kind=="selected" else Color("72ead6") if selection_kind=="target" else CardSkin.faction_color(card_data.faction)
 if selection_kind!="":
  style.shadow_color=Color(1.0,0.72,0.18,0.65) if selection_kind=="selected" else Color(0.3,0.95,0.8,0.48)
  style.shadow_size=9
 style.set_corner_radius_all(10)
 style.draw_center=false
 $Canvas/Frame.z_index=1
 $Canvas/Frame.add_theme_stylebox_override("panel", style)
 var hidden: bool=get_meta("stealth_active",card_data.stealth)
 $Canvas/Artwork.modulate = Color(0.67,0.70,0.81) if hidden else Color.WHITE
 $Canvas/StealthFog.visible=hidden
 var ward_charges: int = int(get_meta("antimagic", card_data.antimagic))
 var ward_node: Control = $Canvas.get_node_or_null("AntimagicField") as Control
 if ward_charges > 0:
  if ward_node == null:
   ward_node = preload("res://scripts/vfx/antimagic_field.gd").new()
   ward_node.name = "AntimagicField"
   $Canvas.add_child(ward_node)
  ward_node.visible = true
 elif ward_node != null:
  ward_node.visible = false
 refresh_rooted_vines()
 $Canvas/Exhausted.texture = CardSkin.texture("attack-spent-icon" if get_meta("attacked_this_turn",false) else "tap-icon" if get_meta("exhausting_action_taken",false) else "exhausted-zzz")
 refresh_exhaustion()
 refresh_ability_icons(attack,health)
 preload("res://scripts/aventura/adventure_items.gd").decorate(self,card_data)

func refresh_rooted_vines() -> void:
 var vines: TextureRect=$Canvas/RootedVines
 vines.visible=get_meta("rooted",false)
 if Engine.is_editor_hint():return
 if not vines.visible:
  if vine_pulse and vine_pulse.is_valid():vine_pulse.kill()
  vines.scale=Vector2.ONE
  return
 if vine_pulse and vine_pulse.is_valid():return
 vines.pivot_offset=vines.size*0.5
 vine_pulse=create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
 vine_pulse.tween_property(vines,"scale",Vector2(0.98,1.025),0.70)
 vine_pulse.tween_property(vines,"scale",Vector2(1.025,0.985),0.68)
 vine_pulse.tween_property(vines,"scale",Vector2.ONE,0.55)

func refresh_exhaustion() -> void:
 var context: Dictionary=get_meta("ability_context",{})
 var own_turn: bool=context.get("side",-1)==context.get("turn",-1)
 $Canvas/Exhausted.visible=exhausted
 var cursed: bool = bool(get_meta("crypt_sentence", false))
 var curse_lbl: Label = $Canvas.get_node_or_null("CryptSentenceBadge") as Label
 if cursed:
  if curse_lbl == null:
   curse_lbl = Label.new()
   curse_lbl.name = "CryptSentenceBadge"
   curse_lbl.text = "Sentença"
   curse_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
   curse_lbl.add_theme_font_size_override("font_size", 15)
   curse_lbl.add_theme_color_override("font_color", Color("9ff0e8"))
   curse_lbl.add_theme_color_override("font_outline_color", Color("071518"))
   curse_lbl.add_theme_constant_override("outline_size", 4)
   curse_lbl.position = Vector2(10, 8)
   $Canvas.add_child(curse_lbl)
  curse_lbl.visible = true
  var chains_ov: Control = $Canvas.get_node_or_null("CryptChainOverlay") as Control
  if chains_ov == null:
   chains_ov = Control.new()
   chains_ov.name = "CryptChainOverlay"
   chains_ov.mouse_filter = Control.MOUSE_FILTER_IGNORE
   chains_ov.size = Vector2(200, 200)
   chains_ov.draw.connect(func():
    var teal := Color(0.46, 0.86, 0.84, 0.62)
    var core := Color(0.84, 1.0, 0.98, 0.72)
    for pair in [[Vector2(8, 192), Vector2(192, 8)], [Vector2(192, 192), Vector2(8, 8)]]:
     var a: Vector2 = pair[0]; var b: Vector2 = pair[1]
     var dir := (b - a).normalized()
     var dist := a.distance_to(b)
     var n := int(dist / 22.0)
     for i in range(n):
      var p := a + dir * (float(i) * 22.0 + 10.0)
      var perp := Vector2(-dir.y, dir.x) * (4.5 if i % 2 == 0 else 1.8)
      var lk := PackedVector2Array([p - dir * 7 + perp, p + dir * 7 + perp, p + dir * 7 - perp, p - dir * 7 - perp, p - dir * 7 + perp])
      chains_ov.draw_polyline(lk, teal, 3.2, true)
      chains_ov.draw_polyline(lk, core, 1.2, true)
   )
   $Canvas.add_child(chains_ov)
   chains_ov.queue_redraw()
  chains_ov.visible = true
 elif curse_lbl != null:
  curse_lbl.visible = false
  var co_hide: Control = $Canvas.get_node_or_null("CryptChainOverlay") as Control
  if co_hide != null: co_hide.visible = false

func refresh_ability_icons(attack: int, health: int) -> void:
 var holder: GridContainer=$Canvas/StatusIcons
 for child in holder.get_children():
  holder.remove_child(child)
  child.queue_free()
 var context: Dictionary=get_meta("ability_context",{})
 var block_value: int=int(get_meta("block",-1))
 var entries:=card_data.ability_entries(block_value,int(context.get("magic_bonus",0)),int(get_meta("armor",card_data.armor)),bool(get_meta("vigor",false)),int(get_meta("poison",0)),int(context.get("aura_attack",0)),int(get_meta("antimagic",card_data.antimagic)))
 if context.get("turn_flying",false) and not card_data.flying:
  entries.append({"name":GameLocale.text("Voo temporário"),"badge":"Flying","icon":"flying-icon","description":GameLocale.text("Ignora Bloqueio até o fim do turno.")})
 if context.get("granted_impulsive",false) and not card_data.impulsive:
  entries.append({"name":GameLocale.text("Impulsivo"),"badge":"Impulsive","icon":"impulsive-icon","description":GameLocale.text("Ataca automaticamente ao encerrar seu turno, se estiver apto.")})
 if context.get("turn_impulsive",false) and not card_data.impulsive and not context.get("granted_impulsive",false):
  entries.append({"name":GameLocale.text("Impulsivo temporário"),"badge":"Impulsive","icon":"impulsive-icon","description":GameLocale.text("Até o fim deste turno, ataca automaticamente ao encerrar o turno se estiver apto.")})
 if int(context.get("bleeding",0))>0:
  entries.append({"name":GameLocale.text("Sangramento %d") % int(context.bleeding),"badge":"Bleeding","icon":"bleed-icon","value":int(context.bleeding),"description":GameLocale.text("Após agir, perde vida igual ao Sangramento. Termina ao fim do turno do dono ou com Cura.")})
 entries=entries.filter(func(e):return e.has("badge") and e.badge not in ["Entry","Swift","AuraBonus"])
 for entry in entries:
  var badge:=HBoxContainer.new()
  badge.name=entry.badge
  badge.mouse_filter=Control.MOUSE_FILTER_IGNORE
  badge.add_theme_constant_override("separation",1)
  holder.add_child(badge)
  var icon:=TextureRect.new()
  icon.name="Icon"
  icon.texture=CardSkin.texture(entry.get("badge_icon",entry.get("icon","")))
  icon.custom_minimum_size=Vector2(23,23)
  icon.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
  icon.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
  icon.mouse_filter=Control.MOUSE_FILTER_IGNORE
  badge.add_child(icon)
  var value=entry.get("value","")
  if entry.badge=="Vigor":value=maxi(attack,health)
  var number:=Label.new()
  number.name="Value"
  number.text=str(value)
  number.mouse_filter=Control.MOUSE_FILTER_IGNORE
  number.add_theme_font_size_override("font_size",14)
  number.add_theme_color_override("font_color",Color("fff4da"))
  if entry.badge in ["Arcane","Necrotic"] and int(context.get("magic_bonus",0))>0:
   number.add_theme_color_override("font_color",Color("62efa3"))
  number.add_theme_color_override("font_outline_color",Color("060b13"))
  number.add_theme_constant_override("outline_size",3)
  badge.add_child(number)
  if entry.badge=="Armor" and int(value)!=card_data.armor:
   number.add_theme_color_override("font_color",Color("62efa3") if int(value)>card_data.armor else Color("ff7682"))
  var inactive: bool=entry.badge in ["Block","Antimagic"] and int(value)==0
  if entry.has("cost"):
   var enough_mana: bool=int(context.get("mana",entry.cost))>=int(entry.cost)
   inactive=not enough_mana or (entry.get("tap",false) and exhausted)
   if entry.badge=="Heal" and context.has("heal_target"):inactive=inactive or not context.heal_target
   if entry.badge=="QuickHeal":inactive=inactive or bool(context.get("quick_heal_used",false)) or not bool(context.get("quick_heal_target",true))
   if entry.badge in ["Arcane","Necrotic"] and context.has("magic_target"):inactive=inactive or not context.magic_target
   if entry.badge=="Fury":inactive=inactive or bool(context.get("fury_used",false))
  badge.modulate.a=0.45 if inactive else 1.0
  badge.set_meta("ability_name",entry.name)
  badge.set_meta("description",entry.description)
 # Keep the compact strip against the lower edge as the number of rows changes.
 var rows: int=ceili(entries.size()/3.0)
 holder.position.y=191-mini(rows,4)*26

func _gui_input(event: InputEvent) -> void:
 if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_RIGHT and card_data:
  accept_event()
  ArtViewer.open(self,card_data)
  return
 if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
  accept_event()
  if available:activated.emit()
  else:activation_rejected.emit()

func set_card(data: CardData, health: int, enabled: bool, highlighted: bool = false, modified_attack: int = -1, remaining_block: int = -1, is_exhausted: bool = false, remaining_armor: int = -1) -> void:
 current_health = health
 available = enabled
 selected = highlighted
 exhausted = is_exhausted
 set_meta("attack", data.attack if modified_attack < 0 else modified_attack)
 set_meta("block", remaining_block)
 set_meta("armor", data.armor if remaining_armor < 0 else remaining_armor)
 card_data = data

