extends SceneTree
func _initialize() -> void:call_deferred("verify")
func verify() -> void:
 var main=load("res://main.tscn").instantiate()
 main.enable_opening=false
 root.add_child(main)
 for key in ["devotion","regeneration","poison_throw","buff"]:
  assert(main.sounds[key].stream is AudioStreamOggVorbis)
 main.duel.players[0].board=[];main.duel.players[1].board=[]
 var devotee:Dictionary=main.duel.spawn_unit(0,"dawn_devotee")
 var enemy:Dictionary=main.duel.spawn_unit(1,"dawn_paladin")
 main.redraw();await process_frame;await process_frame
 var snapshot:Array=main.field_nodes.duplicate()
 var action={"kind":"heal","side":0,"attacker":devotee.id,"target_side":0,"target":devotee.id,"castle":false,"healed":[],"devotion_buffs":[{"side":0,"id":devotee.id,"amount":1},{"side":1,"id":enemy.id,"amount":2}]}
 main.animate_action(action,snapshot)
 await process_frame;await process_frame;await process_frame
 assert(main.sound_counts.get("devotion",0)==1)
 var effects:=0
 for child in main.vfx_layer.get_children():
  if child.get_script()==load("res://scripts/status_vfx.gd") and child.kind=="devotion":effects+=1
 assert(effects==2)
 await create_timer(0.6).timeout
 var old: int=main.sound_counts.devotion
 main.animate_action({"kind":"turn_end","side":0,"healed":[],"devotion_buffs":[]},snapshot)
 await process_frame
 assert(main.sound_counts.devotion==old)
 assert(main.sounds.holy_nova.stream is AudioStreamWAV)
 main.duel.turn=0
 main.duel.players[0].mana=6
 main.duel.players[0].hand=["lia_dawn_voice"]
 main.play(0)
 await process_frame;await process_frame;await process_frame
 var lia: Dictionary=main.duel.players[0].board.back()
 var nova: Node2D=main.vfx_layer.get_node_or_null("HolyNova")
 assert(nova!=null and nova.position.is_equal_approx(main.field_nodes[0][lia.id].get_global_rect().get_center()))
 assert(nova.get("field_area")==Rect2(-nova.position,main.get_viewport_rect().size))
 assert(main.sound_counts.get("holy_nova",0)==1)
 await create_timer(0.72).timeout
 assert(main.vfx_layer.get_node_or_null("HolyNova")==null)
 for player in main.sounds.values():player.stop();player.stream=null
 main.queue_free()
 await create_timer(0.35).timeout
 print("OK: Devoção nos dois lados e nova sagrada originada na Lia, com som e remoção do efeito.")
 quit()

