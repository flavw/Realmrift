extends SceneTree

func _initialize() -> void:
	call_deferred("verify")

func verify() -> void:
	var main = load("res://main.tscn").instantiate()
	main.enable_opening = false
	root.add_child(main)
	await process_frame
	await process_frame
	var player_mana: Control = main.find_child("PlayerMana", true, false)
	var mana_bar: Control = player_mana.get_node("ManaBar")
	var mana_art: TextureRect = mana_bar.get_node("ManaBarArtwork")
	var mana_gems: GridContainer = mana_bar.get_node("ManaGems")
	var mana_amount: Label = player_mana.get_node("ManaAmount")
	var counts: Control = main.find_child("PlayerCardCounts", true, false)
	assert(mana_gems != null and mana_gems.columns == 5 and mana_gems.get_child_count() == 10)
	assert(mana_art != null and mana_art.texture != null and mana_bar.size.y >= 94)
	assert(mana_amount.get_global_rect().end.y <= mana_bar.get_global_rect().position.y)
	assert(counts.get_global_rect().end.y <= mana_amount.get_global_rect().position.y)
	assert(main.find_child("EnemyHudBackdrop", true, false) != null)
	assert(main.find_child("CastleLifePlate", true, false) != null)
	assert(main.find_child("PlayerCardCountsPlate", true, false) != null)

	# 4 base available + 1 temporary (= 5 total mana), 6 max_mana => 2 spent, 3 locked
	main.duel.players[0].max_mana = 6
	main.duel.players[0].mana = 5
	main.duel.players[0].temporary_mana = 1
	main.duel.players[0].hand = ["sentinel"]
	main.redraw()
	await process_frame
	await process_frame

	player_mana = main.find_child("PlayerMana", true, false)
	mana_gems = player_mana.get_node("ManaBar/ManaGems")
	# Expected gem states: 0..3 available (2), 4..5 spent (1), 6 temporary (3), 7..9 locked (0)
	var expected_states: Array[int] = [2, 2, 2, 2, 1, 1, 3, 0, 0, 0]
	for i in range(10):
		var gem: TextureRect = mana_gems.get_node("ManaGem%d" % i)
		var socket: Control = gem.get_node("ManaSocket")
		var ring: Control = gem.get_node("ManaSpendRing")
		assert(socket != null and int(socket.get("state")) == expected_states[i])
		assert(ring != null and not ring.visible and not ring.is_processing())

	main.update_mana_cost_preview(3)
	await process_frame
	var lit_indices: Array[int] = []
	for i in range(10):
		var ring: Control = mana_gems.get_node("ManaGem%d/ManaSpendRing" % i)
		if ring.visible:
			lit_indices.append(i)
			assert(ring.is_processing())
	assert(lit_indices == [2, 3, 6])

	main.update_mana_cost_preview(-1)
	await process_frame
	for i in range(10):
		var ring: Control = mana_gems.get_node("ManaGem%d/ManaSpendRing" % i)
		assert(not ring.visible and not ring.is_processing())

	main.open_combat_menu()
	await process_frame
	assert(is_instance_valid(main.combat_menu_layer))
	main.close_combat_menu()

	var options = load("res://scripts/options_dialog.gd").new()
	root.add_child(options)
	await process_frame
	options.queue_free()

	var mulligan = load("res://scripts/mulligan_view.gd").new()
	mulligan.configure(main.duel)
	root.add_child(mulligan)
	await process_frame
	assert(mulligan.find_child("ConfirmMulligan", true, false) != null)
	mulligan.queue_free()

	var overlay = load("res://scripts/result_overlay.gd").new()
	overlay.configure(0, "Alvorada", 16)
	root.add_child(overlay)
	await process_frame
	assert(overlay.find_child("ResultTitle", true, false) != null and overlay.find_child("ReplayButton", true, false) != null)
	overlay.queue_free()

	main.queue_free()
	await process_frame
	await process_frame
	print("OK: barra de mana 5x2 com engastes por estado, anel animado de custo sob demanda, HUD e menus validados")
	quit()
