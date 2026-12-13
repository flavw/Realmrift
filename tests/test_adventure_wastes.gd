extends SceneTree

const State=preload("res://scripts/adventure_state.gd")
const Match=preload("res://scripts/match.gd")
const Save=preload("res://scripts/adventure_save.gd")
const Profile=preload("res://scripts/adventure_profile.gd")

func _initialize() -> void:call_deferred("verify")

func verify() -> void:
 Save.path="res://.local/test-wastes-expedition.save"
 Save.enabled=false
 var profile=Profile.new("res://.local/test-wastes-profile.json",false)
 var run=State.new(profile,State.WASTES_ADVENTURE)
 run.ensure_routes()
 var fork:=run.stages().find("combat",3)
 var forks:=0
 for at in range(run.route_rows.size()):
  var row: Array=run.route_rows[at]
  if row[0].kind=="combat" and row.size()>1:forks+=1
  for branch in range(row.size()):
   assert(row[branch].kind not in ["bridge","river"])
   if row[branch].kind=="combat":assert(row[branch].portrait in row[branch].deck)
   if at+1<run.route_rows.size():assert(run.linked(at,branch,0))
 assert(forks==1 and run.route_rows[fork].size()==2)
 assert(run.route_rows[1][0].kind=="treasure" and run.route_rows[1][1].kind=="item")
 assert(run.route_rows[7].map(func(node):return node.kind)==["power_event","wastes_salvage","chinjorin"])
 assert(run.route_rows[12][1].kind=="power_event")
 run.step=1;run.chosen_routes[1]=1;run.current_life=15
 assert(not run.can_find_healing_potion())
 run.step=0;run.chosen_routes.clear();run.current_life=run.max_life()
 assert(run.stages().count("combat")==6 and run.stages().count("shop")==2)
 assert(run.route_rows[State.WASTES_RAIDERS_STEP][0].kind=="raiders")
 assert(run.route_rows[State.WASTES_RAIDERS_STEP+1][0].kind=="shop")
 verify_raiders()
 verify_chinjorin()
 verify_salvage()
 var paths: Array=run.route_rows[fork]
 assert(paths[0].faction==CardData.Faction.WASTES and paths[1].faction==CardData.Faction.NECROPOLIS)
 assert(paths[0].deck.size()<paths[1].deck.size() and Match.valid_deck(paths[1].deck))
 for id in State.ADVENTURES:
  var draft=State.new(null,id)
  for origin in range(9):
   assert(origin in State.STARTING_FACTIONS)
   draft.faction=origin;draft.deck.clear()
   for pick in range(15):
    var offers: Array=draft.draft_options()
    assert(offers.size()==3 and offers.all(func(key):return Match.faction_allowed(origin,Match.CARD_DATA[key].faction)))
    draft.deck.append(offers[0])
 var selector=load("res://adventure_select.tscn").instantiate();State.current=run;root.add_child(selector)
 assert(selector.find_child("NewExpedition",true,false)!=null and selector.find_child("NewWastesExpedition",true,false)!=null)
 selector.queue_free();await process_frame
 run.faction=CardData.Faction.NECROPOLIS;run.deck=paths[1].deck.slice(0,15)
 run.phase="map";run.step=fork
 var view=load("res://adventure.tscn").instantiate();root.add_child(view)
 var backdrop: TextureRect=view.find_child("AdventureMapBackdrop",true,false)
 assert(backdrop.texture.resource_path=="res://assets/ui/adventure-wastes-map.webp")
 assert(backdrop.get_parent().node_center(fork,1).y<backdrop.get_parent().node_center(fork,0).y)
 for branch in range(2):
  var trial=State.new(null,State.WASTES_ADVENTURE);trial.step=fork;trial.faction=run.faction
  trial.encounter=paths[branch].get("encounter","");trial.enemy_faction=paths[branch].faction
  assert(trial.enemy_castle_life()==(20 if branch==1 else 17))
  trial.finish_combat(true,12)
  assert(trial.victory_gold==(3 if branch==1 else 1) and trial.extra_item_reward==(branch==1) and trial.options.size()==3)
 view.queue_free();await process_frame
 run.phase="map";run.step=State.WASTES_RAIDERS_STEP;run.gold=4
 view=load("res://adventure.tscn").instantiate();root.add_child(view)
 view.choose_map_node(run.step,0)
 assert(run.phase=="raiders" and view.find_child("RaidersFight",true,false)!=null)
 assert(view.find_child("EncounterArtwork",true,false).texture!=null)
 view.find_child("RaidersPay",true,false).pressed.emit()
 assert(run.phase=="event_result" and run.gold==0)
 view.finish_event()
 assert(run.phase=="map" and run.step==State.WASTES_RAIDERS_STEP+1)
 view.choose_map_node(run.step,0)
 assert(run.phase=="shop" and run.expedition_merchant(run.step).name=="Kharim das Dunas")
 view.queue_free();await process_frame
 run.step=7
 run.phase="map"
 run.gold=5
 view=load("res://adventure.tscn").instantiate();root.add_child(view)
 view.choose_map_node(7,2)
 assert(run.phase=="chinjorin" and view.find_child("EncounterArtwork",true,false).texture!=null)
 assert(view.find_child("ChinjorinSingleBet",true,false)!=null)
 view.find_child("ChinjorinBet",true,false).pressed.emit()
 assert(run.gold==0 and run.chinjorin_stake==5)
 var bowl: Control=view.find_child("ChinjorinBowl",true,false)
 var roll: Button=view.find_child("ChinjorinRoll",true,false)
 var speech: Label=view.find_child("ChinjorinMeiSpeech",true,false)
 assert(speech.text.contains("dois dados") and speech.get_theme_color("font_color")==Color.BLACK)
 assert(view.find_child("ChinjorinSidebar",true,false).is_ancestor_of(speech))
 assert(bowl.custom_minimum_size.y>=500)
 var player_avatar: Control=view.find_child("AdventureXPProgress",true,false)
 player_avatar.size=Vector2(128,164)
 var portrait: TextureRect=player_avatar.get_node("AvatarPortrait")
 assert(portrait.size.x==portrait.size.y and portrait.position==(player_avatar.size-portrait.size)*0.5)
 assert(view.mei_round_reaction({"gambler":[6,6,6],"player":[1,1,1]},0).contains("minha"))
 assert(view.mei_round_reaction({"gambler":[1,1,1],"player":[6,6,6]},0).begins_with("Ah, não."))
 roll.pressed.emit()
 assert(roll.disabled and bowl.bowl!=null and run.chinjorin_rounds.size()==1)
 await create_timer(2.6).timeout
 assert(view.find_child("ChinjorinBowl",true,false).dice==run.chinjorin_rounds[0].gambler)
 view.queue_free();await process_frame
 run.step=run.current_stage_count()-1;run.encounter=run.boss_encounter();run.phase="combat";run.in_combat=true
 var duel=Match.new(run.deck,[],1,false,run.rules())
 var enemy: Dictionary=duel.players[1]
 var king: Dictionary=enemy.board[0]
 assert(duel.is_buried_king() and king.id==duel.creature_boss_id and king.creature_type==CardData.CreatureType.HUMAN)
 assert(enemy.mana==0 and duel.boss_mana_cap()==4 and enemy.board[1].key=="crypt_zombie")
 assert(duel.last_action.turn_summons[0].source==king.id)
 assert(duel.end_turn(1) and duel.turn==0)
 assert(not duel.can_target(0,0,-1,false))
 run.saved_duel=duel
 Save.enabled=true
 assert(run.save_checkpoint())
 var resumed=Save.load_run(profile)
 assert(resumed.adventure_id==State.WASTES_ADVENTURE and resumed.route_rows==run.route_rows and resumed.saved_duel.players[1].board==enemy.board)
 Save.enabled=false;State.current=resumed
 var combat=load("res://main.tscn").instantiate();root.add_child(combat)
 assert(combat.find_child("CreatureBossObjective",true,false).text.contains("NÁDIR"))
 assert(combat.find_child("EnemyCastle",true,false)==null and combat.field_nodes[1].size()==2)
 assert(combat.field_nodes[1][king.id].custom_minimum_size.x>combat.field_nodes[1][enemy.board[1].id].custom_minimum_size.x)
 combat.queue_free();await process_frame
 enemy.hp=0;duel.check_winner();assert(duel.winner==-1)
 king.health=0;duel.remove_dead();duel.check_winner();assert(duel.winner==0 and enemy.board.size()==1)
 run.finish_combat(true,10);run.advance()
 assert(run.phase=="victory" and profile.xp==3)
 Save.enabled=true;State.current=null
 print("OK: Ermos: rotas, Caravana Soterrada, Chinjorin, chefe, salvamento e desfecho.")
 quit()

