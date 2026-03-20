extends SceneTree

func _init() -> void:
	var packed_scene: PackedScene = load("res://scenes/Main.tscn")
	var scene: Node = packed_scene.instantiate()
	root.add_child(scene)
	await process_frame
	await process_frame

	var gm = scene.get_node_or_null("GameManager")
	if gm == null:
		push_error("verify: missing GameManager")
		quit(1)
		return

	var player_hand = gm.player_hand
	var board_root = gm.player_board
	var container = gm._get_board_container("player")
	print("verify: hand=", player_hand)
	print("verify: board_root=", board_root)
	print("verify: board_container=", container)
	print("verify: hand_count=", player_hand.get_child_count() if player_hand else -1)
	if board_root:
		print("verify: board_root children=", board_root.get_child_count())
		for child in board_root.get_children():
			print("verify: board child=", child.name, " class=", child.get_class())

	if player_hand == null or player_hand.get_child_count() == 0:
		push_error("verify: no starting hand cards")
		quit(2)
		return

	var minion_card = null
	for child in player_hand.get_children():
		if child.card_type == "minion":
			minion_card = child
			break
	if minion_card == null:
		push_error("verify: no minion in starting hand")
		quit(4)
		return
	print("verify: target_card=", minion_card.card_name, " type=", minion_card.card_type, " cost=", minion_card.cost)
	var result = gm.play_hand_minion(minion_card)
	print("verify: result=", result)
	print("verify: board_count=", gm.get_board_cards("player").size())
	quit(0 if result else 3)
