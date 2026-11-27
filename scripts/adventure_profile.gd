extends RefCounted
const MAX_LEVEL:=20
const DICE_MILESTONES=[4,8,12,16,20]
const ECONOMY_MILESTONES=[7,10,11,13,17]
const MILESTONES=[3,5]+DICE_MILESTONES+ECONOMY_MILESTONES
const FIRST_VITALITY_LEVEL:=6
const VITALITY_INTERVAL:=3
const TRAINING_LEVELS=[2,14,19]
const TRAINING_CHOICES=["creature_life","creature_attack"]

# Account progression, isolated from decks and duel-vs-AI saves.
const BONUSES={
 "life":{"name":"Vitalidade","description":"+1 de vida máxima no início de cada nova expedição."},
 "gold":{"name":"Economias","description":"+1 ouro inicial em cada nova expedição."},
 "creature_life":{"name":"Treino de resistência","description":"Escolhe uma carta de criatura aleatória ainda sem treino. Todas as cópias ganham +1 de vida na expedição."},
 "creature_attack":{"name":"Treino de força","description":"Escolhe uma carta de criatura aleatória ainda sem treino. Todas as cópias ganham +1 de ataque na expedição."}
}
var path: String
var xp := 0
var claimed: Dictionary={}
var offers: Dictionary={}
var credited_expeditions: Dictionary={}
var last_error := ""

func _init(storage_path: String="user://adventure_profile.json",read_saved: bool=true) -> void:
 path=storage_path
 if read_saved:load_saved()
 ensure_offers()

static func xp_cost(current_level: int) -> int:
 var n: int=maxi(0,current_level-1)
 return 5+3*n+int(n*(n-1)/2.0)

func level() -> int:
 return level_at_xp(xp)

static func level_at_xp(total: int) -> int:
 var result:=1
 var remaining:=maxi(0,total)
 while result<MAX_LEVEL and remaining>=xp_cost(result):
  remaining-=xp_cost(result)
  result+=1
 return result

static func milestone_reward(value: int) -> Dictionary:
 if grants_vitality(value):
  var reward := {"level":value,"title":GameLocale.text("Vitalidade"),"description":GameLocale.text(BONUSES.life.description),"icon":"item-heart","kind":"milestone"}
  if value in DICE_MILESTONES:
   reward.title=GameLocale.text("Vitalidade e dado inicial")
   reward.description+=GameLocale.text(" Receba também +1 dado inicial por expedição.")
  return reward
 if value in DICE_MILESTONES:
  return {"level":value,"title":GameLocale.text("Mais uma oportunidade"),"description":GameLocale.text("+1 dado inicial em cada nova expedição, para trocar ofertas de cartas, poderes ou itens."),"icon":"hud-dice","kind":"milestone"}
 if value in ECONOMY_MILESTONES:
  return {"level":value,"title":BONUSES.gold.name,"description":BONUSES.gold.description,"icon":"adventure-gold-icon","kind":"milestone"}
 match value:
  3:return {"level":value,"title":GameLocale.text("Uma nova chance"),"description":GameLocale.text("+1 vida extra em cada nova expedição: permite tentar novamente após uma derrota."),"icon":"item-heart","kind":"milestone"}
  5:return {"level":value,"title":GameLocale.text("Equipamento inicial"),"description":GameLocale.text("+1 item aleatório no início de cada nova expedição, escolhido depois de montar o deck."),"icon":"item-shield","kind":"milestone"}
 return {}

func reward_for_level(value: int) -> Dictionary:
 if value<2 or value>MAX_LEVEL:return {}
 var milestone:=milestone_reward(value)
 if not milestone.is_empty():return milestone
 var chosen: String=String(claimed.get(str(value),""))
 if BONUSES.has(chosen):
  return {"level":value,"title":BONUSES[chosen].name,"description":BONUSES[chosen].description,"icon":"growth-icon","kind":"chosen"}
 if value in TRAINING_LEVELS:
  return {"level":value,"title":GameLocale.text("Uma melhoria permanente à sua escolha"),"description":GameLocale.text("Escolha entre Treino de resistência ou Treino de força. O bônus valerá nas próximas expedições."),"icon":"growth-icon","kind":"choice"}
 return {}

func rewards_since(previous_xp: int) -> Array:
 var rewards: Array=[]
 for value in range(level_at_xp(previous_xp)+1,level()+1):
  var reward:=reward_for_level(value)
  if not reward.is_empty():rewards.append(reward)
 return rewards

