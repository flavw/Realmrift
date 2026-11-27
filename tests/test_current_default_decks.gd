extends SceneTree
const Match=preload("res://scripts/match.gd")
const Store=preload("res://scripts/deck_store.gd")
func _init() -> void:
 var store=Store.new("user://unused-test.json",false)
 var names=["Baluarte das Cicatrizes","Caçada das Brumas","Círculo Arcano","Aurora Vital","Ruína dos Ermos","União da Colheita","Aliança da Floresta","Ecos das Dunas","Juramento do Véu"]
 var styles=[0,1,2,3,5,4,6,Match.WASTES_DECK_STYLE,Match.NECROPOLIS_DECK_STYLE]
 for i in range(styles.size()):
  assert(store.slots[i].name==names[i])
  assert(store.slots[i].cards==Match.default_deck(styles[i]))
  assert(Match.valid_deck(store.slots[i].cards) and store.accepts_base(store.base_for(i),store.slots[i].cards))
 assert(store.slots[0].cover=="bloodblade")
 var luminares: Array=store.slots[3].cards
 assert(luminares.count("lia_dawn_voice")==1 and luminares.count("dawn_goddess_statue")==2)
 assert(luminares.count("dawn_devotee")==2 and luminares.count("luminary_healer")==1)
 assert(luminares.count("dawn_paladin")==2 and luminares.count("vigor_vow")==1)
 var wild: Array=store.slots[6].cards
 assert(wild.count("wild_badger")==2 and wild.count("wild_wolf")==1)
 var necropolis: Array=store.slots[8].cards
 assert(store.base_for(8)==CardData.Faction.NECROPOLIS)
 assert(necropolis.count("rune_devotee")==2 and necropolis.count("necromancer_summoner")==2 and necropolis.count("silas_undead_apostle")==1)
 assert(necropolis.count("defiled_crypt")==2 and necropolis.count("sepulchral_tide")==2)
 for i in range(styles.size(),Store.SLOT_COUNT):assert(store.slots[i].cards.is_empty())
 print("OK: nove decks padrão válidos e seis espaços livres.")
 quit()
