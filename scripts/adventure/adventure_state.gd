extends RefCounted

# Progressão exclusiva da aventura.
const Match = preload("res://scripts/core/match.gd")
const DEFAULT_ADVENTURE="village_to_rift"
const WASTES_ADVENTURE="wastes_buried_king"
const Chinjorin=preload("res://scripts/core/chinjorin.gd")
const ADVENTURES={
 DEFAULT_ADVENTURE:{"title":"Da Vila à Fenda","art":"res://assets/ui/adventure-opening.webp","description":"Reúna aliados da vila até a fenda do Dragão Negro."},
 WASTES_ADVENTURE:{"title":"Sob as Areias dos Ermos","art":"res://assets/ui/adventure-wastes-opening.webp","description":"Cruze o deserto e enfrente o rei que guarda a necrópole soterrada."},
}
const WASTES_INTRO="As caravanas dos Ermos voltam com os alforjes vazios e histórias de soldados saindo da areia. Entre as dunas, Nádir, o Rei Sepultado, abriu o portão da sua necrópole e convocou a guarda que jurou servi-lo em vida. Parta do acampamento e siga os marcos de pedra até o oásis. A estrada pelas dunas é mais segura, mas as ruínas guardam tesouros para quem ousar enfrentar a Necrópole. Para reabrir a rota das caravanas, você terá de derrotar o rei diante dos portões que ele se recusa a fechar."
var adventure_id: String=DEFAULT_ADVENTURE
const POWERS = {
 "all_trample":{"name":"Avanço imparável","description":"Todas as suas criaturas têm Atropelar durante cada combate."},
 "first_three_keywords":{"name":"Dons do destino","description":"As duas primeiras criaturas jogadas da mão em cada combate recebem uma palavra-chave bônus aleatória: Envenenar 1, Voo, Antimagia 1, Disparada, Atropelar ou Alcance."},
 "bonus_spell":{"name":"Truque na manga","description":"No início de cada combate, receba na mão uma magia aleatória de qualquer facção."},
 "starting_allies":{"name":"Companhia inesperada","description":"No início de cada combate, invoque gratuitamente duas criaturas aleatórias de custo 1, de qualquer facção."},
 "castle_armor":{"name":"Muralhas reforçadas","description":"Seu castelo tem Armadura 1: reduz em 1 cada ocorrência de dano físico. Não reduz dano mágico ou fadiga."},
 "battle_hardened":{"name":"Veterano","description":"+2 de vida máxima em cada duelo desta expedição."},
 "extra_draw":{"name":"Suprimentos","description":"Compre uma carta adicional no seu primeiro turno de cada duelo."},
 "first_mana": {"name":"Impulso inicial", "description":"+1 mana temporária no primeiro turno."},
 "draw_attack": {"name":"Inspiração", "description":"Ao comprar uma carta, suas criaturas recebem +1 de ataque até o fim do turno."},
 "starting_life": {"name":"Fortaleza", "description":"+5 de vida inicial em cada duelo."},
 "combat_gold": {"name":"Tesouro de guerra", "description":"+1 de ouro após cada vitória."},
 "spells_cost_less": {"name":"Feitiçaria ágil", "description":"Suas magias custam 1 de mana a menos (mínimo 1)."},
 "mana_flow": {"name":"Fluxo de mana", "description":"Você e o oponente começam cada combate com +1 de mana máxima (máximo 10)."},
 "first_summon_swift": {"name":"Investida de vanguarda", "description":"A primeira criatura que você jogar da mão em cada combate entra com Disparada."},
 "turn_buff_weakest": {"name":"Disciplina de ferro", "description":"No início de cada turno seu, sua criatura aliada mais fraca ganha +1 de ataque permanente."},
 "spell_castle_heal": {"name":"Essência vital", "description":"Sempre que você lançar uma magia, seu castelo recupera 1 de vida (até a vida máxima)."},
}
const POWER_ICONS={"all_trample":"trample-icon","first_three_keywords":"aura-icon","bonus_spell":"necrotic-icon","starting_allies":"collective-icon","castle_armor":"armor-icon","battle_hardened":"vigor-icon","extra_draw":"draw-icon","first_mana":"ability-mana-diamond","draw_attack":"fury-icon","starting_life":"devotion-icon","combat_gold":"adventure-gold-icon","spells_cost_less":"arcane-icon","mana_flow":"ability-mana-diamond","first_summon_swift":"swift-icon","turn_buff_weakest":"vigor-icon","spell_castle_heal":"heal-icon"}
const POWER_CATEGORIES={
 "all_trample":"combat","first_three_keywords":"combat","bonus_spell":"combat",
 "starting_allies":"combat","draw_attack":"combat","first_summon_swift":"combat",
 "turn_buff_weakest":"combat",
 "castle_armor":"survival","battle_hardened":"survival","starting_life":"survival",
 "spell_castle_heal":"survival",
 "combat_gold":"economy","extra_draw":"economy","first_mana":"economy",
 "mana_flow":"economy","spells_cost_less":"economy",
}
const POWER_CATEGORY_LABELS={"combat":"Combat","survival":"Survival","economy":"Economy"}
const Items=preload("res://scripts/adventure/adventure_items.gd")
const DECK_RULES="Você começa com 15 cartas. Durante a aventura, seu deck pode ultrapassar 22 cartas e ter mais de 2 cópias de cada carta. Você pode recrutar aliados de qualquer facção."
const INTRO_TEXT="Uma fenda se abriu além das montanhas, e uma sombra alada passou a cobrir as ruínas da velha estrada. Na Vila do Vale, as caravanas deixaram de chegar e os campos já não parecem tão seguros. Você possui um dom raro: consegue reunir aliados de qualquer facção, mesmo entre povos que normalmente jamais lutariam juntos. O povo da vila deposita suas esperanças nessa união. Ao amanhecer, você parte pelos caminhos entre fazendas, pontes e bosques, reunindo companheiros e recursos para uma jornada que os guardas da vila não podem enfrentar sozinhos. Nas ruínas além dos últimos refúgios, o Dragão Negro guarda a fenda. Derrotá-lo é a única maneira de devolver a paz ao vale — mas cada escolha na estrada poderá decidir quem chegará vivo até lá."
const CURVE = [1,1,2,2,2,2,3,3,3,3,4,4,4,5,5]
var draft_curve: Array = []
var profile
var farm_blessing_pending := false
var victory_sound_pending := false
var event_art := ""
var farm_blessing_all_run := false
var account_life := 0
var initial_item_available := false
var initial_item_consumed := false
var item_return_phase := ""
var preparation_active := false
var retries_left := 0
var extra_lives_granted := 0
var account_creatures_applied: Dictionary={"creature_life":0,"creature_attack":0}
var account_creature_bonuses: Dictionary={"creature_life":0,"creature_attack":0}
var xp_awarded_steps: Dictionary={}
var last_xp_gained := 0
var expedition_id := ""
var pending_xp := 0
var xp_settled := false
var xp_before_settlement := 0
var xp_animation_pending := false
var settlement_reason := ""
var saved_duel: DuelMatch
var faction := -1
var deck: Array = []
var powers: Array = []
var dice := 2
var gold := 1
var raider_held_gold := 0
var current_life := 20
var treasure_roll := 0
var encounter := ""
var event_message := ""
var pending_item := ""
const HEALING_POTION="healing_potion"
const POTION_HEALING:=5
var potion_expiration_step:=-1
var extra_item_reward := false
var reward_message := ""
var victory_gold := 0
var victory_recovery := 0
var shop_premium_key := ""
var shop_premium_sold := false
var shop_step := -1
var shop_groups: Array = []
var shop_remaining: Array = []
const SHOP_GROUP_COUNTS=[3,3,2]
var chest_result := ""
var route_rows: Array = []
var chosen_routes: Dictionary = {}
var permanent_life := 0
var equipment: Array = []
var card_item_grants: Dictionary = {}
var item_variant_cache: Dictionary = {}
var item_grant_serial := 0
var map_scroll_position := 0.0
var map_scroll_vertical := 0.0
var river_outcome := ""
var river_visits := 0
var clearing_spell_claimed := false
var fortune_outcome := ""
const FORTUNE_PRICE:=1
const FORTUNE_GUARDIANS=[
 "restless_skeleton","restless_skeleton","crypt_sentinel","crypt_sentinel",
 "necropolis_ghost","necropolis_ghost","ash_necromancer","ash_necromancer",
 "defiled_crypt","wastes_spitter","wolf","rotting_guardian",
 "hungry_ghoul","hungry_ghoul","zombie_helper","sepulchral_tide",
]
const PRIMARY_FACTIONS=[
 CardData.Faction.WARRIOR,CardData.Faction.MAGE,CardData.Faction.LADINO,
 CardData.Faction.CLERIC,CardData.Faction.WILD,CardData.Faction.RUIN,CardData.Faction.NECROPOLIS,
]
const STARTING_FACTIONS=PRIMARY_FACTIONS+[CardData.Faction.VILLAGER,CardData.Faction.WASTES]
const MERCHANTS=[
 {"name":"Elara da Ponte","location":"Entreposto da margem","art":"res://assets/ui/adventure-merchant-elara.webp","greeting":"A estrada é longa. Escolha bons aliados antes de partir.","caption":"Beside the stone bridge below the citadel, Elara lays out lavender, warm bread, fine cloth, and road tonics with an easy smile.","crop":Vector2(0.34,0.51),"focus":Vector2(0.50,0.33)},
 {"name":"Orun, o Peregrino","location":"Entreposto das ruínas","art":"res://assets/ui/adventure-merchant-orun.webp","greeting":"Reuni estas ofertas entre as ruínas. As melhores peças chegam até aqui por pouco.","caption":"Beneath misty arches leading toward the jagged peaks, Orun trades scarred helms, violet crystal, and maps older than the ruins.","crop":Vector2(0.34,0.51),"focus":Vector2(0.50,0.33)},
]
var event_claimed := false
var sandstorm_turns := 0
var sandstorm_log := ""
var sandstorm_found := false
const SANDSTORM_MAX_TURNS := 4
const SANDSTORM_CHANCES := [0.20, 0.45, 0.75, 0.90]
var chinjorin_stake := 0
var chinjorin_rounds: Array = []
var chinjorin_bet: int = Chinjorin.Bet.ALL_IN
var chinjorin_gold_target := 0
var chinjorin_gold_closed := false
var rng := RandomNumberGenerator.new()

