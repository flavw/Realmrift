extends Control

const SETTINGS_PATH := "user://battlefield.cfg"
const RANDOM := "random"
const CLASSIC_BOARDS := ["classic","stone","forest"]
const BACKGROUNDS := {
 "classic":{"title":"Arena Clássica","art":"res://assets/ui/arena-background.webp"},
 "stone":{"title":"Arena de Pedra","art":"res://assets/ui/arena-stone.webp"},
 "forest":{"title":"Clareira da Floresta","art":"res://assets/ui/arena-forest.webp"},
 "village":{"title":"Pátio do Vale","art":"res://assets/ui/board-village.webp"},
 "wastes":{"title":"Ruínas dos Ermos","art":"res://assets/ui/board-wastes.webp"},
 "dragon":{"title":"Covil do Dragão Negro","art":"res://assets/ui/board-dragon.webp"},
 "king":{"title":"Tumba de Nádir","art":"res://assets/ui/board-king.webp"},
}
var background: Texture2D
var background_id := ""
var random:=RandomNumberGenerator.new()

func _ready() -> void:
 mouse_filter = Control.MOUSE_FILTER_IGNORE
 resized.connect(queue_redraw)
 random.randomize()

func choose_solo_background() -> void:
 var preference:=solo_preference()
 if preference==RANDOM:choose_random_background()
 else:set_background(preference)

func choose_random_background(pool: Array=[]) -> void:
 var choices:=BACKGROUNDS.keys() if pool.is_empty() else pool.duplicate()
 if choices.size()>1:choices.erase(background_id)
 set_background(choices[random.randi_range(0,choices.size()-1)])

func set_background(id: String) -> void:
 if not BACKGROUNDS.has(id) or id==background_id:return
 background_id=id
 background=load(BACKGROUNDS[id].art)
 queue_redraw()

static func solo_preference() -> String:
 var config:=ConfigFile.new()
 if config.load(SETTINGS_PATH)!=OK:return RANDOM
 var id: String=String(config.get_value("solo","board",RANDOM))
 return id if BACKGROUNDS.has(id) else RANDOM

static func set_solo_preference(id: String) -> Error:
 if id!=RANDOM and not BACKGROUNDS.has(id):return ERR_INVALID_PARAMETER
 var config:=ConfigFile.new()
 config.set_value("solo","board",id)
 return config.save(SETTINGS_PATH)

func _draw() -> void:
 draw_rect(Rect2(Vector2.ZERO, size), Color("101c2b"))
 if background:
  var texture_size := background.get_size()
  var factor := maxf(size.x / texture_size.x, size.y / texture_size.y)
  var rendered := texture_size * factor
  draw_texture_rect(background, Rect2((size - rendered) * 0.5, rendered), false)
  draw_rect(Rect2(Vector2.ZERO, size), Color(0.015, 0.025, 0.055, 0.42 if background_id in CLASSIC_BOARDS else 0.22))
 if background_id not in CLASSIC_BOARDS:return
 # Stone tiles, kept subtle so the cards remain readable.
 for y in range(0, int(size.y), 140):
  var offset := 35 if (y / 70) % 2 else 0
  for x in range(-70 + offset, int(size.x), 280):
   draw_rect(Rect2(x + 2, y + 2, 276, 136), Color(0.12, 0.17, 0.23, 0.1), false, 1)
 var center := size * Vector2(0.5, 0.43)
 draw_circle(center, 72, Color(0.17, 0.3, 0.45, 0.2))
 draw_arc(center, 76, 0, TAU, 64, Color(0.65, 0.52, 0.27, 0.3), 2)
 draw_line(Vector2(size.x * 0.12, center.y), Vector2(size.x * 0.34, center.y), Color(0.7, 0.58, 0.33, 0.22), 1)
 draw_line(Vector2(size.x * 0.66, center.y), Vector2(size.x * 0.88, center.y), Color(0.7, 0.58, 0.33, 0.22), 1)

