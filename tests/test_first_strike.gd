extends SceneTree

const Match=preload("res://scripts/match.gd")
const FOX="wastes_fox_duelist"
const SPEARMAN="vanguard_spearman"

func _initialize() -> void:call_deferred("verify")

func verify() -> void:
 var card: CardData=Match.CARD_DATA[FOX]
 assert(card.collectible and card.faction==CardData.Faction.WASTES and card.first_strike)
 assert(card.attack==3 and card.health==1)
 assert(card.ability_entries().any(func(entry):return entry.name=="Iniciativa"))
 assert(preload("res://scripts/card_skin.gd").texture("first-strike-icon")!=null)

 var duel=Match.new([],[],0,false)
 var fox: Dictionary=duel.spawn_unit(0,FOX)
 var enemy: Dictionary=duel.spawn_unit(1,"squire")
 fox.ready=true
 enemy.merge({"attack":3,"health":2,"armor":0,"envenom":1,"bleed":1},true)
 var forecast: Dictionary=duel.attack_forecast(0,0,0)
 assert(forecast.target_dies and not forecast.attacker_dies and forecast.received==0 and forecast.bleeding==0)
 assert(duel.act(0,0,0))
 assert(duel.players[1].board.is_empty() and fox.health==1 and fox.poison==0 and fox.get("bleeding",0)==0)

 enemy=duel.spawn_unit(1,"squire")
 fox.ready=true
 enemy.merge({"attack":1,"health":4,"armor":1,"vigor":true},true)
 forecast=duel.attack_forecast(0,0,0)
 assert(forecast.damage==2 and forecast.received==2 and forecast.attacker_dies and not forecast.target_dies)
 assert(duel.act(0,0,0))
 assert(duel.last_action.received==forecast.received and enemy.health==2 and duel.players[0].board.is_empty())

 fox=duel.spawn_unit(0,FOX)
 enemy.attack=2;enemy.armor=0
 enemy.ready=true;duel.turn=1
 forecast=duel.attack_forecast(1,0,0)
 assert(forecast.target_dies and forecast.attacker_dies and forecast.received==3)
 assert(duel.act(1,0,0))
 assert(duel.players[0].board.is_empty() and duel.players[1].board.is_empty())

 var regular: Dictionary=duel.spawn_unit(1,"squire")
 regular.merge({"attack":2,"health":4,"armor":0,"ready":true},true)
 var vigorous: Dictionary=duel.spawn_unit(0,"squire")
 vigorous.merge({"attack":1,"health":3,"armor":0,"vigor":true},true)
 forecast=duel.attack_forecast(1,0,0)
 assert(forecast.received==3 and duel.act(1,0,0) and duel.last_action.received==3)
 assert(regular.health==1 and vigorous.health==1)

 verify_first_counter()
 print("OK: Iniciativa e Prontidão, Armadura, Vigor, previsão e ataques simultâneos.")
 quit()

func verify_first_counter() -> void:
 var card: CardData=Match.CARD_DATA[SPEARMAN]
 assert(card.first_counter and card.faction==CardData.Faction.WARRIOR and card.is_human())
 assert(card.ability_entries().any(func(entry):return entry.name=="Prontidão"))
 assert(preload("res://scripts/card_skin.gd").texture("first-counter-icon")!=null)
 var duel=Match.new([],[],0,false)
 var attacker: Dictionary=duel.spawn_unit(0,"squire")
 var guard: Dictionary=duel.spawn_unit(1,SPEARMAN)
 attacker.merge({"ready":true,"attack":5,"health":2,"armor":0,"envenom":1,"bleed":1,"trample":true},true)
 var forecast: Dictionary=duel.attack_forecast(0,0,0)
 assert(forecast.attack_stopped and forecast.damage==0 and forecast.castle_damage==0 and forecast.received==2)
 assert(duel.act(0,0,0) and duel.last_action.attack_stopped and guard.health==3)
 assert(guard.poison==0 and guard.get("bleeding",0)==0 and duel.players[1].hp==20)

 attacker=duel.spawn_unit(0,"squire")
 attacker.merge({"ready":true,"attack":1,"health":4,"armor":1,"vigor":true},true)
 forecast=duel.attack_forecast(0,0,0)
 assert(forecast.defender_first and forecast.damage==3 and forecast.received==1)
 assert(duel.act(0,0,0) and attacker.health==3 and duel.players[1].board.is_empty())

 duel.players[0].board.clear()
 var fox: Dictionary=duel.spawn_unit(0,FOX)
 guard=duel.spawn_unit(1,SPEARMAN)
 fox.ready=true
 forecast=duel.attack_forecast(0,0,0)
 assert(not forecast.defender_first and not forecast.attack_stopped and forecast.target_dies and forecast.attacker_dies)
 assert(duel.act(0,0,0) and duel.players[0].board.is_empty() and duel.players[1].board.is_empty())

 guard=duel.spawn_unit(0,SPEARMAN)
 var defender: Dictionary=duel.spawn_unit(1,"squire")
 guard.ready=true
 defender.merge({"attack":3,"health":2,"armor":0},true)
 assert(duel.act(0,0,0) and duel.players[0].board.is_empty() and duel.players[1].board.is_empty())

 var caster: Dictionary=duel.spawn_unit(0,"mage")
 guard=duel.spawn_unit(1,SPEARMAN)
 caster.ready=true
 duel.players[0].mana=10
 forecast=duel.attack_forecast(0,0,0,true)
 assert(forecast.received==0 and duel.act(0,0,0,true) and not duel.last_action.has("defender_first"))