func _init(account=null,chosen_adventure: String=DEFAULT_ADVENTURE) -> void:
 adventure_id=chosen_adventure if ADVENTURES.has(chosen_adventure) else DEFAULT_ADVENTURE
 rng.randomize()
 expedition_id=str(Time.get_unix_time_from_system())+"_"+str(rng.randi())
 draft_curve=shuffled(CURVE)
 profile=account
 if profile!=null:
  dice+=profile.initial_dice_bonus()
  var bonuses: Dictionary=profile.totals()
  account_life=int(bonuses.life)
  current_life+=account_life
  gold+=int(bonuses.gold)
  account_creature_bonuses={"creature_life":int(bonuses.creature_life),"creature_attack":int(bonuses.creature_attack)}
  extra_lives_granted=profile.extra_lives()
  retries_left=extra_lives_granted
  initial_item_available=profile.initial_items()>0

func shuffled(values: Array) -> Array:
 var result := values.duplicate()
 for i in range(result.size()-1,0,-1):
  var j := rng.randi_range(0,i)
  var item = result[i]
  result[i] = result[j]
  result[j] = item
 return result

const DUPLICATE_LEGENDARY_DRAFT_CHANCE := 0.08

func draft_options(exclude: Array=[]) -> Array:
 if faction<0 or deck.size()>=draft_curve.size():return []
 var candidates := []
 for key in Match.CARD_DATA:
  var card = Match.CARD_DATA[key]
  if not card.collectible or not Match.faction_allowed(faction,card.faction) or card.neutral_deck_only:continue
  candidates.append(key)
 var owned_legendaries: Dictionary={}
 for owned_key in deck:
  var base: String=Items.base_key(owned_key)
  if Match.CARD_DATA.has(base) and Match.CARD_DATA[base].legendary:
   owned_legendaries[base]=true
 var deprioritized_legendaries: Dictionary={}
 for key in candidates:
  if owned_legendaries.has(key) and rng.randf()>=DUPLICATE_LEGENDARY_DRAFT_CHANCE:
   deprioritized_legendaries[key]=true
 var target: int = draft_curve[deck.size()]
 candidates = shuffled(candidates)
 candidates.sort_custom(func(a,b):
  var a_deprioritized: bool=deprioritized_legendaries.has(a)
  var b_deprioritized: bool=deprioritized_legendaries.has(b)
  if a_deprioritized!=b_deprioritized:return not a_deprioritized
  var a_excluded: bool=a in exclude
  var b_excluded: bool=b in exclude
  if a_excluded!=b_excluded:return not a_excluded
  return absi(Match.CARD_DATA[a].cost-target)<absi(Match.CARD_DATA[b].cost-target))
 var faction_cards:=candidates.filter(func(key):return Match.CARD_DATA[key].faction==faction)
 var selected:=faction_cards.slice(0,2)
 if is_wastes() and faction==CardData.Faction.LADINO and "crypt_raider" not in selected and "crypt_raider" not in exclude and "crypt_raider" in faction_cards and deck.count("crypt_raider")==0 and rng.randf()<0.25:
  if selected.size()>=2:selected[1]="crypt_raider"
  else:selected.append("crypt_raider")
 for key in candidates:
  if selected.size()>=3:break
  if key not in selected:selected.append(key)
 return shuffled(selected)

func reroll_draft() -> bool:
 if phase!="draft" or dice<=0:return false
 var replacement:=draft_options(options)
 if replacement.size()!=3:return false
 options=replacement
 dice-=1
 return true

func power_options() -> Array:
 var available := []
 for key in POWERS:
  if key not in powers and not (key == "combat_gold" and (phase != "power" or preparation_active)):available.append(key)
 var combat_pool: Array = shuffled(available.filter(func(k): return POWER_CATEGORIES.get(k, "combat") == "combat"))
 var result: Array = []
 if not combat_pool.is_empty():
  result.append(combat_pool[0])
 for key in shuffled(available):
  if result.size() >= 3: break
  if key not in result: result.append(key)
 return shuffled(result)

func reward_factions(opponent: int) -> Array:
 var initial: int=faction if Match.complement_for(faction)>=0 else opponent if Match.complement_for(opponent)>=0 else CardData.Faction.WARRIOR
 return [initial,Match.complement_for(initial),opponent]

# Keep the three origins on a reroll, and offer different cards when origins overlap.
func reward_options(enemy_faction: int,excluded: Array = []) -> Array:
 var pools: Dictionary={}
 for key in Match.CARD_DATA:
  var card = Match.CARD_DATA[key]
  if not card.collectible or card.neutral_deck_only:continue
  if not pools.has(card.faction):pools[card.faction]=[]
  pools[card.faction].append(key)
 var result: Array=[]
 var origins:=reward_factions(enemy_faction)
 for index in range(origins.size()):
  if index==2 and is_wastes() and step==WASTES_RAIDERS_STEP:
   var recruits:=WASTES_RAIDER_RECRUITS.filter(func(key):return key not in excluded)
   result.append(shuffled(WASTES_RAIDER_RECRUITS if recruits.is_empty() else recruits).front())
   continue
  var origin: int=origins[index]
  var eligible: Array=pools.get(origin,[]).filter(func(key):return key not in result)
  var fresh:=eligible.filter(func(key):return key not in excluded)
  var choices:=fresh if not fresh.is_empty() else eligible
  var cr_owned: int = deck.count("crypt_raider")
  if is_wastes() and origin==CardData.Faction.LADINO and "crypt_raider" in choices and cr_owned < 2 and rng.randf()<(0.25 if cr_owned==0 else 0.125):
   result.append("crypt_raider")
  elif not choices.is_empty():result.append(choices[rng.randi_range(0,choices.size()-1)])
 return shuffled(result)

func rerollable_powers() -> Array:
 var result: Array=[]
 for key in POWERS:
  if key not in powers and not (key == "combat_gold" and (phase != "power" or preparation_active)):result.append(key)
 return result

func item_creatures() -> Array:
 var result: Array=[]
 var bases: Array=[]
 for key in deck:
  if not Match.CARD_DATA.has(key):continue
  var base: String=Items.base_key(key)
  if Match.CARD_DATA[key].card_type==CardData.CardType.CREATURE and base not in bases:
   result.append(key);bases.append(base)
 return result

