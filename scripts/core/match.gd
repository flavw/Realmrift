class_name DuelMatch
extends RefCounted

const MAX_HAND_SIZE := 7

static var CARD_DATA = {
 "grimoire_student": preload("res://cards/grimoire_student.tres"),
 "venom_stalker": preload("res://cards/venom_stalker.tres"),
 "furious_ghoul": preload("res://cards/furious_ghoul.tres"),
 "adventure_buried_king": preload("res://cards/adventure_buried_king.tres"),
 "adventure_buried_king_phase2": preload("res://cards/adventure_buried_king_phase2.tres"),
 "tomb_guard": preload("res://cards/tomb_guard.tres"),
 "ray_of_enfeeblement": preload("res://cards/ray_of_enfeeblement.tres"),
 "crypt_raider": preload("res://cards/crypt_raider.tres"),
 "first_cut": preload("res://cards/first_cut.tres"),
 "iron_golem": preload("res://cards/iron_golem.tres"),
 "dawn_goddess_statue": preload("res://cards/dawn_goddess_statue.tres"),
 "silas_undead_apostle": preload("res://cards/silas_undead_apostle.tres"),
 "silas_ally_zombie": preload("res://cards/silas_ally_zombie.tres"),
 "silas_enemy_zombie": preload("res://cards/silas_enemy_zombie.tres"),
 "lia_dawn_voice": preload("res://cards/lia_dawn_voice.tres"),
 "bento_farmer": preload("res://cards/bento_farmer.tres"),
 "adventure_river_fish": preload("res://cards/adventure_river_fish.tres"),
 "adventure_wastes_raider": preload("res://cards/adventure_wastes_raider.tres"),
 "adventure_wastes_white_raider": preload("res://cards/adventure_wastes_white_raider.tres"),
 "adventure_wastes_hammer_raider": preload("res://cards/adventure_wastes_hammer_raider.tres"),
 "adventure_caravan_raid": preload("res://cards/adventure_caravan_raid.tres"),
 "adventure_river_turtle": preload("res://cards/adventure_river_turtle.tres"),
 "gallant_farmer": preload("res://cards/gallant_farmer.tres"),
 "ruin_worg": preload("res://cards/ruin_worg.tres"),
 "wastes_anubite_stalker": preload("res://cards/wastes_anubite_stalker.tres"),
 "wastes_caravan_guide": preload("res://cards/wastes_caravan_guide.tres"),
 "wastes_camel": preload("res://cards/wastes_camel.tres"),
 "wastes_jackal_leader": preload("res://cards/wastes_jackal_leader.tres"),
 "wastes_fox_duelist": preload("res://cards/wastes_fox_duelist.tres"),
 "wastes_rescuer": preload("res://cards/wastes_rescuer.tres"),
 "wastes_spineback": preload("res://cards/wastes_spineback.tres"),
 "vanguard_spearman": preload("res://cards/vanguard_spearman.tres"),
 "wastes_ancient_worm": preload("res://cards/wastes_ancient_worm.tres"),
 "wastes_spitter": preload("res://cards/wastes_spitter.tres"),
 "orc_mine_caller": preload("res://cards/orc_mine_caller.tres"),
 "orc_miner": preload("res://cards/orc_miner.tres"),
 "orc_mine_overseer": preload("res://cards/orc_mine_overseer.tres"),
 "necropolis_ghost": preload("res://cards/necropolis_ghost.tres"),
 "luminary_healer": preload("res://cards/luminary_healer.tres"),
 "wastes_sandstorm": preload("res://cards/wastes_sandstorm.tres"),
 "wastes_bat": preload("res://cards/wastes_bat.tres"),
 "scarred_troll": preload("res://cards/scarred_troll.tres"),
 "rotting_guardian": preload("res://cards/rotting_guardian.tres"),
 "dwarf_smith": preload("res://cards/dwarf_smith.tres"),
 "sepulchral_tide": preload("res://cards/sepulchral_tide.tres"),
 "profane_blight": preload("res://cards/profane_blight.tres"),
 "crypt_sentence": preload("res://cards/crypt_sentence.tres"),
 "defiled_crypt": preload("res://cards/defiled_crypt.tres"),
 "restless_skeleton": preload("res://cards/restless_skeleton.tres"),
 "crypt_zombie": preload("res://cards/crypt_zombie.tres"),
 "crypt_zombie_female": preload("res://cards/crypt_zombie_female.tres"),
 "wastes_hyena": preload("res://cards/wastes_hyena.tres"),
 "hungry_ghoul": preload("res://cards/hungry_ghoul.tres"),
 "wandering_ogre": preload("res://cards/wandering_ogre.tres"),
 "ash_necromancer": preload("res://cards/ash_necromancer.tres"),
 "crypt_sentinel": preload("res://cards/crypt_sentinel.tres"),
 "battle_howl": preload("res://cards/battle_howl.tres"),
 "alley_ambush": preload("res://cards/alley_ambush.tres"),
 "thorn_snare": preload("res://cards/thorn_snare.tres"),
 "valeria_implacavel": preload("res://cards/valeria_implacavel.tres"),
 "adventure_black_dragon": preload("res://cards/adventure_black_dragon.tres"),
 "adventure_mimic": preload("res://cards/adventure_mimic.tres"),
 "rift_champion": preload("res://cards/rift_champion.tres"),
 "wild_pack_spell": preload("res://cards/wild_pack_spell.tres"),
 "wild_stag": preload("res://cards/wild_stag.tres"),
 "wild_beast_druid": preload("res://cards/wild_beast_druid.tres"),
 "wild_swift_boar": preload("res://cards/wild_swift_boar.tres"),
 "wild_elf": preload("res://cards/wild_elf.tres"),
 "wild_eagle": preload("res://cards/wild_eagle.tres"),
 "kimyr_storm_druid": preload("res://cards/kimyr_storm_druid.tres"),
 "wild_badger": preload("res://cards/wild_badger.tres"),
 "wild_scout": preload("res://cards/wild_scout.tres"),
 "wild_archer": preload("res://cards/wild_archer.tres"),
 "wild_sprout_druid": preload("res://cards/wild_sprout_druid.tres"),
 "wild_roots_druid": preload("res://cards/wild_roots_druid.tres"),
 "wild_guardian": preload("res://cards/wild_guardian.tres"),
 "wild_ancient_ent": preload("res://cards/wild_ancient_ent.tres"),
 "wild_wolf": preload("res://cards/wild_wolf.tres"),
 "wild_wasp": preload("res://cards/wild_wasp.tres"),
 "wild_roots": preload("res://cards/wild_roots.tres"),
 "wild_regeneration": preload("res://cards/wild_regeneration.tres"),

 "warrior": preload("res://cards/warrior.tres"),
 "mage": preload("res://cards/mage.tres"),
 "wizard_apprentice": preload("res://cards/wizard_apprentice.tres"),
 "scorpion_kobold": preload("res://cards/scorpion_kobold.tres"),
 "squire": preload("res://cards/squire.tres"),
 "wolf": preload("res://cards/wolf.tres"),
 "lightning_rogue": preload("res://cards/lightning_rogue.tres"),
 "venom_rooftop": preload("res://cards/venom_rooftop.tres"),
 "street_urchin": preload("res://cards/street_urchin.tres"),
 "raven": preload("res://cards/raven.tres"),
 "rooftop_leaper": preload("res://cards/rooftop_leaper.tres"),
 "sentinel": preload("res://cards/sentinel.tres"),
 "iron_recruit": preload("res://cards/iron_recruit.tres"),
 "fire_mage": preload("res://cards/fire_mage.tres"),
 "farmer": preload("res://cards/farmer.tres"),
 "cleric": preload("res://cards/cleric.tres"),
 "dawn_acolyte": preload("res://cards/dawn_acolyte.tres"),
 "dawn_paladin": preload("res://cards/dawn_paladin.tres"),
 "wall_guard": preload("res://cards/wall_guard.tres"),
 "gate_watcher": preload("res://cards/gate_watcher.tres"),
 "eclipse_channeler": preload("res://cards/eclipse_channeler.tres"),
 "runic_familiar": preload("res://cards/runic_familiar.tres"),
 "dusk_scout": preload("res://cards/dusk_scout.tres"),
 "messenger_hawk": preload("res://cards/messenger_hawk.tres"),
 "dawn_warden": preload("res://cards/dawn_warden.tres"),
 "life_pilgrim": preload("res://cards/life_pilgrim.tres"),
 "iron_stance": preload("res://cards/iron_stance.tres"),
 "astral_flame": preload("res://cards/astral_flame.tres"),
 "shadow_step": preload("res://cards/shadow_step.tres"),
 "restoring_light": preload("res://cards/restoring_light.tres"),
 "vigor_vow": preload("res://cards/vigor_vow.tres"),
 "conductive_bolt": preload("res://cards/conductive_bolt.tres"),
 "moon_herald": preload("res://cards/moon_herald.tres"),
 "wall_smith": preload("res://cards/wall_smith.tres"),
 "aether_summoner": preload("res://cards/aether_summoner.tres"),
 "mist_alchemist": preload("res://cards/mist_alchemist.tres"),
 "secrets_dealer": preload("res://cards/secrets_dealer.tres"),
 "dawn_oracle": preload("res://cards/dawn_oracle.tres"),
 "village_leader": preload("res://cards/village_leader.tres"),
 "generous_peasant": preload("res://cards/generous_peasant.tres"),
 "village_reconstruction": preload("res://cards/village_reconstruction.tres"),
 "village_wall": preload("res://cards/village_wall.tres"),
 "fireball": preload("res://cards/fireball.tres"),
 "antimagic_guardian": preload("res://cards/antimagic_guardian.tres"),
 "peasant_uprising": preload("res://cards/peasant_uprising.tres"),
 "harvest_ox": preload("res://cards/harvest_ox.tres"),
 "dawn_devotee": preload("res://cards/dawn_devotee.tres"),
 "goblin_raider": preload("res://cards/goblin_raider.tres"),
 "minotaur_brute": preload("res://cards/minotaur_brute.tres"),
 "moon_werewolf": preload("res://cards/moon_werewolf.tres"),
 "zombie_helper": preload("res://cards/zombie_helper.tres"),
 "necromancer_summoner": preload("res://cards/necromancer_summoner.tres"),
 "summoned_ghoul": preload("res://cards/summoned_ghoul.tres"),
 "rune_devotee": preload("res://cards/rune_devotee.tres"),
 "rune_ghoul": preload("res://cards/rune_ghoul.tres"),
 "horde_roar": preload("res://cards/horde_roar.tres"),
 "brood_fungus": preload("res://cards/brood_fungus.tres"),
 "marsh_troll": preload("res://cards/marsh_troll.tres"),
 "bloodblade": preload("res://cards/bloodblade.tres"),
 "vanguard_bastion": preload("res://cards/vanguard_bastion.tres"),
 "magic_missiles": preload("res://cards/magic_missiles.tres"),
 "wise_merchant": preload("res://cards/wise_merchant.tres")
}
const Collective=preload("res://scripts/core/collective_rules.gd")
const MAX_BOARD := 6
const DECK_SIZE := 22
const MAX_SUPPORT_CARDS := 6
const MAX_SUPPORT_LEGENDARIES := 1
const MAX_COPIES := 2
static var CARDS: Dictionary = build_cards()

static func build_cards() -> Dictionary:
 var result := {}
 for key in CARD_DATA:
  result[key] = CARD_DATA[key].combat_data()
 return result
var creature_boss_id := -1
var buried_king_phase := 1
var nadir_guard_used_turn := false
var mimic_turns := 0
var wastes_elite_turns := 0
var wastes_elite_guardian_given := false
var nadir_taunts_seen: Dictionary = {}
var pending_boss_speech := ""
var adventure_rules: Dictionary = {}
var castle_traps: Array = [[],[]]
var adventure_opening_applied := false
var adventure_creatures_played := 0
var adventure_first_swift_used := false
var caravan_raid_casts := 0
var raider_gold_stolen := 0
var players: Array = []
var turn := 0
var turn_serial := 0
var winner := -1
var next_id := 0
var human_deaths: Array[int]=[0,0]
var recorded_deaths: Dictionary={}
var history: Array[String] = []
var history_sides: Array[int] = []
var last_action: Dictionary = {}
var draw_events: Array = []
var discovery_side := -1
var discovery_options: Array[String] = []
var first_player := 0
var opening := false
var mulligan_done: Array[bool] = [true,true]
var mulligan_rounds: Array[int]=[0,0]
var multiplayer_names: Array=[]

const WILD_DECK_STYLE := 6
const WASTES_DECK_STYLE := 7
const NECROPOLIS_DECK_STYLE := 8
const DECK_NAMES=["Baluarte das Cicatrizes", "Caçada das Brumas", "Círculo Arcano", "Aurora Vital", "União da Colheita", "Ruína dos Ermos", "Aliança da Floresta", "Ecos das Dunas", "Juramento do Véu"]
static func default_deck_name(style: int=0) -> String:
 return DECK_NAMES[clampi(style,0,DECK_NAMES.size()-1)]

static func default_deck(style: int = 0) -> Array[String]:
 if style==WASTES_DECK_STYLE:
  return [
   "wastes_bat","wastes_bat","wastes_spineback","wastes_spineback","wastes_spitter","wastes_spitter","hungry_ghoul","wandering_ogre","wolf",
   "wastes_fox_duelist","wastes_fox_duelist","wastes_rescuer","wastes_rescuer","wastes_jackal_leader","wastes_jackal_leader",
   "wastes_hyena","wastes_caravan_guide","wastes_caravan_guide","wastes_anubite_stalker","zombie_helper",
   "wastes_sandstorm","wastes_ancient_worm",
  ]
 if style==NECROPOLIS_DECK_STYLE:
  return [
   "restless_skeleton","wastes_bat","profane_blight","profane_blight","furious_ghoul","furious_ghoul",
   "crypt_sentinel","crypt_sentinel","rune_devotee","necropolis_ghost","necropolis_ghost","hungry_ghoul",
   "ash_necromancer","ash_necromancer","necromancer_summoner","defiled_crypt","crypt_sentence",
   "sepulchral_tide","sepulchral_tide","rotting_guardian","rotting_guardian","silas_undead_apostle",
  ]
 if style==WILD_DECK_STYLE:
  return [
   "wild_wolf","wild_pack_spell","messenger_hawk","messenger_hawk",
   "wild_scout","wild_stag","wild_roots","thorn_snare",
   "wild_sprout_druid","wild_sprout_druid","wild_wasp","wild_wasp",
   "wild_elf","wild_roots_druid","wild_regeneration","wild_beast_druid",
   "wild_swift_boar","wild_badger","wild_archer","wild_guardian",
   "kimyr_storm_druid","wild_ancient_ent",
  ]
 var recipes := [
  ["squire", "squire", "sentinel", "sentinel", "wall_smith", "vanguard_spearman", "warrior", "warrior", "wall_guard", "moon_herald", "iron_stance", "dwarf_smith", "wall_guard", "moon_herald", "bloodblade", "antimagic_guardian", "vanguard_bastion", "generous_peasant", "valeria_implacavel", "bloodblade"],
  ["street_urchin", "shadow_step", "shadow_step", "messenger_hawk", "moon_herald", "gate_watcher", "dusk_scout", "dusk_scout", "raven", "secrets_dealer", "first_cut", "first_cut", "mist_alchemist", "mist_alchemist", "rooftop_leaper", "alley_ambush", "crypt_raider", "crypt_raider", "venom_stalker", "lightning_rogue", "venom_rooftop", "venom_rooftop"],
  ["mage", "mage", "aether_summoner", "aether_summoner", "runic_familiar", "runic_familiar", "eclipse_channeler", "eclipse_channeler", "grimoire_student", "wizard_apprentice", "wizard_apprentice", "fire_mage", "fire_mage", "iron_golem", "conductive_bolt", "conductive_bolt", "astral_flame", "astral_flame", "magic_missiles", "magic_missiles", "fireball", "fireball"],
  ["cleric", "cleric", "dawn_goddess_statue", "dawn_goddess_statue", "dawn_oracle", "dawn_oracle", "luminary_healer", "moon_herald", "restoring_light", "moon_herald", "dawn_warden", "restoring_light", "lia_dawn_voice", "dawn_devotee", "dawn_devotee", "generous_peasant", "dawn_acolyte", "dawn_acolyte", "vigor_vow", "dawn_paladin", "generous_peasant", "dawn_paladin"],
  ["moon_herald", "bento_farmer", "generous_peasant", "generous_peasant", "farmer", "farmer", "wise_merchant", "wise_merchant", "harvest_ox", "harvest_ox", "peasant_uprising", "village_leader", "village_leader", "gate_watcher", "gallant_farmer", "squire", "messenger_hawk", "life_pilgrim", "life_pilgrim", "village_reconstruction"],
  ["horde_roar", "horde_roar", "zombie_helper", "ruin_worg", "moon_werewolf", "moon_werewolf", "marsh_troll", "minotaur_brute", "minotaur_brute", "marsh_troll", "wolf", "orc_mine_caller", "goblin_raider", "goblin_raider", "orc_mine_overseer", "orc_mine_overseer", "brood_fungus", "scarred_troll", "scorpion_kobold", "scorpion_kobold"]
 ]
 var result: Array[String] = []
 result.assign(recipes[clampi(style,0,recipes.size()-1)])
 var additions := [["iron_recruit","iron_recruit"],[],[],[],["village_reconstruction","village_wall"],["battle_howl","battle_howl"]]
 # Some recipes already contain the maximum; select only legal additions.
 for key in additions[clampi(style,0,additions.size()-1)]:
  if result.count(key)<copy_limit(key):result.append(key)
 if result.size()<DECK_SIZE:
  for key in CARD_DATA:
   if result.size()>=DECK_SIZE:break
   if result.count(key)<copy_limit(key) and can_add_faction(result,key):result.append(key)
 return result

static func copy_limit(key: String) -> int:
 return CARD_DATA[key].copy_limit() if CARD_DATA.has(key) else 0

static func deck_faction(cards: Array) -> int:
 var faction: int=-1
 var support: int=-1
 for key in cards:
  if not CARD_DATA.has(key):return -2
  var value: int=CARD_DATA[key].faction
  if value in [CardData.Faction.VILLAGER,CardData.Faction.WASTES]:
   if support>=0 and support!=value:return -2
   support=value
   continue
  if faction>=0 and faction!=value:return -2
  faction=value
 return faction if faction>=0 else CardData.Faction.WASTES if support==CardData.Faction.WASTES else -1

static func can_add_faction(cards: Array,key: String) -> bool:
 if not CARD_DATA.has(key) or not CARD_DATA[key].collectible:return false
 var candidate: Array=cards.duplicate()
 candidate.append(key)
 return deck_faction(candidate)!=-2 and restrictions_met(candidate)

static func neutral_monster_forbidden(base: int,key: String) -> bool:
 if not CARD_DATA.has(key):return false
 var card: CardData=CARD_DATA[key]
 return base in [CardData.Faction.WARRIOR,CardData.Faction.MAGE,CardData.Faction.LADINO,CardData.Faction.CLERIC,CardData.Faction.WILD] and card.faction==CardData.Faction.VILLAGER and card.has_creature_type(CardData.CreatureType.MONSTER)

static func support_card_count(cards: Array, base: int) -> int:
 if base in [-1, CardData.Faction.VILLAGER, CardData.Faction.WASTES]:
  return 0
 var comp: int = complement_for(base)
 if comp < 0:
  return 0
 var count := 0
 for key in cards:
  if CARD_DATA.has(key) and CARD_DATA[key].faction == comp:
   count += 1
 return count

static func support_legendary_count(cards: Array, base: int) -> int:
 if base in [-1, CardData.Faction.VILLAGER, CardData.Faction.WASTES]:
  return 0
 var comp: int = complement_for(base)
 if comp < 0:
  return 0
 var count := 0
 for key in cards:
  if CARD_DATA.has(key) and CARD_DATA[key].faction == comp and CARD_DATA[key].legendary:
   count += 1
 return count

static func restrictions_met(cards: Array) -> bool:
 var base: int=deck_faction(cards)
 var only_neutral: bool=base==-1
 if base==-2:return false
 if only_neutral:base=CardData.Faction.VILLAGER
 for key in cards:
  if not CARD_DATA.has(key):return false
  if not faction_allowed(base,CARD_DATA[key].faction):return false
  if neutral_monster_forbidden(base,key):return false
  if CARD_DATA[key].neutral_deck_only and not only_neutral:return false
 if not only_neutral and support_card_count(cards, base) > MAX_SUPPORT_CARDS:
  return false
 if not only_neutral and support_legendary_count(cards, base) > MAX_SUPPORT_LEGENDARIES:
  return false
 return true

static func villagers_allowed(base: int) -> bool:
 return base in [CardData.Faction.VILLAGER,CardData.Faction.WARRIOR,CardData.Faction.MAGE,CardData.Faction.LADINO,CardData.Faction.CLERIC,CardData.Faction.WILD]

