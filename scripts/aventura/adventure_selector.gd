extends Control
const State=preload("res://scripts/aventura/adventure_state.gd")
const Save=preload("res://scripts/aventura/adventure_save.gd")
const Profile=preload("res://scripts/aventura/adventure_profile.gd")
const UiTheme=preload("res://scripts/ui/ui_theme.gd")
const TitleFont=preload("res://assets/fonts/title_font.tres")
var profile

func _ready() -> void:
 theme=preload("res://scripts/ui/ui_theme.gd").build()
 preload("res://scripts/core/game_music.gd").ensure(get_tree()).play_adventure()
 if State.current==null:State.current=Save.load_run()
 profile=State.current.profile if State.current!=null and State.current.profile!=null else Profile.new()
 render()

func render() -> void:
 for child in get_children():remove_child(child);child.queue_free()
 var background:=ColorRect.new();background.color=Color("08121c");background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(background)
 var center:=CenterContainer.new();center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(center)
 var column:=VBoxContainer.new();column.custom_minimum_size.x=1140;column.add_theme_constant_override("separation",16);center.add_child(column)
 var title:=Label.new();title.text=GameLocale.text("Escolha sua aventura");title.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER;title.add_theme_font_override("font",TitleFont);title.add_theme_font_size_override("font_size",34);title.add_theme_color_override("font_color",Color("f2dba4"));column.add_child(title)
 column.add_child(UiTheme.gold_divider(0.45))
 var tiles:=HBoxContainer.new();tiles.add_theme_constant_override("separation",20);column.add_child(tiles)
 for id in State.ADVENTURES:add_adventure_tile(tiles,id)
 if not Save.last_error.is_empty():
  var error:=Label.new();error.text=Save.last_error;column.add_child(error)
 add_button(column,GameLocale.text("Voltar ao menu inicial"),func():get_tree().change_scene_to_file("res://scenes/start_menu.tscn"),"BackToMenu")

func add_adventure_tile(tiles: HBoxContainer,id: String) -> void:
 var definition: Dictionary=State.ADVENTURES[id]
 var tile_style:=UiTheme.panel(Color("102230"),Color("c4a264"),18)
 tile_style.set_border_width_all(2)
 var tile:=PanelContainer.new();tile.size_flags_horizontal=Control.SIZE_EXPAND_FILL;tile.add_theme_stylebox_override("panel",tile_style);tiles.add_child(tile)
 var content:=VBoxContainer.new();content.add_theme_constant_override("separation",14);tile.add_child(content)
 var art_frame:=PanelContainer.new();art_frame.add_theme_stylebox_override("panel",UiTheme.panel(Color("071019"),Color("8c7244"),3));content.add_child(art_frame)
 var art:=TextureRect.new();art.name="AdventureSelectionArtwork" if id==State.DEFAULT_ADVENTURE else "WastesSelectionArtwork";art.texture=load(definition.art);art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED;art.custom_minimum_size=Vector2(510,296);art_frame.add_child(art)
 var heading:=Label.new();heading.text=GameLocale.text(definition.title);heading.add_theme_font_override("font",TitleFont);heading.add_theme_font_size_override("font_size",28);heading.add_theme_color_override("font_color",Color("f4dfb0"));content.add_child(heading)
 var description:=Label.new();description.text=GameLocale.text(definition.description);description.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;description.add_theme_color_override("font_color",Color("c7d8e6"));description.custom_minimum_size.x=510;content.add_child(description)
 var filler:=Control.new();filler.size_flags_vertical=Control.SIZE_EXPAND_FILL;content.add_child(filler)
 var current=State.current
 var has_active_here := false
 if current!=null and current.adventure_id==id:
  var count: int=current.current_stage_count()
  var status:=Label.new();status.text=GameLocale.text("Expedição salva · etapa %d/%d · %d cartas · %d XP acumulado") % [mini(current.step+1,count),count,current.deck.size(),current.pending_xp];status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
  status.add_theme_stylebox_override("normal",UiTheme.pill(Color("091724"),Color("7ab4d6"),10,6,7))
  status.add_theme_color_override("font_color",Color("bfe6ff"))
  content.add_child(status)
  if current.phase not in ["victory","defeat","abandoned"] or current.xp_animation_pending or not current.xp_settled:
   has_active_here = true
   var cont_btn:=add_button(content,GameLocale.text("Ver resultado") if current.phase in ["victory","defeat","abandoned"] else GameLocale.text("Continuar expedição"),continue_run,"ContinueExpedition")
   UiTheme.primary(cont_btn)
  if current.phase not in ["victory","defeat","abandoned"]:
   var abandon:=add_button(content,GameLocale.text("Abandonar expedição"),confirm_abandon,"AbandonExpedition")
   abandon.icon=preload("res://assets/ui/adventure-abandon.svg")
   abandon.expand_icon=true
   abandon.add_theme_constant_override("icon_max_width",26)
 var start_btn:=add_button(content,GameLocale.text("Iniciar nova expedição"),new_run.bind(id),"NewExpedition" if id==State.DEFAULT_ADVENTURE else "NewWastesExpedition")
 if not has_active_here:UiTheme.primary(start_btn)

func add_button(parent: Node,value: String,callback: Callable,node_name: String) -> Button:
 var button:=Button.new();button.name=node_name;button.text=value;button.custom_minimum_size.y=54;button.pressed.connect(callback);parent.add_child(button)
 return button

func continue_run() -> void:
 if State.current==null:return
 var run=State.current
 run.in_combat=run.phase=="combat"
 get_tree().change_scene_to_file("res://scenes/main.tscn" if run.in_combat else "res://scenes/adventure.tscn")

func new_run(id: String=State.DEFAULT_ADVENTURE) -> void:
 if State.current!=null and State.current.phase not in ["victory","defeat","abandoned"]:
  confirm_abandon(true)
  return
 if State.current!=null and (State.current.xp_animation_pending or not State.current.xp_settled):continue_run();return
 State.current=State.new(profile,id);State.current.save_checkpoint()
 get_tree().change_scene_to_file("res://scenes/adventure.tscn")

func confirm_abandon(start_new: bool=false) -> void:
 var dialog:=ConfirmationDialog.new();dialog.name="ConfirmAbandon";dialog.title=GameLocale.text("Abandonar expedição?");dialog.dialog_text=GameLocale.text("Você receberá os %d XP acumulados e encerrará esta expedição.") % State.current.pending_xp;add_child(dialog)
 dialog.confirmed.connect(func():
  dialog.queue_free()
  if State.current.abandon():
   State.current.save_checkpoint()
   if start_new:continue_run()
   else:get_tree().change_scene_to_file("res://scenes/adventure.tscn"))
 dialog.canceled.connect(dialog.queue_free);dialog.popup_centered()