func verify_chinjorin() -> void:
 var good:=0
 var bad:=0
 for a in range(1,7):
  for b in range(1,7):
   for c in range(1,7):
    match State.Chinjorin.result_sound([a,b,c]):
     State.Chinjorin.ResultSound.GOOD:good+=1
     State.Chinjorin.ResultSound.BAD:bad+=1
 assert(good==7 and bad==1)
 assert(State.Chinjorin.result_sound([6,4,5])==State.Chinjorin.ResultSound.GOOD)
 assert(State.Chinjorin.result_sound([6,6,6])==State.Chinjorin.ResultSound.GOOD)
 assert(State.Chinjorin.result_sound([1,1,1])==State.Chinjorin.ResultSound.BAD)
 for example in [[[1,1,1],-5],[[3,1,2],3],[[6,5,4],5],[[6,6,6],8],[[2,2,2],2],[[3,3,3],3],[[4,4,4],4],[[5,5,5],5],[[4,4,2],2],[[6,1,6],1],[[3,5,5],3],[[1,4,6],0]]:
  assert(State.Chinjorin.score(example[0])==example[1])
 var outcomes: Dictionary={}
 for seed in range(80):
  var game=State.new(null,State.WASTES_ADVENTURE)
  game.phase="chinjorin";game.gold=4;game.rng.seed=seed
  assert(game.start_chinjorin() and game.gold==0)
  assert(not game.start_chinjorin() and not game.leave_chinjorin())
  for round in range(3):assert(game.roll_chinjorin_round())
  var totals:=game.chinjorin_totals()
  var expected:=8 if totals.x>totals.y else 4 if totals.x==totals.y else 0
  assert(game.gold==expected and not game.roll_chinjorin_round())
  outcomes[expected]=true
  var copy=State.new(null,State.WASTES_ADVENTURE)
  Save.restore_fields(copy,Save.fields(game).duplicate(true))
  assert(copy.chinjorin_totals()==totals and not copy.roll_chinjorin_round())
  assert(copy.leave_chinjorin() and copy.phase=="map" and copy.gold==expected)
 assert(outcomes.size()==3)
 var game=State.new(null,State.WASTES_ADVENTURE)
 game.gold=3;game.phase="chinjorin";game.current_life=10
 game.deck.assign(Match.default_deck(0).slice(0,15))
 assert(not game.start_chinjorin(State.Chinjorin.Bet.ITEM))
 for _match in range(3):
  var wallet: int=game.gold
  assert(game.start_chinjorin(State.Chinjorin.Bet.SINGLE) and game.gold==wallet-1)
  guarantee_chinjorin_win(game)
  assert(game.gold==wallet+1)
 assert(game.gold==6 and game.chinjorin_gold_closed)
 assert(not game.start_chinjorin(State.Chinjorin.Bet.ALL_IN) and not game.start_chinjorin(State.Chinjorin.Bet.SINGLE))
 assert(game.start_chinjorin(State.Chinjorin.Bet.ITEM) and game.gold==1)
 guarantee_chinjorin_win(game)
 var resumed=State.new(null,State.WASTES_ADVENTURE)
 Save.restore_fields(resumed,Save.fields(game).duplicate(true))
 assert(resumed.chinjorin_item_won() and resumed.gold==1 and not resumed.leave_chinjorin())
 assert(resumed.claim_chinjorin_item() and resumed.phase=="item" and resumed.pending_item!=State.HEALING_POTION)
 assert(not resumed.claim_chinjorin_item() and not resumed.start_chinjorin(State.Chinjorin.Bet.ITEM))
 assert(resumed.apply_item(resumed.options[0]) and resumed.phase=="map")

