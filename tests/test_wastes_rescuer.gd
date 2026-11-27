extends SceneTree

const Match=preload("res://scripts/match.gd")
const Network=preload("res://scripts/network_duel.gd")
const RESCUER="wastes_rescuer"

func _initialize() -> void:call_deferred("verify")

func verify() -> void:
 var card: CardData=Match.CARD_DATA[RESCUER]
 assert(card.is_human() and card.faction==CardData.Faction.WASTES and card.entry_needs_target())
 var duel=Match.new([],[],0,false)
 duel.players[0].mana=10
 duel.players[0].hand=[RESCUER]
 var ally: Dictionary=duel.spawn_unit(0,"rune_devotee")
 var enemy: Dictionary=duel.spawn_unit(1,"squire")
 ally.merge({"attack":9,"health":1,"armor":2,"poison":3},true)
 assert(duel.entry_target_options(0,card.combat_data())==[{"side":1,"index":0},{"side":0,"index":0}])
 assert(not duel.can_play(0,0) and duel.play(0,0,0,"",0))
 assert(duel.players[0].board.size()==1 and duel.players[0].board[0].key==RESCUER)
 assert(duel.players[0].hand==["rune_devotee"] and duel.players[1].board[0].id==enemy.id)
 assert(duel.human_deaths[0]==0 and duel.last_action.dead.is_empty())
 assert(duel.play(0,0))
 var replayed: Dictionary=duel.players[0].board[1]
 assert(replayed.id!=ally.id and replayed.attack==2 and replayed.health==2 and replayed.armor==0 and replayed.poison==0)

 duel=Match.new([],[],1,false)
 duel.players[1].mana=10
 duel.players[1].hand=[RESCUER]
 var boss: Dictionary=duel.spawn_unit(0,"adventure_buried_king")
 duel.creature_boss_id=boss.id
 duel.spawn_unit(0,"squire")
 assert(not duel.can_play(1,0,0,0))
 duel.players[0].hand.resize(Match.MAX_HAND_SIZE)
 assert(duel.can_play(1,0) and not duel.can_play(1,0,1,0))
 duel.players[0].hand.clear()
 assert(Network.execute(duel,1,{"kind":"play","hand":0,"target":1,"target_side":1}))
 assert(duel.players[0].hand==["squire"] and duel.players[0].board.size()==1)

 var scene=load("res://main.tscn").instantiate()
 scene.enable_opening=false;scene.starting_player=0
 root.add_child(scene)
 scene.duel=Match.new([],[],0,false)
 scene.duel.players[0].mana=10
 scene.duel.players[0].hand=[RESCUER]
 var target: Dictionary=scene.duel.spawn_unit(0,"squire")
 scene.duel.spawn_unit(1,"squire")
 scene.redraw()
 scene.play(0)
 assert(scene.summoning==0 and scene.selection_hint().contains("devolver à mão"))
 scene.field_nodes[0][target.id].activated.emit()
 assert(scene.summoning==-1 and scene.duel.players[0].hand==["squire"])
 await process_frame
 for player in scene.sounds.values():player.stop();player.stream=null
 scene.queue_free()
 await process_frame
 await process_frame
 print("OK: resgate aliado e inimigo, atributos originais, interface, rede e limites.")
 quit()