func xp_in_level() -> int:
 var current_level:=level()
 if current_level==MAX_LEVEL:return xp_cost(current_level)
 var remaining:=xp
 for value in range(1,current_level):remaining-=xp_cost(value)
 return remaining

func extra_lives() -> int:
 return 1 if level()>=3 else 0

func initial_items() -> int:
 return 1 if level()>=5 else 0

func initial_dice_bonus() -> int:
 var current_level:=level()
 return DICE_MILESTONES.filter(func(value):return current_level>=value).size()

static func is_milestone(value: int) -> bool:
 return value in MILESTONES or grants_vitality(value)

static func grants_vitality(value: int) -> bool:
 return value>=FIRST_VITALITY_LEVEL and value<=MAX_LEVEL and (value-FIRST_VITALITY_LEVEL)%VITALITY_INTERVAL==0

func initial_vitality_bonus() -> int:
 return maxi(0,1+floori(float(level()-FIRST_VITALITY_LEVEL)/VITALITY_INTERVAL))

func ensure_offers() -> void:
 # Fixed milestones replace minor bonuses, including previous-version choices.
 for value in [3,5]:claimed.erase(str(value))
 offers.clear()
 var current_level:=level()
 for value in TRAINING_LEVELS:
  if value>current_level:break
  var key:=str(value)
  if not claimed.has(key):offers[key]=TRAINING_CHOICES.duplicate()

func pending_choice() -> Dictionary:
 ensure_offers()
 for value in TRAINING_LEVELS:
  if offers.has(str(value)):return {"level":value,"options":offers[str(value)].duplicate()}
 return {}

func choose_bonus(key: String) -> bool:
 var choice:=pending_choice()
 if choice.is_empty() or key not in choice.options:return false
 var value:=str(choice.level)
 claimed[value]=key
 offers.erase(value)
 persist()
 return true

func gain_xp(amount: int) -> void:
 xp+=maxi(0,amount)
 ensure_offers()
 persist()

func credit_expedition(id: String,amount: int) -> bool:
 if credited_expeditions.has(id):return true
 var before:=xp
 xp+=maxi(0,amount);credited_expeditions[id]=true
 if persist():return true
 xp=before;credited_expeditions.erase(id)
 return false

func totals() -> Dictionary:
 var current_level:=level()
 var economy_bonus: int=ECONOMY_MILESTONES.filter(func(value):return current_level>=value).size()
 var result: Dictionary={"life":initial_vitality_bonus(),"gold":economy_bonus,"creature_life":0,"creature_attack":0}
 for value in claimed.values():
  if result.has(value):result[value]+=1
 return result

func load_saved() -> void:
 if not FileAccess.file_exists(path):return
 var file:=FileAccess.open(path,FileAccess.READ)
 if file==null:last_error=GameLocale.text("Não foi possível ler o progresso da aventura.");return
 var data=JSON.parse_string(file.get_as_text())
 if not data is Dictionary:
  last_error=GameLocale.text("O arquivo de progresso da aventura é inválido.");return
 if not (data.get("xp",null) is float or data.get("xp",null) is int):
  last_error=GameLocale.text("O arquivo de progresso da aventura é inválido.");return
 xp=clampi(int(data.xp),0,1000000)
 if data.get("claimed") is Dictionary:
  for key in data.claimed:
   if String(key).is_valid_int() and int(key)>=2 and int(key)<=level() and int(key) not in [3,5] and BONUSES.has(data.claimed[key]):claimed[String(key)]=data.claimed[key]
 if data.get("credited_expeditions") is Dictionary:credited_expeditions=data.credited_expeditions.duplicate()

func persist() -> bool:
 ensure_offers()
 last_error=""
 var temporary: String=path+".tmp"
 var file:=FileAccess.open(temporary,FileAccess.WRITE)
 if file==null:last_error=GameLocale.text("Não foi possível salvar o progresso da aventura.");return false
 file.store_string(JSON.stringify({"version":3,"xp":xp,"claimed":claimed,"offers":offers,"credited_expeditions":credited_expeditions},"  "))
 file.flush()
 if file.get_error()!=OK:last_error=GameLocale.text("Não foi possível gravar o progresso da aventura.");return false
 file.close()
 if DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary),ProjectSettings.globalize_path(path))!=OK:last_error=GameLocale.text("Não foi possível concluir o salvamento do progresso.");return false
 return true