func can_reroll_offer() -> bool:
 if dice<=0:return false
 match phase:
  "draft":return faction>=0 and deck.size()<15
  "power","midpower":return rerollable_powers().any(func(key):return key not in options)
  "reward":
   var origins:=reward_factions(enemy_faction)
   for key in Match.CARD_DATA:
    var card: CardData=Match.CARD_DATA[key]
    if card.faction in origins and card.collectible and not card.neutral_deck_only and key not in options:return true
   return false
  "item","healing_potion":return not item_creatures().is_empty()
 return false

func reroll_offer() -> bool:
 if not can_reroll_offer():return false
 if phase=="draft":return reroll_draft()
 match phase:
  "power","midpower":
   var available:=rerollable_powers()
   var fresh: Array=shuffled(available.filter(func(key):return key not in options))
   var chosen: Array=fresh.slice(0,3)
   if chosen.size()<3:
    var remaining: Array=shuffled(available.filter(func(key):return key not in chosen))
    chosen.append_array(remaining.slice(0,3-chosen.size()))
   options=shuffled(chosen)
  "reward":
   var replacement:=reward_options(enemy_faction,options)
   if replacement.is_empty():return false
   options=replacement
  "item","healing_potion":
   var items: Array=Items.CREATURE_LOOT.duplicate()
   if can_find_healing_potion():items.append(HEALING_POTION)
   items.erase(pending_item)
   if items.is_empty():return false
   pending_item=shuffled(items)[0]
   if pending_item==HEALING_POTION:
    phase="healing_potion"
    options.clear()
   else:
    phase="item"
    var creatures:=item_creatures()
    if options.is_empty() or options.any(func(key):return key not in creatures):options=shuffled(creatures).slice(0,3)
  _:return false
 dice-=1
 return true

func gain_victory_gold(base_amount: int = 1) -> void:
 gold += maxi(0,base_amount) + (1 if "combat_gold" in powers else 0)

func buy_card(key: String, price: int) -> bool:
 if price < 0 or gold < price or not Match.CARD_DATA.has(key):return false
 var card = Match.CARD_DATA[key]
 if not card.collectible or card.neutral_deck_only:return false
 gold -= price
 add_card_to_deck(key)
 return true

static var current
var phase := "intro"
var step := 0
var options: Array = []
var enemy: Array = []
var enemy_faction := 0
var in_combat := false
const STAGES = ["combat","combat","event","healer","combat","power_event","combat","fortune","healer","combat","combat","preparation","boss"]
const WOODED_ROUTES := {1:[0],4:[0,1],5:[2],6:[0,1],7:[0],9:[1]}
const WASTES_STAGES=["combat","treasure","combat","healer","raiders","shop","combat","power_event","chinjorin","healer","combat","shop","combat","combat","preparation","boss"]
const WASTES_SALVAGE_RECRUITS=["wastes_caravan_guide","wastes_rescuer","wastes_spineback"]
const WASTES_SALVAGE_GOLD := 3
const WASTES_RAIDERS_STEP := 4
const WASTES_RAIDER_CARD := "adventure_wastes_raider"
const WASTES_WHITE_RAIDER_CARD := "adventure_wastes_white_raider"
const WASTES_HAMMER_RAIDER_CARD := "adventure_wastes_hammer_raider"
const WASTES_RAIDER_RECRUITS := [WASTES_RAIDER_CARD,WASTES_WHITE_RAIDER_CARD,WASTES_HAMMER_RAIDER_CARD]
const WASTES_RAID_SPELL := "adventure_caravan_raid"
const WASTES_RAIDER_DECK=[
 WASTES_RAIDER_CARD,WASTES_RAIDER_CARD,WASTES_RAIDER_CARD,WASTES_RAIDER_CARD,WASTES_RAIDER_CARD,
 WASTES_WHITE_RAIDER_CARD,WASTES_WHITE_RAIDER_CARD,WASTES_WHITE_RAIDER_CARD,WASTES_WHITE_RAIDER_CARD,
 WASTES_HAMMER_RAIDER_CARD,WASTES_HAMMER_RAIDER_CARD,
 WASTES_RAID_SPELL,WASTES_RAID_SPELL,WASTES_RAID_SPELL,WASTES_RAID_SPELL,WASTES_RAID_SPELL,
]
const CROSSING_STEP := 2
const FIRST_MERCHANT_STEP := 5
const SECOND_MERCHANT_STEP := 7

func is_wastes() -> bool:
 return adventure_id==WASTES_ADVENTURE

func stages() -> Array:
 return WASTES_STAGES if is_wastes() else STAGES

func boss_encounter() -> String:
 return "buried_king" if is_wastes() else "black_dragon"

func combat_board() -> String:
 if is_wastes():return "wastes"
 var branch: int=chosen_routes.get(step,0)
 return "forest" if branch in WOODED_ROUTES.get(step,[]) else "village"

func current_stage_count() -> int:
 return stages().size() if route_rows.is_empty() else route_rows.size()

func rules() -> Dictionary:
 return {"enabled":true,"powers":powers,"enemy_castle_life":enemy_castle_life(),"life_bonus":permanent_life+account_life+(2 if "battle_hardened" in powers else 0),"equipment":equipment,"current_life":current_life,"encounter":encounter,"gold":gold,"farm_blessing":farm_blessing_pending or farm_blessing_all_run,"farm_blessing_persistent":farm_blessing_all_run}

func enemy_castle_life() -> int:
 if encounter=="fortune_ambush":return 16
 if encounter=="wastes_raiders":return 20
 if encounter=="wastes_elite":return 18
 var duel_index:=0
 var route:=stages()
 for at in range(mini(step,route.size())):
  if route[at]=="combat":duel_index+=1
 return [10,12,14,16,18,20,22][mini(duel_index,6)]

func finish_combat(won: bool, remaining_life: int = -1, stolen_gold: int = 0) -> void:
 in_combat=false
 saved_duel=null
 victory_sound_pending=won
 reward_message=""
 victory_gold=0
 victory_recovery=0
 last_xp_gained=0
 if encounter=="wastes_raiders":
  var taken:=clampi(stolen_gold,0,gold)
  gold-=taken
  raider_held_gold+=taken
 if not won:
  phase="retry" if retries_left>0 else "defeat"
  if phase=="defeat":settle_xp("defeat")
  return
 if not xp_awarded_steps.has(step):
  var last_step: int=current_stage_count()-1
  last_xp_gained=3 if step==last_step and encounter not in ["bandits","mimic"] else 1
  pending_xp+=last_xp_gained
  xp_awarded_steps[step]=true
 farm_blessing_pending=false
 if remaining_life >= 0:current_life=clampi(remaining_life,1,max_life())
 var surviving_life:=current_life
 var previous_gold:=gold
 if step==stages().rfind("combat"):current_life=max_life()
 else:heal(encounter_recovery())
 gain_victory_gold()
 if encounter=="mimic":
  gold+=3
  extra_item_reward=true
  reward_message=GameLocale.text("You recovered the mimic\'s treasure. Choose a card, then collect the item.")
 elif encounter=="bandits":
  gold+=2
  extra_item_reward=true
  reward_message=GameLocale.text("The bandits left an item behind. Choose a card before collecting it.")
 elif encounter=="fortune_ambush":
  reward_message=GameLocale.text("The sanctuary guardians fell. The way out is clear.")
 elif encounter=="wastes_raiders":
  gold+=1
  reward_message=GameLocale.text("A raider offers to join your expedition.")
 elif encounter=="wastes_elite":
  gold+=2;extra_item_reward=true
  reward_message=GameLocale.text("You defeated the ruins guard. Choose a card and collect the recovered item.")
 victory_gold=gold-previous_gold
 if encounter=="wastes_raiders" and raider_held_gold>0:
  reward_message=GameLocale.text("You recovered all stolen gold (%d). ") % raider_held_gold+reward_message
  gold+=raider_held_gold
  raider_held_gold=0
 victory_recovery=current_life-surviving_life
 encounter=""
 phase="reward"
 options=reward_options(enemy_faction)

