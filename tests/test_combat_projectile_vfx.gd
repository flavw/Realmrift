extends SceneTree
const Match=preload("res://scripts/match.gd")
const Vfx=preload("res://scripts/combat_projectile_vfx.gd")
func _initialize() -> void:call_deferred("verify")
func verify() -> void:
 var main=load("res://main.tscn").instantiate();main.enable_opening=false;main.starting_player=0;root.add_child(main)
 var m=Match.new([],[],0,false,{"enabled":true,"encounter":"black_dragon"})
 for i in range(3):
  var u=m.spawn_unit(0,"farmer");u.health=12;u.max_health=12
 m.players[0].board[1].spell_immune=true
 m.castle_traps[0]=[{"remaining":2,"damage":5}];m.castle_traps[1]=[{"remaining":1,"damage":5}]
 main.duel=m;main.redraw()
 await process_frame;await process_frame
 var indicators=main.find_children("CastleTrapMark","Button",true,false)
 assert(indicators.size()==2)
 for indicator in indicators:
  if indicator.get_meta("trap_owner")==1:assert(not indicator.tooltip_text.contains("1º") and not indicator.tooltip_text.contains("2º"))
  else:assert(indicator.tooltip_text.contains("2º"))
 var snapshot: Array=main.field_nodes.duplicate()
 var dragon: Control=main.field_nodes[1][m.creature_boss_id]
 m.turn=1;m.players[1].mana=4;m.players[1].board[0].ready=true
 assert(m.dragon_breath(1,0,"poison",1))
 assert(m.last_action.cone_targets.size()==3 and m.last_action.poisoned.size()==2)
 var records: Array=m.last_action.cone_targets
 for palette in ["poison","acid","fire"]:
  var effect=main.create_cone_effect(dragon,records,snapshot,palette)
  assert(effect!=null and effect.half_width>200 and effect.palette==palette)
  for record in records:
   assert(Geometry2D.is_point_in_polygon(main.record_target(record,snapshot).get_global_rect().get_center(),PackedVector2Array([effect.origin,effect.edge_left,effect.edge_right])))
  effect.progress=0.55
  await process_frame;await process_frame
  if DisplayServer.get_name()!="headless":root.get_texture().get_image().save_png("res://.local/cone-%s.png" % palette)
  effect.queue_free();await process_frame
 # Arrow integration uses real attacker snapshots and remains in the VFX layer until impact.
 var archer: Control=main.find_child("PlayerCastle",true,false)
 var target: Control=main.field_nodes[1][m.creature_boss_id]
 main.animate_trap_arrow(archer,target)
 assert(main.sound_counts.get("trap_arrow",0)==1)
 assert(is_equal_approx(main.sounds.trap_arrow.stream.get_length(),0.48))
 await create_timer(0.18).timeout
 assert(main.vfx_layer.find_child("TrapArrowEffect",true,false)!=null)
 if DisplayServer.get_name()!="headless":root.get_texture().get_image().save_png("res://.local/trap-arrow.png")
 await create_timer(0.5).timeout
 assert(main.vfx_layer.find_child("TrapArrowEffect",true,false)==null)
 # Acid still records precisely three contiguous targets; fire uses the same cone renderer.
 m.players[1].board[0].ready=true;m.players[1].board[0].attacked_this_turn=false;m.players[1].mana=4
 assert(m.dragon_breath(1,0,"acid",1) and m.last_action.cone_targets.size()==3)
 assert(m.last_action.area_hits.size()==3)
 # Real Mãos Flamejantes uses the orange cone, not three disconnected impacts.
 m=Match.new()
 for p in m.players:p.board.clear();p.hand.clear();p.mana=5
 var caster=m.spawn_unit(0,"fire_mage");caster.ready=true
 for i in range(3):
  var unit=m.spawn_unit(1,"farmer");unit.health=12;unit.max_health=12
 main.duel=m;main.redraw();await process_frame;await process_frame
 snapshot=main.field_nodes.duplicate()
 assert(m.act(0,0,1,true) and m.last_action.fire_hits.size()==3)
 main.animate_action(m.last_action,snapshot)
 await process_frame
 assert(main.vfx_layer.find_child("ConeEffect_fire",true,false)!=null)
 await create_timer(1.0).timeout
 assert(main.vfx_layer.find_child("ConeEffect_fire",true,false)==null)
 await verify_radiant_and_necrotic_projectiles(main)
 verify_stealth_overlay(main)
 for player in main.sounds.values():player.stop();player.stream=null
 await create_timer(0.1).timeout
 main.queue_free();await process_frame;await process_frame
 print("OK: ícones de ambos os lados sem revelar segredos, cones de três alvos em três paletas e flecha até o impacto")
 quit()

func verify_radiant_and_necrotic_projectiles(main) -> void:
 var game:=Match.new([],[],0)
 for player in game.players:
  player.board.clear()
  player.hand.clear()
  player.mana=10
 var cleric:=game.spawn_unit(0,"cleric")
 cleric.ready=true
 var necromancer:=game.spawn_unit(0,"ash_necromancer")
 var zombie:=game.spawn_unit(1,"crypt_zombie")
 zombie.health=8
 zombie.max_health=8
 game.spawn_unit(1,"warrior")
 main.duel=game
 main.redraw()
 await process_frame
 var snapshot: Array=main.field_nodes.duplicate()
 assert(game.heal(0,0,0,1))
 main.animate_action(game.last_action,snapshot)
 assert(main.vfx_layer.find_child("CombatBolt_radiant",true,false)!=null and main.sound_counts.get("radiant_cure",0)==1)
 await create_timer(0.8).timeout
 game.players[0].hand=["restoring_light"]
 assert(game.cast(0,0,1,0))
 main.animate_action(game.last_action,snapshot)
 assert(main.vfx_layer.find_child("CombatBolt_radiant",true,false)!=null and main.sound_counts.get("radiant_cure",0)==2)
 await create_timer(0.8).timeout
 for index in [1,0]:
  necromancer.ready=true
  assert(game.act(0,1,index,true))
  main.animate_action(game.last_action,snapshot)
  assert(main.vfx_layer.find_child("CombatBolt_necrotic",true,false)!=null)
  await create_timer(0.9).timeout
 assert(main.sound_counts.get("necrotic_shot",0)==2)

func verify_stealth_overlay(main) -> void:
 var game:=Match.new([],[],0)
 var scout:=game.spawn_unit(0,"mist_alchemist")
 scout.ready=true
 main.duel=game
 main.redraw()
 var field: Control=main.field_nodes[0][scout.id]
 assert(field.get_node("Canvas/StealthFog").visible)
 assert(field.get_node("Canvas/Artwork").modulate!=Color.WHITE)
 assert(game.act(0,0,-1))
 main.redraw()
 field=main.field_nodes[0][scout.id]
 assert(not field.get_node("Canvas/StealthFog").visible)
 assert(field.get_node("Canvas/Artwork").modulate==Color.WHITE)