func guarantee_chinjorin_win(game) -> void:
 for _round in range(2):
  game.chinjorin_rounds.append({"player":[6,6,6],"gambler":[1,1,1]})
 assert(game.roll_chinjorin_round())

func verify_salvage() -> void:
 var game=State.new(null,State.WASTES_ADVENTURE)
 game.phase="wastes_salvage";game.gold=2
 assert(game.take_salvage_gold() and game.gold==5 and game.deck.is_empty())
 game.phase="wastes_salvage"
 assert(game.offer_salvage_recruits() and game.options.size()==3)
 var recruit: String=game.options[0]
 assert(game.recruit_from_salvage(recruit) and game.deck==[recruit] and game.gold==5)

func verify_raiders() -> void:
 var raider: CardData=Match.CARD_DATA[State.WASTES_RAIDER_CARD]
 assert(raider.is_human() and raider.swift and raider.loot==1 and raider.bleed==0)
 assert(raider.adventure_only and not raider.collectible)
 var white_raider: CardData=Match.CARD_DATA[State.WASTES_WHITE_RAIDER_CARD]
 assert(white_raider.is_human() and white_raider.cost>raider.cost and white_raider.bleed==1)
 assert(white_raider.adventure_only and not white_raider.collectible and not white_raider.swift and white_raider.loot==0)
 var hammer_raider: CardData=Match.CARD_DATA[State.WASTES_HAMMER_RAIDER_CARD]
 assert(hammer_raider.is_human() and hammer_raider.cost==5 and hammer_raider.attack==4 and hammer_raider.health==4 and hammer_raider.block==2)
 assert(hammer_raider.adventure_only and not hammer_raider.collectible and hammer_raider.artwork!=null)
 var outcomes: Dictionary={}
 for seed in range(36):
  var trial=State.new(null,State.WASTES_ADVENTURE)
  trial.rng.seed=seed
  trial.step=State.WASTES_RAIDERS_STEP;trial.phase="raiders";trial.gold=5;trial.current_life=10
  assert(trial.resolve_wastes_raiders("flee") and trial.phase=="event_result")
  outcomes[Vector2i(trial.gold,trial.current_life)]=true
  assert(not trial.resolve_wastes_raiders("flee"))
 assert(outcomes.size()==3 and outcomes.has(Vector2i(5,10)) and outcomes.has(Vector2i(2,10)) and outcomes.has(Vector2i(5,7)))

 var trial=State.new(null,State.WASTES_ADVENTURE)
 trial.step=State.WASTES_RAIDERS_STEP;trial.phase="raiders";trial.faction=CardData.Faction.WASTES
 trial.gold=0
 assert(not trial.resolve_wastes_raiders("pay"))
 assert(trial.resolve_wastes_raiders("fight") and trial.in_combat and trial.enemy_castle_life()==16)
 assert(trial.enemy.size()==16 and trial.enemy.count(State.WASTES_RAIDER_CARD)==5)
 assert(trial.enemy.count(State.WASTES_WHITE_RAIDER_CARD)==4 and trial.enemy.count(State.WASTES_RAID_SPELL)==5)
 assert(trial.enemy.count(State.WASTES_HAMMER_RAIDER_CARD)==2)
 trial.deck=Match.default_deck(Match.WASTES_DECK_STYLE).slice(0,15)
 var duel=Match.new(trial.deck,trial.enemy,0,false,trial.rules())
 var enemy_cards: Array=duel.players[1].deck+duel.players[1].hand
 enemy_cards.sort()
 var expected_cards: Array=trial.enemy.duplicate()
 expected_cards.sort()
 assert(duel.players[1].hp==16 and enemy_cards==expected_cards)
 trial.finish_combat(true,10)
 var offered: Array=trial.options.filter(func(key):return key in State.WASTES_RAIDER_RECRUITS)
 assert(trial.victory_gold==2 and trial.options.size()==3 and offered.size()==1)
 trial.dice=1
 assert(trial.reroll_offer())
 var replacement: Array=trial.options.filter(func(key):return key in State.WASTES_RAIDER_RECRUITS)
 assert(replacement.size()==1 and replacement[0]!=offered[0])
 var other: String=replacement[0]
 trial.add_card_to_deck(other)
 assert(other in trial.deck and not Match.valid_deck(trial.deck,false,trial.deck.size()))
