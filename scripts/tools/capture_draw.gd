extends SceneTree

const OUTPUT_PATH := "user://draw_capture.png"

func _initialize() -> void:
	var main_scene: PackedScene = load("res://scenes/Main.tscn")
	if main_scene == null:
		push_error("capture_draw: failed to load Main.tscn")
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
	if gm == null:
		push_error("capture_draw: missing GameManager")
		quit(1)
		return
	await create_timer(0.8).timeout
	await gm.draw_cards(1)
	await gm.draw_enemy_cards(1)
	await create_timer(0.25).timeout
	var image := root.get_texture().get_image()
	if image == null:
		push_error("capture_draw: failed to capture viewport image")
		quit(1)
		return
	image.save_png(ProjectSettings.globalize_path(OUTPUT_PATH))
	print("capture_draw saved to %s" % ProjectSettings.globalize_path(OUTPUT_PATH))
	quit()
