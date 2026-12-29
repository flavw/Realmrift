@tool
class_name CardData
extends Resource

enum Faction { WARRIOR, MAGE, VILLAGER, LADINO, CLERIC, RUIN, WILD, NECROPOLIS, WASTES, UNALIGNED }
enum CreatureType { HUMAN, BEAST, ARTIFACT, MONSTER, UNDEAD, ELF, DWARF, ELEMENTAL }
const CREATURE_TYPE_NAMES := ["Humano","Fera","Artefato","Monstro","Morto-vivo","Elfo","Anão","Elemental"]
enum CardType { CREATURE, SPELL }
enum SpellEffect { NONE, FORTIFY, ARCANE, SHADOW_STEP, RESTORE, VIGOR, CONDUCTIVE, RECONSTRUCT, AREA_ARCANE, RUIN_ROAR, MAGIC_MISSILES, ROOTS, NATURE_REGEN, GRANT_PACK, DRAGON_POISON, DRAGON_ACID, CASTLE_TRAP, SEPULCHRAL_TIDE, SANDSTORM, WAR_PAINT, CARAVAN_RAID, VENOM_TRAP, DESTROY_HIGHEST_HP, PROFANE_BLIGHT, WEAKEN_ATTACK, FIRST_CUT }

enum DamageType { PHYSICAL, MAGIC, NECROTIC, RADIANT }
enum AuraEffect { NONE, ATTACK }
enum AuraTargets { ALLIED_VILLAGERS, ALLIES, ALLIED_BEASTS, ALLIED_WASTES, ALLIED_UNDEAD }
enum EntryEffect { NONE, BUFF_ALLY, ARMOR_ALLY, SUMMON, POISON_ENEMY, BUFF_OTHER_ALLIES, SUMMON_AFTER_HUMAN_DEATH, BUFF_MONSTER_UNDEAD, POISON_ALL_ENEMIES, GRANT_ROGUE_CHOICE, HEAL_ALLIES, WHIP_ALLY, DAMAGE_ENEMY, DESTROY_OUTSIDER_AND_STRONGEST, HEAL_ALLIES_AND_DAMAGE_ENEMIES, TRANSFORM_INTO_ZOMBIES, RETURN_CREATURE, DAMAGE_CREATURE, DISCOVER_SPELL, GRANT_SMITH_CHOICE, PAY_MANA_OR_DISCARD_SPELL }

@export_range(0, 10) var cost: int = 1:
	set(value):
		cost = value
		emit_changed()

@export var attack: int = 1:
	set(value):
		attack = value
		emit_changed()

@export var health: int = 2:
	set(value):
		health = value
		emit_changed()

@export_multiline var ability_help_override: String = "":
	set(value):
		ability_help_override = value
		emit_changed()

@export var ability_name_override: String = "":
	set(value):
		ability_name_override = value
		emit_changed()

@export_multiline var ability_text: String = "Sem habilidades":
	set(value):
		ability_text = value
		emit_changed()

@export var adventure_only: bool=false:
	set(value):
		adventure_only=value
		emit_changed()

@export_range(0, 10) var antimagic: int = 0:
	set(value):
		antimagic=value
		emit_changed()

@export var armor: int = 0:
	set(value):
		armor = value
		emit_changed()

@export var artwork: Texture2D:
	set(value):
		artwork = value
		emit_changed()

@export var artwork_focus: Vector2 = Vector2(0.5, 0.5):
	set(value):
		artwork_focus = value.clamp(Vector2.ZERO, Vector2.ONE)
		emit_changed()

@export_range(1.0, 2.0, 0.01) var artwork_zoom: float = 1.0:
	set(value):
		artwork_zoom = clampf(value, 1.0, 2.0)
		emit_changed()

@export var aura_effect: AuraEffect = AuraEffect.NONE:
	set(value):
		aura_effect=value
		emit_changed()

@export var aura_includes_self: bool = true:
	set(value):
		aura_includes_self=value
		emit_changed()

@export var aura_targets: AuraTargets = AuraTargets.ALLIED_VILLAGERS:
	set(value):
		aura_targets=value
		emit_changed()

@export_range(0,10) var aura_value: int = 0:
	set(value):
		aura_value=value
		emit_changed()

@export_range(0,10) var bleed: int = 0:
	set(value):
		bleed=value
		emit_changed()

@export_range(0, 10) var block: int = 0:
	set(value):
		block = value
		emit_changed()

@export var card_type: CardType = CardType.CREATURE:
	set(value):
		card_type = value
		emit_changed()

@export_range(0,5) var carrion: int=0:
	set(value):
		carrion=value
		emit_changed()

@export var collectible: bool = true:
	set(value):
		collectible=value
		emit_changed()

@export var collective: bool=false:
	set(value):
		collective=value
		emit_changed()

@export_range(0, 10) var commerce: int = 0:
	set(value):
		commerce=value
		emit_changed()

@export var creature_type: CreatureType = CreatureType.HUMAN:
	set(value):
		creature_type=value
		emit_changed()

@export var death_summon_key: String = "":
	set(value):
		death_summon_key=value
		emit_changed()

@export_range(0, 10) var devotion: int = 0:
	set(value):
		devotion=value
		emit_changed()

@export var dragon_breaths: bool=false

@export var end_random_attack: bool=false:
	set(value):
		end_random_attack=value
		emit_changed()

@export_range(0,10) var end_turn_attack: int = 0:
	set(value):
		end_turn_attack=value
		emit_changed()

@export_range(0,10) var entry_attack: int = 0:
	set(value):
		entry_attack = value
		emit_changed()

@export var entry_effect: EntryEffect = EntryEffect.NONE:
	set(value):
		entry_effect = value
		emit_changed()

@export_range(0,10) var entry_health: int = 0:
	set(value):
		entry_health = value
		emit_changed()

@export var entry_health_village_only: bool = false

@export var entry_human_only: bool=false
@export var entry_undead_permanent: bool = false

@export_range(0,10) var entry_secondary: int = 0:
	set(value):
		entry_secondary=value
		emit_changed()

@export var entry_summon_key: String = "":
	set(value):
		entry_summon_key=value
		emit_changed()

@export_range(0,10) var entry_value: int = 0:
	set(value):
		entry_value=value
		emit_changed()

@export_range(0,10) var envenom: int = 0:
	set(value):
		envenom = value
		emit_changed()

@export var ephemeral: bool = false:
	set(value):
		ephemeral=value
		emit_changed()

@export var faction: Faction = Faction.VILLAGER:
	set(value):
		faction = value
		emit_changed()

@export var field_artwork_focus: Vector2 = Vector2(0.5,0.5):
	set(value):
		field_artwork_focus=value.clamp(Vector2.ZERO,Vector2.ONE)
		emit_changed()

@export var first_counter: bool = false:
	set(value):
		first_counter=value
		emit_changed()

@export var first_strike: bool = false:
	set(value):
		first_strike=value
		emit_changed()

@export var flying: bool = false:
	set(value):
		flying = value
		emit_changed()

@export_range(0, 10) var fury: int = 0:
	set(value):
		fury = value
		emit_changed()

@export_range(0, 10) var growth: int = 0:
	set(value):
		growth = value
		emit_changed()

@export_range(0, 10) var harvest: int = 0:
	set(value):
		harvest=value
		emit_changed()

@export_range(0, 10) var heal_amount: int = 0:
	set(value):
		heal_amount = value
		emit_changed()

@export_range(0, 10) var heal_cost: int = 1:
	set(value):
		heal_cost = value
		emit_changed()

@export var impulsive: bool=false:
	set(value):
		impulsive=value
		emit_changed()

@export var legendary: bool=false:
	set(value):
		legendary=value
		emit_changed()

@export_range(0,10) var loot: int = 0:
	set(value):
		loot=value
		emit_changed()

