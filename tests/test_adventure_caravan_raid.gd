extends SceneTree

const State=preload("res://scripts/adventure_state.gd")
const Match=preload("res://scripts/match.gd")
const Save=preload("res://scripts/adventure_save.gd")
const Profile=preload("res://scripts/adventure_profile.gd")
const RAID=State.WASTES_RAID_SPELL

func _initialize() -> void:call_deferred("verify")

func verify() -> void:
 Save.path="res://.local/test-caravan-raid.save"
 var profile=Profile.new("res://.local/test-caravan-raid-profile.json",false)
 var run=State.new(profile,State.WASTES_ADVENTURE)
 run.step=State.WASTES_RAIDERS_STEP
 run.phase="raiders"
 run.deck.assign(Match.default_deck(Match.WASTES_DECK_STYLE).slice(0,15))
 run.gold=3
 run.retries_left=1
 assert(run.resolve_wastes_raiders("fight"))
 assert(run.enemy.size()==16 and run.enemy.count(RAID)==5)
 var card: CardData=Match.CARD_DATA[RAID]
 assert(card.artwork!=null and card.cost==3 and card.adventure_only and not card.collectible)

 var duel=Match.new(run.deck,run.enemy,1,false,run.rules())
 duel.players[1].hand=[RAID,RAID,RAID,RAID,RAID]
 duel.players[0].armor=2
 var castle_life: int=duel.players[0].hp
 for use in range(1,6):
  duel.players[1].mana=3
  assert(not duel.can_cast(1,0,1,-1))
  assert(duel.ai_spell_target(0)=={"side":0,"index":-1})
  assert(duel.cast(1,0,0,-1))
  assert(duel.last_action.amount==use and duel.last_action.gold_stolen==(1 if use<=3 else 0))
  assert(duel.players[1].mana==0 and duel.raid_gold_available()==maxi(0,3-use))
  if use==2:
   run.saved_duel=duel
   assert(run.save_checkpoint())
   run=Save.load_run(profile)
   duel=run.saved_duel
   assert(duel.caravan_raid_casts==2 and duel.raider_gold_stolen==2 and run.gold==3)
 assert(duel.players[0].hp==castle_life-15)
 run.finish_combat(false,0,duel.raider_gold_stolen)
 assert(run.phase=="retry" and run.gold==0 and run.raider_held_gold==3)
 assert(run.use_extra_life())
 duel=Match.new(run.deck,run.enemy,1,false,run.rules())
 assert(duel.caravan_raid_casts==0 and duel.raider_gold_stolen==0)
 run.finish_combat(true,10,duel.raider_gold_stolen)
 assert(run.gold==5 and run.raider_held_gold==0 and run.victory_gold==2 and "roubado (3)" in run.reward_message)

 var unrelated=Match.new([],[],1,false)
 unrelated.players[1].hand=[RAID]
 unrelated.players[1].mana=3
 assert(not unrelated.can_cast(1,0,0,-1))
 DirAccess.remove_absolute(ProjectSettings.globalize_path(Save.path))
 print("OK: cinco cópias, dano 1 a 5, ouro limitado à bolsa, retomada e recuperação após vitória.")
 quit()
