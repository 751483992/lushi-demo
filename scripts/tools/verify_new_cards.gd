extends SceneTree

const TEST_MINIONS := [
	"frostwolf_grunt",
	"wolfrider",
	"dalaran_mage",
	"stormwind_knight",
	"oasis_snapjaw"
]

func _init() -> void:
	var packed_scene: PackedScene = load("res://scenes/Main.tscn")
	var scene: Node = packed_scene.instantiate()
	root.add_child(scene)
	await process_frame
	await process_frame

	var gm = scene.get_node("GameManager")
	for card_id in TEST_MINIONS:
		gm._reset_battlefield_state()
		gm.current_turn = "player"
		gm.current_max_mana = 10
		gm.current_mana = 10
		gm._add_card_to_player_hand(card_id)
		await process_frame
		var hand_card = null
		for child in gm.player_hand.get_children():
			if child.card_id == card_id:
				hand_card = child
				break
		if hand_card == null:
			push_error("verify_new_cards: missing hand card %s" % card_id)
			quit(2)
			return
		var result: bool = gm.play_hand_minion(hand_card)
		var board_cards = gm.get_board_cards("player")
		print("verify_new_cards:", card_id, " result=", result, " board_count=", board_cards.size())
		if not result:
			quit(3)
			return
		var placed = board_cards[0]
		print("verify_new_cards:", card_id, " can_attack=", placed.can_attack, " summoning_sick=", placed.summoning_sick)
	quit(0)
