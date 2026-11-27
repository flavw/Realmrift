extends SceneTree
const Match=preload("res://scripts/match.gd")
func _initialize(): call_deferred("verify")
func verify():
 var card: CardData=Match.CARD_DATA.luminary_healer
 assert(card.cost==3 and card.attack==2 and card.health==2 and card.heal_amount==0 and card.devotion==1)
 assert(card.entry_effect==CardData.EntryEffect.HEAL_ALLIES and card.entry_value==1 and not card.entry_needs_target())
 for side in [0,1]:
  var m=Match.new();m.turn=side
  for p in m.players:p.board.clear();p.hand.clear();p.mana=10
  var a=m.spawn_unit(side,"farmer");a.health=1;a.poison=1;a.bleeding=1
  var b=m.spawn_unit(side,"squire");b.health=1
  var wall=m.spawn_unit(side,"village_wall");wall.health=1
  var undead=m.spawn_unit(side,"zombie_helper");undead.health=1;undead.antimagic=0
  var enemy=m.spawn_unit(1-side,"farmer");enemy.health=1
  m.players[side].hand=["luminary_healer"]
  assert(m.play(side,0))
  var guardian=m.players[side].board.back()
  assert(a.health==2 and a.poison==0 and a.bleeding==0 and b.health==2)
  assert(wall.health==1 and enemy.health==1 and not m.players[side].board.has(undead))
  assert(guardian.attack==5 and guardian.health==5 and guardian.max_health==5)
  assert(m.last_action.healed.size()==2 and m.last_action.entry_damage.size()==1 and m.last_action.devotion_buffs.size()==3)
 var lia: CardData=Match.CARD_DATA.lia_dawn_voice
 assert(lia.artwork!=null and lia.legendary and lia.faction==CardData.Faction.CLERIC)
 assert(lia.cost==6 and lia.attack==1 and lia.health==4 and not lia.entry_needs_target())
 for side in [0,1]:
  var m=Match.new();m.turn=side
  for p in m.players:p.board.clear();p.hand.clear();p.mana=10
  var ally=m.spawn_unit(side,"wall_smith");ally.health=1;ally.poison=1;ally.bleeding=1
  var undead=m.spawn_unit(side,"zombie_helper");undead.health=2;undead.antimagic=0
  var wall=m.spawn_unit(side,"village_wall");wall.health=1
  var vulnerable=m.spawn_unit(1-side,"warrior");vulnerable.health=2;vulnerable.armor=5
  var survivor=m.spawn_unit(1-side,"dwarf_smith")
  var undead_enemy=m.spawn_unit(1-side,"rotting_guardian")
  var warded=m.spawn_unit(1-side,"mage");warded.health=2;warded.antimagic=1
  var immune=m.spawn_unit(1-side,"mage");immune.health=2;immune.spell_immune=true
  var castle_health: int=m.players[1-side].hp
  var missing_life: int=3 if side==0 else 1
  var allied_castle: Dictionary=m.players[side]
  allied_castle.hp=allied_castle.max_hp-missing_life
  m.players[side].hand=["lia_dawn_voice"]
  assert(m.play(side,0))
  var restored: int=mini(2,missing_life)
  assert(allied_castle.hp==allied_castle.max_hp-missing_life+restored)
  assert(m.last_action.healed.any(func(event):return event.castle and event.side==side and event.amount==restored))
  assert(ally.health==3 and ally.poison==0 and ally.bleeding==0 and wall.health==1)
  assert(undead not in m.players[side].board and vulnerable not in m.players[1-side].board)
  assert(survivor.health==2 and warded.health==2 and warded.antimagic==0 and immune.health==2)
  assert(undead_enemy.health==3 and m.last_action.damage_type==CardData.DamageType.RADIANT)
  assert(m.last_action.entry_damage.any(func(hit):return hit.id==undead_enemy.id and hit.amount==4 and hit.damage_type==CardData.DamageType.RADIANT))
  assert(m.players[1-side].hp==castle_health and m.last_action.entry_damage.size()==5)
 var statue_card: CardData=Match.CARD_DATA.dawn_goddess_statue
 assert(statue_card.artwork!=null and statue_card.wall and statue_card.faction==CardData.Faction.CLERIC and statue_card.turn_blessing==2)
 for side in [0,1]:
  var m=Match.new();m.turn=side
  for p in m.players:p.board.clear();p.hp=17
  var statue=m.spawn_unit(side,"dawn_goddess_statue");statue.health=1
  var first=m.spawn_unit(side,"dwarf_smith");first.health=2
  var second=m.spawn_unit(side,"dwarf_smith");second.health=2
  var wounded_wall=m.spawn_unit(side,"village_wall");wounded_wall.health=1;wounded_wall.creature_type=CardData.CreatureType.HUMAN
  var wounded_artifact=m.spawn_unit(side,"village_wall");wounded_artifact.health=1;wounded_artifact.wall=false
  var enemy=m.spawn_unit(1-side,"rotting_guardian");enemy.armor=6
  m.begin_turn()
  assert(first.health+second.health==6 and statue.health==1 and enemy.health==7)
  assert(m.last_action.turn_blessing.healed.size()==1)
  m.begin_turn()
  assert(first.health==4 and second.health==4 and enemy.health==7)
  var allied_undead=m.spawn_unit(side,"rotting_guardian");allied_undead.health=3
  m.begin_turn()
  assert(allied_undead.health==1 and enemy.health==7 and m.last_action.turn_blessing.cure_hits[0].amount==2)
  assert(not m.last_action.turn_blessing.has("radiant_hits"))
  m.begin_turn()
  assert(allied_undead not in m.players[side].board and enemy.health==7)
  m.begin_turn()
  assert(statue.health==1 and enemy.health==3 and m.last_action.turn_blessing.radiant_hits[0].amount==4)
  assert(wounded_wall.health==1 and wounded_artifact.health==1)
  m.players[1-side].board.clear()
  m.begin_turn()
  assert(m.players[side].hp==17 and m.players[1-side].hp==17 and not m.last_action.has("turn_blessing"))
 print("OK: Chamados dos Luminares, Bênção da Aurora, Cura 2 e dano radiante dobrado.")
 quit()
