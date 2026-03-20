extends SceneTree

const OUTPUT_PATH := "user://fast_play_layout_capture.png"

func _initialize() -> void:
	var main_scene: PackedScene = load("res://scenes/Main.tscn")
	if main_scene == null:
		push_error("capture_fast_play_layout: failed to load Main.tscn")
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
	var gm := scene.get_node_or_null("GameManager")
	var hand := scene.get_node_or_null("MainLayout/PlayerHand/MarginContainer/HBoxContainer")
	if gm == null or hand == null:
		push_error("capture_fast_play_layout: missing scene nodes")
		quit(1)
		return
	await create_timer(0.8).timeout
	await gm.draw_cards(1)
	await create_timer(0.04).timeout
	var chosen: Card = null
	for child in hand.get_children():
		if child is Card and child.card_type == "minion":
			chosen = child
			break
	if chosen == null:
		push_error("capture_fast_play_layout: no minion found in hand")
		quit(1)
		return
	gm.play_hand_minion(chosen)
	await create_timer(0.45).timeout
	var image := root.get_texture().get_image()
	if image == null:
		push_error("capture_fast_play_layout: failed to capture viewport image")
		quit(1)
		return
	image.save_png(ProjectSettings.globalize_path(OUTPUT_PATH))
	print("capture_fast_play_layout saved to %s" % ProjectSettings.globalize_path(OUTPUT_PATH))
	quit()