@export_multiline var lore: String = "":
	set(value):
		lore=value
		emit_changed()

@export_range(0, 10) var magic_cost: int = 1:
	set(value):
		magic_cost = value
		emit_changed()

@export_range(0, 10) var magic_damage: int = 0:
	set(value):
		magic_damage = value
		emit_changed()

@export_range(0,5) var magic_power: int = 0:
	set(value):
		magic_power = value
		emit_changed()

@export_range(0, 10) var magic_splash: int = 0:
	set(value):
		magic_splash=value
		emit_changed()

@export_range(0,10) var mount_attack: int=0:
	set(value):
		mount_attack=value
		emit_changed()

@export_range(0,10) var necrotic_damage: int=0:
	set(value):
		necrotic_damage=value
		emit_changed()

@export var neutral_deck_only: bool = false:
	set(value):
		neutral_deck_only=value
		emit_changed()

@export_range(0,10) var pack: int=0

@export var poison_immune: bool=false

@export_range(0, 10) var quick_heal_amount: int = 0:
	set(value):
		quick_heal_amount = value
		emit_changed()

@export_range(0, 10) var quick_heal_cost: int = 1:
	set(value):
		quick_heal_cost = value
		emit_changed()

@export var reach: bool=false

@export_range(0,10) var regeneration: int=0:
	set(value):
		regeneration=value
		emit_changed()

@export_range(0, 10) var resonance: int = 0:
	set(value):
		resonance=value
		emit_changed()

@export var root_power: bool=false

@export_range(0, 10) var rural_pride: int = 0:
	set(value):
		rural_pride=value
		emit_changed()

@export var slow: bool = false:
	set(value):
		slow=value
		emit_changed()

@export_range(0,5) var soul_harvest: int=0:
	set(value):
		soul_harvest=value
		emit_changed()

@export var spell_effect: SpellEffect = SpellEffect.NONE:
	set(value):
		spell_effect = value
		emit_changed()

@export var spell_immune: bool=false

@export_range(0,10) var spell_secondary: int = 0:
	set(value):
		spell_secondary = value
		emit_changed()

@export_range(0,10) var spell_value: int = 0:
	set(value):
		spell_value = value
		emit_changed()

@export_range(0,10) var spores: int=0:
	set(value):
		spores=value
		emit_changed()

@export var arrow_shot: bool = false
@export var call_lightning: bool = false
@export var crypt_raider: bool = false
@export var monster_slayer: bool = false
@export var frame_override: String = ""
@export var harmless: bool = false:
	set(value):
		harmless = value
		emit_changed()

@export var stealth: bool = false:
	set(value):
		stealth = value
		emit_changed()

@export var swift: bool = false:
	set(value):
		swift = value
		emit_changed()

@export var title: String = "Nova carta":
	set(value):
		title = value
		emit_changed()

@export var trample: bool=false

@export_range(0,10) var turn_blessing: int=0:
	set(value):
		turn_blessing=value
		emit_changed()

@export_range(0,10) var turn_castle_damage: int=0

@export_range(0,10) var turn_draw: int=0

@export var turn_summon_key: String="":
	set(value):
		turn_summon_key=value
		emit_changed()

@export var vigor: bool = false:
	set(value):
		vigor = value
		emit_changed()

@export var wall: bool = false:
	set(value):
		wall=value
		emit_changed()


@export var wounded_entry: bool=false:
	set(value):
		wounded_entry=value
		emit_changed()

func copy_limit() -> int:
	return 1 if legendary else 2

func display_title() -> String:
	return GameLocale.text(title)

func display_lore() -> String:
	return GameLocale.text(lore)

func creature_type_name() -> String:
	if card_type==CardType.SPELL:return GameLocale.text("Spell")
	return GameLocale.text(CREATURE_TYPE_NAMES[creature_type])

func has_creature_type(value: int) -> bool:
	return card_type==CardType.CREATURE and creature_type==value

func is_human() -> bool:
	return card_type==CardType.CREATURE and creature_type==CreatureType.HUMAN

func combat_data() -> Dictionary:
	return {"crypt_raider":crypt_raider,"monster_slayer":monster_slayer,"arrow_shot":arrow_shot,"death_summon_key":death_summon_key,"first_counter":first_counter,"first_strike":first_strike,"slow":slow,"harmless":harmless,"call_lightning":call_lightning,"mount_attack":mount_attack,"stealth":stealth,"end_random_attack":end_random_attack,"ephemeral":ephemeral,"wounded_entry":wounded_entry,"end_turn_attack":end_turn_attack,"impulsive":impulsive,"necrotic_damage":necrotic_damage,"carrion":carrion,"soul_harvest":soul_harvest,"dragon_breaths":dragon_breaths,"reach":reach,"spell_immune":spell_immune,"poison_immune":poison_immune,"root_power":root_power,"trample":trample,"entry_human_only":entry_human_only,"entry_undead_permanent":entry_undead_permanent,"entry_health_village_only":entry_health_village_only,"turn_blessing":turn_blessing,"turn_castle_damage":turn_castle_damage,"turn_draw":turn_draw,"turn_summon_key":turn_summon_key,"pack":pack,"name": title,"creature_type":creature_type,"legendary":legendary,"collective":collective, "faction":faction, "neutral_deck_only":neutral_deck_only, "cost": cost, "attack": attack, "health": health, "armor": armor, "antimagic":antimagic, "block": block, "fury": fury, "swift": swift, "flying": flying, "magic_damage": magic_damage,"magic_splash":magic_splash, "magic_cost": magic_cost, "growth": growth,"resonance":resonance,"rural_pride":rural_pride,"spores":spores,"regeneration":regeneration,"harvest":harvest,"commerce":commerce,"devotion":devotion, "heal_amount": heal_amount, "heal_cost": heal_cost, "quick_heal_amount":quick_heal_amount,"quick_heal_cost":quick_heal_cost, "card_type":card_type, "spell_effect":spell_effect, "spell_value":spell_value, "spell_secondary":spell_secondary, "magic_power":magic_power,"wall":wall,"vigor":vigor,"envenom":envenom,"loot":loot,"bleed":bleed,"entry_attack":entry_attack,"entry_health":entry_health,"entry_effect":entry_effect,"entry_value":entry_value,"entry_secondary":entry_secondary,"entry_summon_key":entry_summon_key,"aura_effect":aura_effect,"aura_value":aura_value,"aura_targets":aura_targets,"aura_includes_self":aura_includes_self}
static func is_castle_trap(effect: int) -> bool:
	return effect in [SpellEffect.CASTLE_TRAP,SpellEffect.VENOM_TRAP]