func advance() -> void:
 if phase=="farm_recruit" or event_art in ["banquet","farm"]:heal(encounter_recovery())
 if step==potion_expiration_step:potion_expiration_step=-1
 encounter=""
 pending_item=""
 event_art=""
 event_claimed=false
 chinjorin_stake=0
 chinjorin_rounds.clear()
 chinjorin_bet=Chinjorin.Bet.ALL_IN
 chinjorin_gold_target=0
 chinjorin_gold_closed=false
 preparation_active=false
 step+=1
 options.clear()
 phase="victory" if step>=current_stage_count() else "map"
 if phase=="victory":settle_xp("victory")

func max_life() -> int:
 return 20+permanent_life+account_life+(5 if "starting_life" in powers else 0)+(2 if "battle_hardened" in powers else 0)

func heal(amount: int) -> void:
 current_life=mini(max_life(),current_life+maxi(0,amount))

func encounter_recovery() -> int:
 return ceili(max_life()*0.20)

func healer_cost() -> int:
 return ceili(max_life()*0.10)

func healer_max_life_bonus() -> int:
 return maxi(1,ceili(max_life()*0.10))

func healer_max_life_cost() -> int:
 return maxi(2,ceili(gold*0.25))

func upgrade_healer_max_life() -> bool:
 if current_life<max_life():return false
 var cost: int=healer_max_life_cost()
 if gold<cost:return false
 var bonus: int=healer_max_life_bonus()
 gold-=cost
 permanent_life+=bonus
 current_life+=bonus
 return true

func visit_healer(full: bool) -> bool:
 if preparation_active:
  current_life=max_life()
  return true
 if full:
  if gold<healer_cost():return false
  gold-=healer_cost()
  current_life=max_life()
 else:heal(ceili(max_life()*0.25))
 return true

func grant_vitality() -> void:
 permanent_life+=1
 heal(1)

func enemy_deck_for(f: int, at: int) -> Array:
 var style: int={0:0,3:1,1:2,4:3,5:5,6:6,7:Match.NECROPOLIS_DECK_STYLE,8:Match.WASTES_DECK_STYLE}.get(f,0)
 var meta:=Match.default_deck(style)
 var route:=stages()
 var duel_number: int=route.slice(0,mini(at+1,route.size())).count("combat")
 if duel_number>=6:return meta
 # Smooth ramp: combat 1 (2 meta, cost 2-3) through combat 5 (16 meta, cost 2-5), full meta deck at 6+.
 var pool: Array=[]
 var fallback_pool: Array=[]
 for key in Match.CARD_DATA:
  var c=Match.CARD_DATA[key]
  if not c.collectible or not Match.faction_allowed(f,c.faction) or c.neutral_deck_only:continue
  if c.card_type!=CardData.CardType.CREATURE:continue
  if duel_number<=1:
   if c.cost in [2,3]:pool.append(key)
   elif c.cost<=4:fallback_pool.append(key)
  elif duel_number<=4:
   if c.cost in [2,3,4]:pool.append(key)
   elif c.cost<=4:fallback_pool.append(key)
  else:
   if c.cost in [2,3,4,5]:pool.append(key)
   elif c.cost<=5:fallback_pool.append(key)
 pool=shuffled(pool)
 if duel_number>2:
  pool.sort_custom(func(a,b):return Match.CARD_DATA[a].cost<Match.CARD_DATA[b].cost)
 var result: Array=[]
 var target: int=[15,16,17,19,20][mini(maxi(duel_number,1),5)-1]
 var meta_count: int=[2,5,8,12,16][mini(maxi(duel_number,1),5)-1]
 for key in meta:
  if result.size()>=meta_count:break
  if result.count(key)<Match.copy_limit(key):result.append(key)
 for round_index in range(2):
  for key in pool:
   if result.size()>=target:break
   if result.count(key)<Match.copy_limit(key):result.append(key)
 for key in shuffled(fallback_pool):
  if result.size()>=target:break
  if result.count(key)<Match.copy_limit(key):result.append(key)
 for key in meta:
  if result.size()>=target:break
  if result.count(key)<Match.copy_limit(key):result.append(key)
 return result


func card_copies(key: String) -> int:
 var base: String=Items.base_key(key)
 var count:=0
 for k in deck:
  if Items.base_key(k)==base:count+=1
 return count

func can_find_healing_potion() -> bool:
 if chinjorin_bet==Chinjorin.Bet.ITEM:return false
 if step>=0 and step<route_rows.size():
  var branch: int=chosen_routes.get(step,-1)
  if branch>=0 and branch<route_rows[step].size() and route_rows[step][branch].get("equipment_only",false):return false
 return not in_combat and phase!="combat" and current_life<max_life() and item_return_phase.is_empty() and not preparation_active

func prepare_item() -> void:
 var eligible:=item_creatures()
 if pending_item==HEALING_POTION and not can_find_healing_potion():pending_item=""
 if pending_item.is_empty():
  var items: Array=Items.CREATURE_LOOT.duplicate() if eligible.size()>=3 else ["charm"]
  if can_find_healing_potion():items.append(HEALING_POTION)
  pending_item=shuffled(items)[0]
 if pending_item==HEALING_POTION:
  options.clear()
  phase="healing_potion"
  return
 if eligible.size()<3:
  eligible=[]
  for key in deck:
   if key not in eligible:eligible.append(key)
  pending_item="charm"
 options=shuffled(eligible).slice(0,3)
 phase="item"

func drink_healing_potion() -> bool:
 if phase!="healing_potion" or pending_item!=HEALING_POTION or not can_find_healing_potion():return false
 heal(POTION_HEALING)
 advance()
 return true

func stash_healing_potion() -> bool:
 if phase!="healing_potion" or pending_item!=HEALING_POTION or not can_find_healing_potion():return false
 potion_expiration_step=step+1
 advance()
 return true

func has_stored_healing_potion() -> bool:
 return phase=="map" and not in_combat and step==potion_expiration_step

func drink_stored_healing_potion() -> bool:
 if not has_stored_healing_potion() or current_life>=max_life():return false
 potion_expiration_step=-1
 heal(POTION_HEALING)
 return true

func apply_item(key: String) -> bool:
 if phase!="item" or key not in options or not Items.DEFINITIONS.has(pending_item):return false
 if key not in deck:return false
 grant_card_item(key,pending_item)
 sandstorm_found=false
 if not item_return_phase.is_empty():
  phase=item_return_phase;item_return_phase="";pending_item="";options.clear()
  initial_item_consumed=true
 else:advance()
 return true

func resolve_bridge(choice: String) -> bool:
 if phase!="bridge":return false
 if choice=="river":return resolve_river()
 match choice:
  "pay":
   if gold<=0:return false
   var paid: int=gold;gold=0;heal(ceili(max_life()*0.10))
   event_message=GameLocale.text("You paid %d gold and recovered 10%% of your maximum life.") % paid
  "flee":return resolve_river()
  "fight":
   encounter="bandits";enemy_faction=3
   enemy=enemy_deck_for(3,5);in_combat=true;phase="combat"
   return true
  _:return false
 phase="event_result"
 return true

func take_salvage_gold() -> bool:
 if phase!="wastes_salvage":return false
 gold+=WASTES_SALVAGE_GOLD
 advance()
 return true

func offer_salvage_recruits() -> bool:
 if phase!="wastes_salvage":return false
 options=WASTES_SALVAGE_RECRUITS.duplicate()
 phase="wastes_salvage_recruit"
 return true

func recruit_from_salvage(key: String) -> bool:
 if phase!="wastes_salvage_recruit" or key not in options:return false
 add_card_to_deck(key)
 advance()
 return true

func can_start_chinjorin(bet: int) -> bool:
 if phase!="chinjorin" or chinjorin_in_progress() or chinjorin_bet==Chinjorin.Bet.ITEM:return false
 if bet==Chinjorin.Bet.ITEM:return chinjorin_gold_closed and gold>=Chinjorin.ITEM_PRICE and not deck.is_empty()
 return bet in [Chinjorin.Bet.SINGLE,Chinjorin.Bet.ALL_IN] and not chinjorin_gold_closed and gold>0

func chinjorin_in_progress() -> bool:
 return chinjorin_stake>0 and chinjorin_rounds.size()<Chinjorin.ROUNDS

func start_chinjorin(bet: int=Chinjorin.Bet.ALL_IN) -> bool:
 if not can_start_chinjorin(bet):return false
 if chinjorin_gold_target==0:chinjorin_gold_target=gold*2
 chinjorin_bet=bet
 chinjorin_rounds.clear()
 chinjorin_stake=Chinjorin.ITEM_PRICE if bet==Chinjorin.Bet.ITEM else 1 if bet==Chinjorin.Bet.SINGLE else gold
 gold-=chinjorin_stake
 return true

