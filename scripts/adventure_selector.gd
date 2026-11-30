extends Control
const State=preload("res://scripts/adventure_state.gd")
const Save=preload("res://scripts/adventure_save.gd")
const Profile=preload("res://scripts/adventure_profile.gd")
var profile

func _ready() -> void:
 theme=preload("res://scripts/ui_theme.gd").build()
 preload("res://scripts/game_music.gd").ensure(get_tree()).play_adventure()
 if State.current==null:State.current=Save.load_run()
 profile=State.current.profile if State.current!=null and State.current.profile!=null else Profile.new()
 render()

func render() -> void:
 for child in get_children():remove_child(child);child.queue_free()
 var background:=ColorRect.new();background.color=Color("0d1923");background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(background)
 var center:=CenterContainer.new();center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT);add_child(center)
 var column:=VBoxContainer.new();column.custom_minimum_size.x=1120;column.add_theme_constant_override("separation",18);center.add_child(column)
 var title:=Label.new();title.text=GameLocale.text("Escolha sua aventura");title.add_theme_font_size_override("font_size",30);column.add_child(title)
 var tiles:=HBoxContainer.new();tiles.add_theme_constant_override("separation",20);column.add_child(tiles)
 for id in State.ADVENTURES:add_adventure_tile(tiles,id)
 if not Save.last_error.is_empty():
  var error:=Label.new();error.text=Save.last_error;column.add_child(error)
 add_button(column,GameLocale.text("Voltar ao menu inicial"),func():get_tree().change_scene_to_file("res://start_menu.tscn"),"BackToMenu")

func add_adventure_tile(tiles: HBoxContainer,id: String) -> void:
 var definition: Dictionary=State.ADVENTURES[id]
 var tile:=PanelContainer.new();tile.size_flags_horizontal=Control.SIZE_EXPAND_FILL;tile.add_theme_stylebox_override("panel",preload("res://scripts/ui_theme.gd").panel(Color("132733"),Color("b69962"),16));tiles.add_child(tile)
 var content:=VBoxContainer.new();content.add_theme_constant_override("separation",14);tile.add_child(content)
 var art:=TextureRect.new();art.name="AdventureSelectionArtwork" if id==State.DEFAULT_ADVENTURE else "WastesSelectionArtwork";art.texture=load(definition.art);art.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;art.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_COVERED;art.custom_minimum_size=Vector2(510,300);content.add_child(art)
 var heading:=Label.new();heading.text=GameLocale.text(definition.title);heading.add_theme_font_size_override("font_size",30);content.add_child(heading)
 var description:=Label.new();description.text=GameLocale.text(definition.description);description.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;description.custom_minimum_size.x=510;content.add_child(description)
 var filler:=Control.new();filler.size_flags_vertical=Control.SIZE_EXPAND_FILL;content.add_child(filler)
 var current=State.current
 if current!=null and current.adventure_id==id:
  var count: int=current.current_stage_count()
  var status:=Label.new();status.text=GameLocale.text("Expedição salva · etapa %d/%d · %d cartas · %d XP acumulado") % [mini(current.step+1,count),count,current.deck.size(),current.pending_xp];status.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART;content.add_child(status)
  if current.phase not in ["victory","defeat","abandoned"] or current.xp_animation_pending or not current.xp_settled:
   add_button(content,GameLocale.text("Ver resultado") if current.phase in ["victory","defeat","abandoned"] else GameLocale.text("Continuar expedição"),continue_run,"ContinueExpedition")
  if current.phase not in ["victory","defeat","abandoned"]:
   var abandon:=add_button(content,GameLocale.text("Abandonar expedição"),confirm_abandon,"AbandonExpedition")
   abandon.icon=preload("res://assets/ui/adventure-abandon.svg")
   abandon.expand_icon=true
   abandon.add_theme_constant_override("icon_max_width",26)
 add_button(content,GameLocale.text("Iniciar nova expedição"),new_run.bind(id),"NewExpedition" if id==State.DEFAULT_ADVENTURE else "NewWastesExpedition")

func add_button(parent: Node,value: String,callback: Callable,node_name: String) -> Button:
 var button:=Button.new();button.name=node_name;button.text=value;button.custom_minimum_size.y=54;button.pressed.connect(callback);parent.add_child(button)
 return button

func continue_run() -> void:
 if State.current==null:return
 var run=State.current
 run.in_combat=run.phase=="combat"
 get_tree().change_scene_to_file("res://main.tscn" if run.in_combat else "res://adventure.tscn")

func new_run(id: String=State.DEFAULT_ADVENTURE) -> void:
 if State.current!=null and State.current.phase not in ["victory","defeat","abandoned"]:
  confirm_abandon(true)
  return
 if State.current!=null and (State.current.xp_animation_pending or not State.current.xp_settled):continue_run();return
 State.current=State.new(profile,id);State.current.save_checkpoint()
 get_tree().change_scene_to_file("res://adventure.tscn")

func confirm_abandon(start_new: bool=false) -> void:
 var dialog:=ConfirmationDialog.new();dialog.name="ConfirmAbandon";dialog.title=GameLocale.text("Abandonar expedição?");dialog.dialog_text=GameLocale.text("Você receberá os %d XP acumulados e encerrará esta expedição.") % State.current.pending_xp;add_child(dialog)
 dialog.confirmed.connect(func():
  dialog.queue_free()
  if State.current.abandon():
   State.current.save_checkpoint()
   if start_new:continue_run()
   else:get_tree().change_scene_to_file("res://adventure.tscn"))
 dialog.canceled.connect(dialog.queue_free);dialog.popup_centered()