static func complement_for(base: int) -> int:
 if villagers_allowed(base):return CardData.Faction.VILLAGER
 if base in [CardData.Faction.RUIN,CardData.Faction.NECROPOLIS,CardData.Faction.WASTES]:return CardData.Faction.WASTES
 return -1

static func faction_allowed(base: int,card_faction: int) -> bool:
 return base>=0 and (card_faction==base or card_faction==complement_for(base))

static func expand_legacy_deck(cards: Array) -> Array:
 var result: Array=cards.duplicate()
 var faction: int=deck_faction(cards)
 var style: int={0:0,3:1,1:2,4:3,-1:4,5:5}.get(faction,4)
 var candidates: Array=default_deck(style)
 candidates.append_array(CARD_DATA.keys())
 for key in candidates:
  if result.size()>=DECK_SIZE:break
  if result.count(key)>=copy_limit(key):continue
  # Preserve old mixed lists for correction; fill them only with ordinary neutrals.
  var allowed: bool=can_add_faction(result,key) if faction!=-2 else CARD_DATA[key].collectible and CARD_DATA[key].faction==CardData.Faction.VILLAGER and not CARD_DATA[key].neutral_deck_only
  if allowed:result.append(key)
 return result

static func valid_deck(cards: Array,enforce_faction: bool=true,required_size: int=DECK_SIZE) -> bool:
 if cards.size() != required_size:
  return false
 var counts := {}
 for key in cards:
  if not key is String or not CARD_DATA.has(key) or not CARD_DATA[key].collectible:
   return false
  counts[key] = int(counts.get(key, 0)) + 1
  if counts[key] > copy_limit(key):
   return false
 return not enforce_faction or (deck_faction(cards)!=-2 and restrictions_met(cards))

func _init(player_deck: Array = [], ai_deck: Array = [], starting_side: int = 0, with_mulligan: bool = false, rules: Dictionary = {}, names: Array = []) -> void:
 multiplayer_names=names.duplicate()
 adventure_rules = rules.duplicate(true)
 first_player = clampi(starting_side,0,1)
 turn = first_player
 opening = with_mulligan
 mulligan_done = [not with_mulligan,not with_mulligan]
 mulligan_rounds.assign([0,0] if with_mulligan else [mulligan_limit(0),mulligan_limit(1)])
 for side in range(2):
  var deck: Array[String] = []
  var supplied: Array = player_deck if side == 0 else ai_deck
  var is_adventure_deck: bool = adventure_rules.get("enabled",false) and supplied.size() >= 15 and supplied.all(func(key):return CARD_DATA.has(key) and (side==1 or CARD_DATA[key].collectible or CARD_DATA[key].adventure_only or CARD_DATA[key].has_meta("adventure_items")))
  deck.assign(supplied if is_adventure_deck or valid_deck(supplied) else default_deck(side))
  deck.shuffle()
  players.append({"hp": 20, "mana": 0, "temporary_mana":0, "max_mana": 0, "deck": deck, "hand": [], "board": [], "fatigue": 0,"poison":0,"neutral_deck":deck_faction(deck)==-1})
  if side == 0 and adventure_rules.get("enabled",false):
   players[side].hp += int(adventure_rules.get("life_bonus",0)) + (5 if "starting_life" in adventure_rules.get("powers",[]) else 0)
  if side==1 and adventure_rules.get("enabled",false):
   players[side].hp=clampi(int(adventure_rules.get("enemy_castle_life",20)),1,30)
  players[side]["max_hp"] = players[side].hp
  players[side]["armor"]=1 if side==0 and has_adventure_power("castle_armor") else 0
  if side==0 and adventure_rules.get("enabled",false):players[side].hp=clampi(int(adventure_rules.get("current_life",players[side].hp)),1,players[side].max_hp)
  for i in range(3 if side==first_player else 4):
   draw(side)
 if is_creature_encounter():
  players[1].hand.clear();players[1].deck.clear()
  if is_mimic_boss():players[1].hand.assign(["wild_roots","wild_roots","wild_roots","horde_roar","horde_roar"])
  elif is_buried_king():players[1].hand.assign(["profane_blight","profane_blight","sepulchral_tide","sepulchral_tide","crypt_sentence","crypt_sentence","ray_of_enfeeblement","ray_of_enfeeblement","ray_of_enfeeblement","ray_of_enfeeblement"])
  var boss: Dictionary=spawn_unit(1,creature_boss_key())
  creature_boss_id=boss.id
  if is_mimic_boss():boss["mimic_sleeping"]=true
 if adventure_rules.get("enabled",false) and adventure_rules.get("encounter","")=="wastes_elite":
  players[1].max_mana=1
 if not opening:
  draw_events.clear()
  begin_turn()
  apply_adventure_opening_powers()
 else:draw_events.clear()

func log_event(message: String, actor_side: int = -1) -> void:
 history.append(message)
 history_sides.append(turn if actor_side < 0 else actor_side)

func draw(side: int,resolve_result: bool=true) -> void:
 if side==1 and is_creature_encounter():return
 var p: Dictionary = players[side]
 if p.deck.is_empty():
  p.fatigue += 1
  p.hp -= p.fatigue
  log_event(GameLocale.text("%s takes %d fatigue damage.") % [castle_name(side).capitalize(), p.fatigue], side)
 elif p.hand.size() < MAX_HAND_SIZE:
  p.hand.append(p.deck.pop_back())
  draw_events.append({"side":side,"key":p.hand.back()})
  if side == 0 and not opening and turn == 0 and "draw_attack" in adventure_rules.get("powers",[]):
   for unit in p.board:unit["turn_attack"] = int(unit.get("turn_attack",0)) + 1
  log_event(GameLocale.text("%s: Drew %s.") % [side_name(side),GameLocale.text(CARDS[p.hand.back()].name) if side==0 and multiplayer_names.is_empty() else GameLocale.text("a card")], side)
 else:
  var key: String=p.deck.pop_back()
  draw_events.append({"side":side,"key":key,"destroyed":true})
  log_event(GameLocale.text("%s: hand full, %s destroyed.") % [side_name(side),GameLocale.text(CARDS[key].name) if side==0 and multiplayer_names.is_empty() else GameLocale.text("card")], side)
 if resolve_result:check_winner()

func side_name(side: int) -> String:
 if multiplayer_names.size()==2:return multiplayer_names[side]
 return GameLocale.text("You") if side == 0 else GameLocale.text("AI")

func castle_name(side: int) -> String:
 if multiplayer_names.size()==2:return GameLocale.text("%s\'s castle") % multiplayer_names[side]
 return GameLocale.text("allied castle") if side == 0 else GameLocale.text("enemy castle")

func begin_turn() -> void:
 if opening:
  return
 turn_serial+=1
 last_action.erase("turn_blessing")
 last_action.erase("turn_castle_hits")
 for unit in players[turn].board:
  var bonus: int=int(unit.get("resonance_bonus",0))
  if bonus<=0 or unit.health<=0:continue
  unit.attack-=bonus
  unit.max_health=maxi(1,int(unit.get("max_health",CARD_DATA[unit.key].health))-bonus)
  unit.health=clampi(int(unit.health)-bonus,1,int(unit.max_health))
  unit.resonance_bonus=0
  log_event(GameLocale.text("%s\'s Resonance ends: −%d/−%d, minimum 1 health.") % [GameLocale.text(unit.name),bonus,bonus],turn)
 refresh_auras()
 # Both players regain all Block charges at the start of every turn.
 for player in players:
  for unit in player.board:
   if unit.health>0:unit.block=block_capacity(unit)
 var p: Dictionary = players[turn]
 var second_first_turn: bool=turn!=first_player and p.max_mana==0 and not (turn==1 and creature_boss_id>=0)
 p.max_mana = mini(10, p.max_mana + 1)
 if turn==1 and creature_boss_id>=0:
  nadir_guard_used_turn=false
  p.max_mana=mini(boss_mana_cap(),mimic_turns)
  mimic_turns+=1
 if has_adventure_power("mana_flow") and p.max_mana == 1 and not (turn == 1 and creature_boss_id >= 0):
  p.max_mana = mini(10, p.max_mana + 1)
 if turn == 1 and adventure_rules.get("enabled",false) and adventure_rules.get("encounter","")=="wastes_elite":
  wastes_elite_turns += 1
  if wastes_elite_turns == 4 and not wastes_elite_guardian_given:
   wastes_elite_guardian_given = true
   if "rotting_guardian" not in p.hand:
    if "rotting_guardian" in p.deck:p.deck.erase("rotting_guardian")
    if p.hand.size() < MAX_HAND_SIZE:p.hand.append("rotting_guardian")
    else:p.hand[p.hand.size()-1] = "rotting_guardian"
 if turn == 1 and creature_boss_id >= 0 and has_adventure_power("mana_flow") and mimic_turns == 2:
  p.max_mana = mini(boss_mana_cap(), p.max_mana + 1)
 p.mana = p.max_mana
 p.temporary_mana = 0
 if turn == 0 and (p.max_mana == 1 or (p.max_mana == 2 and has_adventure_power("mana_flow"))) and "first_mana" in adventure_rules.get("powers",[]):
  p.mana += 1
  p.temporary_mana += 1
 log_event(GameLocale.text("%s\'s turn — %d mana.") % [side_name(turn),p.mana] if multiplayer_names.size()==2 else GameLocale.text("Your turn — %d mana.") % p.mana if turn == 0 else GameLocale.text("AI turn — %d mana.") % p.mana)
 if second_first_turn:
  p.temporary_mana+=1
  p.mana+=1
  log_event(GameLocale.text("%s: Received 1 temporary mana for going second.") % side_name(turn))
 var cultivation_events: Array=[]
 for unit in p.board:
  unit.ready = true
  unit.fury_used = false
  unit.quick_heal_used = false
  unit.summoned_this_turn=false
  unit.actions_taken=0
  unit.attacked_this_turn=false
  unit["end_random_attack_used"]=false
  unit.exhausting_action_taken=false
  if turn==1 and unit.id==creature_boss_id and is_mimic_boss():
   unit["mimic_sleeping"]=mimic_turns==1
   if unit.mimic_sleeping:
    unit.ready=false
    unit.summoned_this_turn=true
  if turn==1 and unit.id==creature_boss_id and is_dragon_boss() and mimic_turns==1 and first_player==1:
   unit.ready=false
   unit.summoned_this_turn=true
  if turn==1 and unit.id==creature_boss_id and is_buried_king() and mimic_turns==1:
   unit.ready=false
   unit.summoned_this_turn=true
   if not nadir_taunts_seen.has("turn1"):
    nadir_taunts_seen["turn1"]=true
    pending_boss_speech="Turn back, mortals. These sands have claimed far stronger armies than yours."
  if unit.get("crypt_sentence",false) and unit.health>0:
   unit.health-=1
   log_event(GameLocale.text("%s loses 1 life from Crypt Sentence.") % GameLocale.text(unit.name),turn)
  if int(unit.get("weaken_turns",0))>0:
   unit.weaken_turns=int(unit.weaken_turns)-1
   if unit.weaken_turns<=0:
    unit.weaken_turns=0
    unit.weaken_attack=0
    log_event(GameLocale.text("%s is no longer weakened.") % GameLocale.text(unit.name),turn)
  var max_antimagic: int=antimagic_capacity(unit)
  unit.antimagic=mini(max_antimagic,int(unit.get("antimagic",0))+1)
  if int(unit.get("rural_pride",0))>0 and neutral_field(turn):
   var pride: int=int(unit.rural_pride)
   unit.attack+=pride
   if not last_action.has("pride_events"):last_action["pride_events"]=[]
   last_action.pride_events.append({"side":turn,"id":unit.id,"amount":pride})
   log_event(GameLocale.text("Pride: %s gains +%d attack.") % [GameLocale.text(unit.name),pride])
  if unit.get("growth", 0) > 0:
   var gain: int = unit.growth
   unit.max_health = int(unit.get("max_health", CARD_DATA[unit.key].health)) + gain
   unit.health += gain
   cultivation_events.append(unit.id)
   if not last_action.has("cultivate_events"):last_action["cultivate_events"]=[]
   last_action.cultivate_events.append({"side":turn,"id":unit.id,"amount":gain})
   log_event(GameLocale.text("%s gains +%d health: %d/%d.") % [GameLocale.text(unit.name), gain, unit.health, unit.max_health])
 for source in p.board.duplicate():
  var mining: int=int(source.get("turn_castle_damage",0))
  if source.health<=0 or mining<=0:continue
  if not last_action.has("turn_castle_hits"):last_action["turn_castle_hits"]=[]
  for owner in range(2):
   var dealt: int=damage_castle(owner,mining)
   last_action.turn_castle_hits.append({"side":owner,"id":-1,"castle":true,"amount":dealt,"source":source.id})
   log_event(GameLocale.text("%s\'s Excavation deals %d physical damage to the %s.") % [GameLocale.text(source.name),dealt,castle_name(owner)],turn)
  check_winner()
  if winner!=-1:return
 for source in p.board.duplicate():
  var amount: int=int(source.get("spores",0))
  if source.health<=0 or amount<=0:continue
  for ally in p.board:
   if not is_same(ally,source) and ally.health>0 and (has_type(ally,CardData.CreatureType.MONSTER) or has_type(ally,CardData.CreatureType.BEAST)):
    grant_stats(ally,0,amount)
    log_event(GameLocale.text("%s\'s Spores: %s gains +%d health.") % [GameLocale.text(source.name),GameLocale.text(ally.name),amount])
 for source_id in cultivation_events:
  for listener in p.board:
   var bonus: int=int(listener.get("harvest",0))
   if bonus>0 and listener.health>0:
    grant_stats(listener,bonus,bonus)
    log_event(GameLocale.text("Harvest: %s gains +%d/+%d from a Cultivate trigger.") % [GameLocale.text(listener.name),bonus,bonus])
  for listener in p.board:
   var commerce: int=int(listener.get("commerce",0))
   if commerce>0 and listener.health>0:
    p.mana+=commerce
    p.temporary_mana+=commerce
    log_event(GameLocale.text("Trade: %s gains +%d temporary mana from Cultivate.") % [GameLocale.text(listener.name),commerce])
 # Run after readying existing units: new allies keep summoning exhaustion.
 for source in p.board.duplicate():
  var summon_key: String=String(source.get("turn_summon_key",""))
  if source.health<=0 or summon_key.is_empty():continue
  var is_nadir_guard: bool = source.id==creature_boss_id and is_buried_king()
  if is_nadir_guard:
   continue
  if summon_key=="crypt_zombie" and randf()<0.40:summon_key="crypt_zombie_female"
  var companion: Dictionary=spawn_unit(turn,summon_key)
  if companion.is_empty():
   log_event((GameLocale.text("%s\'s Raise Guard: no room to summon.") if is_nadir_guard else GameLocale.text("%s\'s Reanimate: no room to summon.")) % GameLocale.text(source.name),turn)
   continue
  if not last_action.has("turn_summons"):last_action["turn_summons"]=[]
  last_action.turn_summons.append({"side":turn,"id":companion.id,"key":summon_key,"source":source.id})
  log_event((GameLocale.text("Raise Guard: %s summons %s.") if is_nadir_guard else GameLocale.text("Reanimate: %s summons %s.")) % [GameLocale.text(source.name),GameLocale.text(companion.name)],turn)
 resolve_turn_blessing(turn)
 if winner!=-1:return
 refresh_auras()
 draw(turn)
 if winner!=-1:return
 if turn == 0 and has_adventure_power("turn_buff_weakest") and not p.board.is_empty():
  var weakest: Dictionary = {}
  var weakest_atk: int = 999999
  for ally in p.board:
   if ally.health <= 0: continue
   var atk: int = physical_attack(ally)
   if atk < weakest_atk:
    weakest_atk = atk
    weakest = ally
  if not weakest.is_empty():
   grant_stats(weakest, 1, 0)
   weakest["iron_discipline_bonus"] = int(weakest.get("iron_discipline_bonus", 0)) + 1
   last_action["iron_discipline"] = {"side": 0, "id": weakest.id, "amount": 1}
   log_event(GameLocale.text("Iron Discipline: %s gains +1 permanent attack.") % GameLocale.text(weakest.name), 0)
 if turn==0 and (p.max_mana==1 or (p.max_mana==2 and has_adventure_power("mana_flow"))) and "extra_draw" in adventure_rules.get("powers",[]):draw(0)
 if winner!=-1:return
 for observer in p.board.duplicate():
  if observer.health<=0:continue
  for i in range(int(observer.get("turn_draw",0))):
   log_event(GameLocale.text("%s: extra draw at start of turn.") % GameLocale.text(observer.name),turn)
   draw(turn)
   if winner!=-1:return

func resolve_turn_blessing(side: int) -> void:
 var sources: Array=players[side].board.filter(func(unit):return unit.health>0 and int(unit.get("turn_blessing",0))>0)
 if sources.is_empty():return
 var previous_action:=last_action
 last_action={"dead":[]}
 for source in sources:
  if source.health<=0:continue
  var amount: int=source.turn_blessing
  var wounded: Array=players[side].board.filter(func(ally):
   return ally.id!=source.id and ally.health>0 and ally.health<ally.max_health and not ally.get("wall",false) and not has_type(ally,CardData.CreatureType.ARTIFACT))
  if not wounded.is_empty():
   var ally: Dictionary=wounded.pick_random()
   var before: int=ally.health
   apply_healing(side,ally,amount,side)
   if is_undead(ally):
    if not last_action.has("cure_hits"):last_action["cure_hits"]=[]
    last_action.cure_hits.append({"side":side,"id":ally.id,"castle":false,"amount":before-int(ally.health),"damage_type":CardData.DamageType.MAGIC})
  elif not players[1-side].board.is_empty():
   var target: Dictionary=players[1-side].board.pick_random()
   var dealt:=apply_radiant_damage(target,amount)
   if not last_action.has("radiant_hits"):last_action["radiant_hits"]=[]
   last_action.radiant_hits.append({"side":1-side,"id":target.id,"castle":false,"amount":dealt,"damage_type":CardData.DamageType.RADIANT})
   log_event(GameLocale.text("Dawn Blessing: %s takes %d radiant damage.") % [GameLocale.text(target.name),dealt],side)
  else:continue
  remove_dead()
  refresh_auras()
  check_winner()
  if winner!=-1:break
 if last_action.has("healed") or last_action.has("radiant_hits") or last_action.has("cure_hits"):previous_action["turn_blessing"]=last_action
 last_action=previous_action

func spend_mana(p: Dictionary, amount: int) -> void:
 var paid: int=maxi(0,amount)
 p.mana=maxi(0,int(p.mana)-paid)
 # Mana temporária é sempre consumida antes das gemas normais.
 p.temporary_mana=maxi(0,int(p.get("temporary_mana",0))-paid)

func perform_impulsive_attack(side: int) -> bool:
 if opening or winner!=-1 or side!=turn or side not in [0,1]:return false
 for index in range(players[side].board.size()):
  var unit: Dictionary=players[side].board[index]
  if unit.health<=0 or not (unit.get("impulsive",false) or unit.get("turn_impulsive",false)) or not unit.ready or unit.get("attacked_this_turn",false):continue
  var target: int=preferred_attack_target(side,index)
  if target==-2:continue
  var title: String=unit.name
  if act(side,index,target,false):
   last_action["impulsive"]=true
   log_event(GameLocale.text("Reckless: %s attacks before the turn ends.") % GameLocale.text(title),side)
   return true
 return false

func automatic_hunt_targets(side: int,index: int) -> Array:
 var result: Array=[]
 if opening or winner!=-1 or side not in [0,1] or side!=turn or index<0 or index>=players[side].board.size():return result
 var attacker: Dictionary=players[side].board[index]
 if attacker.health<=0 or not attacker.get("end_random_attack",false) or attacker.get("end_random_attack_used",false) or attacker.get("rooted",false) or attacker.get("wall",false) or physical_attack(attacker)<=0:return result
 for owner in [side,1-side]:
  for i in range(players[owner].board.size()):
   var victim: Dictionary=players[owner].board[i]
   if victim.health<=0 or victim.get("stealth",false) or is_same(attacker,victim) or unit_faction(victim)==CardData.Faction.WASTES:continue
   result.append({"side":owner,"index":i})
 return result

func perform_automatic_hunt(side: int) -> bool:
 if side not in [0,1] or side!=turn or winner!=-1:return false
 for index in range(players[side].board.size()):
  var candidates:=automatic_hunt_targets(side,index)
  if candidates.is_empty():continue
  var chosen: Dictionary=candidates.pick_random()
  if act(side,index,int(chosen.index),false,int(chosen.side),true):
   last_action["automatic_hunt"]=true
   return true
 return false