func chinjorin_totals() -> Vector2i:
 var totals:=Vector2i.ZERO
 for round in chinjorin_rounds:
  totals.x+=Chinjorin.score(round.player)
  totals.y+=Chinjorin.score(round.gambler)
 return totals

func roll_chinjorin_round() -> bool:
 if phase!="chinjorin" or not chinjorin_in_progress():return false
 chinjorin_rounds.append({"player":Chinjorin.roll(rng),"gambler":Chinjorin.roll(rng)})
 if chinjorin_rounds.size()==Chinjorin.ROUNDS:
  var totals:=chinjorin_totals()
  if totals.x==totals.y:gold+=chinjorin_stake
  elif totals.x>totals.y and chinjorin_bet!=Chinjorin.Bet.ITEM:
   gold+=2*chinjorin_stake
   chinjorin_gold_closed=chinjorin_bet==Chinjorin.Bet.ALL_IN or gold>=chinjorin_gold_target
 return true

func chinjorin_item_won() -> bool:
 if phase!="chinjorin" or chinjorin_bet!=Chinjorin.Bet.ITEM or chinjorin_rounds.size()!=Chinjorin.ROUNDS:return false
 var totals:=chinjorin_totals()
 return totals.x>totals.y

func claim_chinjorin_item() -> bool:
 if not chinjorin_item_won():return false
 pending_item=""
 prepare_item()
 return true

func leave_chinjorin() -> bool:
 if phase!="chinjorin" or chinjorin_in_progress() or chinjorin_item_won():return false
 advance()
 return true

func resolve_wastes_raiders(choice: String) -> bool:
 if phase!="raiders" or not is_wastes():return false
 match choice:
  "pay":
   if gold<=0:return false
   event_message=GameLocale.text("The raiders take all your gold (%d) and let you pass.") % gold
   gold=0
  "flee":
   var roll:=rng.randi_range(0,3)
   if roll<2:
    event_message=GameLocale.text("The rocky path hides the expedition. You reach the caravan without losses.")
   elif roll==2 and gold>0:
    var lost:=ceili(gold*0.5)
    gold-=lost
    event_message=GameLocale.text("A pouch tears as you flee. You lose %d gold.") % lost
   else:
    var hurt:=mini(current_life-1,ceili(max_life()*0.15))
    current_life-=hurt
    event_message=GameLocale.text("The rocks give way as you flee. You lose %d life.") % hurt if hurt>0 else GameLocale.text("The rocks give way behind you. The expedition narrowly escapes.")
  "fight":
   encounter="wastes_raiders"
   enemy_faction=CardData.Faction.LADINO
   enemy=WASTES_RAIDER_DECK.duplicate()
   in_combat=true
   phase="combat"
   return true
  _:return false
 event_art="raiders"
 phase="event_result"
 return true

const RIVER_CREATURES=["adventure_river_fish","adventure_river_turtle"]

static func river_outcome_for_roll(roll: int) -> String:
 return "negative" if roll<50 else "positive" if roll<75 else "treasure"

func resolve_river() -> bool:
 if phase not in ["bridge","river"] or event_claimed:return false
 if step==CROSSING_STEP:chosen_routes[step]=1
 event_claimed=true;river_visits+=1
 river_outcome=river_outcome_for_roll(rng.randi_range(0,99))
 event_art="river"
 match river_outcome:
  "negative":
   if gold>0 and rng.randf()<0.5:
    var lost: int=mini(gold,rng.randi_range(1,2));gold-=lost
    event_message=GameLocale.text("The current tears a purse from your pack. You lose %d gold, but everyone reaches the bank.") % lost
   else:
    var lost: int=mini(maxi(0,current_life-1),ceili(max_life()*0.15));current_life-=lost
    event_message=GameLocale.text("Slippery rocks make the crossing difficult. You lose %d life.") % lost
  "positive":
   options=RIVER_CREATURES.duplicate();phase="river_recruit"
   event_message=GameLocale.text("A river creature approaches on the calm bank. Choose an unaligned companion for the expedition.")
   return true
  "treasure":
   var found: int=rng.randi_range(4,6);gold+=found
   extra_item_reward=true
   event_message=GameLocale.text("Under the roots on the bank, you find a lost chest: %d gold and an item.") % found
 phase="event_result"
 return true

func recruit_from_river(key: String) -> bool:
 if phase!="river_recruit" or key not in options or key not in RIVER_CREATURES:return false
 add_card_to_deck(key)
 event_message=GameLocale.text("%s joins the expedition. Unaligned creatures can be recruited at encounters and can carry items.") % Match.CARD_DATA[key].display_title()
 options.clear();phase="event_result"
 return true

func visit_spell_clearing() -> bool:
 if phase!="map" or not can_visit_spell_clearing():return false
 var spells:=Match.CARD_DATA.keys().filter(func(key):
  var card: CardData=Match.CARD_DATA[key]
  return card.collectible and card.card_type==CardData.CardType.SPELL and not card.neutral_deck_only)
 options=shuffled(spells).slice(0,3)
 if options.is_empty():return false
 phase="spell_clearing"
 return true

func can_visit_spell_clearing() -> bool:
 return step==CROSSING_STEP+1 and not clearing_spell_claimed and chosen_routes.get(CROSSING_STEP,-1)==0

func recruit_clearing_spell(key: String) -> bool:
 if phase!="spell_clearing" or clearing_spell_claimed or key not in options:return false
 add_card_to_deck(key)
 clearing_spell_claimed=true
 options.clear()
 phase="map"
 return true

func resolve_fortune() -> bool:
 if phase!="fortune" or event_claimed or gold<FORTUNE_PRICE:return false
 gold-=FORTUNE_PRICE
 event_claimed=true;event_art="fortune"
 fortune_outcome="luck" if rng.randi_range(0,99)<50 else "setback"
 var effect: int=rng.randi_range(0,2)
 if fortune_outcome=="luck":
  if effect==0:
   var found: int=rng.randi_range(2,4);gold+=found
   event_message=GameLocale.text("Good fortune! A pouch forgotten beneath the stone holds %d gold.") % found
  elif effect==1:
   var recovered: int=mini(max_life()-current_life,ceili(max_life()*0.25));heal(recovered);dice+=1
   event_message=GameLocale.text("Good fortune! A refreshing breeze restores %d life, and you find one die to reroll an offer.") % recovered
  else:
   extra_item_reward=true;gold+=1
   event_message=GameLocale.text("Good fortune! The sanctuary reveals an item and 1 gold.")
 else:
  if effect==0:
   fortune_outcome="ambush"
   event_message=GameLocale.text("Misfortune! Your offering wakes the sanctuary\'s dead guardians. They surround the exit.")
  elif effect==1 and dice>0:
   dice-=1
   event_message=GameLocale.text("Misfortune! A die vanishes among the roots. You lose 1 die.")
  else:
   var hurt: int=mini(maxi(0,current_life-1),ceili(max_life()*0.15));current_life-=hurt
   event_message=GameLocale.text("Misfortune! The storm deals %d damage to the expedition.") % hurt if hurt>0 else GameLocale.text("Misfortune! The storm takes your offering. You escape without further injury.")
 phase="event_result"
 return true

func start_fortune_ambush() -> bool:
 if phase!="event_result" or event_art!="fortune" or fortune_outcome!="ambush":return false
 encounter="fortune_ambush"
 enemy_faction=CardData.Faction.NECROPOLIS
 enemy=FORTUNE_GUARDIANS.duplicate()
 in_combat=true
 phase="combat"
 return true

func leave_fortune() -> bool:
 if phase!="fortune" or event_claimed:return false
 advance()
 return true

func pick_prioritized_item() -> String:
 var eligible:=item_creatures()
 if eligible.size()<3:return "charm"
 var owned: Dictionary={}
 for grants in card_item_grants.values():
  for grant in grants:
   var id: String=String(grant.get("item",""))
   if id=="boots_attack":id="boots"
   if not id.is_empty():owned[id]=true
 var fresh: Array=Items.CREATURE_LOOT.filter(func(id):return not owned.has(id))
 var pool: Array=fresh if not fresh.is_empty() else Items.CREATURE_LOOT.duplicate()
 return shuffled(pool)[0]

