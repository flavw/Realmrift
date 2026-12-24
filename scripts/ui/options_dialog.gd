extends AcceptDialog

signal solo_board_changed
signal language_changed
const GameDisplaySettings=preload("res://scripts/core/game_display.gd")
const BattleBoard=preload("res://scripts/ui/board.gd")
const UiTheme=preload("res://scripts/ui/ui_theme.gd")


var music: Node
var rules_action: Callable
var content: VBoxContainer

func configure(audio: Node,rules: Callable) -> void:
 music=audio
 rules_action=rules
 name="OptionsDialog"
 refresh_content()

func refresh_content() -> void:
 title=GameLocale.text("Opções")
 ok_button_text=GameLocale.text("Fechar")
 if is_instance_valid(content):
  remove_child(content)
  content.queue_free()
 content=VBoxContainer.new()
 content.custom_minimum_size=Vector2(548,396)
 content.add_theme_constant_override("separation",14)
 add_child(content)
 var music_slider:=add_slider(content,GameLocale.text("Música"),"MusicVolume",music.music_volume)
 music_slider.value_changed.connect(func(value):music.set_music_volume(value/100.0))
 var effects_slider:=add_slider(content,GameLocale.text("Efeitos sonoros"),"EffectsVolume",music.effects_volume)
 effects_slider.value_changed.connect(func(value):music.set_effects_volume(value/100.0))
 content.add_child(UiTheme.gold_divider(0.35))
 add_language_selector()
 add_board_selector(content)
 content.add_child(UiTheme.gold_divider(0.35))
 var display:=Button.new()
 display.name="DisplayMode"
 display.add_to_group("display_mode_buttons")
 display.text=display_text()
 display.custom_minimum_size.y=46
 display.pressed.connect(func():
  GameDisplaySettings.toggle(get_tree().root)
  display.text=display_text())
 content.add_child(display)
 var rules_button:=Button.new()
 rules_button.name="OptionsRules"
 rules_button.text=GameLocale.text("Regras")
 rules_button.custom_minimum_size.y=46
 rules_button.pressed.connect(func():hide();rules_action.call())
 content.add_child(rules_button)

func add_language_selector() -> void:
 var row:=HBoxContainer.new()
 row.add_theme_constant_override("separation",12)
 content.add_child(row)
 var caption:=Label.new()
 caption.text=GameLocale.text("Idioma")
 row.add_child(caption)
 var selector:=OptionButton.new()
 selector.name="LanguageSelector"
 selector.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 selector.custom_minimum_size.y=44
 row.add_child(selector)
 var choices: Array[String]=[GameLocale.text("Automático (sistema)"),"English","Português (Brasil)"]
 var preference:=GameLocale.preference()
 for i in range(GameLocale.SUPPORTED.size()):
  selector.add_item(choices[i])
  selector.set_item_metadata(i,GameLocale.SUPPORTED[i])
  if preference==GameLocale.SUPPORTED[i]:selector.select(i)
 selector.item_selected.connect(func(index: int):
  var before:=TranslationServer.get_locale()
  var value:=String(selector.get_item_metadata(index))
  if GameLocale.set_preference(value)!=OK:
   selector.select(GameLocale.SUPPORTED.find(GameLocale.preference()))
   selector.tooltip_text=GameLocale.text("Não foi possível salvar o idioma escolhido.")
   return
  selector.tooltip_text=""
  if before!=TranslationServer.get_locale():
   refresh_content.call_deferred()
   language_changed.emit())

func add_board_selector(parent: VBoxContainer) -> void:
 var row:=HBoxContainer.new()
 row.add_theme_constant_override("separation",12)
 parent.add_child(row)
 var caption:=Label.new()
 caption.text=GameLocale.text("Tabuleiro · Jogar Solo")
 row.add_child(caption)
 var selector:=OptionButton.new()
 selector.name="SoloBoardSelector"
 selector.custom_minimum_size.y=44
 selector.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 selector.add_item(GameLocale.text("Aleatório"))
 selector.set_item_metadata(0,BattleBoard.RANDOM)
 var preference:=BattleBoard.solo_preference()
 for id in BattleBoard.BACKGROUNDS:
  selector.add_item(GameLocale.text(BattleBoard.BACKGROUNDS[id].title))
  var index:=selector.item_count-1
  selector.set_item_metadata(index,id)
  if id==preference:selector.select(index)
 row.add_child(selector)
 selector.item_selected.connect(func(index: int):
  if BattleBoard.set_solo_preference(String(selector.get_item_metadata(index)))==OK:
   solo_board_changed.emit()
  else:selector.tooltip_text=GameLocale.text("Não foi possível salvar o tabuleiro escolhido."))

func add_slider(parent: VBoxContainer,caption: String,node_name: String,initial: float) -> HSlider:
 var row:=HBoxContainer.new()
 row.add_theme_constant_override("separation",12)
 parent.add_child(row)
 var label:=Label.new()
 label.text=caption
 label.custom_minimum_size.x=150
 row.add_child(label)
 var slider:=HSlider.new()
 slider.name=node_name
 slider.min_value=0;slider.max_value=100;slider.step=1;slider.value=roundi(initial*100)
 slider.size_flags_horizontal=Control.SIZE_EXPAND_FILL
 slider.custom_minimum_size=Vector2(250,40)
 row.add_child(slider)
 var amount:=Label.new()
 amount.text="%d%%" % int(slider.value)
 amount.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
 amount.add_theme_stylebox_override("normal",UiTheme.pill(Color("091420"),Color("6f5d3c"),8,3,6))
 amount.add_theme_color_override("font_color",Color("f0dfb8"))
 amount.custom_minimum_size.x=64
 row.add_child(amount)
 slider.value_changed.connect(func(value):amount.text="%d%%" % int(value))
 return slider

func display_text() -> String:
 return GameLocale.text("Modo janela · F11") if GameDisplaySettings.is_fullscreen(get_tree().root) else GameLocale.text("Tela cheia · F11")