func ability_entries(remaining_block: int = -1, magic_bonus: int = 0, remaining_armor: int = -1, granted_vigor: bool = false, poison_stacks: int = 0, received_aura_attack: int = 0, remaining_antimagic: int = -1, persistent_poison: int = 0) -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	if collective:
		entries.append({"name":GameLocale.text("Crowd"),"icon":"collective-icon","badge":"Collective","value":attack,"description":GameLocale.text("Base attack and health equal the number of allied Village creatures in play. Inherits abilities from other Village allies. Compatible values add together. Unique abilities do not stack.")})
	if card_type == CardType.SPELL:
		var entry := {"cost":cost,"spell":true,"name":GameLocale.text("Spell"),"description":GameLocale.text("Choose a spell effect in the Inspector.")}
		match spell_effect:
			SpellEffect.CARAVAN_RAID:
				entry.merge({"name":GameLocale.text("Deal %d damage to the castle and steal %d gold.\nThe next copy deals 1 more damage.") % [spell_value,spell_secondary],"icon":"adventure-gold-icon","description":GameLocale.text("Deals magic damage to the expedition\'s castle and steals up to %d gold. Each casting this duel increases the damage of later copies by 1. Win the encounter to recover all stolen gold.") % spell_secondary},true)
			SpellEffect.CASTLE_TRAP:
				entry.merge({"name":GameLocale.text("Trap: Deal %d physical damage\nto the first or second castle attacker.") % spell_value,"icon":"trap-icon","description":GameLocale.text("Secretly choose the next or second creature attack against your castle. The trap deals %d physical damage to the attacker before it strikes. If it dies, the strike is canceled. The trap persists until triggered or disarmed. Spells played from hand and attacks against creatures do not count.") % spell_value},true)
			SpellEffect.VENOM_TRAP:
				entry.merge({"name":GameLocale.text("Persistent Poison %d on the first\nor second attacker at your castle.") % spell_value,"icon":"trap-icon","description":GameLocale.text("Secretly choose the first or second creature attack at your castle. Applies persistent Poison %d until healed. Shot abilities do not trigger this trap. Artifacts and Undead are immune.") % spell_value},true)
			SpellEffect.GRANT_PACK:
				entry.merge({"name":GameLocale.text("All allied creatures gain\nPack 1."),"icon":"pack-icon","description":GameLocale.text("All allied creatures in play gain Pack 1. Creatures immune to magic are unaffected.")},true)
			SpellEffect.ROOTS:
				entry.merge({"name":GameLocale.text("Deal %d magic damage and\nroot an enemy creature.") % (spell_value+magic_bonus),"icon":"growth-icon","description":GameLocale.text("Deals %d magic damage to an enemy creature and prevents it from attacking during its next turn. Antimagic negates both effects.") % (spell_value+magic_bonus)},true)
			SpellEffect.NATURE_REGEN:
				entry.merge({"name":GameLocale.text("Give an ally Regeneration 2\nfor 5 turns."),"icon":"regeneration-icon","description":GameLocale.text("An allied creature gains Regeneration 2 for five end-of-turn steps.")},true)
			SpellEffect.MAGIC_MISSILES:
				entry.merge({"name":GameLocale.text("Deal %d magic damage\nto two different enemies.") % (spell_value+magic_bonus),"icon":"arcane-icon","description":GameLocale.text("Choose two different enemy creatures, or an enemy creature and the enemy castle. Deal %d magic damage to each target. Ignores Armor and Block. Amplify increases each missile.") % (spell_value+magic_bonus)},true)
			SpellEffect.WAR_PAINT:
				entry.merge({"name":GameLocale.text("Give an ally +%d attack\nand Reckless.") % spell_value,"icon":"impulsive-icon","description":GameLocale.text("An allied creature permanently gains +%d attack and Reckless. Reckless forces an attack at the end of your turn if able. It does not ready the creature or grant an extra attack.") % spell_value},true)
			SpellEffect.RUIN_ROAR:
				if spell_secondary>0:
					entry.merge({"name":GameLocale.text("Your Monsters gain +%d attack\nand Reckless this turn.") % spell_value,"icon":"impulsive-icon","description":GameLocale.text("Your Monsters in play gain +%d attack and Reckless until end of turn. Reckless forces an attack at end of turn if able. It does not ready them or grant extra attacks.") % spell_value},true)
				else:
					entry.merge({"name":GameLocale.text("Your Monsters gain\n+%d attack this turn.") % spell_value,"icon":"fury-icon","description":GameLocale.text("All allied Monsters already in play gain +%d attack until end of turn. Other creature types are unaffected. Bonuses stack and expire together. Creatures do not ready.") % spell_value},true)
			SpellEffect.SANDSTORM:
				entry.merge({"name":GameLocale.text("Deal %d magic damage to all\nexcept Wastes creatures.") % (spell_value+magic_bonus),"icon":"sandstorm-icon","description":GameLocale.text("Deal %d magic damage to both castles and all creatures outside the Wastes faction. Ignores Armor. Antimagic and magic immunity protect against it. Amplify increases the damage.") % (spell_value+magic_bonus)},true)
			SpellEffect.DESTROY_HIGHEST_HP:
				entry.merge({"name":GameLocale.text("Curse: cannot attack, block\nor heal; -1 life/turn."),"icon":"necrotic-icon","description":GameLocale.text("Places a curse on a non-Undead, non-Artifact enemy creature. It cannot attack, Block, or be healed, and loses 1 life at the start of its owner's turn (ignores Armor). Counterattacks still work.")},true)
			SpellEffect.SEPULCHRAL_TIDE:
				entry.merge({"name":GameLocale.text("Deal %d necrotic damage to enemies.\nRestore %d health to all Undead.") % [spell_value+magic_bonus,spell_value+magic_bonus],"icon":"necrotic-icon","description":GameLocale.text("Deals %d necrotic damage to all enemy creatures and all Undead on both sides. Necrotic damage restores Undead to maximum health, ignores Artifacts, and damages other types while ignoring Armor.") % (spell_value+magic_bonus)},true)
			SpellEffect.PROFANE_BLIGHT:
				entry.merge({"name":GameLocale.text("Deal %d necrotic damage.\nDoubled vs Heal or Devotion.") % (spell_value+magic_bonus),"icon":"necrotic-icon","description":GameLocale.text("Choose a creature and deal %d necrotic damage. Deals double damage to creatures with Heal, Quick Heal, or Devotion. Restores Undead up to maximum health, ignores Armor and Artifacts. Amplify increases the base amount. Antimagic protects against damage.") % (spell_value+magic_bonus)},true)
			SpellEffect.WEAKEN_ATTACK:
				entry.merge({"name":GameLocale.text("Reduce target attack by −%d\nfor %d turns (min. 0).") % [spell_value, spell_secondary],"icon":"necrotic-icon","description":GameLocale.text("Choose an enemy creature and reduce its attack by −%d (minimum 0) for %d of its controller's turns.") % [spell_value, spell_secondary]},true)
			SpellEffect.FIRST_CUT:
				entry.merge({"name":GameLocale.text("Give an ally +%d attack\nand Initiative this turn.") % spell_value,"icon":"first-strike-icon","description":GameLocale.text("Until end of turn, an allied creature gains +%d attack and Initiative (strikes before the defender's counterattack). If the target has Slow, it loses Slow instead of gaining Initiative.") % spell_value},true)
			SpellEffect.AREA_ARCANE:
				entry.merge({"name":GameLocale.text("Deal %d magic damage\nto all enemy creatures.") % (spell_value+magic_bonus),"icon":"arcane-icon","description":GameLocale.text("Deal %d magic damage to all enemy creatures. Ignores Armor and prevents counterattacks.") % (spell_value+magic_bonus)},true)
			SpellEffect.RECONSTRUCT:
				entry.merge({"name":GameLocale.text("Restore %d health to your castle\nor an allied Artifact.") % spell_secondary,"icon":"rebuild-icon","description":GameLocale.text("Restore %d health to your castle or an allied Artifact. Reconstruction can repair Artifacts that ordinary Heal cannot affect.") % spell_secondary},true)
			SpellEffect.VIGOR:
				entry.merge({"name":GameLocale.text("Give an ally Vigor."),"icon":"vigor-icon","description":GameLocale.text("Grants permanent Vigor to an ally that does not have it. Does not stack.")},true)
			SpellEffect.CONDUCTIVE:
				entry.merge({"name":GameLocale.text("Deal %d magic damage to a creature.\nDouble it if the target has Armor.") % (spell_value+magic_bonus),"icon":"lightning-icon","description":GameLocale.text("Deal %d magic damage to an enemy creature. Double it to %d if it has any Armor. Apply Amplify before doubling. Armor does not reduce the damage. No castle targets or counterattacks.") % [spell_value+magic_bonus,(spell_value+magic_bonus)*2]},true)
			SpellEffect.FORTIFY:
				if spell_value==0:
					entry.merge({"name":GameLocale.text("Give an ally +%d Armor\nand Block 1.") % spell_secondary,"icon":"fortify-icon","description":GameLocale.text("An ally permanently gains +%d Armor and +1 Block.") % spell_secondary},true)
				else:
					entry.merge({"name":GameLocale.text("Give an ally +%d attack,\n%d Armor and Block 1.") % [spell_value,spell_secondary],"icon":"fortify-icon","description":GameLocale.text("An ally permanently gains +%d attack, +%d Armor and +1 Block.") % [spell_value,spell_secondary]},true)
			SpellEffect.ARCANE:
				entry.merge({"name":GameLocale.text("Deal %d magic damage\nto an enemy creature or castle.") % (spell_value+magic_bonus),"icon":"arcane-icon","description":GameLocale.text("Deal %d magic damage to an enemy creature or castle. Ignores Armor and Block. No counterattack.") % (spell_value+magic_bonus)},true)
			SpellEffect.SHADOW_STEP:
				entry.merge({"name":GameLocale.text("Give an ally +%d attack, Flying\nand Charge this turn.") % spell_value,"icon":"shadow-step-icon","description":GameLocale.text("An ally gains +%d attack, Flying and Charge until end of turn. Charge allows it to attack on the turn it was summoned. It does not ready a creature that has attacked or used an exhausting ability.") % spell_value},true)
			SpellEffect.RESTORE:
				entry.merge({"name":GameLocale.text("Heal an ally or your castle\nfor %d health.") % spell_value,"icon":"heal-icon","description":GameLocale.text("Heal an allied creature or your castle for %d health. Removes Poison from living creatures. Deals that much magic damage to Undead on either side, ignoring Armor. Antimagic can negate it.") % spell_value},true)
		if not ability_name_override.is_empty(): entry.name = ability_name_override
		if not ability_help_override.is_empty(): entry.description = ability_help_override
		entries.append(entry)
		if spell_effect==SpellEffect.RECONSTRUCT:
			entries.append({"name":GameLocale.text("Only Village in play? Draw 1."),"icon":"draw-icon","description":GameLocale.text("If all your creatures in play are from Village, draw a card. An empty field also qualifies.")})
		if neutral_deck_only:
			entries.append({"name":GameLocale.text("Requires a Village-only deck."),"icon":"faction-small-village","description":GameLocale.text("Your starting deck must contain only Village cards. This applies during deck building and casting, regardless of where those cards are during play.")})
		if legendary:entries.append({"name":GameLocale.text("Legendary"),"description":GameLocale.text("Only one copy of this card is allowed in your deck."),"runtime":true})
		return entries
	if aura_effect!=AuraEffect.NONE:
		var group: String=GameLocale.text("all your Wastes allies in play") if aura_targets==AuraTargets.ALLIED_WASTES else (GameLocale.text("all your Beasts in play") if aura_targets==AuraTargets.ALLIED_BEASTS else (GameLocale.text("all your Village allies in play") if aura_targets==AuraTargets.ALLIED_VILLAGERS else GameLocale.text("all your allies in play")))
		if aura_targets==AuraTargets.ALLIED_UNDEAD:group=GameLocale.text("all your Undead in play")
		var self_note: String="" if (aura_targets==AuraTargets.ALLIED_BEASTS and creature_type!=CreatureType.BEAST) or (aura_targets==AuraTargets.ALLIED_UNDEAD and creature_type!=CreatureType.UNDEAD) else (GameLocale.text(" Includes this creature.") if aura_includes_self else GameLocale.text(" Excludes this creature."))
		entries.append({"name":"Aura","icon":"aura-icon","badge":"Aura","value":aura_value,"summary":aura_summary(),"description":GameLocale.text("While this creature is in play, %s gain +%d attack.%s") % [group,aura_value,self_note]})
	if entry_effect!=EntryEffect.NONE:
		var details: String=GameLocale.text("When you play this creature from hand:")
		if entry_effect==EntryEffect.BUFF_ALLY and entry_health_village_only:
			details+=GameLocale.text("\nChoose another ally. Permanently grants +%d attack (+%d/+%d if they’re from the Village).") % [entry_attack,entry_attack,entry_health]
		elif entry_effect==EntryEffect.BUFF_ALLY and entry_undead_permanent:
			details+=GameLocale.text("\nChoose another ally. Grants +%d attack this turn, or +%d/+%d permanently if they are Undead.") % [entry_attack,entry_attack,entry_health]
		elif entry_effect==EntryEffect.GRANT_SMITH_CHOICE:
			details+=GameLocale.text("\nChoose: another ally permanently gains +%d attack or +%d Armor.") % [entry_value,entry_secondary]
		elif entry_effect==EntryEffect.PAY_MANA_OR_DISCARD_SPELL:
			details+=GameLocale.text("\nPay 1 additional mana or discard a random spell from your hand. Cannot be played if neither option is available.")
		elif entry_effect==EntryEffect.BUFF_ALLY:
			details+=GameLocale.text("\nPermanently grants %s to %s.") % [entry_bonus_description(),GameLocale.text("another allied Human") if entry_human_only else GameLocale.text("another ally")]
		elif entry_effect==EntryEffect.GRANT_ROGUE_CHOICE:
			details+=GameLocale.text("\nChoose: another ally permanently gains Pickpocket %d or Envenom %d.") % [entry_value,entry_secondary]
		elif entry_effect==EntryEffect.ARMOR_ALLY:
			details+=GameLocale.text("\nAnother ally permanently gains +%d Armor.") % entry_value
		elif entry_effect==EntryEffect.BUFF_MONSTER_UNDEAD:
			details+=GameLocale.text("\nAnother allied Monster or Undead permanently gains %s.") % entry_bonus_description()
		elif entry_effect==EntryEffect.SUMMON_AFTER_HUMAN_DEATH:
			details+=GameLocale.text("\nIf an allied or enemy Human died this match, summon a 3/2 Undead Ghoul if space permits.")
		elif entry_effect==EntryEffect.SUMMON:
			var summon_path: String="res://cards/%s.tres" % entry_summon_key
			var companion: CardData=load(summon_path) if ResourceLoader.exists(summon_path) else null
			var summon_name: String="%s %d/%d" % [companion.display_title(),companion.attack,companion.health] if companion!=null else GameLocale.text("an ally")
			if companion!=null and companion.block>0:summon_name+=GameLocale.text(" with Block %d") % companion.block
			if companion!=null and companion.legendary:
				details+=GameLocale.text("\nSummons %s if space permits.") % summon_name
			else:
				details+=GameLocale.text("\nSummons %s if space permits. It enters exhausted unless it has Charge.") % summon_name
		elif entry_effect==EntryEffect.POISON_ALL_ENEMIES:
			details+=GameLocale.text("\nApplies Poison %d to every eligible enemy creature.") % entry_value
		elif entry_effect==EntryEffect.POISON_ENEMY:
			details+=GameLocale.text("\nApplies Poison %d to an enemy creature. Artifacts and Undead are immune.") % entry_value
		elif entry_effect==EntryEffect.DAMAGE_ENEMY:
			details+=GameLocale.text("\nDeals %d physical damage to an enemy creature, reduced by Armor. Has no effect if there are no enemies.") % entry_value
		elif entry_effect==EntryEffect.DAMAGE_CREATURE:
			details+=GameLocale.text("\nChoose another allied or enemy creature. Deal %d physical damage to it, reduced by Armor.") % entry_value
		elif entry_effect==EntryEffect.DISCOVER_SPELL:
			details+=GameLocale.text("\nChoose one of three random Arcane spells and add it to your hand.")
		elif entry_effect==EntryEffect.DESTROY_OUTSIDER_AND_STRONGEST:
			details+=GameLocale.text("\nDestroys a random non-Village allied creature and the highest-attack enemy creature. On a tie, hits the leftmost one. If the creature is immune to destruction effects, deals physical damage equal to its attack.")
		elif entry_effect==EntryEffect.TRANSFORM_INTO_ZOMBIES:
			details+=GameLocale.text("\nTransform a chosen enemy and another random ally into exhausted 2/2 Zombies. They lose their original abilities and effects. If no eligible ally is present, only the enemy is transformed. Undead and Adventure bosses are immune.")
		elif entry_effect==EntryEffect.RETURN_CREATURE:
			details+=GameLocale.text("\nReturn another allied creature to your hand with its original stats and remove all effects it gained in play.")
		elif entry_effect==EntryEffect.WHIP_ALLY:
			details+=GameLocale.text("\nAnother ally permanently gains +%d attack and takes %d physical damage, reduced by Armor. Has no effect with no other allies.") % [entry_attack,entry_value]
		elif entry_effect in [EntryEffect.HEAL_ALLIES,EntryEffect.HEAL_ALLIES_AND_DAMAGE_ENEMIES]:
			if entry_effect==EntryEffect.HEAL_ALLIES_AND_DAMAGE_ENEMIES:
				details+=GameLocale.text("\nDeals %d radiant damage to all enemy creatures. Radiant damage doubles against Undead, ignores Armor, and can be negated by Antimagic.") % entry_secondary
			details+=GameLocale.text("\nHeal all allied creatures, including this one, for %d. Removes Poison and Bleeding. Deals magic damage to Undead. Walls cannot receive Heal.") % entry_value
			if entry_effect==EntryEffect.HEAL_ALLIES_AND_DAMAGE_ENEMIES:
				details+=GameLocale.text("\nAlso heals your castle for %d.") % entry_value
		elif entry_effect==EntryEffect.BUFF_OTHER_ALLIES:
			details+=GameLocale.text("\nAll other allies permanently gain %s.") % entry_bonus_description()
		entries.append({"name":GameLocale.text("Call"),"icon":"entry-icon","badge":"Entry","summary":entry_summary(),"description":details})
	if not death_summon_key.is_empty():
		var summoned: CardData=load("res://cards/%s.tres" % death_summon_key)
		if summoned:
			var token: String="%s %d/%d" % [summoned.display_title(),summoned.attack,summoned.health]
			if summoned.ephemeral:token+=GameLocale.text(" with Ephemeral")
			entries.append({"name":GameLocale.text("Last Rite"),"summary":GameLocale.text("On death, summon %s") % summoned.display_title(),"description":GameLocale.text("When this creature dies, summon %s into the same position.") % token,"icon":"soul-harvest-icon","badge":"DeathSummon"})
	if ephemeral:
		entries.append({"name":GameLocale.text("Ephemeral"),"icon":"ephemeral-icon","badge":"Ephemeral","description":GameLocale.text("This creature is destroyed after attacking or defending against a physical attack. Arcane Shot, other abilities and spells do not count.")})
	if wounded_entry:
		entries.append({"name":GameLocale.text("Wounded"),"icon":"wounded-entry-icon","badge":"WoundedEntry","description":GameLocale.text("Always summoned with 1 current health and its usual maximum health. This does not count as damage. It can recover health normally in play.")})
	if creature_type == CreatureType.ARTIFACT:
		entries.append({"name":GameLocale.text("Artifact"),"icon":"rebuild-icon","runtime":true,"description":GameLocale.text("Immune to Poison, Bleeding and necrotic damage. Cannot receive ordinary Heal, but can be repaired by Reconstruction.")})
	if creature_type == CreatureType.UNDEAD:
		entries.append({"name":GameLocale.text("Undead"),"icon":"necrotic-icon","runtime":true,"description":GameLocale.text("Immune to Poison. Heal deals magic damage, Radiant damage doubles, and necrotic damage restores health.")})
	if wall:
		entries.append({"name":GameLocale.text("Wall"),"icon":"wall-icon","badge":"Wall","description":GameLocale.text("Cannot attack.")})
	if end_turn_attack>0:
		entries.append({"name":GameLocale.text("Forge %d") % end_turn_attack,"badge":"Forge","value":end_turn_attack,"icon":"forge-icon","description":GameLocale.text("At end of turn, another random ally permanently gains +%d attack. Nothing happens if there is no other ally.") % end_turn_attack})
	if end_random_attack:
		entries.append({"name":GameLocale.text("Wastes Predator"),"badge":"RandomHunt","icon":"random-hunt-icon","description":GameLocale.text("Cannot attack normally. At end of turn, attacks a random allied or enemy creature outside the Wastes, even if exhausted or just summoned. Ignores Block but obeys attack restrictions. No attack without a valid target.")})
	if impulsive:
		entries.append({"name":GameLocale.text("Reckless"),"badge":"Impulsive","icon":"impulsive-icon","description":GameLocale.text("At end of turn, attacks automatically using Attack with All if ready and has not attacked. Obeys Block and other restrictions. Does not grant another attack or ready the creature.")})
	if vigor or granted_vigor:
		entries.append({"name":"Vigor","badge":"Vigor","icon":"vigor-icon","description":GameLocale.text("Always uses current health as attack when attacking and defending, including against castles. The printed attack does not change.")})
	if carrion>0:
		entries.append({"name":GameLocale.text("Carrion %d") % carrion,"badge":"Carrion","value":carrion,"icon":"carrion-icon","description":GameLocale.text("When another allied or enemy creature dies, recover %d health up to maximum.") % carrion})
	if mount_attack>0:
		entries.append({"name":GameLocale.text("Mount %d") % mount_attack,"badge":"Mount","value":mount_attack,"icon":"mount-icon","description":GameLocale.text("Gains +%d attack while adjacent to at least one living ally. Allies on both sides do not double the bonus.") % mount_attack})
	if soul_harvest>0:
		entries.append({"name":GameLocale.text("Soul Harvest %d") % soul_harvest,"badge":"SoulHarvest","value":soul_harvest,"icon":"soul-harvest-icon","description":GameLocale.text("When another ally dies, this creature permanently gains +%d attack and +%d health.") % [soul_harvest,soul_harvest]})
	if magic_power > 0:
		entries.append({"name":GameLocale.text("Amplify %d") % magic_power,"badge":"Amplify","value":magic_power,"icon":"amplify-icon","description":GameLocale.text("While this creature is in play, allied spells and abilities deal +%d magic or necrotic damage. Stacks with other Amplify sources and ends when it leaves play.") % magic_power})
	var effective_armor := armor if remaining_armor<0 else remaining_armor
	if effective_armor > 0:
		entries.append({"name": GameLocale.text("Armor %d") % effective_armor, "icon":"armor-icon", "badge_icon":"armor-icon","badge":"Armor","value":effective_armor, "description": GameLocale.text("Reduces each incoming instance of physical damage by %d, including counterattacks. It is not spent and does not reduce magic damage.") % effective_armor})
	if block > 0:
		var charges := block if remaining_block < 0 else remaining_block
		entries.append({"name": GameLocale.text("Block %d") % charges, "icon":"block-icon", "badge_icon":"block-icon","badge":"Block","value":charges, "description": GameLocale.text("While charged, must be targeted by physical attacks. Each attack spends one charge. Refills at the start of each turn.")})
	if antimagic > 0:
		var charges: int=antimagic if remaining_antimagic<0 else remaining_antimagic
		entries.append({"name":GameLocale.text("Antimagic %d") % charges,"badge":"Antimagic","value":charges,"icon":"antimagic-icon","description":GameLocale.text("Each charge negates one offensive spell or instance of magic or necrotic damage. Recovers one charge at the start of your turn, up to %d. Physical attacks and Poison bypass Antimagic.") % antimagic})
	if stealth:
		entries.append({"name":GameLocale.text("Stealth"),"badge":"Stealth","icon":"stealth-icon","description":GameLocale.text("Cannot be attacked or targeted by spells or abilities, even allied ones. Untargeted effects still apply. Attacking permanently breaks Stealth.")})
	if harmless:
		entries.append({"name":GameLocale.text("Harmless"),"badge":"Harmless","icon":"harmless-icon","description":GameLocale.text("Cannot be blocked by creatures with higher attack than it.")})
	if fury > 0:
		entries.append({"name": GameLocale.text("Fury %d") % fury,"badge":"Fury","value":fury, "cost": 1, "icon": "fury-icon", "description": GameLocale.text("Once per turn, pay 1 mana to permanently gain +%d attack without exhausting.") % fury})
	if first_strike:
		entries.append({"name":GameLocale.text("Initiative"),"badge":"FirstStrike","icon":"first-strike-icon","description":GameLocale.text("When attacking a creature, deals physical damage before its counterattack. If the target dies, it cannot strike back. Against Readiness, both strike simultaneously.")})
	if first_counter:
		entries.append({"name":GameLocale.text("Readiness"),"badge":"FirstCounter","icon":"first-counter-icon","description":GameLocale.text("When defending, deals physical damage before the enemy\'s attack. If the attacker dies, it cannot strike. Against Initiative, both strike simultaneously.")})
	if slow:
		entries.append({"name":GameLocale.text("Slow"),"badge":"Slow","icon":"slow-icon","description":GameLocale.text("In physical combat, strikes last. If it dies first, its strike is canceled. If it would gain Initiative or Readiness, it does not gain the keyword and loses Slow instead.")})
	if swift:
		entries.append({"name": GameLocale.text("Charge"),"icon":"swift-icon","badge":"Swift", "description": GameLocale.text("Enters ready and can attack on the turn it was summoned.")})
	if trample:
		entries.append({"name":GameLocale.text("Trample"),"badge":"Trample","icon":"trample-icon","description":GameLocale.text("When attacking a creature, physical damage beyond its remaining health after Armor and Flying hits the enemy castle. Does not apply to counterattacks.")})
	if turn_blessing>0:
		entries.append({"name":GameLocale.text("Dawn Blessing %d") % turn_blessing,"badge":"DawnBlessing","value":turn_blessing,"icon":"dawn-blessing-icon","description":GameLocale.text("At the start of your turn, apply Heal %d to a random wounded ally. If none is wounded, deal %d radiant damage to a random enemy creature.") % [turn_blessing,turn_blessing]})
	if turn_castle_damage>0:entries.append({"name":GameLocale.text("Excavation %d") % turn_castle_damage,"badge":"Mining","value":turn_castle_damage,"icon":"mining-icon","description":GameLocale.text("At the start of your turn, deal %d physical damage to each castle. Armor reduces the damage. Each creature with Excavation triggers separately.") % turn_castle_damage})
	if turn_draw>0:entries.append({"name":GameLocale.text("Draw %d at turn start") % turn_draw,"badge":"TurnDraw","value":turn_draw,"icon":"draw-icon","description":GameLocale.text("At the start of your turn, draw %d card(s).") % turn_draw})
	if not turn_summon_key.is_empty():
		var summon_path: String="res://cards/%s.tres" % turn_summon_key
		var companion: CardData=load(summon_path) if ResourceLoader.exists(summon_path) else null
		var summon_name: String="%s %d/%d" % [companion.display_title(),companion.attack,companion.health] if companion!=null else GameLocale.text("an ally")
		if title in ["Nadir, the Buried King", "Nadir, the Undying Sovereign"]:
			var guard_cost: int = 3 if turn_summon_key == "tomb_guard" else 2
			entries.append({"name":GameLocale.text("Raise Guard: ")+summon_name,"badge":"TurnSummon","value":1,"cost":guard_cost,"icon":"reanimate-icon","description":GameLocale.text("At the start of your turn (from turn 2 on), spend %d mana to summon %s if space and mana permit.") % [guard_cost, summon_name]})
		else:
			entries.append({"name":GameLocale.text("Reanimate: ")+summon_name,"badge":"TurnSummon","value":1,"icon":"reanimate-icon","description":GameLocale.text("At the start of your turn, summon %s if space permits. It enters exhausted unless it has Charge. Costs no mana or cards from hand.") % summon_name})
	if pack>0:entries.append({"name":GameLocale.text("Pack %d") % pack,"badge":"Pack","value":pack,"icon":"pack-icon","description":GameLocale.text("When another allied Beast enters play, gains +%d attack until end of turn. Stacks.") % pack})
	if reach:entries.append({"name":GameLocale.text("Reach"),"badge":"Reach","icon":"reach-icon","description":GameLocale.text("Flying attackers must attack a defender with Reach. Gains +1 attack against Flying and bypasses its damage reduction while attacking.")})
	if crypt_raider:entries.append({"name":GameLocale.text("Cryptbreaker +3"),"badge":"CryptRaider","value":3,"icon":"forge-icon","description":GameLocale.text("Gains +3 attack when attacking or counter-attacking Undead or Artifacts.")})
	if monster_slayer:entries.append({"name":GameLocale.text("Monster Slayer +1"),"badge":"MonsterSlayer","value":1,"icon":"forge-icon","description":GameLocale.text("Gains +1 attack when attacking or counter-attacking Monsters.")})
	if spell_immune:entries.append({"name":GameLocale.text("Immune to magic"),"badge":"MagicImmunity","icon":"antimagic-icon","description":GameLocale.text("Immune to all spells, including allied ones, and to magic and necrotic damage.")})
	if poison_immune:entries.append({"name":GameLocale.text("Immune to Poison"),"badge":"PoisonImmunity","icon":"poison-icon","description":GameLocale.text("Cannot be Poisoned.")})
	if root_power:entries.append({"name":GameLocale.text("Entangle"),"badge":"Roots","icon":"growth-icon","cost":1,"tap":true,"description":GameLocale.text("Pay 1 mana and exhaust: An enemy creature cannot attack during its next turn.")})
	if necrotic_damage>0:
		entries.append({"name":GameLocale.text("Necrotic Shot %d") % (necrotic_damage+magic_bonus),"badge":"Necrotic","value":necrotic_damage+magic_bonus,"cost":magic_cost,"tap":true,"icon":"necrotic-icon","description":GameLocale.text("Pay %d mana and exhaust: Deal %d necrotic damage to an enemy creature, enemy castle or allied Undead. Restores Undead and ignores Armor and counterattacks. Antimagic protects against damage.") % [magic_cost,necrotic_damage+magic_bonus]})
	if flying:
		entries.append({"name": GameLocale.text("Flying"),"icon":"flying-icon","badge":"Flying", "description": GameLocale.text("When defending, takes 1 less physical damage from attacks, except from creatures with Reach or Flying. Counter-attacks and magic damage are not reduced. Its attacks ignore Block; attacking a blocker consumes one charge.")})
	if magic_damage > 0 and magic_splash>0:
		entries.append({"name":GameLocale.text("Burning Hands %d") % (magic_damage+magic_bonus),"badge":"Arcane","value":magic_damage+magic_bonus,"cost":magic_cost,"tap":true,"icon":"flame-icon","description":GameLocale.text("Pay %d mana and exhaust: Deal %d magic damage to an enemy creature and %d to each adjacent creature. Cannot hit castles. Ignores Armor, Block and counterattacks. Amplify increases each hit.") % [magic_cost,magic_damage+magic_bonus,magic_splash+magic_bonus]})
	elif magic_damage > 0 and arrow_shot:
		entries.append({"name": GameLocale.text("Longshot %d") % magic_damage,"badge":"ArrowShot","value":magic_damage, "cost": magic_cost, "tap": true, "icon": "arrow-shot-icon", "description": GameLocale.text("Pay %d mana and exhaust: Shoot an arrow dealing %d physical damage to an enemy creature or castle. Ignores Block and counterattacks. Armor reduces this damage.") % [magic_cost, magic_damage]})
	elif magic_damage > 0 and call_lightning:
		entries.append({"name": GameLocale.text("Call Lightning %d") % (magic_damage+magic_bonus),"badge":"Arcane","value":magic_damage+magic_bonus, "cost": magic_cost, "tap": true, "icon": "lightning-icon", "description": GameLocale.text("Pay %d mana and exhaust: Call down lightning to deal %d magic damage to an enemy creature. Cannot hit castles. Ignores Armor, Block and counterattacks.") % [magic_cost, magic_damage+magic_bonus]})
	elif magic_damage > 0:
		entries.append({"name": GameLocale.text("Arcane Shot %d") % (magic_damage+magic_bonus),"badge":"Arcane","value":magic_damage+magic_bonus, "cost": magic_cost, "tap": true, "icon": "arcane-icon", "description": GameLocale.text("Pay %d mana and exhaust: Deal %d magic damage to an enemy creature or castle. Ignores Armor, Block and counterattacks.") % [magic_cost, magic_damage+magic_bonus]})
	if spores>0:
		entries.append({"name":GameLocale.text("Spores %d") % spores,"icon":"spores-icon","badge":"Spores","value":spores,"description":GameLocale.text("At the start of your turn, all other allied Monsters and Beasts in play gain +%d current and maximum health. Each creature receives the bonus once per source. Stacks independently of Heal and Cultivate.") % spores})
	if regeneration>0:
		entries.append({"name":GameLocale.text("Regeneration %d") % regeneration,"icon":"regeneration-icon","badge":"Regeneration","value":regeneration,"description":GameLocale.text("At the end of your turn, after Poison, restores %d health up to maximum.") % regeneration})
	if resonance > 0:
		entries.append({"name":GameLocale.text("Resonance %d") % resonance,"icon":"resonance-icon","badge":"Resonance","value":resonance,"description":GameLocale.text("When you cast a spell or use an ability that deals magic or necrotic damage, gain +%d/+%d until the start of your next turn. Bonuses stack and expire together, leaving at least 1 current health. Triggers once per action, even if the damage is negated.") % [resonance,resonance]})
	if rural_pride > 0:
		entries.append({"name":GameLocale.text("Pride %d") % rural_pride,"icon":"pride-icon","badge":"Pride","value":rural_pride,"description":GameLocale.text("At the start of your turn, if every allied creature in play is from Village, permanently gain +%d attack.") % rural_pride})
	if growth > 0:
		entries.append({"name": GameLocale.text("Cultivate %d") % growth,"icon":"growth-icon","badge":"Growth","value":growth, "description": GameLocale.text("At the start of your turn, gain +%d current and maximum health.") % growth})
	if devotion > 0:
		entries.append({"name":GameLocale.text("Devotion %d") % devotion,"icon":"devotion-icon","badge":"Devotion","value":devotion,"description":GameLocale.text("When your Heal restores an ally\'s health or damages an Undead, permanently gain +%d/+%d. Also applies to healing your castle. Triggers once per affected target if damage or healing occurs.") % [devotion,devotion]})
	if harvest > 0:
		entries.append({"name":GameLocale.text("Harvest %d") % harvest,"icon":"harvest-icon","badge":"Harvest","value":harvest,"description":GameLocale.text("Whenever an ally triggers Cultivate, permanently gain +%d/+%d. Triggers once regardless of the Cultivate value. Includes its own Cultivate if it gains it.") % [harvest,harvest]})
	if commerce > 0:
		entries.append({"name":GameLocale.text("Trade %d") % commerce,"icon":"commerce-icon","badge":"Commerce","value":commerce,"description":GameLocale.text("Whenever an ally triggers Cultivate, gain %d temporary mana this turn. Triggers once per activation. Temporary mana is spent first and expires at end of turn.") % commerce})
	if heal_amount > 0:
		entries.append({"name": GameLocale.text("Heal %d") % heal_amount,"badge":"Heal","value":heal_amount, "cost": heal_cost, "tap": true, "icon": "heal-icon", "description": GameLocale.text("Pay %d mana and exhaust: Heal an ally or your castle for %d. Removes Poison from living creatures. Deals that much magic damage to Undead on either side, ignoring Armor. Antimagic can negate it.") % [heal_cost, heal_amount]})
	if quick_heal_amount>0:
		entries.append({"name":GameLocale.text("Quick Heal %d") % quick_heal_amount,"badge":"QuickHeal","value":quick_heal_amount,"cost":quick_heal_cost,"icon":"heal-icon","description":GameLocale.text("Once per turn, pay %d mana to heal a creature for %d life without exhausting. Creatures only: cannot target castles. Removes Poison and Bleeding from living allies; deals magic damage to Undead on either side.") % [quick_heal_cost,quick_heal_amount]})
	if loot > 0:
		entries.append({"name":GameLocale.text("Pickpocket %d") % loot,"badge":"Loot","value":loot,"icon":"draw-icon","description":GameLocale.text("Draw %d card(s) when attacking the enemy castle.") % loot})
	if dragon_breaths:
		entries.append({"name":GameLocale.text("Poison Breath 2"),"cost":4,"tap":true,"icon":"poison-icon","description":GameLocale.text("Pay 4 mana and exhaust: apply Poison 2 to up to three consecutive enemy creatures. Requires being ready and not having attacked this turn. Cannot attack after breathing.")})
		entries.append({"name":GameLocale.text("Acid Breath 3"),"cost":5,"tap":true,"icon":"arcane-icon","description":GameLocale.text("Pay 5 mana and exhaust: deal 3 magic damage to up to three consecutive enemy creatures, or 6 to the castle. Requires being ready and not having attacked this turn. Cannot attack after breathing.")})
	if envenom > 0:
		entries.append({"name":GameLocale.text("Envenom %d") % envenom,"badge":"Envenom","value":envenom,"icon":"envenom-icon","description":GameLocale.text("Physical attacks and counterattacks apply %d Poison, even if Armor absorbs the damage. The target loses health at end of turn and the effect ends. Artifacts and Undead are immune.") % envenom})
	if bleed > 0:
		entries.append({"name":GameLocale.text("Bleed %d") % bleed,"badge":"Bleed","value":bleed,"icon":"bleed-icon","description":GameLocale.text("Attacks and counterattacks apply %d Bleeding to the opposing creature. Stacks. That creature loses that much health after acting, ignoring Armor. Lasts until the end of its owner\'s turn.") % bleed})
	if received_aura_attack>0:
		entries.append({"name":GameLocale.text("Aura bonus"),"icon":"aura-icon","badge":"AuraBonus","value":"+%d" % received_aura_attack,"runtime":true,"description":GameLocale.text("Gains +%d attack from allied Auras. The bonus ends when their sources leave play.") % received_aura_attack})
	if poison_stacks > 0:
		var duration: String=GameLocale.text("Poison %d persists until removed by Heal.") % persistent_poison if persistent_poison>0 else GameLocale.text("The Poison then expires. Heal removes it before damage is dealt.")
		entries.append({"name":GameLocale.text("Poisoned %d") % poison_stacks,"badge":"Poison","value":poison_stacks,"icon":"poison-icon","runtime":true,"description":GameLocale.text("At the end of your turn, lose %d health, ignoring Armor. %s") % [poison_stacks,duration]})
	if entries.is_empty() and not ability_text.is_empty():
		entries.append({"name": GameLocale.text("Ability"), "description": GameLocale.text(ability_text)})
	if not entries.is_empty():
		if not ability_name_override.is_empty():
			entries[0].name = ability_name_override
		if not ability_help_override.is_empty():
			entries[0].description = ability_help_override
	if legendary:entries.append({"name":GameLocale.text("Legendary"),"description":GameLocale.text("Only one copy of this card is allowed in your deck."),"runtime":true})
	return entries

