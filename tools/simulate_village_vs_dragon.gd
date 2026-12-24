extends "res://tools/simulate_adventure.gd"
# Simula o deck padrão de 22 cartas da Aldeia (União da Colheita) contra o Dragão Negro da Fenda.
# Uso: godot --headless --path . -s res://tools/simulate_village_vs_dragon.gd
const GAMES := 10
func _initialize() -> void:call_deferred("run_dragon")
func run_dragon() -> void:
 for style in [4]:await_style(style)
 quit()
func await_style(style: int) -> void:
 var deck: Array=Match.default_deck(style)
 print("== Estilo %d: %s" % [style,Match.default_deck_name(style)])
 print("Deck (%d cartas, válido=%s): %s" % [deck.size(), Match.valid_deck(deck), ", ".join(deck)])
 var rules:={"enabled":true,"powers":[],"enemy_castle_life":20,"life_bonus":0,"current_life":20,"encounter":"black_dragon","equipment":[]}
 var acid:=0;var venom:=0;var poison_ticks:=0;var deaths:=0;var dragon_hp:=0;var wins:=0;var losses:=0;var limit:=0;var turns_sum:=0;var life_sum:=0
 for g in range(GAMES):
  seed(1000+g)
  var m=Match.new(deck,[],g%2,true,rules)
  for side in [0,1]:
   var swaps: Array=[]
   for i in range(m.players[side].hand.size()):
    if Match.CARD_DATA[m.players[side].hand[i]].cost>=4:swaps.append(i)
   m.mulligan(side,swaps)
  var turns:=1
  for action in range(3000):
   if m.winner!=-1:break
   var acted: bool=m.ai_step() if m.turn==1 else player_step(m)
   if not acted:m.end_turn(m.turn);turns+=1
  if m.winner==0:wins+=1
  elif m.winner==1:losses+=1
  else:limit+=1
  for line in m.history:
   if line.begins_with("Sopro Ácido"):acid+=1
   elif line.begins_with("Sopro Venenoso"):venom+=1
   elif "Veneno" in line and "recebe" in line:poison_ticks+=1
   elif "destruíd" in line or "morre" in line:deaths+=1
  turns_sum+=turns;life_sum+=m.players[0].hp
  for u in m.players[1].board:
   if u.has("health") and u.key=="adventure_black_dragon":dragon_hp+=maxi(0,int(u.health))
 print("SOPROS por partida: ácido %.1f, venenoso %.1f | aplicações de Veneno %.1f | mortes citadas %.1f" % [float(acid)/GAMES,float(venom)/GAMES,float(poison_ticks)/GAMES,float(deaths)/GAMES])
 print("RESULTADO: %d partidas | vitórias do jogador: %d (%.1f%%) | derrotas: %d | sem resultado: %d | turnos médios: %.1f | vida média final do castelo: %.1f | vida média restante do dragão: %.1f" % [GAMES,wins,100.0*wins/GAMES,losses,limit,float(turns_sum)/GAMES,float(life_sum)/GAMES,float(dragon_hp)/GAMES])
