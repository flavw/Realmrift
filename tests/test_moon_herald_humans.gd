extends SceneTree
const Match=preload("res://scripts/match.gd")

func fresh(side: int):
 var m=Match.new()
 for p in m.players:
  p.board.clear()
  p.hand.clear()
  p.mana=10
 m.turn=side
 m.players[side].hand.assign(["moon_herald"])
 return m

func _initialize() -> void:
 call_deferred("verify")

func verify() -> void:
 var data: CardData=Match.CARD_DATA.moon_herald
 assert(not data.entry_human_only and data.entry_health_village_only)
 for locale in ["pt_BR","en"]:
  TranslationServer.set_locale(locale)
  assert(data.entry_summary().contains("Aldeia" if locale=="pt_BR" else "Village"))
  assert(not data.entry_prompt().contains("Humano") and not data.entry_prompt().contains("Human"))
 for side in [0,1]:
  var m=fresh(side)
  var wolf: Dictionary=m.spawn_unit(side,"wolf")
  var wolf_health: int=wolf.health
  var wolf_attack: int=wolf.attack
  m.spawn_unit(1-side,"squire")
  assert(m.entry_valid_targets(side,Match.CARDS.moon_herald)==[0])
  assert(not m.play(side,0,0,"",1-side))
  assert(m.play(side,0,0) and wolf.attack==wolf_attack+1 and wolf.health==wolf_health and wolf.max_health==wolf_health)
  assert(m.last_action.buff_health==0)
  m=fresh(side)
  var hawk: Dictionary=m.spawn_unit(side,"messenger_hawk")
  var hawk_health: int=hawk.health
  var hawk_attack: int=hawk.attack
  assert(m.play(side,0,0) and hawk.attack==hawk_attack+1 and hawk.health==hawk_health+1 and hawk.max_health==hawk_health+1)
  assert(m.last_action.buff_health==1)
  m=fresh(side)
  assert(m.play(side,0) and m.players[side].board.size()==1 and not m.last_action.has("buff_target"))
 var ai=fresh(1)
 ai.players[1].mana=2
 var ai_wolf: Dictionary=ai.spawn_unit(1,"wolf")
 var ai_wolf_health: int=ai_wolf.health
 var ai_wolf_attack: int=ai_wolf.attack
 assert(ai.ai_step() and ai_wolf.attack==ai_wolf_attack+1 and ai_wolf.health==ai_wolf_health)
 print("OK: Chamado bilíngue, alvos aliados, bônus por facção, entrada sem alvo e IA.")
 quit()
