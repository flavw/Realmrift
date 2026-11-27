extends SceneTree
const Match=preload("res://scripts/match.gd")
const Store=preload("res://scripts/deck_store.gd")
func _initialize():
 var card: CardData=Match.CARD_DATA.gallant_farmer
 assert(card.title=="Fazendeiro Galante" and card.cost==4 and card.attack==3 and card.health==4 and card.rural_pride==1 and card.faction==CardData.Faction.VILLAGER and card.creature_type==CardData.CreatureType.HUMAN)
 assert(card.artwork!=null and Store.accepts_base(CardData.Faction.VILLAGER,["gallant_farmer"]))
 for side in [0,1]:
  var m=Match.new();for p in m.players:p.board.clear();p.hand.clear();p.mana=10
  m.turn=side;var farmer=m.spawn_unit(side,"gallant_farmer");m.begin_turn()
  assert(farmer.attack==4 and farmer.health==4)
  m.begin_turn();assert(farmer.attack==5)
  var foreign=m.spawn_unit(side,"mage");m.begin_turn();assert(farmer.attack==5)
  m.players[side].board.erase(foreign);m.begin_turn();assert(farmer.attack==6)
  var bento: CardData=Match.CARD_DATA.bento_farmer
  assert(bento.title=="Bento, o Camponês" and bento.attack==4 and bento.health==4)
  assert(bento.legendary and bento.cost==5 and bento.rural_pride==0 and bento.armor==1 and bento.artwork!=null)
  assert(bento.faction==CardData.Faction.VILLAGER and not bento.entry_needs_target())
  m.spawn_unit(side,"mage");m.spawn_unit(side,"warrior")
  var strongest=m.spawn_unit(1-side,"warrior");strongest.attack=9;strongest.armor=10
  var rival=m.spawn_unit(1-side,"mage");rival.attack=9
  m.players[side].hand=["bento_farmer"];m.players[side].mana=10
  assert(m.play(side,0) and m.players[1-side].board==[rival])
  assert(m.players[side].board.size()==3 and farmer in m.players[side].board and m.last_action.dead.size()==2)
  m.players[side].board=[farmer]
  m.players[side].hand=["bento_farmer"];m.players[side].mana=10
  assert(m.play(side,0) and m.players[side].board.size()==2 and m.players[1-side].board.is_empty())
  var peasant: Dictionary=m.players[side].board.back()
  assert(Match.damage(peasant,2)==1 and peasant.health==3)
 for encounter in ["mimic","black_dragon"]:
  var m=Match.new([],[],0,false,{"enabled":true,"encounter":encounter})
  var boss: Dictionary=m.players[1].board[0]
  assert(boss.id==m.creature_boss_id)
  var boss_health: int=boss.health
  var minion:=m.spawn_unit(1,"mage")
  m.players[0].hand=["bento_farmer","bento_farmer"];m.players[0].mana=10
  assert(m.play(0,0) and m.last_action.dead==[{"side":1,"id":minion.id}])
  assert(m.play(0,0) and m.last_action.dead.is_empty())
  assert(m.players[1].board==[boss] and boss.health==boss_health)
 print("OK: Brio do Fazendeiro Galante, Armadura e Chamado de Bento em ambos os lados.")
 quit()