func end_turn(side: int) -> bool:
 if discovery_side>=0 or opening or side != turn or winner != -1:
  return false
 # Forced attacks happen while turn bonuses and attack restrictions still apply.
 for i in range(MAX_BOARD):
  if not perform_impulsive_attack(side):break
  if winner!=-1:return true
 for i in range(MAX_BOARD):
  if not perform_automatic_hunt(side):break
  if winner!=-1:return true
 log_event(GameLocale.text("%s: Ended the turn.") % side_name(side))
 for player in players:
  for unit in player.board:
   unit["turn_attack"]=int(unit.get("turn_attack",0))-int(unit.get("pack_turn_attack",0))
   unit["pack_turn_attack"]=0
 for unit in players[side].board:
  unit["turn_attack"]=0
  unit["turn_flying"]=false
  unit["turn_first_strike"]=false
  unit["turn_swift"]=false
  unit["turn_impulsive"]=false
 for unit in players[side].board:unit["bleeding"]=0;unit["rooted"]=false
 resolve_poison(side)
 resolve_regeneration(side)
 if winner==-1:resolve_end_turn_attack(side)
 for unit in players[side].board:
  if int(unit.get("nature_regen_turns",0))>0:
   unit.nature_regen_turns-=1
   if unit.nature_regen_turns==0:unit.regeneration=maxi(0,int(unit.regeneration)-2)
 var p: Dictionary=players[side]
 if int(p.get("temporary_mana",0))>0:
  p.mana=maxi(0,int(p.mana)-int(p.temporary_mana))
  p.temporary_mana=0
 if winner != -1:
  return true
 turn = 1 - turn
 begin_turn()
 return true

func resolve_end_turn_attack(side: int) -> void:
 var buffs: Array=[]
 for source in players[side].board:
  var amount: int=int(source.get("end_turn_attack",0))
  if source.health<=0 or amount<=0:continue
  var candidates: Array=players[side].board.filter(func(ally):return ally.health>0 and ally.id!=source.id)
  if candidates.is_empty():continue
  var ally: Dictionary=candidates.pick_random()
  grant_stats(ally,amount,0)
  buffs.append({"side":side,"id":ally.id,"source":source.id,"castle":false,"amount":amount})
  log_event(GameLocale.text("Forge: %s grants +%d attack to %s.") % [GameLocale.text(source.name),amount,GameLocale.text(ally.name)],side)
 if not buffs.is_empty():last_action["end_turn_buffs"]=buffs

func spell_hand_indices(side: int) -> Array[int]:
 var out: Array[int] = []
 var hand: Array = players[side].hand
 for i in range(hand.size()):
  var c: Dictionary = CARDS.get(hand[i], {})
  if int(c.get("card_type", 0)) == CardData.CardType.SPELL:
   out.append(i)
 return out

func can_play(side: int,hand_index: int,target: int=-1,target_side: int=-1) -> bool:
 if discovery_side>=0 or opening or winner!=-1 or side!=turn or side<0 or side>1:return false
 var p: Dictionary=players[side]
 if hand_index<0 or hand_index>=p.hand.size() or p.board.size()>=MAX_BOARD:return false
 var card: Dictionary=CARDS[p.hand[hand_index]]
 if card.get("card_type",0)==CardData.CardType.SPELL or p.mana<card.cost:return false
 if int(card.get("entry_effect",0))==CardData.EntryEffect.PAY_MANA_OR_DISCARD_SPELL:
  if p.mana<effective_spell_cost(side,card)+1 and spell_hand_indices(side).is_empty():return false
 var targets:=entry_target_options(side,card)
 if targets.is_empty():return target==-1 and target_side==-1
 var owner:=entry_target_side(side,card) if target_side==-1 else target_side
 return {"side":owner,"index":target} in targets

func play(side: int, hand_index: int,target: int=-1,entry_choice: String="",target_side: int=-1) -> bool:
 if not can_play(side,hand_index,target,target_side):return false
 var p: Dictionary=players[side]
 var key: String=p.hand[hand_index]
 var card: Dictionary=CARDS[key]
 if int(card.get("entry_effect",0))==CardData.EntryEffect.GRANT_ROGUE_CHOICE and target>=0 and entry_choice not in ["loot","envenom"]:return false
 if int(card.get("entry_effect",0))==CardData.EntryEffect.GRANT_SMITH_CHOICE and target>=0 and entry_choice not in ["attack","armor"]:return false
 if int(card.get("entry_effect",0))==CardData.EntryEffect.PAY_MANA_OR_DISCARD_SPELL:
  var can_pay_extra: bool=p.mana>=effective_spell_cost(side,card)+1
  var has_spell: bool=not spell_hand_indices(side).is_empty()
  if entry_choice.is_empty():entry_choice="pay_mana" if can_pay_extra else "discard_spell"
  if entry_choice not in ["pay_mana","discard_spell"]:return false
  if entry_choice=="pay_mana" and not can_pay_extra:return false
  if entry_choice=="discard_spell" and not has_spell:return false
 spend_mana(p,effective_spell_cost(side,card))
 p.hand.remove_at(hand_index)
 if side==0 and has_adventure_power("spell_castle_heal") and players[0].hp<int(players[0].get("max_hp",players[0].hp)):
  players[0].hp+=1
  log_event(GameLocale.text("Vital Essence: Your castle recovers 1 health."),0)
 var unit: Dictionary=spawn_unit(side,key)
 if side==0:apply_adventure_keyword(unit)
 last_action = {"kind": "summon", "side": side, "attacker": unit.id, "card": key, "dead": []}
 match int(card.get("entry_effect",0)):
  CardData.EntryEffect.DISCOVER_SPELL:
   var options := collectible_spells(side,CardData.Faction.MAGE)
   options.shuffle()
   discovery_options.assign(options.slice(0,3))
   if not discovery_options.is_empty():discovery_side=side
  CardData.EntryEffect.BUFF_ALLY,CardData.EntryEffect.BUFF_MONSTER_UNDEAD:
   if target>=0:
    var ally: Dictionary=p.board[target]
    if card.get("entry_undead_permanent",false):
     if is_undead(ally):
      var ua: int=int(card.get("entry_attack",0))
      var uh: int=int(card.get("entry_health",0))
      grant_stats(ally,ua,uh)
      last_action["buff_target"]=ally.id
      last_action["buff_attack"]=ua
      last_action["buff_health"]=uh
      log_event(GameLocale.text("Call: %s grants +%d/+%d to %s.") % [GameLocale.text(card.name),ua,uh,GameLocale.text(ally.name)])
     else:
      var ta: int=int(card.get("entry_attack",0))
      ally["turn_attack"]=int(ally.get("turn_attack",0))+ta
      last_action["buff_target"]=ally.id
      last_action["buff_attack"]=ta
      last_action["buff_health"]=0
      log_event(GameLocale.text("Call: %s grants +%d attack this turn to %s.") % [GameLocale.text(card.name),ta,GameLocale.text(ally.name)])
    else:
     var attack_bonus: int=card.get("entry_attack",0)
     var health_bonus:=entry_health_bonus(card,ally)
     grant_stats(ally,attack_bonus,health_bonus)
     last_action["buff_target"]=ally.id
     last_action["buff_attack"]=attack_bonus
     last_action["buff_health"]=health_bonus
     if health_bonus==0:
      log_event(GameLocale.text("Call: %s grants +%d attack to %s.") % [GameLocale.text(card.name),attack_bonus,GameLocale.text(ally.name)])
     elif attack_bonus!=0:
      log_event(GameLocale.text("Call: %s grants +%d/+%d to %s.") % [GameLocale.text(card.name),attack_bonus,health_bonus,GameLocale.text(ally.name)])
     else:
      log_event(GameLocale.text("Call: %s grants +%d health to %s.") % [GameLocale.text(card.name),health_bonus,GameLocale.text(ally.name)])
  CardData.EntryEffect.GRANT_SMITH_CHOICE:
   if target>=0:
    var ally: Dictionary=p.board[target]
    if entry_choice=="attack":
     grant_stats(ally,int(card.entry_value),0)
     last_action["buff_target"]=ally.id
     last_action["buff_attack"]=int(card.entry_value)
     log_event(GameLocale.text("Call: %s grants +%d attack to %s.") % [GameLocale.text(card.name),card.entry_value,GameLocale.text(ally.name)])
    else:
     ally.armor+=int(card.entry_secondary)
     last_action["buff_target"]=ally.id
     last_action["buff_armor"]=int(card.entry_secondary)
     log_event(GameLocale.text("Call: %s grants +%d Armor to %s.") % [GameLocale.text(card.name),card.entry_secondary,GameLocale.text(ally.name)])
  CardData.EntryEffect.GRANT_ROGUE_CHOICE:
   if target>=0:
    var ally: Dictionary=p.board[target]
    var amount: int=int(card.entry_value) if entry_choice=="loot" else int(card.entry_secondary)
    ally[entry_choice]=int(ally.get(entry_choice,0))+amount
    last_action["buff_target"]=ally.id
    last_action["granted_ability"]=entry_choice
    last_action["granted_amount"]=amount
    log_event(GameLocale.text("Call: %s grants %s %d to %s.") % [GameLocale.text(card.name),GameLocale.text("Pickpocket") if entry_choice=="loot" else GameLocale.text("Envenom"),amount,GameLocale.text(ally.name)])
  CardData.EntryEffect.WHIP_ALLY:
   if target>=0:
    var ally: Dictionary=p.board[target]
    grant_stats(ally,int(card.entry_attack),0)
    var dealt: int=damage(ally,int(card.entry_value))
    last_action["buff_target"]=ally.id
    last_action["buff_attack"]=int(card.entry_attack)
    last_action["whip_target"]={"side":side,"id":ally.id}
    last_action["entry_damage"]=[{"side":side,"id":ally.id,"castle":false,"amount":dealt}]
    log_event(GameLocale.text("Call: %s grants +%d attack and deals %d physical damage to %s.") % [GameLocale.text(card.name),card.entry_attack,dealt,GameLocale.text(ally.name)],side)
    remove_dead()
  CardData.EntryEffect.ARMOR_ALLY:
   if target>=0:
    var ally: Dictionary=p.board[target]
    ally.armor+=int(card.entry_value)
    last_action["buff_target"]=ally.id
    last_action["buff_armor"]=card.entry_value
    log_event(GameLocale.text("Call: %s grants +%d Armor to %s.") % [GameLocale.text(card.name),card.entry_value,GameLocale.text(ally.name)])
  CardData.EntryEffect.POISON_ALL_ENEMIES:
   var affected:=0
   for victim in players[1-side].board:
    if victim.health>0 and int(card.entry_value)>0 and apply_poison(victim,int(card.entry_value)):
     record_poison(1-side,victim,int(card.entry_value))
     affected+=1
   log_event(GameLocale.text("Call: %s applies Poison %d to %d enemy creature(s).") % [GameLocale.text(card.name),card.entry_value,affected])
  CardData.EntryEffect.DAMAGE_ENEMY,CardData.EntryEffect.DAMAGE_CREATURE:
   if target>=0:
    var owner: int=1-side if target_side==-1 else target_side
    var victim: Dictionary=players[owner].board[target]
    var dealt: int=damage(victim,int(card.entry_value))
    last_action["entry_damage"]=[{"side":owner,"id":victim.id,"castle":false,"amount":dealt}]
    if key=="wastes_spineback":last_action["entry_arrow"]=true
    log_event(GameLocale.text("Call: %s deals %d physical damage to %s.") % [GameLocale.text(card.name),dealt,GameLocale.text(victim.name)],side)
    remove_dead()
  CardData.EntryEffect.DESTROY_OUTSIDER_AND_STRONGEST:
   var outsiders: Array=p.board.filter(func(ally):return ally.health>0 and ally.id!=creature_boss_id and unit_faction(ally)!=CardData.Faction.VILLAGER)
   var strongest: Dictionary={}
   for enemy in players[1-side].board:
    if enemy.health<=0:continue
    if strongest.is_empty() or physical_attack(enemy)>physical_attack(strongest):strongest=enemy
   var bento_targets: Array=[]
   if not strongest.is_empty():
    if strongest.id==creature_boss_id:
     var dealt: int=damage(strongest,int(card.attack))
     bento_targets.append({"side":1-side,"id":strongest.id,"ally":false,"damage":dealt})
     log_event(GameLocale.text("Call: %s deals %d physical damage to %s (immune to destruction).") % [GameLocale.text(card.name),dealt,GameLocale.text(strongest.name)],side)
    else:
     strongest.health=0
     bento_targets.append({"side":1-side,"id":strongest.id,"ally":false})
     log_event(GameLocale.text("Chamado: %s ceifa %s.") % [GameLocale.text(card.name),GameLocale.text(strongest.name)],side)
   if not outsiders.is_empty():
    var outsider: Dictionary=outsiders.pick_random()
    outsider.health=0
    bento_targets.append({"side":side,"id":outsider.id,"ally":true})
    log_event(GameLocale.text("Chamado: %s ceifa o aliado %s.") % [GameLocale.text(card.name),GameLocale.text(outsider.name)],side)
   if not bento_targets.is_empty():last_action["bento_targets"]=bento_targets
   remove_dead()
  CardData.EntryEffect.TRANSFORM_INTO_ZOMBIES:
   var transformed: Array=[]
   if target>=0:
    var enemy_id: int=int(players[1-side].board[target].id)
    transform_into_zombie(1-side,target,"silas_enemy_zombie")
    transformed.append({"side":1-side,"id":enemy_id})
    refresh_auras()
   var ally_candidates: Array[int]=[]
   for index in range(players[side].board.size()):
    var candidate: Dictionary=players[side].board[index]
    if int(candidate.id)==int(unit.id) or not can_transform_into_zombie(candidate):continue
    ally_candidates.append(index)
   if not ally_candidates.is_empty():
    var ally_index: int=ally_candidates.pick_random()
    var ally_id: int=int(players[side].board[ally_index].id)
    transform_into_zombie(side,ally_index,"silas_ally_zombie")
    transformed.append({"side":side,"id":ally_id})
   if not transformed.is_empty():last_action["zombie_transforms"]=transformed
  CardData.EntryEffect.RETURN_CREATURE:
   if target>=0:
    var owner:=entry_target_side(side,card) if target_side==-1 else target_side
    var returned: Dictionary=players[owner].board.pop_at(target)
    players[owner].hand.append(returned.key)
    last_action["returned"]={"side":owner,"id":returned.id}
    log_event(GameLocale.text("Call: %s returns %s to its owner\'s hand.") % [GameLocale.text(card.name),GameLocale.text(returned.name)],side)
  CardData.EntryEffect.POISON_ENEMY:
   if target>=0:
    var victim: Dictionary=players[1-side].board[target]
    if apply_poison(victim,int(card.entry_value)):
     last_action["poison_target"]=victim.id
     record_poison(1-side,victim,int(card.entry_value))
     log_event(GameLocale.text("Call: %s applies Poison %d to %s.") % [GameLocale.text(card.name),card.entry_value,GameLocale.text(victim.name)])
    else:
     last_action["poison_immune_target"]={"side":1-side,"id":victim.id}
     log_event(GameLocale.text("%s is immune to Poison.") % GameLocale.text(victim.name))
  CardData.EntryEffect.SUMMON_AFTER_HUMAN_DEATH:
   if human_has_died():
    var companion: Dictionary=spawn_unit(side,String(card.entry_summon_key))
    if not companion.is_empty():
     last_action["spawned"]=[{"side":side,"id":companion.id,"key":companion.key}]
     log_event(GameLocale.text("Call: %s summons a Ghoul after a Human dies.") % GameLocale.text(card.name))
    else:log_event(GameLocale.text("%s\'s Call: no room for the Ghoul.") % GameLocale.text(card.name))
   else:log_event(GameLocale.text("%s\'s Call: no Human has died this match.") % GameLocale.text(card.name))
  CardData.EntryEffect.SUMMON:
   var companion: Dictionary=spawn_unit(side,String(card.entry_summon_key))
   if not companion.is_empty():
    last_action["spawned"]=[{"side":side,"id":companion.id,"key":companion.key}]
    log_event(GameLocale.text("Call: %s summons %s.") % [GameLocale.text(card.name),GameLocale.text(companion.name)])
   else:
    log_event(GameLocale.text("%s\'s Call: no room to summon.") % GameLocale.text(card.name))
  CardData.EntryEffect.PAY_MANA_OR_DISCARD_SPELL:
   if entry_choice=="pay_mana":
    spend_mana(p,1)
    log_event(GameLocale.text("Call: %s consumes 1 extra mana.") % GameLocale.text(card.name),side)
   else:
    var spell_idxs: Array[int]=spell_hand_indices(side)
    if not spell_idxs.is_empty():
     var drop_i: int=spell_idxs.pick_random()
     var dropped_key: String=p.hand[drop_i]
     p.hand.remove_at(drop_i)
     log_event(GameLocale.text("Call: %s discards %s.") % [GameLocale.text(card.name),GameLocale.text(CARDS[dropped_key].name)],side)
  CardData.EntryEffect.HEAL_ALLIES,CardData.EntryEffect.HEAL_ALLIES_AND_DAMAGE_ENEMIES:
   for ally in p.board:
    if ally.health<=0 or ally.get("wall",false) or has_type(ally,CardData.CreatureType.ARTIFACT):continue
    var undead: bool=is_undead(ally)
    var before: int=int(ally.health)
    apply_healing(side,ally,int(card.entry_value),side)
    if undead:
     if not last_action.has("entry_damage"):last_action["entry_damage"]=[]
     last_action.entry_damage.append({"side":side,"id":ally.id,"castle":false,"amount":maxi(0,before-int(ally.health))})
   log_event(GameLocale.text("Call: %s applies Heal %d to all allied creatures.") % [GameLocale.text(card.name),card.entry_value],side)
   if card.entry_effect==CardData.EntryEffect.HEAL_ALLIES_AND_DAMAGE_ENEMIES:
    last_action["holy_nova"]=true
    last_action["damage_type"]=CardData.DamageType.RADIANT
    var restored: int=mini(int(card.entry_value),int(p.get("max_hp",20))-int(p.hp))
    p.hp+=restored
    record_heal(side,{},restored,true)
    var hits: Array=last_action.get("entry_damage",[])
    var amount: int=card.entry_secondary
    for victim in players[1-side].board:
     if victim.health<=0 or victim.get("spell_immune",false):continue
     var dealt: int=apply_radiant_damage(victim,amount)
     hits.append({"side":1-side,"id":victim.id,"castle":false,"amount":dealt,"antimagic_blocked":dealt==0 and amount>0,"damage_type":CardData.DamageType.RADIANT})
    last_action["entry_damage"]=hits
    log_event(GameLocale.text("Call: %s deals %d radiant damage to enemies, doubled against Undead.") % [GameLocale.text(card.name),amount],side)
   remove_dead()
  CardData.EntryEffect.BUFF_OTHER_ALLIES:
   var recipients: Array=[]
   for ally in p.board:
    if ally.health>0 and not is_same(ally,unit):
     grant_stats(ally,int(card.entry_attack),int(card.entry_health))
     recipients.append(ally.id)
   last_action["buff_targets"]=recipients
   last_action["buff_attack"]=card.entry_attack
   last_action["buff_health"]=card.entry_health
   log_event(GameLocale.text("Call: %s grants +%d/+%d to %d other allies.") % [GameLocale.text(card.name),card.entry_attack,card.entry_health,recipients.size()])
 log_event(GameLocale.text("%s: Summoned %s.") % [side_name(side), GameLocale.text(card.name)])
 refresh_auras()
 return true

func collectible_spells(side: int,faction: int=-1) -> Array[String]:
 var spells: Array[String]=[]
 for key in CARD_DATA:
  var card: CardData=CARD_DATA[key]
  if faction>=0 and card.faction!=faction:continue
  if card.collectible and not card.adventure_only and card.card_type==CardData.CardType.SPELL and (not card.neutral_deck_only or players[side].neutral_deck):
   spells.append(key)
 return spells

func resolve_discovery(side: int,key: String) -> bool:
 if side not in [0,1] or side!=discovery_side or side!=turn or winner!=-1 or key not in discovery_options:return false
 if players[side].hand.size()>=MAX_HAND_SIZE:return false
 players[side].hand.append(key)
 discovery_side=-1
 discovery_options.clear()
 last_action={"kind":"discover","side":side,"dead":[]}
 log_event(GameLocale.text("%s: Discovered a spell.") % side_name(side),side)
 return true

static func is_undead(unit: Dictionary) -> bool:
 return int(unit.get("creature_type",-1))==CardData.CreatureType.UNDEAD or String(unit.get("key",""))=="adventure_buried_king"

func human_has_died() -> bool:
 return human_deaths[0]>0 or human_deaths[1]>0

static func has_type(unit: Dictionary,value: int) -> bool:
 var kind:int=int(unit.get("creature_type",-1))
 return kind==value