func start_sandstorm() -> void:
 sandstorm_turns=0
 sandstorm_log=""
 sandstorm_found=false
 phase="sandstorm"

func sandstorm_next_chance() -> float:
 return float(SANDSTORM_CHANCES[clampi(sandstorm_turns,0,SANDSTORM_CHANCES.size()-1)])

func hide_in_sandstorm_cave() -> bool:
 if phase!="sandstorm":return false
 event_art="sandstorm"
 event_message=GameLocale.text("You sheltered in the cave until the storm passed. You escaped unharmed, but the sand buried the items forever.")
 phase="event_result"
 return true

func search_sandstorm() -> String:
 if phase!="sandstorm":return ""
 sandstorm_turns+=1
 var damage: int=rng.randi_range(1,3)
 current_life=maxi(0,current_life-damage)
 if current_life<=0:
  sandstorm_log=GameLocale.text("The storm dealt %d damage and your castle fell.") % damage
  phase="defeat"
  settle_xp("defeat")
  return "defeat"
 var chance: float=float(SANDSTORM_CHANCES[clampi(sandstorm_turns-1,0,SANDSTORM_CHANCES.size()-1)])
 if rng.randf()<chance:
  sandstorm_found=true
  pending_item=pick_prioritized_item()
  sandstorm_log=GameLocale.text("You lost %d life, but found an item in the sand and ran into the cave!") % damage
  prepare_item()
  return "found"
 if sandstorm_turns>=SANDSTORM_MAX_TURNS:
  event_art="sandstorm"
  event_message=GameLocale.text("You took %d damage on the final attempt, but the storm subsided before you found anything.") % damage
  phase="event_result"
  return "ended"
 sandstorm_log=GameLocale.text("Turn %d/%d: the biting wind dealt %d damage, but you found nothing yet.") % [sandstorm_turns,SANDSTORM_MAX_TURNS,damage]
 return "searching"

func resolve_sun_altar(choice: String) -> String:
 if phase!="sun_altar":return ""
 event_art="sun_altar"
 match choice:
  "chalice":
   var amount: int=ceili(max_life()*0.30)
   var before:=current_life
   heal(amount)
   var recovered:=current_life-before
   event_message=GameLocale.text("You drank from the golden chalice and restored %d life.") % recovered if recovered>0 else GameLocale.text("The chalice warmed your spirit, but your life was already full.")
   phase="event_result"
   return "chalice"
  "idol":
   if current_life<=4:return ""
   current_life-=4
   dice+=1
   gold+=3
   event_message=GameLocale.text("The obsidian idol drained 4 life, but granted +1 die and +3 gold.")
   phase="event_result"
   return "idol"
  "crack":
   if current_life<=3:return ""
   current_life-=3
   pending_item=pick_prioritized_item()
   prepare_item()
   return "item"
  "leave":
   event_message=GameLocale.text("You left the shattered altar behind and returned to the dunes.")
   phase="event_result"
   return "leave"
 return ""

func resolve_chest() -> String:
 if phase!="chest":return chest_result
 if rng.randf()<0.5:
  chest_result="mimic";encounter="mimic";enemy_faction=2
  enemy=Match.default_deck(0);in_combat=true;phase="combat"
 elif rng.randf()<0.5:
  chest_result="item";pending_item="";prepare_item()
 else:
  chest_result="gold";treasure_roll=rng.randi_range(1,6);gold+=treasure_roll
  event_message=GameLocale.text("The chest held %d gold.") % treasure_roll;phase="event_result"
 return chest_result

func ensure_routes() -> void:
 if not route_rows.is_empty():return
 if is_wastes():
  build_wastes_routes()
  return
 for at in range(STAGES.size()):
  var kind: String=STAGES[at]
  var row: Array=[]
  if kind=="boss":
   row=[{"kind":"boss","faction":5,"deck":Match.default_deck(5),"portrait":"adventure_black_dragon"}]
  elif kind=="preparation":
   row=[{"kind":"item","portrait":"wall_smith","preparation":true},{"kind":"power_event","portrait":"","preparation":true}]
  elif kind=="combat":
   var choices: int=1 if at==0 or at==STAGES.rfind("combat") else 2
   for f in shuffled(PRIMARY_FACTIONS).slice(0,choices):
    var cards: Array=enemy_deck_for(f,at)
    var portrait: String=""
    for key in cards:
     if portrait.is_empty() and Match.CARD_DATA[key].faction==f and Match.CARD_DATA[key].card_type==CardData.CardType.CREATURE:portrait=key
    if portrait.is_empty():portrait=cards[0]
    row.append({"kind":kind,"faction":f,"deck":cards,"portrait":portrait})
  elif kind=="power_event":row=[{"kind":"power_event","portrait":""},{"kind":"farm","portrait":"generous_peasant"}]
  elif kind=="healer":row=[{"kind":"healer","portrait":"cleric"}]
  elif kind=="fortune":row=[{"kind":"fortune","portrait":""},{"kind":"treasure","portrait":""},{"kind":"shop","portrait":"wise_merchant"}]
  else:row=[{"kind":"treasure","portrait":"generous_peasant"},{"kind":"healer","portrait":"cleric"}]
  # Wider branches in the first half, narrowing back to two paths near the end.

  if at==CROSSING_STEP:
   row=[{"kind":"bridge","portrait":"lightning_rogue"},{"kind":"river","portrait":"adventure_river_fish"}]
  elif at==CROSSING_STEP+1:
   row.append({"kind":"spell_clearing","portrait":"astral_flame"})

  if kind=="power_event":
   row.append({"kind":"chest","portrait":""})
   row.append({"kind":"item","portrait":"wall_smith"})
   row.append({"kind":"shop","portrait":"wise_merchant"})

  route_rows.append(row)

func build_wastes_routes() -> void:
 var duel_factions: Array=[CardData.Faction.WASTES,CardData.Faction.RUIN,CardData.Faction.WASTES,CardData.Faction.NECROPOLIS,CardData.Faction.RUIN,CardData.Faction.NECROPOLIS]
 var portraits: Array=["wastes_caravan_guide","goblin_raider","wastes_jackal_leader","necromancer_summoner","minotaur_brute","silas_undead_apostle"]
 var duel_index:=0
 for at in range(WASTES_STAGES.size()):
  var kind: String=WASTES_STAGES[at]
  var row: Array=[]
  match kind:
   "combat":
    var opponent: int=duel_factions[duel_index]
    var cards:=enemy_deck_for(opponent,at)
    var portrait: String=portraits[duel_index]
    if portrait not in cards:
     for key in cards:
      var card: CardData=Match.CARD_DATA[key]
      if card.faction==opponent and card.card_type==CardData.CardType.CREATURE:
       portrait=key
       break
    row.append({"kind":"combat","faction":opponent,"deck":cards,"portrait":portrait})
    if duel_index==1:
     var used_in_wastes: Array=[CardData.Faction.RUIN,CardData.Faction.NECROPOLIS,CardData.Faction.LADINO,CardData.Faction.WASTES]
     var other_factions: Array=PRIMARY_FACTIONS.filter(func(f):return f not in used_in_wastes)
     var alt_faction: int=shuffled(other_factions)[0]
     var alt_cards:=enemy_deck_for(alt_faction,at)
     var alt_portrait: String=""
     for key in alt_cards:
      var card: CardData=Match.CARD_DATA[key]
      if card.faction==alt_faction and card.card_type==CardData.CardType.CREATURE:
       alt_portrait=key
       break
     if alt_portrait.is_empty():alt_portrait=alt_cards[0]
     row.append({"kind":"combat","faction":alt_faction,"deck":alt_cards,"portrait":alt_portrait})
    elif duel_index==2:
     row[0].title="Patrulha das Dunas"
     var fourth_combat_at: int=WASTES_STAGES.rfind("combat")
     var seen_combats:=0
     for s_idx in range(WASTES_STAGES.size()):
      if WASTES_STAGES[s_idx]=="combat":
       seen_combats+=1
       if seen_combats==4:
        fourth_combat_at=s_idx
        break
     var elite:=enemy_deck_for(CardData.Faction.NECROPOLIS,fourth_combat_at)
     var recruit:=elite.find("wastes_bat")
     if recruit>=0:elite[recruit]="wastes_anubite_stalker"
     row.append({"kind":"combat","faction":CardData.Faction.NECROPOLIS,"deck":elite,"portrait":"rotting_guardian","title":"Guarda das Ruínas · elite","encounter":"wastes_elite"})
    duel_index+=1
   "boss":row.append({"kind":"boss","faction":CardData.Faction.NECROPOLIS,"deck":[],"portrait":"adventure_buried_king","title":"Nádir, o Rei Sepultado"})
   "raiders":row.append({"kind":kind,"portrait":WASTES_RAIDER_CARD,"title":"Saqueadores das Dunas"})
   "preparation":
    row.append({"kind":"item","portrait":"wastes_camel","preparation":true})
    row.append({"kind":"power_event","portrait":"wastes_sandstorm","preparation":true})
   "treasure":
    row.append({"kind":kind,"portrait":"","title":"Tesouro das Dunas"})
    row.append({"kind":"item","portrait":"wastes_camel","title":"Oficina Soterrada","equipment_only":true})
   "power_event":
    row.append({"kind":"item","portrait":"wastes_camel","title":"Suprimentos das Dunas","equipment_only":true})
    row.append({"kind":kind,"portrait":"wastes_sandstorm","title":"Obelisco das Areias"})
   "chinjorin":
    row.append({"kind":"chinjorin","portrait":"","title":"Mesa de Chinjorin"})
   "shop":
    row.append({"kind":kind,"portrait":""})
    if at==FIRST_MERCHANT_STEP:
     row.append({"kind":"sandstorm","portrait":"wastes_sandstorm","title":"Tempestade de Areia"})
    else:
     row.append({"kind":"sun_altar","portrait":"","title":"Altar do Sol Partido"})
   _:row.append({"kind":kind,"portrait":""})
  route_rows.append(row)