func entry_bonus_description() -> String:
	var bonuses: PackedStringArray=[]
	if entry_attack!=0:bonuses.append(GameLocale.text("+%d attack") % entry_attack)
	if entry_health!=0:bonuses.append(GameLocale.text("+%d health") % entry_health)
	return GameLocale.text(" and ").join(bonuses)

func entry_needs_target() -> bool:
	return entry_effect in [EntryEffect.BUFF_ALLY,EntryEffect.ARMOR_ALLY,EntryEffect.POISON_ENEMY,EntryEffect.BUFF_MONSTER_UNDEAD,EntryEffect.GRANT_ROGUE_CHOICE,EntryEffect.GRANT_SMITH_CHOICE,EntryEffect.WHIP_ALLY,EntryEffect.DAMAGE_ENEMY,EntryEffect.TRANSFORM_INTO_ZOMBIES,EntryEffect.RETURN_CREATURE,EntryEffect.DAMAGE_CREATURE]

func entry_summary() -> String:
	match entry_effect:
		EntryEffect.BUFF_ALLY:
			if entry_health_village_only:return GameLocale.text("+%d attack (+%d/+%d if Village)") % [entry_attack,entry_attack,entry_health]
			if entry_undead_permanent:return GameLocale.text("+%d attack this turn\n(+%d/+%d if Undead)") % [entry_attack,entry_attack,entry_health]
			var target: String=GameLocale.text("allied Human") if entry_human_only else GameLocale.text("ally")
			if entry_attack==0:return GameLocale.text("+%d health to an %s") % [entry_health,target]
			if entry_health==0:return GameLocale.text("+%d attack to an %s") % [entry_attack,target]
			return "+%d/+%d %s" % [entry_attack,entry_health,target]
		EntryEffect.DAMAGE_ENEMY:return GameLocale.text("%d physical damage to an enemy") % entry_value
		EntryEffect.DAMAGE_CREATURE:return GameLocale.text("%d physical damage to another creature") % entry_value
		EntryEffect.DISCOVER_SPELL:return GameLocale.text("Discover an Arcane spell")
		EntryEffect.DESTROY_OUTSIDER_AND_STRONGEST:return GameLocale.text("Destroy a random non-Village ally\nand the enemy with highest attack")
		EntryEffect.TRANSFORM_INTO_ZOMBIES:return GameLocale.text("Chosen enemy and random ally\nbecome 2/2 Zombies")
		EntryEffect.RETURN_CREATURE:return GameLocale.text("Return another ally\nto your hand")
		EntryEffect.WHIP_ALLY:return GameLocale.text("Give another ally +%d attack and deal %d damage to it") % [entry_attack,entry_value]
		EntryEffect.HEAL_ALLIES:return GameLocale.text("Heal all allies for %d") % entry_value
		EntryEffect.HEAL_ALLIES_AND_DAMAGE_ENEMIES:return GameLocale.text("%d radiant damage to enemies,\nHeal %d to allies and your castle") % [entry_secondary,entry_value]
		EntryEffect.BUFF_OTHER_ALLIES:return GameLocale.text("Give other allies +%d health") % entry_health if entry_attack==0 else GameLocale.text("Give other allies +%d/+%d") % [entry_attack,entry_health]
		EntryEffect.GRANT_ROGUE_CHOICE:return GameLocale.text("Give an ally Pickpocket %d or Envenom %d") % [entry_value,entry_secondary]
		EntryEffect.GRANT_SMITH_CHOICE:return GameLocale.text("Give an ally +%d attack or +%d Armor") % [entry_value,entry_secondary]
		EntryEffect.PAY_MANA_OR_DISCARD_SPELL:return GameLocale.text("1 mana or discard 1 spell")
		EntryEffect.ARMOR_ALLY:return GameLocale.text("Give an ally +%d Armor") % entry_value
		EntryEffect.BUFF_MONSTER_UNDEAD:return GameLocale.text("Give an allied Monster or Undead +%d/+%d") % [entry_attack,entry_health]
		EntryEffect.SUMMON:
			var summon_path: String="res://cards/%s.tres" % entry_summon_key
			var companion: CardData=load(summon_path) if ResourceLoader.exists(summon_path) else null
			if companion==null:return GameLocale.text("Summon an ally")
			var display: String=companion.display_title().split(",")[0] if companion.legendary else companion.display_title()
			return GameLocale.text("Summon %s %d/%d") % [display,companion.attack,companion.health]
		EntryEffect.SUMMON_AFTER_HUMAN_DEATH:return GameLocale.text("Summon a 3/2 Ghoul if a Human died")
		EntryEffect.POISON_ENEMY:return GameLocale.text("Poison %d to an enemy") % entry_value
		EntryEffect.POISON_ALL_ENEMIES:return GameLocale.text("Poison %d to all enemies") % entry_value
	return ""

