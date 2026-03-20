extends SceneTree

const OUTPUT_PATH := "user://frostbolt_capture.png"

func _initialize() -> void:
	var main_scene: PackedScene = load("res://scenes/Main.tscn")
	if main_scene == null:
		push_error("capture_frostbolt: failed to load Main.tscn")
		quit(1)
		return
	var scene := main_scene.instantiate()
	root.add_child(scene)
	var intro := scene.get_node_or_null("UI/OpeningIntro")
	if intro:
		intro.queue_free()
	await process_frame
	await process_frame
	await process_frame
	await create_timer(0.8).timeout
	var gm := scene.get_node_or_null("GameManager")
	var hand := scene.get_node_or_null("MainLayout/PlayerHand/MarginContainer/HBoxContainer")
	if gm == null or hand == null:
		push_error("capture_frostbolt: missing scene nodes")
		quit(1)
		return
	var frostbolt: Card = null
	for child in hand.get_children():
		if child is Card and child.card_id == "frostbolt":
			frostbolt = child
			break
	if frostbolt == null:
		push_error("capture_frostbolt: frostbolt not found in hand")
		quit(1)
		return
	var target := gm.get_node_or_null("../MainLayout/EnemyBoard/MarginContainer/HBoxContainer/0")
	if target == null:
		var enemy_board = gm.get_board_cards("enemy")
		if not enemy_board.is_empty():
			target = enemy_board[0]
	if target == null:
		push_error("capture_frostbolt: enemy target not found")
		quit(1)
		return
	gm._cast_spell_from_hand(frostbolt, target)
	await create_timer(0.9).timeout
	var image := root.get_texture().get_image()
	if image == null:
		push_error("capture_frostbolt: failed to capture viewport image")
		quit(1)
		return
	image.save_png(ProjectSettings.globalize_path(OUTPUT_PATH))
	print("capture_frostbolt saved to %s" % ProjectSettings.globalize_path(OUTPUT_PATH))
	quit()
