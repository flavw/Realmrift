extends SceneTree
const Match=preload("res://scripts/match.gd")
const Store=preload("res://scripts/deck_store.gd")
func _initialize():
 var deck=Match.default_deck(Match.WASTES_DECK_STYLE)
 assert(deck.size()==22 and Match.valid_deck(deck) and Match.deck_faction(deck)==CardData.Faction.WASTES)
 assert(Store.accepts_base(CardData.Faction.WASTES,deck))
 assert(deck.count("wastes_ancient_worm")==1 and deck.count("wastes_caravan_guide")==2 and deck.count("wastes_anubite_stalker")==2 and deck.count("wastes_jackal_leader")==2)
 for key in ["wastes_fox_duelist","wastes_rescuer","wastes_spineback"]:assert(deck.count(key)==2)
 for key in deck:assert(Match.CARD_DATA[key].faction==CardData.Faction.WASTES and deck.count(key)<=Match.copy_limit(key))
 var store=Store.new("user://deck-validation-unused.json",false)
 assert(store.slots[7].cards==deck)
 verify_spineback()
 print("OK: Ecos das Dunas na biblioteca e Chamado do Espinhento nos dois lados.")
 quit()

func verify_spineback() -> void:
 var key: String="wastes_spineback"
 var card: CardData=Match.CARD_DATA[key]
 assert(card.has_creature_type(CardData.CreatureType.MONSTER) and card.artwork!=null)
 for owner in [0,1]:
  var duel=Match.new([],[],0,false)
  duel.players[0].mana=3
  duel.players[0].hand=[key,key]
  var victim: Dictionary=duel.spawn_unit(owner,"sentinel")
  victim.health=2
  victim.armor=0
  assert(duel.play(0,0,0,"",owner) and victim.health==1)
  assert(duel.last_action.entry_damage[0]=={"side":owner,"id":victim.id,"castle":false,"amount":1})
  victim.armor=1
  assert(duel.play(0,0,0,"",owner) and victim.health==1)
