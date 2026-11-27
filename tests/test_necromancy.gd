extends SceneTree
const Match=preload("res://scripts/match.gd")
const Store=preload("res://scripts/deck_store.gd")
func _initialize() -> void:call_deferred("verify")
func fresh():
 var m=Match.new()
 for p in m.players:
  p.board.clear();p.hand.clear();p.mana=10;p.hp=20
 return m
func summon_necro(m,side: int=0) -> void:
 m.turn=side;m.players[side].mana=10;m.players[side].hand=["necromancer_summoner"]
 assert(m.play(side,0))
func verify() -> void:
 var necro: CardData=Match.CARD_DATA.necromancer_summoner
 assert(necro.is_human() and not necro.has_creature_type(CardData.CreatureType.MONSTER) and necro.faction==7)
 assert(Match.CARD_DATA.zombie_helper.creature_type==CardData.CreatureType.UNDEAD)
 assert(Match.CARD_DATA.summoned_ghoul.creature_type==CardData.CreatureType.UNDEAD)
 assert(not Match.CARD_DATA.summoned_ghoul.collectible)
 assert(Store.accepts_base(7,["necromancer_summoner","zombie_helper"]))
 assert(not Store.accepts_base(7,["farmer","necromancer_summoner"]))
 assert(not Store.accepts_base(2,["summoned_ghoul"]))
 assert(not Match.can_add_faction([],"summoned_ghoul"))
 var deck=Match.default_deck(5)
 assert(deck.count("necromancer_summoner")==0)
 assert(Match.valid_deck(deck))
 var m=fresh();summon_necro(m)
 assert(m.players[0].board.size()==1) # No Human has died.
 var friendly=m.spawn_unit(0,"farmer");friendly.health=0;m.remove_dead()
 assert(m.human_deaths==[1,0]);summon_necro(m)
 assert(m.players[0].board.size()==3 and m.players[0].board.back().key=="summoned_ghoul")
 m=fresh()
 var caster=m.spawn_unit(0,"mage");caster.ready=true
 var victim=m.spawn_unit(1,"farmer");victim.health=1
 assert(m.act(0,0,0,true) and m.human_deaths[1]==1)
 m.remove_dead();assert(m.human_deaths[1]==1) # Count each death only once.
 summon_necro(m)
 assert(m.players[0].board.size()==3)
 var ghoul=m.players[0].board[2]
 assert(ghoul.key=="summoned_ghoul" and ghoul.attack==3 and ghoul.health==2 and not ghoul.ready)
 assert(m.last_action.spawned.size()==1)
 # Human death to poison also unlocks the condition, regardless of whose turn.
 m=fresh();victim=m.spawn_unit(1,"farmer");victim.health=1;victim.poison=1;m.resolve_poison(1)
 assert(m.human_deaths[1]==1);summon_necro(m)
 assert(m.players[0].board.size()==2)
 # A dead Beast does not unlock it; history persists after the body leaves.
 m=fresh();victim=m.spawn_unit(1,"wolf");victim.health=0;m.remove_dead();summon_necro(m)
 assert(m.human_deaths[1]==0 and m.players[0].board.size()==1)
 # Necromancer's own death counts as a Human death.
 m=fresh();victim=m.spawn_unit(1,"necromancer_summoner");victim.health=0;m.remove_dead()
 assert(m.human_deaths[1]==1)
 for i in range(5):m.spawn_unit(0,"wolf")
 summon_necro(m)
 assert(m.players[0].board.size()==6 and not m.last_action.has("spawned"))
 var apostle: CardData=Match.CARD_DATA.silas_undead_apostle
 assert(apostle.artwork!=null and apostle.legendary and apostle.attack==2 and apostle.health==5)
 var zombie_arts: Array=[Match.CARD_DATA.crypt_zombie.artwork]
 for key in ["silas_ally_zombie","silas_enemy_zombie"]:
  var token: CardData=Match.CARD_DATA[key]
  assert(not token.collectible and token.has_creature_type(CardData.CreatureType.UNDEAD))
  assert(token.artwork!=null and token.artwork not in zombie_arts)
  zombie_arts.append(token.artwork)
 for side in [0,1]:
  var battle=fresh();battle.turn=side
  var allied_undead=battle.spawn_unit(side,"zombie_helper")
  var convert=battle.spawn_unit(side,"mage");convert.poison=2;convert.ready=true
  assert(convert.magic_damage>0)
  var enemy_undead=battle.spawn_unit(1-side,"crypt_zombie")
  enemy_undead.attack=12
  for i in range(5):
   var soldier: Dictionary=battle.spawn_unit(1-side,"warrior")
   if i in [1,3]:soldier.turn_attack=4
  var own: Dictionary=battle.players[side]
  var opposing: Dictionary=battle.players[1-side]
  var original_enemies: Array=opposing.board.duplicate()
  own.hand=["silas_undead_apostle"]
  assert(not battle.can_play(side,0,0) and battle.play(side,0,1))
  var zombie: Dictionary=own.board[1]
  assert(zombie.key=="silas_ally_zombie" and zombie.attack==2 and zombie.health==2 and zombie.poison==0 and not zombie.ready)
  assert(zombie.magic_damage==0 and battle.card_for_unit(zombie).ability_entries().is_empty())
  assert(Match.physical_attack(zombie)==3 and allied_undead.aura_attack==1 and own.board.back().aura_attack==0)
  assert(opposing.board.size()==6 and is_same(opposing.board[0],enemy_undead) and enemy_undead.aura_attack==0)
  var converted: Array=opposing.board.filter(func(unit):return unit not in original_enemies)
  assert(converted.size()==1 and converted[0].key=="silas_enemy_zombie" and Match.physical_attack(converted[0])==2)
  assert(is_same(opposing.board[2],converted[0]) and is_same(opposing.board[4],original_enemies[4]))
  assert(converted[0].armor==0 and battle.card_for_unit(converted[0]).ability_entries().is_empty())
  assert(battle.human_deaths==[0,0] and battle.last_action.dead.is_empty())
  own.board.back().health=0;battle.remove_dead();battle.refresh_auras()
  assert(Match.physical_attack(zombie)==2 and allied_undead.aura_attack==0)
 m=fresh();m.players[0].hand=["silas_undead_apostle"]
 m.spawn_unit(1,"mage")
 assert(m.play(0,0) and m.players[0].board.size()==1 and m.players[1].board[0].key=="silas_enemy_zombie")
 m=fresh();m.players[0].hand=["silas_undead_apostle"]
 var boss=m.spawn_unit(1,"warrior");m.creature_boss_id=boss.id
 assert(m.play(0,0) and is_same(m.players[1].board[0],boss))
 # Healing an undead deals exactly the healing amount as magic: armor ignored,
 # no counterattack or poison cleanse. Only the caster's Devotion triggers.
 m=fresh();caster=m.spawn_unit(0,"dawn_devotee");caster.ready=true
 var observer=m.spawn_unit(1,"dawn_devotee")
 victim=m.spawn_unit(1,"rotting_guardian");victim.health=3;victim.armor=99;victim.poison=2
 assert(m.can_heal(0,0,1,1,true) and m.heal(0,0,1,1,true))
 assert(victim.health==2 and victim.poison==2 and caster.health==5 and observer.health==4)
 assert(caster.ready and m.players[0].mana==9)
 assert(m.last_action.kind=="magic" and m.last_action.target_side==1 and not m.last_action.has("healed"))
 caster.quick_heal_used=false;victim.antimagic=1
 assert(m.heal(0,0,1,1,true) and victim.health==2 and victim.antimagic==0 and m.last_action.antimagic_blocked)
 caster.quick_heal_used=false
 assert(m.heal(0,0,1,1,true) and victim.health==1)
 # Friendly undead can also be targeted, including at full health.
 victim=m.spawn_unit(0,"summoned_ghoul");caster.quick_heal_used=false
 assert(m.heal(0,0,1,0,true) and victim.health==1)
 # Restoration spell can target enemy undead and kill, spending the spell/mana.
 m=fresh();victim=m.spawn_unit(1,"zombie_helper");m.players[0].hand=["restoring_light"]
 assert(m.can_cast(0,0,1,0) and m.cast(0,0,1,0))
 assert(m.players[1].board.is_empty() and m.players[0].hand.is_empty() and m.players[0].mana==8)
 assert(m.last_action.undead_damage and m.last_action.dead.size()==1 and not m.last_action.has("healed"))
 # Living enemies and enemy castles remain invalid healing targets.
 m=fresh();caster=m.spawn_unit(0,"cleric");caster.ready=true
 victim=m.spawn_unit(1,"farmer");victim.health=1;m.players[1].hp=10
 m.players[0].hand=["restoring_light"]
 assert(not m.can_heal(0,0,0,1) and not m.can_heal(0,0,-1,1))
 assert(not m.can_cast(0,0,1,0) and not m.can_cast(0,0,1,-1))
 # AI understands offensive healing and does not cure its own undead.
 m=fresh();m.turn=1;caster=m.spawn_unit(1,"cleric");caster.ready=true
 victim=m.spawn_unit(0,"summoned_ghoul")
 assert(m.ai_step() and m.players[0].board.is_empty())
 m=fresh();m.turn=1;m.players[1].hand=["restoring_light"];victim=m.spawn_unit(0,"zombie_helper")
 assert(m.ai_spell_target(0)=={"side":0,"index":0})
 var main=load("res://main.tscn").instantiate();main.enable_opening=false;main.muted=true;root.add_child(main)
 main.duel=fresh();caster=main.duel.spawn_unit(0,"dawn_devotee");caster.ready=true
 victim=main.duel.spawn_unit(1,"zombie_helper");main.duel.players[0].mana=1
 main.selected=0;main.healing=true;main.quick_healing=true;main.redraw()
 assert(main.context_for(caster,0).quick_heal_target and "usar habilidades" in main.remaining_actions())
 var field=main.field_nodes[1][victim.id]
 var connections=field.activated.get_connections()
 assert(connections.size()==1 and connections[0].callable.get_bound_arguments()==[0,1])
 # The generator keeps the non-copyable, deck-only exception out of field badges.
 var field_necro=load("res://field_card.tscn").instantiate();root.add_child(field_necro)
 field_necro.set_card(necro,4,false,false,2,0,true,0)
 assert(field_necro.find_child("Pacto Sombrio",true,false)==null)
 field_necro.queue_free();main.queue_free();await process_frame;await create_timer(0.35).timeout
 print("OK: Necromancia, Carniçal 3/2, transformação em Zumbis e aura de Silas em ambos os lados.")
 quit()
