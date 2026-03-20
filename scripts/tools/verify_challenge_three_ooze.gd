extends SceneTree

func _init() -> void:
	var packed_scene: PackedScene = load("res://scenes/Main.tscn")
	var scene: Node = packed_scene.instantiate()
	root.add_child(scene)
	await process_frame
	await process_frame

	var gm = scene.get_node("GameManager")
	gm._start_challenge(2)
	await process_frame

	var ooze = null
	for child in gm.player_hand.get_children():
		if child.card_id == "acidic_swamp_ooze":
			ooze = child
			break

	print("verify_ch3: mana=", gm.current_mana, "/", gm.current_max_mana)
	print("verify_ch3: board_count_before=", gm.get_board_cards("player").size())
	print("verify_ch3: ooze=", ooze)
	if ooze:
		print("verify_ch3: ooze_cost=", ooze.cost, " type=", ooze.card_type)
	var result: bool = gm.play_hand_minion(ooze)
	print("verify_ch3: result=", result)
	print("verify_ch3: board_count_after=", gm.get_board_cards("player").size())
	quit(0 if result else 3)