func record_death(owner: int,unit: Dictionary) -> void:
 var id: int=int(unit.get("id",-1))
 if recorded_deaths.has(id):return
 recorded_deaths[id]=true
 log_event(GameLocale.text("%s: Lost %s.") % [side_name(owner),GameLocale.text(unit.name)], owner)
 if int(unit.get("creature_type",-1))==CardData.CreatureType.HUMAN:human_deaths[owner]+=1
 for observer in players[owner].board:
  var amount: int=int(observer.get("soul_harvest",0))
  if observer.health<=0 or observer.id==id or amount<=0:continue
  grant_stats(observer,amount,amount)
  if not last_action.has("soul_harvest_buffs"):last_action["soul_harvest_buffs"]=[]
  last_action.soul_harvest_buffs.append({"side":owner,"id":observer.id,"amount":amount})
  log_event(GameLocale.text("Soul Harvest: %s gains +%d/+%d.") % [GameLocale.text(observer.name),amount,amount],owner)
 # Scavengers feed on deaths from either side. Dead sources never recover.
 for side in range(players.size()):
  for observer in players[side].board:
   var amount: int=int(observer.get("carrion",0))
   if observer.health<=0 or observer.id==id or amount<=0:continue
   var restored: int=mini(amount,maxi(0,int(observer.get("max_health",CARD_DATA[observer.key].health))-int(observer.health)))
   if restored<=0:continue
   observer.health+=restored
   if not last_action.has("carrion_heals"):last_action["carrion_heals"]=[]
   last_action.carrion_heals.append({"side":side,"id":observer.id,"castle":false,"amount":restored})
   log_event(GameLocale.text("Carrion: %s recovers %d health.") % [GameLocale.text(observer.name),restored],side)

func remove_dead() -> void:
 var replacements: Array[Dictionary]=[]
 for owner in range(players.size()):
  var board: Array=players[owner].board
  for index in range(board.size()):
   var unit: Dictionary=board[index]
   if unit.health<=0:
    var summon_key: String=unit.get("death_summon_key","")
    if not summon_key.is_empty() and not recorded_deaths.has(unit.id):
     replacements.append({"owner":owner,"index":index,"key":summon_key})
    record_death(owner,unit)
    if not last_action.has("dead"):last_action["dead"]=[]
    if not last_action.dead.any(func(v):return v.side==owner and v.id==unit.id):last_action.dead.append({"side":owner,"id":unit.id})
 for replacement in replacements:
  var owner: int=replacement.owner
  var token:=create_board_unit(owner,replacement.key)
  if token.is_empty():continue
  players[owner].board[replacement.index]=token
  log_event(GameLocale.text("Last Rite: %s returns to play.") % GameLocale.text(token.name),owner)
 for owner in range(players.size()):
  players[owner].board=players[owner].board.filter(func(u):return u.health>0)

func apply_healing(owner: int,unit: Dictionary,amount: int,source_side: int=-1) -> int:
 if unit.get("crypt_sentence",false):
  return 0
 if is_undead(unit):
  var dealt: int=damage(unit,amount,true)
  last_action["undead_damage"]=true
  last_action["amount"]=dealt
  last_action["antimagic_blocked"]=dealt==0 and amount>0
  log_event(GameLocale.text("%s takes %d magic damage from Heal.") % [GameLocale.text(unit.name),dealt])
  if dealt>0:trigger_devotion(owner if source_side<0 else source_side)
  return 0
 var restored: int=mini(amount,int(unit.get("max_health",CARD_DATA[unit.key].health))-int(unit.health))
 unit.health+=restored
 record_heal(owner,unit,restored)
 if restored>0:log_event(GameLocale.text("%s recovers %d health from Heal.") % [GameLocale.text(unit.name),restored])
 return restored

static func is_poison_immune(unit: Dictionary) -> bool:
 return unit.get("wall",false) or unit.get("poison_immune",false) or is_undead(unit) or has_type(unit,CardData.CreatureType.ARTIFACT)

static func apply_poison(unit: Dictionary,amount: int,persistent: bool=false) -> bool:
 if is_poison_immune(unit):
  unit.poison=0
  unit.persistent_poison=0
  return false
 unit.poison=int(unit.get("poison",0))+amount
 if persistent:unit.persistent_poison=int(unit.get("persistent_poison",0))+amount
 return true

func record_poison(side: int,unit: Dictionary,amount: int,castle: bool=false) -> void:
 if castle or amount<=0 or unit.get("wall",false):return
 if not last_action.has("poisoned"):last_action["poisoned"]=[]
 last_action.poisoned.append({"side":side,"id":-1 if castle else unit.id,"castle":castle,"amount":amount})
 log_event(GameLocale.text("%s receives Poison %d.") % [GameLocale.text(unit.name),amount])

func record_heal(side: int,unit: Dictionary,amount: int,castle: bool=false) -> void:
 var cleansed: int=0 if castle else int(unit.get("poison",0))+int(unit.get("bleeding",0))
 if not castle:unit.poison=0;unit.persistent_poison=0;unit.bleeding=0
 if amount<=0 and cleansed<=0:return
 if not last_action.has("healed"):last_action["healed"]=[]
 last_action.healed.append({"side":side,"id":-1 if castle else unit.id,"castle":castle,"amount":amount,"cleansed":cleansed})
 if cleansed>0:log_event(GameLocale.text("Heal removes harmful effects from %s.") % GameLocale.text(unit.name))
 if amount<=0:return
 trigger_devotion(side)

func trigger_devotion(side: int) -> void:
 for observer in players[side].board:
  var bonus: int=int(observer.get("devotion",0))
  if observer.health<=0 or bonus<=0:continue
  grant_stats(observer,bonus,bonus)
  if not last_action.has("devotion_buffs"):last_action["devotion_buffs"]=[]
  last_action.devotion_buffs.append({"side":side,"id":observer.id,"amount":bonus})
  log_event(GameLocale.text("Devotion: %s gains +%d/+%d after an allied Heal.") % [GameLocale.text(observer.name),bonus,bonus],side)

func attack_blockers(side: int,index: int,target: int) -> Array[int]:
 var result: Array[int]=[]
 if opening or winner!=-1 or turn!=side or side<0 or side>1:return result
 if index<0 or index>=players[side].board.size():return result
 var unit: Dictionary=players[side].board[index]
 if not unit.ready or unit.get("wall",false) or has_flying(unit) or physical_attack(unit)<=0:return result
 var guards:=blockers(1-side,unit)
 if not guards.is_empty() and target not in guards:result.assign(guards)
 return result

static func damage(unit: Dictionary, amount: int, magical: bool = false) -> int:
 if magical and unit.get("spell_immune",false):return 0
 if magical and amount>0 and int(unit.get("antimagic",0))>0:
  unit.antimagic-=1
  return 0
 var dealt: int = amount if magical else maxi(0, amount - int(unit.armor))
 unit.health -= dealt
 return dealt

static func apply_radiant_damage(unit: Dictionary,amount: int) -> int:
 return damage(unit,amount*2 if is_undead(unit) else amount,true)

func apply_necrotic_damage(owner: int,unit: Dictionary,amount: int) -> int:
 if amount<=0 or unit.health<=0 or unit.get("spell_immune",false) or has_type(unit,CardData.CreatureType.ARTIFACT):return 0
 if is_undead(unit):
  var restored: int=mini(amount,maxi(0,int(unit.get("max_health",CARD_DATA[unit.key].health))-int(unit.health)))
  if restored>0:
   unit.health+=restored
   if not last_action.has("healed"):last_action["healed"]=[]
   last_action.healed.append({"side":owner,"id":unit.id,"castle":false,"amount":restored,"cleansed":0})
   log_event(GameLocale.text("Necrotic energy: %s recovers %d health.") % [GameLocale.text(unit.name),restored],owner)
  return -restored
 var dealt: int=damage(unit,amount,true)
 log_event(GameLocale.text("%s takes %d necrotic damage.") % [GameLocale.text(unit.name),dealt])
 return dealt

func can_necrotic_target(side: int,index: int,owner: int,target: int) -> bool:
 if discovery_side>=0 or opening or winner!=-1 or side!=turn or side not in [0,1] or owner not in [0,1]:return false
 if index<0 or index>=players[side].board.size():return false
 var actor: Dictionary=players[side].board[index]
 if actor.health<=0 or not actor.ready or int(actor.get("necrotic_damage",0))<=0 or players[side].mana<int(actor.get("magic_cost",1)):return false
 if target==-1:return owner==1-side and not (side==0 and creature_boss_id>=0)
 if target<0 or target>=players[owner].board.size():return false
 var victim: Dictionary=players[owner].board[target]
 return victim.health>0 and not victim.get("stealth",false) and not victim.get("spell_immune",false) and not has_type(victim,CardData.CreatureType.ARTIFACT) and (owner!=side or is_undead(victim))

func necrotic_shot(side: int,index: int,owner: int,target: int) -> bool:
 if not can_necrotic_target(side,index,owner,target):return false
 var actor: Dictionary=players[side].board[index]
 var amount: int=int(actor.necrotic_damage)+magic_bonus(side)
 last_action={"kind":"magic","side":side,"attacker":actor.id,"target_side":owner,"target":-1 if target<0 else players[owner].board[target].id,"castle":target<0,"damage_type":CardData.DamageType.NECROTIC,"dead":[]}
 actor.ready=false;actor.exhausting_action_taken=true;actor.actions_taken=int(actor.get("actions_taken",0))+1
 spend_mana(players[side],int(actor.get("magic_cost",1)))
 if target<0:
  resolve_castle_traps(owner,actor,true)
  if actor.health<=0:
   last_action["trap_stopped"]=true;last_action["amount"]=0
   remove_dead();refresh_auras();check_winner();return true
  players[owner].hp-=amount;last_action["amount"]=amount
  log_event(GameLocale.text("Necrotic Shot deals %d damage to the %s.") % [amount,castle_name(owner)],side)
 else:
  var victim: Dictionary=players[owner].board[target]
  last_action["necrotic_healing"]=is_undead(victim)
  var result: int=apply_necrotic_damage(owner,victim,amount)
  last_action["amount"]=maxi(0,result)
  last_action["antimagic_blocked"]=result==0 and not is_undead(victim)
 trigger_resonance(side);trigger_bleeding(actor,side)
 remove_dead();refresh_auras();check_winner()
 return true

func necrotic_target_score(side: int,owner: int,victim: Dictionary,amount: int) -> int:
 if victim.health<=0 or victim.get("spell_immune",false) or has_type(victim,CardData.CreatureType.ARTIFACT):return 0
 if is_undead(victim):
  var recovered: int=mini(amount,maxi(0,int(victim.get("max_health",victim.health))-int(victim.health)))
  return recovered*3*(1 if owner==side else -1)
 return ai_magic_score(victim,amount) if owner!=side else 0

func ai_necrotic_target(side: int,index: int) -> Dictionary:
 var best: Dictionary={};var score: int=0
 var amount: int=int(players[side].board[index].get("necrotic_damage",0))+magic_bonus(side)
 for owner in range(2):
  for target in range(-1,players[owner].board.size()):
   if not can_necrotic_target(side,index,owner,target):continue
   var value: int=(100 if players[owner].hp<=amount else 2) if target<0 else necrotic_target_score(side,owner,players[owner].board[target],amount)
   if value>score:score=value;best={"side":owner,"index":target}
 return best

func blockers(side: int, attacker: Dictionary = {}) -> Array[int]:
 var result: Array[int] = []
 var attacker_harmless: bool = attacker.get("harmless", false)
 var attacker_atk: int = physical_attack(attacker) if attacker_harmless else 0
 for i in range(players[side].board.size()):
  var candidate: Dictionary = players[side].board[i]
  if candidate.get("block", 0) > 0 and not candidate.get("stealth",false) and not candidate.get("crypt_sentence",false):
   if attacker_harmless and physical_attack(candidate) > attacker_atk:
    continue
   result.append(i)
 return result

func can_target(side: int, index: int, target: int, magical: bool = false, target_side: int=-1) -> bool:
 if magical and side in [0,1] and index>=0 and index<players[side].board.size() and int(players[side].board[index].get("necrotic_damage",0))>0:
  return can_necrotic_target(side,index,1-side if target_side<0 else target_side,target)
 if target_side>=0 and target_side!=1-side:return false
 if side==0 and target==-1 and creature_boss_id>=0:return false
 refresh_auras()
 if discovery_side>=0 or opening or winner != -1 or side != turn:
  return false
 var p: Dictionary = players[side]
 var foe: Dictionary = players[1 - side]
 if index < 0 or index >= p.board.size() or target < -1 or target >= foe.board.size():
  return false
 var unit: Dictionary = p.board[index]
 if not unit.ready:
  return false
 if target>=0 and foe.board[target].get("stealth",false):return false
 if magical and unit.get("root_power",false):return target>=0 and p.mana>=1 and not foe.board[target].get("spell_immune",false)
 if magical:
  return unit.get("magic_damage", 0) > 0 and p.mana >= unit.get("magic_cost", 1) and (target>=0 or (int(unit.get("magic_splash",0))==0 and not unit.get("call_lightning",false)))
 if unit.get("wall",false) or unit.get("rooted",false) or unit.get("crypt_sentence",false) or unit.get("end_random_attack",false) or physical_attack(unit) <= 0:
  return false
 if has_flying(unit):
  var reachers: Array=[]
  for j in range(foe.board.size()):
   if foe.board[j].get("reach",false) and not foe.board[j].get("stealth",false):reachers.append(j)
  return reachers.is_empty() or target in reachers
 var guards := blockers(1 - side, unit)
 return guards.is_empty() or target in guards

func has_magic_target(side: int,index: int) -> bool:
 if side in [0,1] and index>=0 and index<players[side].board.size() and int(players[side].board[index].get("necrotic_damage",0))>0:
  for owner in range(2):
   for target in range(-1,players[owner].board.size()):
    if can_necrotic_target(side,index,owner,target):return true
  return false
 if can_target(side,index,-1,true):return true
 for target in range(players[1-side].board.size()):
  if can_target(side,index,target,true):return true
 return false

func magic_hit_plan(side: int,index: int,target: int) -> Array:
 var result: Array=[]
 if target<0:return result
 var unit: Dictionary=players[side].board[index]
 var board: Array=players[1-side].board
 var splash: int=int(unit.get("magic_splash",0))
 var targets: Array=[target]
 if splash>0:
  if target>0:targets.append(target-1)
  if target+1<board.size():targets.append(target+1)
 var bonus: int=magic_bonus(side)
 for at in targets:
  var victim: Dictionary=board[at]
  var power: int=(int(unit.magic_damage) if at==target else splash)+bonus
  result.append({"index":at,"side":1-side,"id":victim.id,"castle":false,"power":power,"amount":0 if int(victim.get("antimagic",0))>0 else power})
 return result

func attack_forecast(side: int,index: int,target: int,magical: bool=false,target_side: int=-1) -> Dictionary:
 if not can_target(side,index,target,magical,target_side):return {}
 if magical and int(players[side].board[index].get("necrotic_damage",0))>0:
  var owner: int=1-side if target_side<0 else target_side
  var actor: Dictionary=players[side].board[index]
  var victim: Dictionary={} if target<0 else players[owner].board[target]
  var power: int=int(actor.necrotic_damage)+magic_bonus(side)
  var healing: bool=target>=0 and is_undead(victim)
  var warded: bool=not healing and target>=0 and int(victim.get("antimagic",0))>0
  var restored: int=mini(power,maxi(0,int(victim.get("max_health",victim.get("health",0)))-int(victim.get("health",0)))) if healing else 0
  var dealt: int=0 if healing or warded else power
  return {"damage":dealt,"healing":restored,"necrotic_healing":healing,"received":0,"absorbed":0,"flight_reduction":0,"counter_absorbed":0,"bleeding":int(actor.get("bleeding",0)),"warded":warded,"castle":target<0,"target_dies":not healing and dealt>=(players[owner].hp if target<0 else victim.health),"attacker_dies":int(actor.get("bleeding",0))>=actor.health,"damage_type":CardData.DamageType.NECROTIC}
 var attacker: Dictionary=players[side].board[index]
 var defender: Dictionary={} if target<0 else players[1-side].board[target]
 if not magical and target>=0:
  var exchange:=physical_exchange(attacker,defender)
  var bleeding: int=int(attacker.get("bleeding",0))
  if exchange.counter>0 and not attacker.get("wall",false) and not attacker.get("poison_immune",false):
   bleeding+=int(defender.get("bleed",0))
  return {"damage":exchange.dealt,"castle_damage":maxi(0,exchange.overflow-int(players[1-side].get("armor",0))),"received":exchange.received,"absorbed":exchange.absorbed,"flight_reduction":exchange.flight_reduction,"counter_absorbed":exchange.counter_absorbed,"bleeding":bleeding,"warded":false,"splash_hits":[],"castle":false,"target_dies":exchange.dealt>=int(defender.health),"attacker_dies":exchange.received+bleeding>=int(attacker.health),"attack_stopped":exchange.attack_stopped,"defender_first":exchange.defender_first,"slow_order":exchange.slow_order}
 var power: int=int(attacker.get("magic_damage",0))+magic_bonus(side) if magical else physical_attack(attacker)
 var armor: int=int(players[1-side].get("armor",0)) if target<0 else int(defender.get("armor",0))
 var absorbed: int=0 if magical else mini(power,maxi(0,armor))
 var warded: bool=magical and target>=0 and (int(defender.get("antimagic",0))>0 or defender.get("spell_immune",false))
 var dealt: int=0 if warded else maxi(0,power-absorbed)
 var bleeding: int=int(attacker.get("bleeding",0))
 var target_health: int=int(players[1-side].hp) if target<0 else int(defender.health)
 return {"damage":dealt,"castle_damage":0,"received":0,"absorbed":absorbed,"flight_reduction":0,"counter_absorbed":0,"bleeding":bleeding,"warded":warded,"splash_hits":magic_hit_plan(side,index,target) if magical and int(attacker.get("magic_splash",0))>0 else [],"castle":target<0,"target_dies":dealt>=target_health,"attacker_dies":bleeding>=int(attacker.health)+(int(attacker.get("resonance",0)) if magical else 0)}

func preferred_attack_target(side: int,index: int) -> int:
 if side==0 and creature_boss_id>=0:
  for i in range(players[1].board.size()):
   if players[1].board[i].id==creature_boss_id and can_target(side,index,i,false):return i
  return -2
 # -1 is the castle; -2 means no legal physical attack.
 if can_target(side,index,-1,false):return -1
 if side<0 or side>=players.size():return -2
 for target in range(players[1-side].board.size()):
  if can_target(side,index,target,false):return target
 return -2

func apply_bleeding(unit: Dictionary,amount: int,side: int) -> void:
 if amount<=0 or unit.get("wall",false) or unit.get("poison_immune",false) or has_type(unit,CardData.CreatureType.ARTIFACT):return
 unit.bleeding=int(unit.get("bleeding",0))+amount
 if not last_action.has("bleeding_applied"):last_action["bleeding_applied"]=[]
 last_action.bleeding_applied.append({"side":side,"id":unit.id,"castle":false,"amount":amount})
 log_event(GameLocale.text("%s receives Bleeding %d.") % [GameLocale.text(unit.name),amount])

func trigger_bleeding(unit: Dictionary,side: int) -> void:
 var amount:int=int(unit.get("bleeding",0))
 if amount<=0 or unit.health<=0:return
 unit.health-=amount
 last_action["bleeding_damage"]=[{"side":side,"id":unit.id,"castle":false,"amount":amount}]
 log_event(GameLocale.text("%s takes %d Bleeding damage after acting.") % [GameLocale.text(unit.name),amount])

func fury(side: int, index: int) -> bool:
 if discovery_side>=0 or opening or winner != -1 or side != turn or index < 0 or index >= players[side].board.size():
  return false
 var p: Dictionary = players[side]
 var unit: Dictionary = p.board[index]
 if unit.get("fury", 0) <= 0 or unit.get("fury_used",false) or p.mana < 1:
  return false
 spend_mana(p,1)
 unit.fury_used=true
 unit.actions_taken=int(unit.get("actions_taken",0))+1
 unit.attack += unit.fury
 last_action = {"kind": "fury", "side": side, "attacker": unit.get("id", -1), "dead": []}
 trigger_bleeding(unit,side)
 remove_dead();refresh_auras();check_winner()
 log_event(GameLocale.text("%s uses Fury %d: attack is now %d, without exhausting.") % [GameLocale.text(unit.name), unit.fury, physical_attack(unit)])
 return true

