extends SceneTree

const Match=preload("res://scripts/match.gd")
const DEVOTEE="rune_devotee"
const GHOUL="rune_ghoul"

func _initialize() -> void:call_deferred("verify")

func verify() -> void:
 var card: CardData=Match.CARD_DATA[DEVOTEE]
 var token: CardData=Match.CARD_DATA[GHOUL]
 assert(card.is_human() and card.collectible and card.death_summon_key==GHOUL)
 assert(not token.collectible and token.ephemeral and token.creature_type==CardData.CreatureType.UNDEAD)
 assert(card.artwork!=null and token.artwork!=null and card.artwork!=token.artwork)
 var entries:=card.ability_entries()
 assert(entries.any(func(entry):return entry.name=="Último Rito" and "3/1" in entry.description))
 var card_view=load("res://card_model.tscn").instantiate()
 card_view.card_data=card
 root.add_child(card_view)
 assert(card_view.find_child("RuleText",true,false).text.contains("Carniçal Rúnico"))

 var duel=Match.new([],[],0,false)
 var attacker: Dictionary=duel.spawn_unit(0,"squire")
 attacker.merge({"attack":3,"health":5,"ready":true,"armor":0},true)
 for i in range(Match.MAX_BOARD):
  duel.spawn_unit(1,DEVOTEE if i==2 else "restless_skeleton")
 var dead: Dictionary=duel.players[1].board[2]
 dead.poison=2
 assert(duel.act(0,0,2))
 var ghoul: Dictionary=duel.players[1].board[2]
 assert(duel.players[1].board.size()==Match.MAX_BOARD and duel.human_deaths[1]==1)
 assert(ghoul.key==GHOUL and ghoul.id!=dead.id and ghoul.attack==3 and ghoul.health==1)
 assert(ghoul.poison==0 and not ghoul.ready and duel.last_action.dead.has({"side":1,"id":dead.id}))
 attacker.ready=true
 attacker.attack=1
 ghoul.armor=1
 assert(duel.act(0,0,2))
 assert(duel.players[1].board.size()==Match.MAX_BOARD-1 and duel.human_deaths[1]==1)
 assert(not duel.players[1].board.any(func(unit):return unit.key==GHOUL))

 duel=Match.new([],[],0,false)
 var caster: Dictionary=duel.spawn_unit(0,"mage")
 caster.ready=true
 caster.magic_damage=3
 duel.players[0].mana=10
 duel.spawn_unit(1,DEVOTEE)
 assert(duel.act(0,0,0,true) and duel.players[1].board.front().key==GHOUL)
 print("OK: Último Rito em combate e magia, mesma posição e fim do Carniçal Efêmero.")
 quit()
