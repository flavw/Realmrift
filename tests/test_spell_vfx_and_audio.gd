extends SceneTree

const Match = preload("res://scripts/match.gd")
const SpellVfx = preload("res://scripts/spell_vfx.gd")
const StatusVfx = preload("res://scripts/status_vfx.gd")

func _initialize() -> void:
	call_deferred("verify")

func fixture():
	var m = Match.new()
	for p in m.players:
		p.board = []
		p.hand = []
		p.mana = 10
	m.draw_events.clear()
	return m

func verify() -> void:
	var main = load("res://main.tscn").instantiate()
	main.enable_opening = false
	root.add_child(main)
	await process_frame

	# 1. Verify every card artwork uses compact .webp and loads cleanly
	for card_key in Match.CARD_DATA:
		var cd: CardData = Match.CARD_DATA[card_key]
		assert(cd.artwork is Texture2D and cd.artwork.get_width() > 0, "Missing art: " + card_key)
		assert(cd.artwork.resource_path.ends_with(".webp"), "Expected .webp art for " + card_key + ": " + cd.artwork.resource_path)
	for ui_webp in ["adventure-wastes-map", "adventure-wastes-healer", "adventure-wastes-merchant", "adventure-wastes-opening"]:
		var tex = load("res://assets/ui/" + ui_webp + ".webp")
		assert(tex is Texture2D and tex.get_width() > 0, "Missing UI webp: " + ui_webp)

	# 2. Verify complete 30-cue Ogg sound bank + WAV cues
	var expected_ogg := [
		"summon", "attack", "death", "magic", "victory", "castle", "block", "heal",
		"poison_apply", "poison_tick", "fury", "draw", "devotion", "regeneration",
		"poison_throw", "buff", "resonance", "fire", "astral", "lightning",
		"fireball", "sandstorm", "necrotic", "roots", "holy_beam", "shadow",
		"fortify", "roar", "antimagic", "acid"
	]
	for key in expected_ogg:
		assert(main.sounds.has(key), "Missing sound: " + key)
		assert(main.sounds[key].stream is AudioStreamOggVorbis, "Expected Ogg stream for: " + key)
		assert(main.sounds[key].stream.get_length() > 0.10, "Too short sound: " + key)
	assert(main.sounds.has("trap_arrow") and main.sounds["trap_arrow"].stream != null)

	# 2. Verify lightweight additive material (shaderless BLEND_MODE_ADD for 60fps iGPU batching)
	var vfx_a := SpellVfx.new()
	var vfx_b := StatusVfx.new()
	assert(vfx_a._glow.material is CanvasItemMaterial and vfx_a._glow.material.blend_mode == CanvasItemMaterial.BLEND_MODE_ADD)
	assert(vfx_b._glow.material is CanvasItemMaterial and vfx_b._glow.material.blend_mode == CanvasItemMaterial.BLEND_MODE_ADD)
	vfx_a.free()
	vfx_b.free()

	# 3. Conductive Bolt overcharge on Armored enemy + Lightning cue
	main.duel = fixture()
	var armored = main.duel.spawn_unit(1, "iron_recruit")
	armored.health = 10
	armored.max_health = 10
	armored.armor = 2
	main.duel.players[0].hand = ["conductive_bolt"]
	main.redraw()
	await process_frame
	await process_frame
	var snap: Array = main.field_nodes.duplicate()
	assert(main.duel.cast(0, 0, 1, 0) and main.duel.last_action.get("conductive_boosted", false))
	await main.animate_action(main.duel.last_action, snap)
	assert(main.sound_counts.get("lightning", 0) == 1)

	# 4. Astral Flame blocked by Antimagic triggers Astral + Antimagic Ward shatter
	main.duel = fixture()
	main.duel.spawn_unit(1, "antimagic_guardian")
	main.duel.players[0].hand = ["astral_flame"]
	main.redraw()
	await process_frame
	await process_frame
	snap = main.field_nodes.duplicate()
	assert(main.duel.cast(0, 0, 1, 0) and main.duel.last_action.get("antimagic_blocked", false))
	await main.animate_action(main.duel.last_action, snap)
	assert(main.sound_counts.get("astral", 0) == 1 and main.sound_counts.get("antimagic", 0) == 1)

	# 5. Creature Raízes Enredantes uses roots sound/VFX instead of Magic Missile
	main.duel = fixture()
	var druid = main.duel.spawn_unit(0, "wild_roots_druid")
	druid.ready = true
	main.duel.spawn_unit(1, "wolf")
	main.redraw()
	await process_frame
	await process_frame
	snap = main.field_nodes.duplicate()
	var magic_before: int = main.sound_counts.get("magic", 0)
	assert(main.duel.act(0, 0, 0, true) and main.duel.last_action.get("root_power", false))
	await main.animate_action(main.duel.last_action, snap)
	assert(main.sound_counts.get("roots", 0) == 1 and main.sound_counts.get("magic", 0) == magic_before)

	# 6. Sandstorm, Sepulchral Tide, Shadow Step, Fortify, Magic Missiles & Holy Beam vs Undead
	main.duel = fixture()
	var ally = main.duel.spawn_unit(0, "squire")
	ally.health = 10
	ally.max_health = 10
	var undead = main.duel.spawn_unit(1, "crypt_zombie")
	undead.health = 12
	undead.max_health = 12
	main.duel.players[0].hand = ["wastes_sandstorm", "sepulchral_tide", "shadow_step", "iron_stance", "restoring_light", "magic_missiles"]
	main.duel.players[0].mana = 40
	for step_cast in [
		[0, -1, "sandstorm"],
		[0, -1, "necrotic"],
		[0, 0, "shadow"],
		[0, 0, "fortify"],
		[1, 0, "holy_beam"]
	]:
		main.redraw()
		await process_frame
		await process_frame
		snap = main.field_nodes.duplicate()
		assert(main.duel.cast(0, 0, step_cast[0], step_cast[1]))
		await main.animate_action(main.duel.last_action, snap)
		assert(main.sound_counts.get(step_cast[2], 0) >= 1, "Expected cue: " + step_cast[2])

	main.redraw()
	await process_frame
	await process_frame
	snap = main.field_nodes.duplicate()
	var magic_count_before: int = main.sound_counts.get("magic", 0)
	assert(main.duel.cast_multiple(0, 0, [{"side": 1, "index": 0}, {"side": 1, "index": -1}]))
	await main.animate_action(main.duel.last_action, snap)
	assert(main.sound_counts.get("magic", 0) == magic_count_before + 2)

	assert(ally.health > 0)
	for player in main.sounds.values():
		player.stop()
		player.stream = null
	await create_timer(0.1).timeout
	main.queue_free()
	await process_frame
	await process_frame
	print("OK: 30 sons Ogg + trap_arrow, additive material unico (60fps iGPU), VFX e audio de todas as escolas de magia e Antimagia.")
	quit()