func linked(at: int, source: int, target: int) -> bool:
 if at<0 or at>=route_rows.size()-1:return false
 var a: int=route_rows[at].size();var b: int=route_rows[at+1].size()
 if source<0 or source>=a or target<0 or target>=b:return false
 if is_wastes():
  if at in [1,6] and route_rows[at+1].size()>=2:
   return source==target
  return true
 if route_rows[at][source].kind=="spell_clearing":return false
 if route_rows[at+1][target].kind=="spell_clearing":return route_rows[at][source].kind=="bridge"
 if at+1==CROSSING_STEP:return true
 if route_rows[at+1][target].kind=="shop":return true
 if at+1==STAGES.find("fortune"):return true
 # The roadside shop is reachable from both branches and does not shift the other paths.
 if at+1==FIRST_MERCHANT_STEP and route_rows[at+1].back().kind=="shop":b-=1
 # Each route has neighbours; expansion and convergence are actual connections.
 var nearest: int=clampi(roundi(float(source)*float(b-1)/maxi(1,a-1)),0,b-1)
 return absi(target-nearest)<=1

func route_available(index: int) -> bool:
 if step<0 or step>=route_rows.size() or index<0 or index>=route_rows[step].size():return false
 if route_rows[step][index].kind=="spell_clearing":return can_visit_spell_clearing()
 if step==0 or not chosen_routes.has(step-1):return true
 return linked(step-1,int(chosen_routes[step-1]),index)




func apply_account_creature_bonuses() -> void:
 if account_creatures_applied==account_creature_bonuses:return
 var training_ids: Array=Items.TRAINING_ITEMS.values()
 var candidates: Array=item_creatures().filter(func(key):
  var grants: Array=card_item_grants.get(Items.base_key(key),[])
  return not grants.any(func(granted):return granted.item in training_ids))
 for perk in Items.TRAINING_ITEMS:
  while int(account_creatures_applied[perk])<int(account_creature_bonuses[perk]):
   if candidates.is_empty():return
   var key: String=candidates.pop_at(rng.randi_range(0,candidates.size()-1))
   grant_card_item(key,Items.TRAINING_ITEMS[perk],false)
   account_creatures_applied[perk]+=1

func use_extra_life() -> bool:
 if phase!="retry" or retries_left<=0:return false
 retries_left-=1
 saved_duel=null
 phase="combat"
 in_combat=true
 return true

func decline_retry() -> void:
 if phase=="retry":phase="defeat";settle_xp("defeat")



func begin_initial_item(next_phase: String="power") -> bool:
 if not initial_item_available or initial_item_consumed or deck.size()<15:return false
 item_return_phase=next_phase
 pending_item=""
 prepare_item()
 return true



func visit_farm_recruits() -> void:
 if phase!="farm":return
 var available: Array=[]
 for key in Match.CARD_DATA:
  var card=Match.CARD_DATA[key]
  if card.collectible and card.card_type==CardData.CardType.CREATURE and card.faction==CardData.Faction.VILLAGER and not card.neutral_deck_only:available.append(key)
 options=shuffled(available).slice(0,3)
 if options.is_empty():
  gold+=1;event_message=GameLocale.text("No recruits are available today. The farmer offers 1 gold in thanks.");event_art="farm";phase="event_result"
 else:phase="farm_recruit"

func recruit_from_farm(key: String) -> bool:
 if phase!="farm_recruit" or key not in options:return false
 add_card_to_deck(key)
 advance()
 return true

func gift_farmer(large: bool=false) -> bool:
 var price: int=4 if large else 2
 if phase!="farm" or gold<price:return false
 gold-=price
 if large:
  farm_blessing_all_run=true
  farm_blessing_pending=false
  event_message=GameLocale.text("Your gift of 4 gold helps the whole family. In thanks, the Generous Villager prepares a feast for your allies. Your creatures gain +1 current and maximum health in every remaining battle.")
 else:
  farm_blessing_pending=true
  event_message=GameLocale.text("Your gift of 2 gold is met with a smile. The Generous Villager serves a hearty meal to the travelers. Your creatures gain +1 current and maximum health in the next battle.")
 event_art="banquet"
 phase="event_result"
 return true
func leave_closed_chest() -> bool:
 if phase!="chest":return false
 advance()
 return true


func generate_shop() -> void:
 if shop_step!=step:
  shop_step=step;shop_premium_sold=false;shop_premium_key=""
  shop_remaining.clear()
  var available: Array=Match.CARD_DATA.keys().filter(func(key):return Match.CARD_DATA[key].collectible and not Match.CARD_DATA[key].neutral_deck_only)
  generate_shop_groups(available)
  var premium: Array=available.filter(func(key):return Match.CARD_DATA[key].card_type==CardData.CardType.CREATURE)
  premium=premium_pool_for_roll(premium,rng.randf())
  if not premium.is_empty():
   shop_premium_key=Items.enhance(apply_card_items(shuffled(premium)[0]),shuffled(Items.CREATURE_LOOT)[0])
 phase="shop"

func can_reopen_shop(at: int,branch: int) -> bool:
 if phase!="map" or at!=step-1 or at!=shop_step or chosen_routes.has(step):return false
 return at>=0 and at<route_rows.size() and branch>=0 and branch<route_rows[at].size() and route_rows[at][branch].kind=="shop" and chosen_routes.get(at,-1)==branch

func reopen_shop(at: int,branch: int) -> bool:
 if not can_reopen_shop(at,branch):return false
 options=shop_remaining.duplicate()
 phase="shop"
 return true

func leave_shop() -> void:
 shop_remaining=options.duplicate()
 if step==shop_step:advance()
 else:
  options.clear()
  phase="map"

static func merchant_at(at: int) -> Dictionary:
 return MERCHANTS[0 if at<=FIRST_MERCHANT_STEP else 1]

func expedition_merchant(at: int) -> Dictionary:
 if is_wastes():
  if at > FIRST_MERCHANT_STEP:
   return {"name":GameLocale.text("Lin, Oasis Merchant"),"location":GameLocale.text("Oasis Bazaar"),"art":"res://assets/ui/adventure-wastes-merchant-2.webp","greeting":GameLocale.text("See my sister Mei at the red bowl? Don't fall for her dice bets—stick to honest relics here."),"caption":GameLocale.text("Leaning beneath striped shade above the oasis water, Lin trades maps, saffron, and bright gems—always balanced on honest brass scales."),"crop":Vector2(0.281,0.50),"focus":Vector2(0.49,0.30)}
  return {"name":GameLocale.text("Kharim of the Dunes"),"location":GameLocale.text("Wastes Caravan"),"art":"res://assets/ui/adventure-wastes-merchant.webp","greeting":GameLocale.text("Buy now. The next storm waits for no one."),"caption":GameLocale.text("Draped in amber beads and crimson silk, Kharim weighs every coin twice on his brass scale while caravans pass through the canyon arches."),"crop":Vector2(0.375,0.50),"focus":Vector2(0.50,0.30)}
 return merchant_at(at)