func can_heal(side: int, index: int, target: int, target_side: int=-1, quick: bool=false) -> bool:
 if discovery_side>=0 or opening or winner!=-1 or side!=turn or side<0 or side>=players.size():return false
 var owner: int=side if target_side<0 else target_side
 if owner<0 or owner>=players.size():return false
 var p: Dictionary=players[side]
 if index<0 or index>=p.board.size() or target < -1 or target>=players[owner].board.size():return false
 var caster: Dictionary=p.board[index]
 if quick:
  if caster.get("quick_heal_amount",0)<=0 or caster.get("quick_heal_used",false) or p.mana<caster.get("quick_heal_cost",1):return false
 else:
  if not caster.ready or caster.get("heal_amount",0)<=0 or p.mana<caster.get("heal_cost",1):return false
 if quick and target==-1:return false
 if target==-1:return owner==side and p.hp>0 and p.hp<int(p.get("max_hp",20))
 var unit: Dictionary=players[owner].board[target]
 if unit.health<=0 or unit.get("stealth",false):return false
 if unit.get("crypt_sentence",false):return false
 if is_undead(unit):return true
 return owner==side and not unit.get("wall",false) and not has_type(unit,CardData.CreatureType.ARTIFACT) and (unit.health<int(unit.get("max_health",CARD_DATA[unit.key].health)) or int(unit.get("poison",0))>0 or int(unit.get("bleeding",0))>0)

func heal(side: int, index: int, target: int, target_side: int=-1, quick: bool=false) -> bool:
 if not can_heal(side,index,target,target_side,quick):return false
 var owner: int=side if target_side<0 else target_side
 var p: Dictionary=players[side]
 var caster: Dictionary=p.board[index]
 var unit: Dictionary={} if target<0 else players[owner].board[target]
 last_action={"kind":"heal","side":side,"attacker":caster.id,"target_side":owner,"target":-1 if target<0 else unit.id,"castle":target<0,"dead":[]}
 var amount: int=int(caster.get("quick_heal_amount",0)) if quick else int(caster.heal_amount)
 spend_mana(p,int(caster.get("quick_heal_cost",1)) if quick else int(caster.heal_cost))
 if quick:caster.quick_heal_used=true
 else:caster.ready=false
 caster.actions_taken=int(caster.get("actions_taken",0))+1
 if not quick:caster.exhausting_action_taken=true
 if target<0:
  var restored: int=mini(amount,int(p.get("max_hp",20))-int(p.hp))
  p.hp+=restored
  record_heal(side,{},restored,true)
  log_event(GameLocale.text("%s restores %d life to the %s.") % [GameLocale.text(caster.name),restored,castle_name(side)])
 else:
  apply_healing(owner,unit,amount,side)
  if is_undead(unit):
   last_action.kind="magic"
   if unit.id == creature_boss_id and is_buried_king() and buried_king_phase == 1 and not nadir_taunts_seen.has("heal"):
    nadir_taunts_seen["heal"] = true
    pending_boss_speech = "Foolish light! How did you know...?"
 if quick:log_event(GameLocale.text("%s uses Quick Heal %d.") % [GameLocale.text(caster.name),amount],side)
 trigger_bleeding(caster,side)
 remove_dead()
 refresh_auras()
 check_winner()
 return true

func act(side: int, index: int, target: int, magical: bool = false, target_side: int=-1, automatic_hunt: bool=false) -> bool:
 if magical and side in [0,1] and index>=0 and index<players[side].board.size() and int(players[side].board[index].get("necrotic_damage",0))>0:
  return necrotic_shot(side,index,1-side if target_side<0 else target_side,target)
 if automatic_hunt:
  if magical or {"side":target_side,"index":target} not in automatic_hunt_targets(side,index):return false
 elif not can_target(side, index, target, magical):
  return false
 var p: Dictionary = players[side]
 var defender_side: int=target_side if automatic_hunt else 1-side
 var foe: Dictionary = players[defender_side]
 if index < 0 or index >= p.board.size() or target < -1 or target >= foe.board.size():
  return false
 var unit: Dictionary = p.board[index]
 var defender: Dictionary = {} if target<0 else foe.board[target]
 if not unit.ready and not automatic_hunt:
  return false
 if automatic_hunt:unit["end_random_attack_used"]=true
 if not magical and unit.get("stealth",false):
  unit["stealth"]=false
  log_event(GameLocale.text("%s loses Stealth by attacking.") % GameLocale.text(unit.name),side)
 last_action = {"kind": "magic" if magical else "attack", "side": side, "attacker": unit.get("id", -1), "target": -1 if target == -1 else foe.board[target].get("id", -1), "castle": target == -1, "target_side": defender_side, "dead": []}
 unit.ready = false
 unit.actions_taken=int(unit.get("actions_taken",0))+1
 unit.exhausting_action_taken=true
 if not magical:unit.attacked_this_turn=true
 if target==-1:
  resolve_castle_traps(1-side,unit,magical)
  if unit.health<=0:
   if magical:spend_mana(p,int(unit.get("magic_cost",1)))
   last_action["amount"]=0
   last_action["trap_stopped"]=true
   remove_dead();refresh_auras();check_winner()
   return true
 if magical:
  if unit.get("root_power",false):
   spend_mana(p,1)
   last_action["root_power"]=true
   var victim: Dictionary=foe.board[target]
   if int(victim.get("antimagic",0))>0:
    victim.antimagic-=1
    last_action["antimagic_blocked"]=true
   else:victim.rooted=true
   last_action["amount"]=0
   log_event(GameLocale.text("%s uses Entangle on %s.") % [GameLocale.text(unit.name),GameLocale.text(victim.name)])
  else:
   spend_mana(p,unit.magic_cost)
   if unit.get("call_lightning",false):last_action["call_lightning"]=true
   if unit.get("arrow_shot",false):last_action["arrow_shot"]=true
  if unit.get("root_power",false):pass
  elif unit.get("arrow_shot",false):
   var arrow_power: int = int(unit.magic_damage)
   var dealt: int = damage_castle(1-side,arrow_power,false) if target<0 else damage(foe.board[target],arrow_power,false)
   last_action["amount"]=dealt
   last_action["antimagic_blocked"]=false
   log_event(GameLocale.text("%s shoots an arrow for %d physical damage to %s.") % [GameLocale.text(unit.name),dealt,castle_name(1-side) if target<0 else GameLocale.text(foe.board[target].name)])
  elif int(unit.get("magic_splash",0))>0:
   last_action["fire_hits"]=[]
   for hit in magic_hit_plan(side,index,target):
    var victim: Dictionary=foe.board[hit.index]
    hit.amount=damage(victim,int(hit.power),true)
    hit["antimagic_blocked"]=hit.amount==0 and hit.power>0
    last_action.fire_hits.append(hit)
    if hit.index==target:
     last_action["amount"]=hit.amount
     last_action["antimagic_blocked"]=hit.antimagic_blocked
    log_event(GameLocale.text("%s\'s Burning Hands: %d magic damage to %s.") % [GameLocale.text(unit.name),hit.amount,GameLocale.text(victim.name)])
  else:
   var total_magic: int = unit.magic_damage + magic_bonus(side)
   var dealt: int=total_magic if target<0 else damage(foe.board[target],total_magic,true)
   if target<0:dealt=damage_castle(1-side,dealt,true)
   last_action["amount"]=dealt
   last_action["antimagic_blocked"]=target>=0 and dealt==0 and total_magic>0
   log_event(GameLocale.text("%s: Antimagic negates the magic damage.") % GameLocale.text(foe.board[target].name) if last_action.antimagic_blocked else GameLocale.text("%s deals %d magic damage to %s.") % [GameLocale.text(unit.name),dealt,castle_name(1-side) if target<0 else GameLocale.text(foe.board[target].name)])
  if not unit.get("root_power",false) and not unit.get("arrow_shot",false):trigger_resonance(side)
 elif target == -1:
  last_action["amount"]=damage_castle(1-side,physical_attack(unit))
  foe.poison=0
  log_event(GameLocale.text("%s attacks the %s for %d damage.") % [GameLocale.text(unit.name), castle_name(1-side), last_action.amount])
  var loot: int=int(unit.get("loot",0))
  if loot>0:
   log_event(GameLocale.text("%s triggers Pickpocket %d.") % [GameLocale.text(unit.name),loot],side)
   for i in range(loot):draw(side,false)
 else:
  if defender.get("block", 0) > 0:
   defender.block -= 1
   log_event(GameLocale.text("%s spends a Block charge.") % GameLocale.text(defender.name))
  var exchange:=physical_exchange(unit,defender)
  unit.health-=exchange.received
  defender.health-=exchange.dealt
  var castle_damage: int=exchange.overflow
  if castle_damage>0:
   castle_damage=damage_castle(1-side,castle_damage)
   log_event(GameLocale.text("Trample: %s deals %d damage to the %s.") % [GameLocale.text(unit.name),castle_damage,castle_name(1-side)],side)
  last_action.merge({"amount":exchange.dealt,"castle_damage":castle_damage,"received":exchange.received,"absorbed":exchange.absorbed,"flight_reduction":exchange.flight_reduction,"counter_absorbed":exchange.counter_absorbed,"attack_stopped":exchange.attack_stopped,"defender_first":exchange.defender_first})
  var attack_poison: int=0 if exchange.attack_stopped else int(unit.get("envenom",0))
  if attack_poison>0 and apply_poison(defender,attack_poison):
   record_poison(defender_side,defender,attack_poison)
  var counter_poison: int=int(defender.get("envenom",0))
  if exchange.counter>0 and counter_poison>0 and apply_poison(unit,counter_poison):
   record_poison(side,unit,counter_poison)
  if not exchange.attack_stopped:apply_bleeding(defender,int(unit.get("bleed",0)),defender_side)
  if exchange.counter>0:apply_bleeding(unit,int(defender.get("bleed",0)),side)
  if exchange.attack_stopped:
   var reason:=GameLocale.text("Slow: %s fell before striking.") % GameLocale.text(unit.name) if exchange.slow_order else GameLocale.text("Readiness: %s brings down %s before the strike.") % [GameLocale.text(defender.name),GameLocale.text(unit.name)]
   log_event(reason,defender_side)
  else:log_event(GameLocale.text("%s attacks %s: %d damage dealt, %d taken.") % [GameLocale.text(unit.name),GameLocale.text(defender.name),exchange.dealt,exchange.received])
 if not magical:
  if unit.get("ephemeral",false):
   unit.health=0
   log_event(GameLocale.text("Ephemeral: %s fades after attacking.") % GameLocale.text(unit.name),side)
  if target>=0 and defender.get("ephemeral",false):
   defender.health=0
   log_event(GameLocale.text("Ephemeral: %s fades after defending.") % GameLocale.text(defender.name),defender_side)
 trigger_bleeding(unit,side)
 remove_dead()
 refresh_auras()
 check_winner()
 return true

func resolve_castle_traps(owner: int,attacker: Dictionary,is_shot: bool=false) -> void:
 var pending: Array=[]
 for trap in castle_traps[owner]:
  var venom: int=int(trap.get("venom",0))
  if is_shot and venom>0:
   pending.append(trap)
   continue
  trap.remaining-=1
  if trap.remaining>0:
   pending.append(trap)
   continue
  var dealt: int
  if venom>0:
   dealt=venom if apply_poison(attacker,venom,true) else 0
   if dealt>0:log_event(GameLocale.text("Thorn Snare triggers: %s receives persistent Poison %d.") % [GameLocale.text(attacker.name),dealt],owner)
   else:log_event(GameLocale.text("Thorn Snare triggers: %s is immune to Poison.") % GameLocale.text(attacker.name),owner)
  else:
   dealt=damage(attacker,int(trap.damage))
   log_event(GameLocale.text("Alley Ambush triggers: %d physical damage to %s.") % [dealt,GameLocale.text(attacker.name)],owner)
  if not last_action.has("trap_hits"):last_action["trap_hits"]=[]
  last_action.trap_hits.append({"side":1-owner,"id":attacker.id,"castle":false,"amount":dealt,"venom":venom>0})
 castle_traps[owner]=pending

func disarm_castle_traps(owner: int) -> int:
 if owner not in [0,1]:return 0
 var removed: int=castle_traps[owner].size()
 castle_traps[owner].clear()
 if removed>0:
  last_action["disarmed_traps"]={"side":owner,"count":removed}
  log_event(GameLocale.text("Disarmed %d trap(s) at the %s.") % [removed,castle_name(owner)])
 return removed

func check_winner() -> void:
 if players.size() < 2:
  return
 if creature_boss_id>=0:
  if players[0].hp<=0:winner=1
  elif not players[1].board.any(func(u):return u.id==creature_boss_id and u.health>0):
   if is_buried_king() and buried_king_phase==1:
    trigger_buried_king_phase2()
   else:
    winner=0
  return
 if players[0].hp <= 0 and players[1].hp <= 0:
  winner = 2
 elif players[0].hp <= 0:
  winner = 1
 elif players[1].hp <= 0:
  winner = 0

# Scores reflect actual damage and remaining protection, not printed attack alone.
func ai_magic_score(victim: Dictionary,amount: int) -> int:
 if int(victim.get("antimagic",0))>0 or victim.get("spell_immune",false):return -3
 var damage_amount: int=maxi(0,amount)
 var threat: int=physical_attack(victim)+int(victim.get("magic_damage",0))*2+int(victim.get("heal_amount",0))+int(victim.get("envenom",0))
 return mini(damage_amount,int(victim.health))*3+threat+(12 if int(victim.health)<=damage_amount else 0)

func ai_best_magic_target(side: int,amount: int,excluded: Array = []) -> int:
 var best: int=-1
 var best_score: int=-999999
 for index in range(players[1-side].board.size()):
  if index in excluded or players[1-side].board[index].get("stealth",false):continue
  var score: int=ai_magic_score(players[1-side].board[index],amount)
  if score>best_score:
   best_score=score
   best=index
 return best

func ai_magic_target(side: int,index: int) -> int:
 var unit: Dictionary=players[side].board[index]
 if int(unit.get("magic_splash",0))==0:return ai_best_magic_target(side,int(unit.magic_damage)+magic_bonus(side))
 var best: int=-1
 var best_score: int=-999999
 for target in range(players[1-side].board.size()):
  if not can_target(side,index,target,true):continue
  var score:=0
  for hit in magic_hit_plan(side,index,target):score+=ai_magic_score(players[1-side].board[hit.index],int(hit.power))
  if score>best_score:best=target;best_score=score
 return best if best_score>0 else -1

func ai_attack_score(attacker: Dictionary,defender: Dictionary) -> int:
 var exchange:=physical_exchange(attacker,defender)
 var dealt: int=exchange.dealt
 var received: int=exchange.received
 var kills: bool=dealt>=int(defender.health) or defender.get("ephemeral",false)
 var dies: bool=received>=int(attacker.health) or attacker.get("ephemeral",false)
 var enemy_threat: int=physical_attack(defender)+int(defender.get("magic_damage",0))*2+int(defender.get("heal_amount",0))+int(defender.get("envenom",0))
 var own_value: int=physical_attack(attacker)+int(attacker.get("magic_damage",0))*2+int(attacker.get("heal_amount",0))
 var score: int=mini(dealt,int(defender.health))*2+enemy_threat+(12 if kills else 0)
 score+=int(exchange.overflow)*3
 score-=mini(received,int(attacker.health))*2+(12+own_value if dies else 0)
 if int(attacker.get("envenom",0))>0 and not defender.get("wall",false) and not exchange.attack_stopped:score+=3
 if int(defender.get("envenom",0))>0 and not attacker.get("wall",false) and exchange.counter>0:score-=3
 return score

func ai_quick_heal(index: int) -> bool:
 var actor: Dictionary=players[1].board[index]
 var amount: int=int(actor.get("quick_heal_amount",0))
 if amount<=0 or actor.get("quick_heal_used",false):return false
 var best_side: int=-1
 var best_index: int=-1
 var best_score: int=0
 for side in [0,1]:
  for j in range(players[side].board.size()):
   if not can_heal(1,index,j,side,true):continue
   var target: Dictionary=players[side].board[j]
   if side==0:
    var score: int=ai_magic_score(target,amount)
    if score>best_score:best_score=score;best_side=side;best_index=j
   elif not is_undead(target):
    var missing: int=int(target.get("max_health",target.health))-int(target.health)
    var score: int=mini(amount,missing)*2+int(target.get("poison",0))*3+int(target.get("bleeding",0))*3
    if int(target.health)<=2 and missing>0:score+=2
    if score>best_score:best_score=score;best_side=side;best_index=j
 return best_index>=0 and best_score>0 and heal(1,index,best_index,best_side,true)

func ai_step() -> bool:
 refresh_auras()
 if opening or turn != 1 or winner != -1:return false
 if discovery_side==1:return resolve_discovery(1,discovery_options.pick_random())
 var p: Dictionary=players[1]
 var enemy: Dictionary=players[0]
 if adventure_rules.get("enabled",false) and adventure_rules.get("encounter","")=="wastes_elite" and wastes_elite_turns == 4:
  var g_idx: int = p.hand.find("rotting_guardian")
  if g_idx >= 0 and play(1, g_idx):
   return true
 if is_buried_king():
  if mimic_turns == 2:
   return false
  # Prioritize expensive spells (e.g. Crypt Sentence cost 5, Sepulchral Tide cost 4) when mana allows.
  var best_exp_idx: int = -1
  var best_exp_cost: int = 3
  var best_exp_choice: Dictionary = {}
  for hi in range(p.hand.size()):
   var hcard: Dictionary = CARDS[p.hand[hi]]
   if hcard.get("card_type", 0) != CardData.CardType.SPELL: continue
   var hcost: int = effective_spell_cost(1, hcard)
   if hcost <= best_exp_cost or p.mana < hcost: continue
   var hchoice: Dictionary = ai_spell_target(hi)
   if not hchoice.is_empty():
    best_exp_cost = hcost
    best_exp_idx = hi
    best_exp_choice = hchoice
  if best_exp_idx >= 0 and cast(1, best_exp_idx, best_exp_choice.side, best_exp_choice.index):
   return true
  if p.mana >= 2:
   var chill_idx: int = p.hand.find("ray_of_enfeeblement")
   if chill_idx >= 0:
    var best_t: int = -1
    var best_atk: int = -1
    for ti in range(enemy.board.size()):
     var eu: Dictionary = enemy.board[ti]
     if int(eu.get("weaken_turns", 0)) > 0: continue
     if int(eu.get("cost", 0)) < 3: continue
     if not can_cast(1, chill_idx, 0, ti): continue
     var eatk: int = physical_attack(eu)
     if eatk > best_atk:
      best_atk = eatk
      best_t = ti
    if best_t >= 0 and cast(1, chill_idx, 0, best_t):
     return true
  if not nadir_taunts_seen.has("low_player") and players[0].hp <= 10:
   nadir_taunts_seen["low_player"] = true
   pending_boss_speech = "Your walls crumble like dry dune stone."
  if buried_king_phase >= 2 and not nadir_taunts_seen.has("low_boss"):
   for bu in p.board:
    if bu.id == creature_boss_id and bu.health <= 6:
     nadir_taunts_seen["low_boss"] = true
     pending_boss_speech = "Impossible! This throne cannot fall!"
     break
 if is_dragon_boss():
  for i in range(p.board.size()):
   if p.board[i].id!=creature_boss_id:continue
   if enemy.hp<=6 and can_dragon_breath(1,i,"acid",-1):return dragon_breath(1,i,"acid",-1)
   var best_target: int=0;var best_score: int=-1
   for target in range(enemy.board.size()):
    if not can_dragon_breath(1,i,"acid",target):continue
    var score:=0
    for j in dragon_breath_targets(0,target):score+=maxi(1,physical_attack(enemy.board[j]))+mini(3,int(enemy.board[j].health))
    if score>best_score:best_score=score;best_target=target
   if enemy.board.size()>=2 and can_dragon_breath(1,i,"acid",best_target):return dragon_breath(1,i,"acid",best_target)
   if enemy.board.size()>0 and can_dragon_breath(1,i,"poison",best_target):return dragon_breath(1,i,"poison",best_target)
   if enemy.board.is_empty() and can_dragon_breath(1,i,"acid",-1):return dragon_breath(1,i,"acid",-1)
 # Immediate castle lethal takes precedence over setup and healing.
 for i in range(p.board.size()):
  if can_target(1,i,-1,false) and physical_attack(p.board[i])>=enemy.hp:return act(1,i,-1)
  if p.board[i].get("trample",false):
   for j in range(enemy.board.size()):
    var forecast:=attack_forecast(1,i,j,false)
    if not forecast.is_empty() and int(forecast.get("castle_damage",0))>=enemy.hp:return act(1,i,j,false)
 for i in range(p.board.size()):
  var caster: Dictionary=p.board[i]
  var amount: int=int(caster.get("magic_damage",0))+magic_bonus(1)
  if int(caster.get("magic_damage",0))>0 and amount>=enemy.hp and can_target(1,i,-1,true):return act(1,i,-1,true)
 # Prefer useful healing and magic, accounting for magical protection.
 for i in range(p.board.size()):
  if ai_quick_heal(i):return true
  var actor: Dictionary=p.board[i]
  if not actor.ready:continue
  if int(actor.get("necrotic_damage",0))>0:
   var choice: Dictionary=ai_necrotic_target(1,i)
   if not choice.is_empty():return necrotic_shot(1,i,choice.side,choice.index)
  if actor.get("root_power",false):
   for j in range(enemy.board.size()):
    if physical_attack(enemy.board[j])>0 and not enemy.board[j].get("rooted",false) and can_target(1,i,j,true):return act(1,i,j,true)
  var heal_amount: int=int(actor.get("heal_amount",0))
  if heal_amount>0:
   var best_undead: int=-1
   var best_undead_score: int=0
   for j in range(enemy.board.size()):
    if not is_undead(enemy.board[j]) or not can_heal(1,i,j,0):continue
    var score: int=ai_magic_score(enemy.board[j],heal_amount)
    if score>best_undead_score:best_undead_score=score;best_undead=j
   if best_undead>=0:return heal(1,i,best_undead,0)
   var best_heal: int=-1
   var best_heal_score: int=0
   for j in range(p.board.size()):
    var target: Dictionary=p.board[j]
    if is_undead(target) or not can_heal(1,i,j):continue
    var missing: int=int(target.get("max_health",target.health))-int(target.health)
    var score: int=mini(heal_amount,missing)*2+int(target.get("poison",0))*3+int(target.get("bleeding",0))*3
    if target.get("vigor",false):score+=mini(heal_amount,missing)*2
    if int(target.health)<=2 and missing>0:score+=2
    if score>best_heal_score:best_heal_score=score;best_heal=j
   if best_heal>=0 and best_heal_score>=2:return heal(1,i,best_heal)
   if p.hp<=12 and can_heal(1,i,-1):return heal(1,i,-1)
  var magic_damage: int=int(actor.get("magic_damage",0))+magic_bonus(1)
  if int(actor.get("magic_damage",0))>0 and p.mana>=int(actor.get("magic_cost",1)):
   var j:=ai_magic_target(1,i)
   if j<0 and can_target(1,i,-1,true):return act(1,i,-1,true)
   if j>=0 and can_target(1,i,j,true) and (int(actor.get("magic_splash",0))>0 or ai_magic_score(enemy.board[j],magic_damage)>0):
    if int(actor.get("magic_splash",0))>0 or int(enemy.board[j].health)<=magic_damage or int(enemy.board[j].get("armor",0))>0 or physical_attack(actor)==0:
     return act(1,i,j,true)
 # Play affordable cards before spending leftover mana on permanent Fury.
 for i in range(p.hand.size()):
  var card: Dictionary=CARDS[p.hand[i]]
  if p.mana<card.cost:continue
  if card.get("card_type",0)==CardData.CardType.SPELL:
   var choice:=ai_spell_target(i)
   if not choice.is_empty():return cast(1,i,choice.side,choice.index)
  elif p.board.size()<MAX_BOARD:
   var target_owner:=entry_target_side(1,card)
   var target:=entry_target(1,card)
   if target<0 and entry_allows_either_side(card):
    target_owner=1
    target=entry_target(1,card,target_owner)
   var choice: String=ai_rogue_choice(1,target) if card.entry_effect==CardData.EntryEffect.GRANT_ROGUE_CHOICE and target>=0 else (ai_smith_choice(1,target) if card.entry_effect==CardData.EntryEffect.GRANT_SMITH_CHOICE and target>=0 else "")
   if play(1,i,target,choice,target_owner if target>=0 else -1):return true
 # Nadir optional Raise Guard ability: activated after higher-priority spells and hand plays.
 if is_buried_king() and try_nadir_raise_guard():
  return true
 # Fury is permanent and does not exhaust; do not sacrifice its user to bleeding.
 for i in range(p.board.size()):
  var unit: Dictionary=p.board[i]
  if int(unit.get("fury",0))>0 and not unit.get("fury_used",false) and p.mana>=1 and int(unit.health)>int(unit.get("bleeding",0)):
   return fury(1,i)
 # Favor a safe, valuable trade; otherwise attack the castle when legal.
 for i in range(p.board.size()):
  var unit: Dictionary=p.board[i]
  if not unit.ready or unit.get("wall",false) or physical_attack(unit)<=0:continue
  var best: int=-1
  var best_score: int=-999999
  for j in range(enemy.board.size()):
   if not can_target(1,i,j):continue
   var score: int=ai_attack_score(unit,enemy.board[j])
   if score>best_score:best_score=score;best=j
  if best>=0 and best_score>=12:return act(1,i,best)
  if can_target(1,i,-1):return act(1,i,-1)
  if best>=0:return act(1,i,best)
 return false
