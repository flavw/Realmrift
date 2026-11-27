extends SceneTree
const Adventure = preload("res://scripts/adventure_state.gd")
func _initialize() -> void:
 var run = Adventure.new()
 var sorted_curve: Array=run.draft_curve.duplicate()
 sorted_curve.sort()
 assert(sorted_curve==Adventure.CURVE)
 var orders: Array=[]
 for seed_value in range(5):
  run.rng.seed=seed_value
  orders.append(run.shuffled(Adventure.CURVE))
 assert(orders.any(func(order):return order!=orders[0]))
 for faction in Adventure.PRIMARY_FACTIONS:
  run.faction = faction
  run.deck.clear()
  for i in range(15):
   var options: Array = run.draft_options()
   assert(options.size() == 3)
   assert(options[0] != options[1] and options[1] != options[2] and options[0] != options[2])
   assert(options.filter(func(key):return DuelMatch.CARD_DATA[key].faction==faction).size()>=2)
   for key in options:
    var card = DuelMatch.CARD_DATA[key]
    assert(DuelMatch.faction_allowed(faction,card.faction))
   run.deck.append(options[0])
  assert(run.draft_options().is_empty())
  var complement: int=DuelMatch.complement_for(faction)
  for opponent in Adventure.PRIMARY_FACTIONS+[complement]:
   var rewards: Array=run.reward_options(opponent)
   var expected: Array=[faction,complement,opponent]
   var factions:=rewards.map(func(key):return DuelMatch.CARD_DATA[key].faction)
   expected.sort()
   factions.sort()
   assert(factions==expected)
   assert(rewards[0]!=rewards[1] and rewards[0]!=rewards[2] and rewards[1]!=rewards[2])
 var choices: Array = run.power_options()
 assert(choices.size() == 3)
 run.powers.append_array(choices)
 assert(run.power_options().size() == mini(3,Adventure.POWERS.size()-choices.size()))
 print("OK: recrutamento inicial e opções de poderes")
 quit()

