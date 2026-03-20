extends SceneTree

const OUTPUT_PATH := "user://flamestrike_capture.png"

func _initialize() -> void:
	var main_scene: PackedScene = load("res://scenes/Main.tscn")
	if main_scene == null:
		push_error("capture_flamestrike: failed to load Main.tscn")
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
		push_error("capture_flamestrike: missing scene nodes")
		quit(1)
		return
	gm.current_mana = 10
	gm.current_max_mana = 10
	gm.update_ui()
	var flamestrike: Card = null
	for child in hand.get_children():
		if child is Card and child.card_id == "flamestrike":
			flamestrike = child
			break
	if flamestrike == null:
		var card_data = gm.card_library.get("flamestrike", {})
		if card_data.is_empty():
			push_error("capture_flamestrike: flamestrike data not found in library")
			quit(1)
			return
		flamestrike = gm._create_card(card_data.duplicate(true))
		if flamestrike == null:
			push_error("capture_flamestrike: failed to create flamestrike card")
			quit(1)
			return
		hand.add_child(flamestrike)
		hand.queue_sort()
		await process_frame
		await process_frame
	gm._cast_spell_from_hand(flamestrike, null)
	await create_timer(0.9).timeout
	var image := root.get_texture().get_image()
	if image == null:
		push_error("capture_flamestrike: failed to capture viewport image")
		quit(1)
		return
	image.save_png(ProjectSettings.globalize_path(OUTPUT_PATH))
	print("capture_flamestrike saved to %s" % ProjectSettings.globalize_path(OUTPUT_PATH))
	quit()