func trigger_resonance(side: int) -> void:
 for unit in players[side].board:
  var bonus: int=int(unit.get("resonance",0))
  if bonus<=0 or unit.health<=0:continue
  grant_stats(unit,bonus,bonus)
  unit.resonance_bonus=int(unit.get("resonance_bonus",0))+bonus
  if not last_action.has("resonance_buffs"):last_action["resonance_buffs"]=[]
  last_action.resonance_buffs.append({"side":side,"id":unit.id,"amount":bonus})
  log_event(GameLocale.text("Resonance: %s gains +%d/+%d until your next turn.") % [GameLocale.text(unit.name),bonus,bonus],side)

func magic_bonus(side: int) -> int:
 var total := 0
 for unit in players[side].board:
  if unit.health > 0:
   total += int(unit.get("magic_power",0))
 return total

func can_cast(side: int, hand_index: int, target_side: int, target: int) -> bool:
 if discovery_side>=0 or opening or winner != -1 or side != turn or side < 0 or side > 1:
  return false
 var p: Dictionary = players[side]
 if hand_index < 0 or hand_index >= p.hand.size() or target_side < 0 or target_side > 1:
  return false
 var card: Dictionary = CARDS[p.hand[hand_index]]
 if card.get("card_type",0) != CardData.CardType.SPELL or p.mana < effective_spell_cost(side,card):
  return false
 if card.get("neutral_deck_only",false) and not p.get("neutral_deck",false):return false
 var target_player: Dictionary = players[target_side]
 if target < -1 or target >= target_player.board.size():
  return false
 if target >= 0 and (target_player.board[target].health <= 0 or target_player.board[target].get("spell_immune",false) or target_player.board[target].get("stealth",false)):
  return false
 match int(card.spell_effect):
  CardData.SpellEffect.CARAVAN_RAID:
   return is_raider_encounter() and side==1 and target_side==0 and target==-1
  CardData.SpellEffect.SANDSTORM:
   return target_side==side and target==-1
  CardData.SpellEffect.DESTROY_HIGHEST_HP:
   if target_side!=1-side or target<0 or target>=players[target_side].board.size():return false
   var victim_chk: Dictionary=players[target_side].board[target]
   return victim_chk.health>0 and not victim_chk.get("stealth",false) and not victim_chk.get("spell_immune",false) and not victim_chk.get("crypt_sentence",false) and not is_undead(victim_chk) and not has_type(victim_chk,CardData.CreatureType.ARTIFACT)
  CardData.SpellEffect.SEPULCHRAL_TIDE:
   if target_side!=side or target!=-1:return false
   for owner in range(2):
    for creature in players[owner].board:
     if creature.health>0 and not creature.get("spell_immune",false) and not has_type(creature,CardData.CreatureType.ARTIFACT) and (owner!=side or is_undead(creature)):return true
   return false
  CardData.SpellEffect.PROFANE_BLIGHT:
   if target<0 or target>=players[target_side].board.size():return false
   var victim_pb: Dictionary=players[target_side].board[target]
   return victim_pb.health>0 and not victim_pb.get("stealth",false) and not victim_pb.get("spell_immune",false) and not has_type(victim_pb,CardData.CreatureType.ARTIFACT) and (target_side!=side or is_undead(victim_pb))
  CardData.SpellEffect.WEAKEN_ATTACK:
   if target_side!=1-side or target<0 or target>=players[target_side].board.size():return false
   var victim_wk: Dictionary=players[target_side].board[target]
   return victim_wk.health>0 and not victim_wk.get("stealth",false) and not victim_wk.get("spell_immune",false)
  CardData.SpellEffect.FIRST_CUT:
   return target_side==side and target>=0 and target<players[side].board.size() and players[side].board[target].health>0 and not players[side].board[target].get("spell_immune",false)
  CardData.SpellEffect.CASTLE_TRAP,CardData.SpellEffect.VENOM_TRAP:
   return target_side==side and target==-1
  CardData.SpellEffect.GRANT_PACK:
   return target_side==side and target==-1 and players[side].board.any(func(creature):return creature.health>0 and not creature.get("spell_immune",false))
  CardData.SpellEffect.ROOTS:
   return target_side==1-side and target>=0
  CardData.SpellEffect.NATURE_REGEN:
   return target_side==side and target>=0
  CardData.SpellEffect.MAGIC_MISSILES:
   return target_side==1-side and (target>=0 or target==-1) and players[1-side].board.size()>=1
  CardData.SpellEffect.RUIN_ROAR:
   return target_side==side and target==-1 and players[side].board.any(func(unit):return unit.health>0 and has_type(unit,CardData.CreatureType.MONSTER))
  CardData.SpellEffect.AREA_ARCANE:
   return target_side==1-side and target==-1 and not target_player.board.is_empty()
  CardData.SpellEffect.RECONSTRUCT:
   return target_side==side and (target==-1 or has_type(target_player.board[target],CardData.CreatureType.ARTIFACT))
  CardData.SpellEffect.ARCANE:
   if side==0 and target_side==1 and target==-1 and creature_boss_id>=0:return false
   return target_side==1-side
  CardData.SpellEffect.CONDUCTIVE:
   return target_side == 1-side and target >= 0
  CardData.SpellEffect.VIGOR:
   return target_side==side and target>=0 and not target_player.board[target].get("vigor",false)
  CardData.SpellEffect.FORTIFY, CardData.SpellEffect.SHADOW_STEP, CardData.SpellEffect.WAR_PAINT:
   return target_side == side and target >= 0
  CardData.SpellEffect.RESTORE:
   if target==-1:return target_side==side and p.hp>0 and p.hp<int(p.get("max_hp",20))
   var unit: Dictionary=target_player.board[target]
   if is_undead(unit):return true
   return target_side==side and not unit.get("wall",false) and not has_type(unit,CardData.CreatureType.ARTIFACT) and (unit.health<int(unit.get("max_health",CARD_DATA[unit.key].health)) or int(unit.get("poison",0))>0 or int(unit.get("bleeding",0))>0)
 return false

func has_spell_target(side: int, hand_index: int) -> bool:
 for owner in range(2):
  for target in range(-1,players[owner].board.size()):
   if can_cast(side,hand_index,owner,target):
    return true
 return false

func neutral_field(side: int) -> bool:
 for unit in players[side].board:
  if unit.health>0 and unit_faction(unit)!=CardData.Faction.VILLAGER:return false
 return true

func spell_target_count(side: int,hand_index: int) -> int:
 if hand_index<0 or hand_index>=players[side].hand.size():return 0
 return 2 if int(CARDS[players[side].hand[hand_index]].get("spell_effect",0))==CardData.SpellEffect.MAGIC_MISSILES else 1

func cast_multiple(side: int,hand_index: int,targets: Array) -> bool:
 if spell_target_count(side,hand_index)!=2 or targets.size()!=2:return false
 if targets[0]==targets[1]:return false
 for target in targets:
  if not target is Dictionary or not target.has("side") or not target.has("index") or not can_cast(side,hand_index,target.side,target.index):return false
 if targets[0].side==targets[1].side and targets[0].index==targets[1].index:return false
 var p:Dictionary=players[side]
 var key:String=p.hand[hand_index]
 var card:Dictionary=CARDS[key]
 if int(card.spell_effect)!=CardData.SpellEffect.MAGIC_MISSILES:return false
 var amount:int=int(card.spell_value)+magic_bonus(side)
 last_action={"kind":"spell","side":side,"attacker":-1,"target_side":1-side,"target":-1,"castle":false,"effect":card.spell_effect,"card":key,"dead":[],"missile_hits":[]}
 spend_mana(p,effective_spell_cost(side,card));p.hand.remove_at(hand_index)
 for target in targets:
  var is_castle: bool=target.index<0
  var victim: Dictionary={} if is_castle else players[target.side].board[target.index]
  var dealt: int=amount if is_castle else damage(victim,amount,true)
  if is_castle:players[target.side].hp-=dealt
  last_action.missile_hits.append({"side":target.side,"id":-1 if is_castle else victim.id,"castle":is_castle,"amount":dealt,"antimagic_blocked":not is_castle and dealt==0 and amount>0})
  log_event(GameLocale.text("Missile hits %s for %d magic damage.") % [castle_name(target.side) if is_castle else GameLocale.text(victim.name),dealt])
 trigger_resonance(side)
 remove_dead();refresh_auras();check_winner()
 log_event(GameLocale.text("%s: Cast Magic Missiles at two targets.") % side_name(side))
 return true

func cast(side: int, hand_index: int, target_side: int, target: int,trap_choice: int=0) -> bool:
 if side>=0 and side<players.size() and spell_target_count(side,hand_index)==2:
  if side!=1:return false
  if players[1-side].board.is_empty():return false
  var amount: int=int(CARDS[players[side].hand[hand_index]].spell_value)+magic_bonus(side)
  var first:=ai_best_magic_target(side,amount)
  if first<0:return false
  var second:=ai_best_magic_target(side,amount,[first])
  var castle_score: int=100 if players[1-side].hp<=amount else 3
  if second<0 or castle_score>ai_magic_score(players[1-side].board[second],amount):second=-1
  return cast_multiple(side,hand_index,[{"side":1-side,"index":first},{"side":1-side,"index":second}])
 if not can_cast(side,hand_index,target_side,target):
  return false
 var p: Dictionary = players[side]
 var key: String = p.hand[hand_index]
 var card: Dictionary = CARDS[key]
 if CardData.is_castle_trap(card.spell_effect):
  if side==1 and trap_choice==0:trap_choice=randi_range(1,2)
  if trap_choice not in [1,2]:return false
 var unit: Dictionary = {} if target < 0 else players[target_side].board[target]
 last_action = {"kind":"spell","side":side,"attacker":-1,"target_side":target_side,"target":-1 if target<0 else unit.get("id",-1),"castle":target<0 and card.spell_effect not in [CardData.SpellEffect.AREA_ARCANE,CardData.SpellEffect.RUIN_ROAR,CardData.SpellEffect.GRANT_PACK,CardData.SpellEffect.SANDSTORM],"effect":card.spell_effect,"card":key,"dead":[]}
 spend_mana(p,effective_spell_cost(side,card))
 p.hand.remove_at(hand_index)
 if side==0 and has_adventure_power("spell_castle_heal") and players[0].hp<int(players[0].get("max_hp",players[0].hp)):
  players[0].hp+=1
  log_event(GameLocale.text("Vital Essence: Your castle recovers 1 health."),0)
 match int(card.spell_effect):
  CardData.SpellEffect.CARAVAN_RAID:
   last_action["amount"]=damage_castle(target_side,int(card.spell_value)+caravan_raid_casts,true)
   caravan_raid_casts+=1
   var stolen:=mini(int(card.spell_secondary),raid_gold_available())
   raider_gold_stolen+=stolen
   last_action["gold_stolen"]=stolen
  CardData.SpellEffect.SANDSTORM:
   var total: int=int(card.spell_value)+magic_bonus(side)
   last_action["castle"]=false;last_action["area_hits"]=[]
   for owner in range(2):
    var castle_hit: int=damage_castle(owner,total,true)
    last_action.area_hits.append({"side":owner,"id":-1,"castle":true,"amount":castle_hit})
    for victim in players[owner].board:
     if victim.health<=0 or unit_faction(victim)==CardData.Faction.WASTES or victim.get("spell_immune",false):continue
     var charges: int=int(victim.get("antimagic",0))
     var dealt: int=damage(victim,total,true)
     last_action.area_hits.append({"side":owner,"id":victim.id,"castle":false,"amount":dealt,"antimagic_blocked":charges>0})
  CardData.SpellEffect.DESTROY_HIGHEST_HP:
   if int(unit.get("antimagic",0))>0:
    unit.antimagic=maxi(0,int(unit.antimagic)-1)
    last_action["antimagic_blocked"]=true
    log_event(GameLocale.text("Antimagia bloqueia %s em %s.") % [GameLocale.text(card.name),GameLocale.text(unit.name)],side)
   else:
    unit["crypt_sentence"]=true
    last_action["sentenced"]={"side":target_side,"id":unit.id,"name":unit.name}
  CardData.SpellEffect.SEPULCHRAL_TIDE:
   var amount: int=int(card.spell_value)+magic_bonus(side)
   last_action["damage_type"]=CardData.DamageType.NECROTIC
   last_action["castle"]=false;last_action["area_hits"]=[]
   for owner in range(2):
    for creature in players[owner].board:
     if creature.health<=0 or creature.get("spell_immune",false) or has_type(creature,CardData.CreatureType.ARTIFACT) or (owner==side and not is_undead(creature)):continue
     var result: int=apply_necrotic_damage(owner,creature,amount)
     if not is_undead(creature):last_action.area_hits.append({"side":owner,"id":creature.id,"castle":false,"amount":maxi(0,result),"antimagic_blocked":result==0})
  CardData.SpellEffect.PROFANE_BLIGHT:
   var base_amount: int=int(card.spell_value)+magic_bonus(side)
   var doubled: bool=int(unit.get("heal_amount",0))>0 or int(unit.get("quick_heal_amount",0))>0 or int(unit.get("devotion",0))>0
   var amount: int=base_amount*(2 if doubled else 1)
   last_action["damage_type"]=CardData.DamageType.NECROTIC
   last_action["necrotic_healing"]=is_undead(unit)
   last_action["blight_doubled"]=doubled
   var result: int=apply_necrotic_damage(target_side,unit,amount)
   last_action["amount"]=maxi(0,result)
   last_action["antimagic_blocked"]=result==0 and not is_undead(unit)
  CardData.SpellEffect.WEAKEN_ATTACK:
   unit["weaken_attack"] = int(card.spell_value)
   unit["weaken_turns"] = int(card.spell_secondary)
   last_action["amount"] = int(card.spell_value)
   log_event(GameLocale.text("%s casts %s on %s: −%d attack for %d turns.") % [side_name(side), GameLocale.text(card.name), GameLocale.text(unit.name), int(card.spell_value), int(card.spell_secondary)], side)
  CardData.SpellEffect.FIRST_CUT:
   unit["turn_attack"] = int(unit.get("turn_attack", 0)) + int(card.spell_value)
   var gained_init: bool = false
   if unit.get("slow", false):
    unit["slow"] = false
   else:
    unit["turn_first_strike"] = true
    gained_init = true
   last_action["amount"] = int(card.spell_value)
   log_event((GameLocale.text("%s casts %s on %s: +%d attack and Initiative this turn.") if gained_init else GameLocale.text("%s casts %s on %s: +%d attack this turn and removes Slow.")) % [side_name(side), GameLocale.text(card.name), GameLocale.text(unit.name), int(card.spell_value)], side)
  CardData.SpellEffect.CASTLE_TRAP:
   castle_traps[side].append({"remaining":trap_choice,"damage":int(card.spell_value)})
  CardData.SpellEffect.VENOM_TRAP:
   castle_traps[side].append({"remaining":trap_choice,"venom":int(card.spell_value)})
  CardData.SpellEffect.GRANT_PACK:
   last_action["buffs"]=[]
   for creature in players[side].board:
    if creature.health<=0 or creature.get("spell_immune",false):continue
    creature.pack=int(creature.get("pack",0))+1
    last_action.buffs.append({"side":side,"id":creature.id,"castle":false,"amount":1})
  CardData.SpellEffect.ROOTS:
   var dealt: int=damage(unit,spell_damage(side,card,unit),true)
   last_action["amount"]=dealt
   last_action["antimagic_blocked"]=dealt==0
   if dealt>0 and unit.health>0:unit.rooted=true
  CardData.SpellEffect.NATURE_REGEN:
   if int(unit.get("nature_regen_turns",0))<=0:unit.regeneration=int(unit.get("regeneration",0))+2
   unit.nature_regen_turns=5
  CardData.SpellEffect.RUIN_ROAR:
   last_action["buffs"]=[]
   for ally in p.board:
    if ally.health>0 and not ally.get("spell_immune",false) and has_type(ally,CardData.CreatureType.MONSTER):
     ally["turn_attack"]=int(ally.get("turn_attack",0))+int(card.spell_value)
     if int(card.get("spell_secondary",0))>0:ally["turn_impulsive"]=true
     last_action.buffs.append({"side":side,"id":ally.id,"castle":false,"amount":card.spell_value})
  CardData.SpellEffect.AREA_ARCANE:
   var total: int=int(card.spell_value)+magic_bonus(side)
   last_action["area_hits"]=[]
   for victim in players[1-side].board:
    if victim.get("spell_immune",false):continue
    var dealt: int=damage(victim,total,true)
    last_action.area_hits.append({"side":1-side,"id":victim.id,"castle":false,"amount":dealt,"antimagic_blocked":dealt==0 and total>0})
    if dealt==0 and total>0:log_event(GameLocale.text("%s: Antimagic negates the spell.") % GameLocale.text(victim.name))
  CardData.SpellEffect.RECONSTRUCT:
   if target<0:
    var restored: int=mini(card.spell_secondary,int(p.get("max_hp",20))-int(p.hp))
    p.hp+=restored
    record_heal(side,{},restored,true)
   else:
    apply_healing(target_side,unit,int(card.spell_secondary),side)
   if neutral_field(side):draw(side,false)
  CardData.SpellEffect.WAR_PAINT:
   grant_stats(unit,int(card.spell_value),0)
   unit["granted_impulsive"]=true
   unit["impulsive"]=true
  CardData.SpellEffect.FORTIFY:
   unit.attack += card.spell_value
   unit.armor += card.spell_secondary
   unit["block_capacity"] = block_capacity(unit) + 1
   unit["block"] = int(unit.get("block", 0)) + 1
   last_action["armor_gain"]=int(card.spell_secondary)
  CardData.SpellEffect.ARCANE, CardData.SpellEffect.CONDUCTIVE:
   var total: int=spell_damage(side,card,unit)
   last_action["conductive_boosted"]=card.spell_effect==CardData.SpellEffect.CONDUCTIVE and target>=0 and int(unit.get("armor",0))>0
   var dealt: int=total if target<0 else damage(unit,total,true)
   if target<0:players[target_side].hp-=dealt
   last_action["amount"]=dealt
   last_action["antimagic_blocked"]=dealt==0 and total>0
   log_event(GameLocale.text("%s deals %d magic damage to %s.") % [GameLocale.text(card.name),dealt,castle_name(target_side) if target<0 else GameLocale.text(unit.name)])
   if last_action.antimagic_blocked:log_event(GameLocale.text("%s: Antimagic negates the spell.") % GameLocale.text(unit.name))
  CardData.SpellEffect.VIGOR:
   unit.vigor = true
   unit.granted_vigor=true
  CardData.SpellEffect.SHADOW_STEP:
   unit["turn_attack"]=int(unit.get("turn_attack",0))+int(card.spell_value)
   unit["turn_flying"]=true
   unit["turn_swift"]=true
   if unit.get("summoned_this_turn",false) and not unit.get("exhausting_action_taken",false) and not unit.get("wall",false):unit.ready=true
  CardData.SpellEffect.RESTORE:
   if target < 0:
    var restored: int=mini(card.spell_value,int(p.get("max_hp",20))-int(p.hp))
    p.hp+=restored
    record_heal(side,{},restored,true)
   else:
    apply_healing(target_side,unit,int(card.spell_value),side)
 trigger_resonance(side)
 remove_dead()
 refresh_auras()
 if card.spell_effect==CardData.SpellEffect.DESTROY_HIGHEST_HP:
  var s: Dictionary=last_action.get("sentenced",{})
  if not s.is_empty():
   log_event(GameLocale.text("%s casts %s and destroys %s.") % [side_name(side),GameLocale.text(card.name),GameLocale.text(s.name)],side)
 elif card.spell_effect==CardData.SpellEffect.SANDSTORM:
  log_event(GameLocale.text("%s: Cast %s for %d magic damage to both castles and all creatures outside the Wastes.") % [side_name(side),GameLocale.text(card.name),int(card.spell_value)+magic_bonus(side)],side)
 elif card.spell_effect==CardData.SpellEffect.SEPULCHRAL_TIDE:
  log_event(GameLocale.text("%s: Cast %s, harming enemies and restoring Undead on both sides.") % [side_name(side),GameLocale.text(card.name)],side)
 elif card.spell_effect==CardData.SpellEffect.PROFANE_BLIGHT:
  log_event(GameLocale.text("%s: Cast %s on %s for %d necrotic damage%s.") % [side_name(side),GameLocale.text(card.name),GameLocale.text(unit.name),int(last_action.get("amount",0)),GameLocale.text(" (doubled)") if last_action.get("blight_doubled",false) else ""],side)
 elif card.spell_effect==CardData.SpellEffect.GRANT_PACK:
  log_event(GameLocale.text("%s: Granted Pack 1 to allied creatures.") % side_name(side),side)
 elif card.spell_effect==CardData.SpellEffect.RUIN_ROAR:
  log_event(GameLocale.text("%s: Cast %s, giving allied Monsters +%d attack%s until end of turn.") % [side_name(side),GameLocale.text(card.name),card.spell_value,GameLocale.text(" and Reckless") if int(card.get("spell_secondary",0))>0 else ""])
 elif card.spell_effect==CardData.SpellEffect.AREA_ARCANE:
  log_event(GameLocale.text("%s: Cast %s for %d magic damage to all enemy creatures.") % [side_name(side),GameLocale.text(card.name),card.spell_value+magic_bonus(side)])
 elif card.spell_effect==CardData.SpellEffect.CARAVAN_RAID:
  var theft: String=GameLocale.text(" and steals %d gold") % last_action.gold_stolen if last_action.gold_stolen>0 else ""
  log_event(GameLocale.text("%s deals %d damage to your castle%s.") % [GameLocale.text(card.name),last_action.amount,theft],side)
 else:log_event(GameLocale.text("%s: Cast %s on %s.") % [side_name(side),GameLocale.text(card.name),castle_name(target_side) if target<0 else GameLocale.text(unit.name)])
 check_winner()
 return true

