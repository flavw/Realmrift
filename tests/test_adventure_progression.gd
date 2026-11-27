extends SceneTree
const State=preload("res://scripts/adventure_state.gd")
func _initialize() -> void:call_deferred("verify")
func verify() -> void:
 var run=State.new()
 assert(run.gold==1 and run.current_life==20)
 run.permanent_life=1;run.current_life=7
 run.finish_combat(true,7)
 assert(run.current_life==12 and run.gold==2) # ceil(21*.20)=5
 run.current_life=1
 assert(run.visit_healer(false) and run.current_life==7) # ceil(21*.25)=6
 assert(run.healer_cost()==3)
 assert(not run.visit_healer(true) and run.current_life==7 and run.gold==2)
 run.gold=3
 assert(run.visit_healer(true) and run.current_life==21 and run.gold==0)
 run.current_life=20;run.finish_combat(true,20)
 assert(run.current_life==21)
 run.powers.append("combat_gold");run.gold=0;run.gain_victory_gold();assert(run.gold==2)
 for f in State.PRIMARY_FACTIONS:
  var early: Array=run.enemy_deck_for(f,0)
  var late: Array=run.enemy_deck_for(f,State.STAGES.rfind("combat"))
  assert(early.size()==15 and late.size()==22)
  for key in early:assert(DuelMatch.CARD_DATA[key].cost<=3)
  assert(DuelMatch.valid_deck(late))
 var combat_steps: Array=[]
 for at in range(State.STAGES.size()):
  if State.STAGES[at]=="combat":combat_steps.append(at)
 var castle_lives: Array=[12,15,17,18,19,20]
 for i in range(combat_steps.size()):
  run.step=combat_steps[i]
  var duel=DuelMatch.new(DuelMatch.default_deck(0),DuelMatch.default_deck(1),0,false,run.rules())
  assert(duel.players[1].hp==castle_lives[i] and duel.players[1].max_hp==castle_lives[i])
 var normal=DuelMatch.new(DuelMatch.default_deck(0),DuelMatch.default_deck(1),0,false)
 assert(normal.players[1].hp==20 and normal.players[1].max_hp==20)
 run.step=0
 run.ensure_routes()
 assert(run.route_rows.size()==State.STAGES.size())
 for at in [State.CROSSING_STEP+1,State.SECOND_MERCHANT_STEP+1]:
  assert(run.route_rows[at][0].kind=="healer")
  for branch in range(run.route_rows[at-1].size()):
   if run.route_rows[at-1][branch].kind!="spell_clearing":assert(run.linked(at-1,branch,0))
 var final_duel: int=State.STAGES.rfind("combat")
 assert(run.route_rows[0].size()==1 and run.route_rows[final_duel].size()==1)
 assert(run.route_rows[final_duel+1].map(func(node):return node.kind)==["item","power_event"])
 assert(run.route_rows[final_duel+2].map(func(node):return node.kind)==["boss"])
 for branch in range(2):
  assert(run.linked(final_duel,0,branch))
  assert(run.linked(final_duel+1,branch,0))
 var last_battle=State.new();last_battle.step=final_duel;last_battle.finish_combat(true,1)
 assert(last_battle.current_life==last_battle.max_life() and last_battle.victory_recovery==last_battle.max_life()-1)
 run.current_life=1
 run.preparation_active=true
 assert(not run.can_find_healing_potion())
 run.preparation_active=false
 for row in run.route_rows:
  assert(not row.is_empty())
  for node in row:
   if node.kind=="combat":assert(node.portrait in node.deck)
 State.current=run
 run.deck=DuelMatch.default_deck(0).slice(0,15);run.current_life=8;run.enemy=run.enemy_deck_for(0,0);run.in_combat=true
 var main=load("res://main.tscn").instantiate();root.add_child(main)
 assert(main.duel.players[0].hp==8 and main.duel.players[0].max_hp==21)
 main.open_combat_menu()
 assert(not main.find_children("*","Button",true,false).any(func(button):return button.text=="Abandonar expedição"))
 main.close_combat_menu()
 main.queue_free();await process_frame
 run.in_combat=false;run.phase="map";run.step=0
 var view=load("res://adventure.tscn").instantiate();root.add_child(view)
 await process_frame
 await process_frame
 assert(view.find_child("Route_0_0",true,false)!=null)
 assert(view.find_child("AdventureStart",true,false)!=null)
 var map: Control=view.find_child("AdventureMapBackdrop",true,false).get_parent()
 assert(not map.find_children("*","Label",true,false).any(func(label):return label.text in ["1 · Vila","6 · Santuário","14 · Fenda"]))
 if DisplayServer.get_name()!="headless":get_root().get_texture().get_image().save_png("res://.local/adventure-route-map.png")
 run.faction=CardData.Faction.WARRIOR
 for at in [State.FIRST_MERCHANT_STEP,State.SECOND_MERCHANT_STEP]:
  run.step=at;run.gold=15;view.render()
  var shop: int=run.route_rows[at].find_custom(func(node):return node.kind=="shop")
  var node_name: String="Route_%d_%d" % [at,shop]
  view.find_child(node_name,true,false).pressed.emit()
  assert(run.phase=="shop")
  assert(view.find_child("SaveAndLeaveExpedition",true,false)==null)
  var purchased: String=run.options[0]
  view.purchase(purchased)
  view.purchase_premium(run.shop_premium_key)
  var remaining: Array=run.options.duplicate()
  var merchant_rng: int=run.rng.state
  assert(remaining.size()==7 and purchased not in remaining and run.shop_premium_sold)
  view.find_child("LeaveMarket",true,false).pressed.emit()
  assert(run.phase=="map" and run.step==at+1)
  assert(not view.find_child("Route_%d_0" % (at+1),true,false).disabled)
  var reopen: Button=view.find_child(node_name,true,false)
  assert(not reopen.disabled and reopen.tooltip_text.contains("voltar à loja"))
  reopen.pressed.emit()
  assert(run.phase=="shop" and run.step==at+1 and run.rng.state==merchant_rng)
  assert(run.options==remaining and run.shop_premium_sold and run.shop_premium_key.is_empty())
  view.find_child("LeaveMarket",true,false).pressed.emit()
  assert(run.phase=="map" and run.step==at+1)
 view.find_child("Route_%d_0" % run.step,true,false).pressed.emit()
 assert(run.phase=="healer")
 assert(not run.can_reopen_shop(State.SECOND_MERCHANT_STEP,2))
 run.phase="map"
 run.step=2;view.render();await process_frame
 var before: int=run.gold
 view.choose_route(0)
 assert(run.phase=="bridge" and run.gold==before)
 var after: int=run.gold
 view.choose_route(0)
 assert(run.gold==after)
 run.phase="healer";run.step=2;run.current_life=1;run.gold=1;view.render()
 view.heal_at_node(true)
 assert(run.phase=="healer" and run.step==2 and run.current_life==1 and run.gold==1)
 var vitality: int=run.permanent_life
 var items: int=run.equipment.size()
 view.heal_at_node(false)
 assert(run.phase=="map" and run.step==3 and run.current_life==7 and run.gold==1)
 assert(run.permanent_life==vitality and run.equipment.size()==items)
 run.phase="healer";run.step=6;run.current_life=1;run.gold=3;view.render()
 view.heal_at_node(true)
 assert(run.phase=="map" and run.step==7 and run.current_life==21 and run.gold==0)
 run.phase="healer";run.step=9;run.preparation_active=true;run.current_life=1;view.render()
 view.heal_at_node(false)
 assert(run.phase=="map" and run.step==10 and run.current_life==21 and run.gold==0)
 assert(run.permanent_life==vitality and run.equipment.size()==items)
 view.queue_free();await process_frame;await process_frame
 State.current=null
 print("OK: vida persistente, arredondamentos, curandeira, economia, decks progressivos, mapa e tesouro")
 quit()


