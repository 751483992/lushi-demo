extends SceneTree

const OUTPUT_PATH := "user://opening_hand_capture.png"

func _initialize() -> void:
	var main_scene: PackedScene = load("res://scenes/Main.tscn")
	if main_scene == null:
		push_error("capture_opening_hand: failed to load Main.tscn")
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
	await create_timer(0.95).timeout
	var image := root.get_texture().get_image()
	if image == null:
		push_error("capture_opening_hand: failed to capture viewport image")
		quit(1)
		return
	image.save_png(ProjectSettings.globalize_path(OUTPUT_PATH))
	print("capture_opening_hand saved to %s" % ProjectSettings.globalize_path(OUTPUT_PATH))
	quit()