func ai_spell_target(hand_index: int) -> Dictionary:
 var p: Dictionary = players[1]
 var card: Dictionary = CARDS[p.hand[hand_index]]
 if card.spell_effect==CardData.SpellEffect.CARAVAN_RAID:
  return {"side":0,"index":-1} if can_cast(1,hand_index,0,-1) else {}
 if card.spell_effect==CardData.SpellEffect.SANDSTORM:
  if not can_cast(1,hand_index,1,-1):return {}
  var amount: int=int(card.spell_value)+magic_bonus(1)
  var score: int=0
  for owner in range(2):
   for creature in players[owner].board:
    if unit_faction(creature)==CardData.Faction.WASTES:continue
    var value: int=maxi(0,ai_magic_score(creature,amount))
    score+=value if owner==0 else -value
  if players[0].hp<=amount:score+=100
  if players[1].hp<=amount:score-=200
  return {"side":1,"index":-1} if score>0 else {}
 if card.spell_effect==CardData.SpellEffect.DESTROY_HIGHEST_HP:
  if not can_cast(1,hand_index,0,-1) and players[0].board.is_empty():return {}
  var best_i: int=-1; var best_score: int=-1
  for i in range(players[0].board.size()):
   if not can_cast(1,hand_index,0,i):continue
   var sc: int=physical_attack(players[0].board[i])*2+int(players[0].board[i].health)
   if sc>best_score:best_score=sc;best_i=i
  return {"side":0,"index":best_i} if best_i>=0 and best_score>=6 else {}
 if card.spell_effect==CardData.SpellEffect.PROFANE_BLIGHT:
  var best_pb: Dictionary={};var best_pb_score: int=0
  var base_pb: int=int(card.spell_value)+magic_bonus(1)
  for side_pb in range(2):
   for t_pb in range(players[side_pb].board.size()):
    if not can_cast(1,hand_index,side_pb,t_pb):continue
    var v_pb: Dictionary=players[side_pb].board[t_pb]
    var doubled_pb: bool=int(v_pb.get("heal_amount",0))>0 or int(v_pb.get("quick_heal_amount",0))>0 or int(v_pb.get("devotion",0))>0
    var sc_pb: int=necrotic_target_score(1,side_pb,v_pb,base_pb*(2 if doubled_pb else 1))
    if sc_pb>best_pb_score:best_pb_score=sc_pb;best_pb={"side":side_pb,"index":t_pb}
  return best_pb
 if card.spell_effect==CardData.SpellEffect.SEPULCHRAL_TIDE:
  if not can_cast(1,hand_index,1,-1):return {}
  var score: int=0
  var amount: int=int(card.spell_value)+magic_bonus(1)
  for owner in range(2):
   for creature in players[owner].board:score+=necrotic_target_score(1,owner,creature,amount)
  return {"side":1,"index":-1} if score>0 else {}
 var owner := 0 if card.spell_effect in [CardData.SpellEffect.ARCANE,CardData.SpellEffect.CONDUCTIVE,CardData.SpellEffect.AREA_ARCANE,CardData.SpellEffect.MAGIC_MISSILES,CardData.SpellEffect.ROOTS] else 1
 if card.spell_effect==CardData.SpellEffect.RESTORE:
  for target in range(players[0].board.size()):
   if can_cast(1,hand_index,0,target) and ai_magic_score(players[0].board[target],int(card.spell_value))>0:return {"side":0,"index":target}
 var best := {}
 var best_score := -1
 for target in range(-1,players[owner].board.size()):
  if not can_cast(1,hand_index,owner,target):
   continue
  var score := 0
  var unit: Dictionary = {} if target < 0 else players[owner].board[target]
  match int(card.spell_effect):
   CardData.SpellEffect.CASTLE_TRAP,CardData.SpellEffect.VENOM_TRAP:
    score=4+players[0].board.size()*2
   CardData.SpellEffect.ROOTS:
    score=ai_magic_score(unit,spell_damage(1,card,unit))
    if int(unit.get("antimagic",0))==0 and not unit.get("rooted",false):score+=physical_attack(unit)*3
   CardData.SpellEffect.NATURE_REGEN:
    score=maxi(0,int(unit.get("max_health",unit.health))-int(unit.health))*2+2
   CardData.SpellEffect.GRANT_PACK:
    var eligible_allies: Array=p.board.filter(func(v):return v.health>0 and not v.get("spell_immune",false))
    var friendly_beasts: int=eligible_allies.filter(func(v):return has_type(v,CardData.CreatureType.BEAST)).size()
    score=friendly_beasts*3+eligible_allies.size()
   CardData.SpellEffect.RUIN_ROAR:
    for ally in p.board:
     if ally.health>0 and ally.ready and not ally.get("wall",false) and has_type(ally,CardData.CreatureType.MONSTER):score+=int(card.spell_value)*3
    if score==0:continue
   CardData.SpellEffect.AREA_ARCANE:
    for victim in players[0].board:
     var hit: int=spell_damage(1,card,victim)
     score+=mini(hit,int(victim.health))+(5 if victim.health<=hit else 0)
   CardData.SpellEffect.ARCANE, CardData.SpellEffect.CONDUCTIVE:
    score = (100 if players[owner].hp<=spell_damage(1,card,{}) else 3) if target<0 else ai_magic_score(unit,spell_damage(1,card,unit))
    if score<0:continue
   CardData.SpellEffect.VIGOR:
    score = maxi(0,unit.health-unit.attack)*2+unit.get("growth",0)*2
    if score<=0:continue
   CardData.SpellEffect.WAR_PAINT:
    if unit.get("wall",false):continue
    score=int(card.spell_value)*3+physical_attack(unit)+(4 if unit.ready else 0)+(0 if unit.get("impulsive",false) else 2)
   CardData.SpellEffect.FORTIFY:
    score = unit.attack+unit.health+(4 if unit.get("block",0)>0 else 0)
   CardData.SpellEffect.SHADOW_STEP:
    if unit.get("wall",false) or (not unit.ready and (not unit.get("summoned_this_turn",false) or unit.get("exhausting_action_taken",false))):
     continue
    score = (physical_attack(unit)+int(card.spell_value))*3
   CardData.SpellEffect.RECONSTRUCT:
    score=(3 if neutral_field(1) else 0)+mini(card.spell_secondary,int(p.get("max_hp",20))-int(p.hp) if target<0 else int(unit.get("max_health",CARD_DATA[unit.key].health))-int(unit.health))
    if score<=0:continue
   CardData.SpellEffect.RESTORE:
    if target>=0 and is_undead(unit):continue
    score = int(p.get("max_hp",20))-p.hp if target<0 else int(unit.get("max_health",CARD_DATA[unit.key].health))-unit.health+int(unit.get("poison",0))*2
    if score<2:
     continue
  if score>best_score:
   best_score=score
   best={"side":owner,"index":target}
 return best
static func attack_value(unit: Dictionary) -> int:
 return maxi(0,int(unit.attack)+int(unit.get("aura_attack",0))+int(unit.get("turn_attack",0))+int(unit.get("mount_attack_bonus",0))-int(unit.get("weaken_attack",0)))

static func has_flying(unit: Dictionary) -> bool:
 return bool(unit.get("flying",false)) or bool(unit.get("turn_flying",false))

static func physical_attack(unit: Dictionary, health_lost: int=0) -> int:
 var attack:=attack_value(unit)
 return maxi(0,int(unit.health)-health_lost) if unit.get("vigor",false) else attack

static func defense_attack(unit: Dictionary) -> int:
 return physical_attack(unit)

static func apply_combat_keyword(unit: Dictionary,keyword: String) -> bool:
 if keyword in ["first_strike","first_counter"] and unit.get("slow",false):
  unit["slow"]=false
  return false
 unit[keyword]=true
 return true

static func physical_exchange(attacker: Dictionary,defender: Dictionary) -> Dictionary:
 var attacker_slow: bool=attacker.get("slow",false)
 var defender_slow: bool=defender.get("slow",false)
 var slow_order: bool=attacker_slow!=defender_slow
 var defender_first: bool=slow_order and attacker_slow
 var attacker_first: bool=slow_order and defender_slow
 if not attacker_slow and not defender_slow:
  var has_initiative: bool=bool(attacker.get("first_strike",false)) or bool(attacker.get("turn_first_strike",false))
  var has_readiness: bool=defender.get("first_counter",false)
  defender_first=has_readiness and not has_initiative
  attacker_first=has_initiative and not has_readiness
 var reach_bonus: int=1 if defender.get("reach",false) and has_flying(attacker) else 0
 var def_crypt_bonus: int=3 if defender.get("crypt_raider",false) and (is_undead(attacker) or has_type(attacker,CardData.CreatureType.ARTIFACT)) else 0
 var def_monster_bonus: int=1 if defender.get("monster_slayer",false) and has_type(attacker,CardData.CreatureType.MONSTER) else 0
 var counter: int=maxi(0,defense_attack(defender)+reach_bonus+def_crypt_bonus+def_monster_bonus)
 var attacker_armor: int=maxi(0,int(attacker.get("armor",0)))
 var early_damage: int=maxi(0,counter-attacker_armor) if defender_first else 0
 var attack_stopped: bool=defender_first and early_damage>=int(attacker.health)
 var reaches_defender: bool=attacker.get("reach",false) and has_flying(defender)
 var atk_crypt_bonus: int=3 if attacker.get("crypt_raider",false) and (is_undead(defender) or has_type(defender,CardData.CreatureType.ARTIFACT)) else 0
 var atk_monster_bonus: int=1 if attacker.get("monster_slayer",false) and has_type(defender,CardData.CreatureType.MONSTER) else 0
 var attack_power: int=0 if attack_stopped else maxi(0,physical_attack(attacker,early_damage)+(1 if reaches_defender else 0)+atk_crypt_bonus+atk_monster_bonus)
 var absorbed: int=mini(attack_power,maxi(0,int(defender.get("armor",0))))
 var flight_reduction: int=mini(1,attack_power-absorbed) if has_flying(defender) and not reaches_defender and not has_flying(attacker) else 0
 var dealt: int=attack_power-absorbed-flight_reduction
 if attacker_first:
  counter=0 if dealt>=int(defender.health) else maxi(0,physical_attack(defender,dealt)+reach_bonus+def_crypt_bonus)
 var overflow: int=maxi(0,dealt-int(defender.health)) if attacker.get("trample",false) else 0
 var counter_absorbed: int=mini(counter,attacker_armor)
 return {"dealt":dealt-overflow,"overflow":overflow,"absorbed":absorbed,"flight_reduction":flight_reduction,"counter":counter,"counter_absorbed":counter_absorbed,"received":counter-counter_absorbed,"attack_stopped":attack_stopped,"defender_first":defender_first,"slow_order":slow_order}

func spell_damage(side: int, card: Dictionary, target: Dictionary) -> int:
 var value: int = int(card.spell_value)+magic_bonus(side)
 if int(card.spell_effect)==CardData.SpellEffect.CONDUCTIVE and int(target.get("armor",0))>0:
  value *= 2
 return value

func mulligan_limit(side: int) -> int:
 return 1

func mulligan_max_cards(side: int) -> int:
 return players[side].hand.size()

func mulligan(side: int, indices: Array) -> bool:
 if not opening or side<0 or side>1 or mulligan_done[side]:
  return false
 var p: Dictionary=players[side]
 var seen: Dictionary={}
 for index in indices:
  if not index is int or index<0 or index>=p.hand.size() or seen.has(index):
   return false
  seen[index]=true
 if indices.size()>p.deck.size() or indices.size()>mulligan_max_cards(side):
  return false
 var returned: Array=[]
 for index in indices:
  returned.append(p.hand[index])
  p.hand[index]=p.deck.pop_back()
 p.deck.append_array(returned)
 p.deck.shuffle()
 mulligan_rounds[side]+=1
 mulligan_done[side]=mulligan_rounds[side]>=mulligan_limit(side)
 log_event(GameLocale.text("%s: Replaced %d card(s) in the mulligan.") % [side_name(side),indices.size()], side)
 if mulligan_done[0] and mulligan_done[1]:
  opening=false
  turn=first_player
  begin_turn()
  apply_adventure_opening_powers()
 return true

func resolve_poison(side: int) -> void:
 var p: Dictionary=players[side]
 var ticks: Array=[]
 p.poison=0 # Castles are immune; discard any legacy status.
 var charges:=0
 for unit in p.board:
  if is_poison_immune(unit):
   unit.poison=0
   unit.persistent_poison=0
   continue
  charges=int(unit.get("poison",0))
  if charges>0:
   unit.health-=charges
   unit.poison=int(unit.get("persistent_poison",0))
   ticks.append({"side":side,"id":unit.get("id",-1),"castle":false,"amount":charges})
   log_event(GameLocale.text("%s loses %d health to Poison%s.") % [GameLocale.text(unit.name),charges,GameLocale.text(" and still has persistent Poison %d") % unit.poison if unit.poison>0 else ""])
 # Damage resolves together: death triggers cannot save another poisoned victim.
 last_action={"kind":"poison" if not ticks.is_empty() else "turn_end","side":side,"ticks":ticks,"dead":[]}
 remove_dead()
 refresh_auras()
 check_winner()

func resolve_regeneration(side: int) -> void:
 for unit in players[side].board.duplicate():
  var amount: int=int(unit.get("regeneration",0))
  if unit.health<=0 or amount<=0:continue
  var restored: int=mini(amount,maxi(0,int(unit.get("max_health",CARD_DATA[unit.key].health))-int(unit.health)))
  if restored<=0:continue
  unit.health+=restored
  if not last_action.has("regenerated"):last_action["regenerated"]=[]
  last_action.regenerated.append({"side":side,"id":unit.id,"castle":false,"amount":restored})
  log_event(GameLocale.text("Regeneration: %s recovers %d health.") % [GameLocale.text(unit.name),restored],side)
 remove_dead()
 refresh_auras()
 check_winner()

static func entry_target_side(side: int,card: Dictionary) -> int:
 match int(card.get("entry_effect",0)):
  CardData.EntryEffect.BUFF_ALLY,CardData.EntryEffect.ARMOR_ALLY,CardData.EntryEffect.BUFF_MONSTER_UNDEAD,CardData.EntryEffect.GRANT_ROGUE_CHOICE,CardData.EntryEffect.WHIP_ALLY,CardData.EntryEffect.RETURN_CREATURE:return side
  CardData.EntryEffect.POISON_ENEMY,CardData.EntryEffect.DAMAGE_ENEMY,CardData.EntryEffect.DAMAGE_CREATURE,CardData.EntryEffect.TRANSFORM_INTO_ZOMBIES:return 1-side
 return -1

static func entry_allows_either_side(card: Dictionary) -> bool:
 return card.get("entry_effect",0) in [CardData.EntryEffect.DAMAGE_CREATURE]

func entry_target_options(side: int,card: Dictionary) -> Array[Dictionary]:
 var options: Array[Dictionary]=[]
 var owner:=entry_target_side(side,card)
 if owner<0:return options
 for index in entry_valid_targets(side,card,owner):
  options.append({"side":owner,"index":index})
 if entry_allows_either_side(card):
  for index in entry_valid_targets(side,card,side):
   options.append({"side":side,"index":index})
 return options