func expedition_healer(at: int) -> Dictionary:
 if is_wastes():
  if at > FIRST_MERCHANT_STEP:
   return {"name":GameLocale.text("Nadia of the Spring"),"art":"res://assets/ui/adventure-wastes-healer-2.webp","description":GameLocale.text("In the sunlit archway above the oasis, she offers glowing turquoise water from her brass basin. 'I hope you kept your coin safe at the Chinjorin table. Ahead, Nadir's dead guard the sunken gates—let this water steady your heart.'"),"crop":Vector2(0.32,0.48),"focus":Vector2(0.35,0.28)}
  return {"name":GameLocale.text("Safira of the Oasis"),"art":"res://assets/ui/adventure-wastes-healer.webp","description":GameLocale.text("The sphinx grinds desert herbs beside the cool spring. 'Drink deeply, traveler. Beyond these palms, raiders prowl the pass—and blinding sandstorms swallow careless caravans.'"),"crop":Vector2(0.36,0.46),"focus":Vector2(0.57,0.23)}
 if at > FIRST_MERCHANT_STEP:
  return {"name":GameLocale.text("Healer"),"art":"res://assets/ui/adventure-healer.webp","description":GameLocale.text("Warm herbs steep beside her lantern as the mountain winds rise. 'You have come far from Dawnvale. Keep your steel close—the Black Dragon's scorched cliffs lie just beyond the next ridges.'"),"crop":Vector2.ONE,"focus":Vector2(0.5,0.5)}
 return {"name":GameLocale.text("Healer"),"art":"res://assets/ui/adventure-healer.webp","description":GameLocale.text("In the cool shade of her tent, she binds the wounds from the crossing. 'Rest while you can—shadows grow bolder near the old watchtowers, and that Black Dragon has claimed the pass.'"),"crop":Vector2.ONE,"focus":Vector2(0.5,0.5)}

func premium_pool_for_roll(available: Array,roll: float) -> Array:
 var initial: int=int(shop_groups[0].factions[0]) if not shop_groups.is_empty() else faction
 var extras: Array=shop_groups[1].factions if shop_groups.size()>1 else []
 var pools: Dictionary={"initial":[],"extra":[],"new":[],"neutral":[]}
 for key in available:
  var origin: int=Match.CARD_DATA[key].faction
  var group: String="initial" if origin==initial else "extra" if origin in extras else "neutral" if origin in [CardData.Faction.VILLAGER,CardData.Faction.WASTES] else "new"
  pools[group].append(key)
 var choice: String="initial" if roll<0.5 else "extra" if roll<0.8 else "new" if roll<0.9 else "neutral"
 if not pools[choice].is_empty():return pools[choice]
 for fallback in ["initial","extra","new","neutral"]:
  if not pools[fallback].is_empty():return pools[fallback]
 return []

func generate_shop_groups(available: Array) -> void:
 var initial: int=faction
 if initial<0 or initial in [CardData.Faction.VILLAGER,CardData.Faction.WASTES]:
  initial=CardData.Faction.WARRIOR
  for key in deck:
   var origin: int=Match.CARD_DATA[key].faction
   if origin not in [CardData.Faction.VILLAGER,CardData.Faction.WASTES]:initial=origin;break
 var extras: Array=[]
 for key in deck:
  var origin: int=Match.CARD_DATA[key].faction
  if origin not in [initial,CardData.Faction.VILLAGER,CardData.Faction.WASTES,CardData.Faction.UNALIGNED] and origin not in extras:extras.append(origin)
 var initial_pool: Array=available.filter(func(key):return Match.CARD_DATA[key].faction==initial)
 var extra_pool: Array=available.filter(func(key):return Match.CARD_DATA[key].faction in extras)
 var other_pool: Array=available.filter(func(key):return Match.CARD_DATA[key].faction!=initial and Match.CARD_DATA[key].faction not in extras)
 var used: Array=[]
 shop_groups=[]
 var groups: Array=[{"kind":"initial","factions":[initial],"pool":initial_pool,"novel":true},{"kind":"extra","factions":extras,"pool":extra_pool,"novel":true},{"kind":"other","factions":[],"pool":other_pool,"novel":false}]
 for index in range(groups.size()):
  var spec: Dictionary=groups[index]
  var count: int=SHOP_GROUP_COUNTS[index]
  var pool: Array=spec.pool
  var fallback: bool=pool.is_empty()
  if fallback:pool=other_pool.filter(func(key):return Match.CARD_DATA[key].faction not in [CardData.Faction.VILLAGER,CardData.Faction.WASTES]) if spec.kind=="extra" else available
  var cards:=shop_group_choices(pool,used,bool(spec.novel),count)
  if cards.size()<count:
   cards.append_array(shop_group_choices(available,used+cards,false,count-cards.size()))
  used.append_array(cards)
  shop_groups.append({"kind":spec.kind,"factions":spec.factions.duplicate(),"fallback":fallback,"cards":cards})
 options=used

func shop_group_choices(pool: Array,used: Array,novel: bool,count: int) -> Array:
 var candidates:=shuffled(pool.filter(func(key):return key not in used))
 var result: Array=[]
 if novel:
  var unseen: Array=candidates.filter(func(key):return card_copies(key)==0)
  if not unseen.is_empty():
   result.append(unseen[0]);candidates.erase(unseen[0])
 result.append_array(candidates.slice(0,maxi(0,count-result.size())))
 return shuffled(result)

func buy_premium_card(key: String) -> bool:
 if phase!="shop" or shop_premium_sold or key.is_empty() or key!=shop_premium_key:return false
 var price:=market_price(key,true)
 if gold<price:return false
 gold-=price
 var base: String=Items.base_key(key)
 var item: String=Match.CARD_DATA[key].get_meta("adventure_items").back()
 if item=="boots_attack":item="boots"
 add_card_to_deck(base)
 grant_card_item(base,item)
 shop_premium_sold=true;shop_premium_key=""
 return true



func market_price(key: String,with_item: bool=false) -> int:
 var mana: int=Match.CARD_DATA[key].cost
 var base_price:=1 if mana<=2 else 2 if mana<=4 else 3
 return base_price+(2 if with_item else 0)

func add_card_to_deck(key: String) -> String:
 deck.append(apply_card_items(key))
 if phase!="draft" or deck.size()>=draft_curve.size():apply_account_creature_bonuses()
 return deck.back()

func apply_card_items(key: String) -> String:
 var base:=Items.base_key(key)
 var applied: Array=Match.CARD_DATA[key].get_meta("adventure_run_item_grants",[]).duplicate()
 for grant in card_item_grants.get(base,[]):
  if grant.id in applied:continue
  var cache_key: String=key+":"+str(grant.id)
  if item_variant_cache.has(cache_key):key=item_variant_cache[cache_key]
  else:
   key=Items.enhance(key,grant.item)
   item_variant_cache[cache_key]=key
  applied.append(grant.id)
  Match.CARD_DATA[key].set_meta("adventure_run_item_grants",applied.duplicate())
 return key

func grant_card_item(key: String,item: String,record_equipment: bool=true) -> void:
 var base:=Items.base_key(key)
 item_grant_serial+=1
 if not card_item_grants.has(base):card_item_grants[base]=[]
 card_item_grants[base].append({"id":item_grant_serial,"item":item})
 var representative: String=key
 for at in range(deck.size()):
  if Items.base_key(deck[at])==base:
   deck[at]=apply_card_items(deck[at])
   representative=deck[at]
 if record_equipment:equipment.append({"card":representative,"item":item,"base":base})

func settle_xp(reason: String) -> bool:
 if xp_settled:return true
 xp_before_settlement=profile.xp if profile!=null else 0
 if profile!=null and not profile.credit_expedition(expedition_id,pending_xp):return false
 xp_settled=true;settlement_reason=reason;xp_animation_pending=pending_xp>0
 return true

func abandon() -> bool:
 if not settle_xp("abandoned"):return false
 in_combat=false;saved_duel=null;phase="abandoned"
 return true

func save_checkpoint() -> bool:
 return preload("res://scripts/adventure/adventure_save.gd").save_run(self)