func entry_prompt() -> String:
	if entry_effect==EntryEffect.RETURN_CREATURE:
		return GameLocale.text("Choose another ally to return to your hand.")
	if entry_effect==EntryEffect.DAMAGE_CREATURE:
		return GameLocale.text("Choose another creature to deal %d physical damage to.") % entry_value
	if entry_effect==EntryEffect.TRANSFORM_INTO_ZOMBIES:
		return GameLocale.text("Call: Choose a non-Undead enemy to turn into a 2/2 Zombie.")
	if entry_effect==EntryEffect.BUFF_ALLY and entry_health_village_only:
		return GameLocale.text("Choose another ally for the Call.")
	if entry_effect==EntryEffect.BUFF_ALLY and entry_human_only:
		return GameLocale.text("Call: Choose another allied Human to gain +%d/+%d.") % [entry_attack,entry_health]
	if entry_effect==EntryEffect.WHIP_ALLY:
		return GameLocale.text("Call: Choose another ally to gain +%d attack and take %d physical damage.") % [entry_attack,entry_value]
	if entry_effect==EntryEffect.GRANT_SMITH_CHOICE:
		return GameLocale.text("Call: Choose another ally, then choose +%d attack or +%d Armor.") % [entry_value,entry_secondary]
	if entry_effect==EntryEffect.GRANT_ROGUE_CHOICE:
		return GameLocale.text("Call: Choose another ally, then choose Pickpocket %d or Envenom %d.") % [entry_value,entry_secondary]
	if entry_effect==EntryEffect.DAMAGE_ENEMY:
		return GameLocale.text("Call: Choose an enemy creature to take %d physical damage.") % entry_value
	if entry_effect==EntryEffect.POISON_ENEMY:
		return GameLocale.text("Call: Choose an enemy creature to receive %s.") % entry_summary()
	return GameLocale.text("Call: Choose another ally to receive %s before summoning.") % entry_summary()

func aura_summary() -> String:
	if aura_effect==AuraEffect.ATTACK and aura_targets==AuraTargets.ALLIED_UNDEAD:return GameLocale.text("Allied Undead: +%d attack") % aura_value
	if aura_effect==AuraEffect.ATTACK and aura_targets==AuraTargets.ALLIED_WASTES:return GameLocale.text("%s: +%d attack") % [GameLocale.text("Wastes") if aura_includes_self else GameLocale.text("Other Wastes allies"),aura_value]
	match aura_effect:
		AuraEffect.ATTACK:return GameLocale.text("%s: +%d attack") % [(GameLocale.text("Other Beasts") if creature_type==CreatureType.BEAST and not aura_includes_self else GameLocale.text("Beasts")) if aura_targets==AuraTargets.ALLIED_BEASTS else (GameLocale.text("Village") if aura_targets==AuraTargets.ALLIED_VILLAGERS else (GameLocale.text("Allies") if aura_includes_self else GameLocale.text("Other allies"))),aura_value]
	return ""