func entry_valid_targets(side: int,card: Dictionary,owner: int=-1) -> Array:
 var default_owner:=entry_target_side(side,card)
 if owner==-1:owner=default_owner
 var result:=[]
 var returns_creature: bool=card.get("entry_effect",0)==CardData.EntryEffect.RETURN_CREATURE
 if owner not in [0,1] or (owner!=default_owner and not entry_allows_either_side(card)):return result
 # The caster's hand gains a slot when the summoning card is played.
 if returns_creature and owner!=side and players[owner].hand.size()>=MAX_HAND_SIZE:return result
 for i in range(players[owner].board.size()):
  var target: Dictionary=players[owner].board[i]
  if target.health<=0 or target.get("stealth",false):continue
  if returns_creature and target.id==creature_boss_id:continue
  if int(card.get("entry_effect",0))==CardData.EntryEffect.BUFF_ALLY and card.get("entry_human_only",false) and not has_type(target,CardData.CreatureType.HUMAN):continue
  if int(card.get("entry_effect",0))==CardData.EntryEffect.BUFF_MONSTER_UNDEAD and not (has_type(target,CardData.CreatureType.MONSTER) or has_type(target,CardData.CreatureType.UNDEAD)):continue
  if int(card.get("entry_effect",0))==CardData.EntryEffect.TRANSFORM_INTO_ZOMBIES and not can_transform_into_zombie(target):continue
  result.append(i)
 return result

func create_board_unit(side: int,key: String) -> Dictionary:
 if not CARDS.has(key):return {}
 var card: Dictionary=CARDS[key]
 if card.get("card_type",0)!=CardData.CardType.CREATURE:return {}
 var unit: Dictionary=card.duplicate(true)
 unit.merge({"key":key,"id":next_id,"ready":card.get("swift",false),"max_health":card.health,"poison":0,"summoned_this_turn":true,"actions_taken":0,"exhausting_action_taken":false})
 if side==0 and adventure_rules.get("enabled",false):
  if has_adventure_power("all_trample"):unit.trample=true;unit["adventure_flag_trample"]=true
  var bonus: int=adventure_rules.get("equipment",[]).count(key)
  unit.health+=bonus
  unit.max_health+=bonus
 if side==0 and adventure_rules.get("farm_blessing",false):
  unit.health+=1;unit.max_health+=1;unit["farm_blessing"]=true;unit["farm_blessing_persistent"]=adventure_rules.get("farm_blessing_persistent",false)
 next_id+=1
 return unit

func spawn_unit(side: int,key: String) -> Dictionary:
 if players[side].board.size()>=MAX_BOARD:return {}
 var unit:=create_board_unit(side,key)
 if unit.is_empty():return {}
 if has_type(unit,CardData.CreatureType.BEAST):
  for observer in players[side].board:
   var bonus: int=int(observer.get("pack",0))
   if observer.health<=0 or bonus<=0:continue
   observer["turn_attack"]=int(observer.get("turn_attack",0))+bonus
   observer["pack_turn_attack"]=int(observer.get("pack_turn_attack",0))+bonus
   if not last_action.has("pack_events"):last_action["pack_events"]=[]
   last_action.pack_events.append({"side":side,"id":observer.id,"amount":bonus})
   log_event(GameLocale.text("Pack: %s gains +%d attack until end of turn.") % [GameLocale.text(observer.name),bonus],side)
 players[side].board.append(unit)
 refresh_auras()
 unit.ready=unit.get("swift",false)
 if unit.get("wounded_entry",false):
  unit.health=1
  log_event(GameLocale.text("Wounded: %s is summoned with 1/%d health.") % [GameLocale.text(unit.name),unit.max_health],side)
 return unit

func can_transform_into_zombie(unit: Dictionary) -> bool:
 return unit.health>0 and unit.id!=creature_boss_id and not is_undead(unit)

func transform_into_zombie(side: int,index: int,key: String) -> void:
 var board: Array=players[side].board
 var original: Dictionary=board[index]
 var zombie:=create_board_unit(side,key)
 board[index]=zombie
 log_event(GameLocale.text("Call: %s transforms into a 2/2 %s.") % [GameLocale.text(original.name),GameLocale.text(zombie.name)],side)

func ai_smith_choice(side: int,target: int) -> String:
 var ally: Dictionary=players[side].board[target]
 if ally.get("wall",false) or ally.get("block",0)>0:return "armor"
 return "attack"

func ai_rogue_choice(side: int,target: int) -> String:
 var ally: Dictionary=players[side].board[target]
 if ally.get("wall",false):return "envenom"
 if players[side].hand.size()<MAX_HAND_SIZE and not players[side].deck.is_empty() and (has_flying(ally) or blockers(1-side,ally).is_empty()):return "loot"
 return "envenom"

func entry_target(side: int,card: Dictionary,owner: int=-1) -> int:
 if owner==-1:owner=entry_target_side(side,card)
 if owner<0:return -1
 refresh_auras()
 var best: int=-1
 var score: int=-99999
 for i in entry_valid_targets(side,card,owner):
  var ally: Dictionary=players[owner].board[i]
  var value: int=0
  match int(card.entry_effect):
   CardData.EntryEffect.DAMAGE_ENEMY,CardData.EntryEffect.DAMAGE_CREATURE:
    var dealt: int=maxi(0,int(card.entry_value)-int(ally.get("armor",0)))
    value=dealt*3+physical_attack(ally)+(12 if dealt>=int(ally.health) else 0)
    if owner==side:value=-value if dealt>0 else 0
   CardData.EntryEffect.POISON_ENEMY:
    if is_poison_immune(ally):value=-100
    else:
     var poison: int=int(ally.get("poison",0))+int(card.entry_value)
     value=physical_attack(ally)*2+ally.armor+(12 if ally.health<=poison else 0)
   CardData.EntryEffect.GRANT_ROGUE_CHOICE:
    value=ally.health+(5 if ally.ready else 0)+(5 if has_flying(ally) else 0)-(8 if ally.get("wall",false) else 0)
   CardData.EntryEffect.WHIP_ALLY:
    var dealt: int=maxi(0,int(card.entry_value)-int(ally.get("armor",0)))
    value=int(card.entry_attack)*4+physical_attack(ally)+(3 if ally.ready else 0)-dealt*3-(100 if dealt>=int(ally.health) else 0)
   CardData.EntryEffect.TRANSFORM_INTO_ZOMBIES:
    value=2*physical_attack(ally)+int(ally.health)+int(ally.get("cost",0))
   CardData.EntryEffect.RETURN_CREATURE:
    value=2*physical_attack(ally)+ally.health+ally.cost if owner!=side else 2*(int(ally.max_health)-int(ally.health))+int(ally.get("poison",0))-int(ally.cost)
   CardData.EntryEffect.ARMOR_ALLY:
    value=ally.health+physical_attack(ally)+(5 if ally.get("block",0)>0 else 0)+(3 if ally.ready else 0)
   _:
    var boosted: Dictionary=ally.duplicate()
    boosted.attack+=int(card.get("entry_attack",0))
    boosted.health+=entry_health_bonus(card,ally)
    value=(physical_attack(boosted)-physical_attack(ally))*5+ally.health+(3 if ally.ready else 0)+(2 if ally.get("flying",false) else 0)
    if card.get("entry_health_village_only",false):value+=entry_health_bonus(card,ally)
  if value>score:
   score=value
   best=i
 return best

static func entry_health_bonus(card: Dictionary, ally: Dictionary) -> int:
 if card.get("entry_health_village_only",false) and unit_faction(ally)!=CardData.Faction.VILLAGER:return 0
 return int(card.get("entry_health",0))

static func unit_faction(unit: Dictionary) -> int:
 if unit.has("faction"):return int(unit.faction)
 var key: String=String(unit.get("key",""))
 return int(CARD_DATA[key].faction) if CARD_DATA.has(key) else -1

static func grant_stats(unit: Dictionary,attack_bonus: int,health_bonus: int) -> void:
 unit.attack+=attack_bonus
 unit.health+=health_bonus
 unit.max_health=int(unit.get("max_health",CARD_DATA[unit.key].health))+health_bonus

func block_capacity(unit: Dictionary) -> int:
 return int(unit.get("block_capacity",CARD_DATA[unit.key].block))

func antimagic_capacity(unit: Dictionary) -> int:
 return int(unit.get("antimagic_capacity",CARD_DATA[unit.key].antimagic))

func card_for_unit(unit: Dictionary) -> CardData:
 var view: CardData=Collective.display_card(self,unit)
 if view.block!=block_capacity(unit) or view.loot!=int(unit.get("loot",0)) or view.envenom!=int(unit.get("envenom",0)) or view.regeneration!=int(unit.get("regeneration",0)) or view.pack!=int(unit.get("pack",0)):
  view=view.duplicate()
  view.block=block_capacity(unit)
  view.loot=int(unit.get("loot",0))
  view.envenom=int(unit.get("envenom",0))
  view.regeneration=int(unit.get("regeneration",0))
  view.pack=int(unit.get("pack",0))
 var dynamic: Dictionary={"antimagic":antimagic_capacity(unit),"flying":unit.get("flying",false),"trample":unit.get("trample",false),"swift":unit.get("swift",false),"reach":unit.get("reach",false),"stealth":unit.get("stealth",false)}
 var copied:=false
 for field in dynamic:
  if view.get(field)!=dynamic[field]:
   if not copied:view=view.duplicate();copied=true
   view.set(field,dynamic[field])
 return view

func refresh_auras() -> void:
 # A source leaving can reduce a damaged collective's life to zero. Settle those deaths.
 for iteration in range(11):
  Collective.refresh(self)
  for player in players:
   for unit in player.board:unit["aura_attack"]=0
   for index in range(player.board.size()):
    var mount: Dictionary=player.board[index]
    var has_neighbor: bool=(index>0 and player.board[index-1].health>0) or (index+1<player.board.size() and player.board[index+1].health>0)
    mount["mount_attack_bonus"]=int(mount.get("mount_attack",0)) if mount.health>0 and has_neighbor else 0
   for source in player.board:
    if source.health<=0:continue
    var auras: Array=source.get("inherited_auras",[]).duplicate()
    if int(source.get("aura_effect",0))!=CardData.AuraEffect.NONE:auras.append(source)
    for aura in auras:
     for target in player.board:
      if target.health<=0:continue
      if is_same(source,target) and not aura.get("aura_includes_self",true):continue
      if int(aura.get("aura_targets",0))==CardData.AuraTargets.ALLIED_VILLAGERS and unit_faction(target)!=CardData.Faction.VILLAGER:continue
      if int(aura.get("aura_targets",0))==CardData.AuraTargets.ALLIED_BEASTS and not has_type(target,CardData.CreatureType.BEAST):continue
      if int(aura.get("aura_targets",0))==CardData.AuraTargets.ALLIED_WASTES and unit_faction(target)!=CardData.Faction.WASTES:continue
      if int(aura.get("aura_targets",0))==CardData.AuraTargets.ALLIED_UNDEAD and not is_undead(target):continue
      if int(aura.aura_effect)==CardData.AuraEffect.ATTACK:target.aura_attack+=int(aura.aura_value)
  var departed:=false
  for owner in range(players.size()):
   for unit in players[owner].board.duplicate():
    if unit.get("collective",false) and unit.health<=0:
     record_death(owner,unit)
     if not last_action.has("dead"):last_action["dead"]=[]
     if not last_action.dead.any(func(v):return v.side==owner and v.id==unit.id):last_action.dead.append({"side":owner,"id":unit.id})
     players[owner].board.erase(unit)
     departed=true
  if not departed:return







func is_dragon_boss() -> bool:
 return adventure_rules.get("encounter","")=="black_dragon"

func is_mimic_boss() -> bool:
 return adventure_rules.get("encounter","")=="mimic"

func is_buried_king() -> bool:
 return adventure_rules.get("encounter","")=="buried_king"

func try_nadir_raise_guard() -> bool:
 if nadir_guard_used_turn or mimic_turns == 2:
  return false
 var p: Dictionary = players[1]
 var guard_cost: int = 3 if buried_king_phase >= 2 else 2
 if p.mana < guard_cost or p.board.size() >= MAX_BOARD:
  return false
 var source: Dictionary = {}
 for u in p.board:
  if u.id == creature_boss_id and u.health > 0:
   source = u
   break
 if source.is_empty():
  return false
 var summon_key: String = String(source.get("turn_summon_key", ""))
 if summon_key.is_empty():
  return false
 nadir_guard_used_turn = true
 p.mana -= guard_cost
 if summon_key == "crypt_zombie" and randf() < 0.40:
  summon_key = "crypt_zombie_female"
 var companion: Dictionary = spawn_unit(1, summon_key)
 if companion.is_empty():
  return false
 last_action = {"kind": "turn_summon", "side": 1, "attacker": source.id, "dead": [], "turn_summons": [{"side": 1, "id": companion.id, "key": summon_key, "source": source.id}]}
 log_event(GameLocale.text("Raise Guard: %s summons %s.") % [GameLocale.text(source.name), GameLocale.text(companion.name)], 1)
 return true

func is_raider_encounter() -> bool:
 return adventure_rules.get("enabled",false) and adventure_rules.get("encounter","")=="wastes_raiders"

func raid_gold_available() -> int:
 return maxi(0,int(adventure_rules.get("gold",0))-raider_gold_stolen)

func is_creature_encounter() -> bool:
 return adventure_rules.get("encounter","") in ["mimic","black_dragon","buried_king"]

func boss_mana_cap() -> int:
 return 3 if is_mimic_boss() else 6 if is_buried_king() else 5 if is_dragon_boss() else 4

func trigger_buried_king_phase2() -> void:
 buried_king_phase=2
 nadir_taunts_seen["phase2"]=true
 pending_boss_speech="A clever trick—to shatter my shroud! Now meet the king beneath the sand."
 var phase2: Dictionary=create_board_unit(1,"adventure_buried_king_phase2")
 phase2.ready=false
 players[1].board.insert(0,phase2)
 creature_boss_id=phase2.id
 var msg:=GameLocale.text("It was only an illusion! Nadir reveals his true form!")
 last_action["boss_phase2"]={"id":phase2.id,"key":"adventure_buried_king_phase2","title":phase2.name,"message":msg}
 log_event(msg,1)

func creature_boss_key() -> String:
 if is_buried_king():return "adventure_buried_king_phase2" if buried_king_phase>=2 else "adventure_buried_king"
 return "adventure_black_dragon" if is_dragon_boss() else "adventure_mimic"

func creature_boss_name() -> String:
 return CARD_DATA[creature_boss_key()].display_title()

func dragon_breath_targets(owner: int,target: int) -> Array[int]:
 var result: Array[int]=[]
 var count: int=players[owner].board.size()
 if count==0 or target<0 or target>=count:return result
 var first: int=clampi(target-1,0,maxi(0,count-3))
 for i in range(first,mini(first+3,count)):result.append(i)
 return result

func can_dragon_breath(side: int,index: int,kind: String,target: int) -> bool:
 if discovery_side>=0 or opening or winner!=-1 or turn!=side or side not in [0,1] or index<0 or index>=players[side].board.size():return false
 if kind not in ["poison","acid"]:return false
 var actor: Dictionary=players[side].board[index]
 if not actor.get("dragon_breaths",false) or not actor.ready or actor.get("attacked_this_turn",false):return false
 if players[side].mana<(4 if kind=="poison" else 5):return false
 if target==-1:return kind=="acid" and not (side==0 and creature_boss_id>=0)
 return target>=0 and target<players[1-side].board.size() and not players[1-side].board[target].get("stealth",false)

func dragon_breath(side: int,index: int,kind: String,target: int) -> bool:
 if not can_dragon_breath(side,index,kind,target):return false
 var actor: Dictionary=players[side].board[index]
 var owner: int=1-side
 spend_mana(players[side],4 if kind=="poison" else 5)
 actor.ready=false;actor.exhausting_action_taken=true;actor.actions_taken=int(actor.get("actions_taken",0))+1
 last_action={"kind":"spell","side":side,"attacker":actor.id,"target_side":owner,"target":-1 if target<0 else players[owner].board[target].id,"castle":target<0,"effect":CardData.SpellEffect.DRAGON_POISON if kind=="poison" else CardData.SpellEffect.DRAGON_ACID,"card":"adventure_black_dragon","dead":[],"area_hits":[]}
 if target<0:
  last_action["cone_targets"]=[{"side":owner,"id":-1,"castle":true}]
  players[owner].hp-=6
  last_action.area_hits.append({"side":owner,"id":-1,"castle":true,"amount":6})
  log_event(GameLocale.text("Acid Breath: 6 damage to the castle."),side)
 else:
  last_action["cone_targets"]=[]
  for at in dragon_breath_targets(owner,target):
   var victim: Dictionary=players[owner].board[at]
   last_action.cone_targets.append({"side":owner,"id":victim.id,"castle":false})
   if kind=="poison":
    if victim.get("spell_immune",false) or is_poison_immune(victim):continue
    if int(victim.get("antimagic",0))>0:victim.antimagic-=1;continue
    if apply_poison(victim,2):record_poison(owner,victim,2)
   else:
    var amount: int=damage(victim,3,true)
    last_action.area_hits.append({"side":owner,"id":victim.id,"castle":false,"amount":amount})
  log_event(GameLocale.text("%s: %s to up to three adjacent creatures.") % [GameLocale.text("Poison Breath") if kind=="poison" else GameLocale.text("Acid Breath"),GameLocale.text("Poison 2") if kind=="poison" else GameLocale.text("3 magic damage")],side)
 trigger_resonance(side)
 trigger_bleeding(actor,side)
 remove_dead();refresh_auras();check_winner()
 return true






func has_adventure_power(key: String) -> bool:
 return adventure_rules.get("enabled",false) and key in adventure_rules.get("powers",[])

func apply_adventure_opening_powers() -> void:
 if adventure_opening_applied or not adventure_rules.get("enabled",false):return
 adventure_opening_applied=true
 if has_adventure_power("bonus_spell"):
  var spells:=collectible_spells(0)
  if not spells.is_empty():
   var key: String=spells.pick_random();players[0].hand.append(key)
   log_event(GameLocale.text("Trick Up Your Sleeve: %s was added to your hand for this battle only.") % CARD_DATA[key].display_title(),0)
 if has_adventure_power("starting_allies"):
  var creatures: Array=[]
  for key in CARD_DATA:
   var card: CardData=CARD_DATA[key]
   if card.collectible and card.card_type==CardData.CardType.CREATURE and card.cost==1:creatures.append(key)
  if not creatures.is_empty():
   for i in range(2):
    var unit: Dictionary=spawn_unit(0,creatures.pick_random())
    if not unit.is_empty():log_event(GameLocale.text("Unexpected Company summons %s for free.") % GameLocale.text(unit.name),0)

func effective_spell_cost(side: int,card: Dictionary) -> int:
 var cost: int=int(card.get("cost",0))
 if side==0 and has_adventure_power("spells_cost_less") and int(card.get("card_type",0))==CardData.CardType.SPELL:
  cost=maxi(1,cost-1)
 return cost

func apply_adventure_keyword(unit: Dictionary) -> void:
 if has_adventure_power("first_summon_swift") and not adventure_first_swift_used:
  adventure_first_swift_used=true
  if not unit.get("swift",false):
   unit.swift=true
   unit["adventure_flag_swift"]=true
   unit.ready=true
   log_event(GameLocale.text("Vanguard Rush: %s enters with Charge.") % GameLocale.text(unit.name),0)
 if not has_adventure_power("first_three_keywords") or adventure_creatures_played>=2:return
 adventure_creatures_played+=1
 var keywords: Array=["envenom","antimagic"]
 for key in ["flying","swift","trample","reach"]:
  if not unit.get(key,false):keywords.append(key)
 var chosen: String=keywords.pick_random()
 if chosen=="antimagic":
  unit["antimagic_capacity"]=antimagic_capacity(unit)+1
  unit.antimagic+=1
  unit["adventure_antimagic_bonus"]=int(unit.get("adventure_antimagic_bonus",0))+1
 elif chosen=="envenom":unit.envenom=int(unit.get("envenom",0))+1
 else:
  unit[chosen]=true
  unit["adventure_flag_"+chosen]=true
  if chosen=="swift":unit.ready=true
 unit["adventure_keyword"]=chosen
 var title: String={"envenom":GameLocale.text("Envenom 1"),"antimagic":GameLocale.text("Antimagic 1"),"flying":GameLocale.text("Flying"),"swift":GameLocale.text("Charge"),"trample":GameLocale.text("Trample"),"reach":GameLocale.text("Reach")}[chosen]
 log_event(GameLocale.text("Gifts of Fate: %s gains %s for this battle (%d/2).") % [GameLocale.text(unit.name),title,adventure_creatures_played],0)

func damage_castle(side: int,amount: int,magical: bool=false) -> int:
 var armor: int=0 if magical else int(players[side].get("armor",0))
 var dealt: int=maxi(0,amount-armor)
 players[side].hp-=dealt
 return dealt
