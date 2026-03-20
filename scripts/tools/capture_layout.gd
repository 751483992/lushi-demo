extends SceneTree

const OUTPUT_PATH := "user://layout_capture.png"

func _initialize() -> void:
	var main_scene: PackedScene = load("res://scenes/Main.tscn")
	if main_scene == null:
		push_error("capture_layout: failed to load Main.tscn")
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
	if gm:
		await create_timer(0.8).timeout
		var hand := scene.get_node_or_null("MainLayout/PlayerHand/MarginContainer/HBoxContainer")
		if hand:
			var played := 0
			for child in hand.get_children():
				if played >= 2:
					break
				if child is Card and child.card_type == "minion":
					if gm.play_hand_minion(child):
						played += 1
						await create_timer(0.35).timeout
	await create_timer(1.2).timeout
	var image := root.get_texture().get_image()
	if image == null:
		push_error("capture_layout: failed to capture viewport image")
		quit(1)
		return
	image.save_png(ProjectSettings.globalize_path(OUTPUT_PATH))
	print("capture_layout saved to %s" % ProjectSettings.globalize_path(OUTPUT_PATH))
	quit()
