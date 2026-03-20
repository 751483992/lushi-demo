extends SceneTree

const CARD_SCENE := preload("res://scenes/Card.tscn")
const OUTPUT_DIR := "res://artifacts/mirror_verify"

func _initialize() -> void:
	var library := _load_card_library()
	var ids := ["mirror_image", "mirror_image_token"]
	for card_id in ids:
		if not library.has(card_id):
			push_error("missing card id: %s" % card_id)
			quit(1)
			return
		var err := await _render_card(card_id, library[card_id].duplicate(true))
		if err != OK:
			push_error("failed to render %s: %s" % [card_id, err])
			quit(1)
			return
	quit()

func _load_card_library() -> Dictionary:
	var file := FileAccess.open("res://data/cards.json", FileAccess.READ)
	if file == null:
		return {}
	var parsed = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		return {}
	var cards = parsed.get("cards", [])
	if typeof(cards) != TYPE_ARRAY:
		return {}
	var result: Dictionary = {}
	for item in cards:
		if typeof(item) == TYPE_DICTIONARY and item.has("id"):
			result[str(item["id"])] = item
	return result

func _render_card(card_id: String, card_data: Dictionary) -> int:
	var viewport := SubViewport.new()
	viewport.disable_3d = true
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.size = Vector2i(180, 240)
	root.add_child(viewport)

	var holder := Control.new()
	holder.custom_minimum_size = viewport.size
	holder.size = viewport.size
	viewport.add_child(holder)

	var card = CARD_SCENE.instantiate()
	holder.add_child(card)
	card.position = Vector2(22, 20)
	card.setup_from_data(card_data)

	await process_frame
	await process_frame

	var image := viewport.get_texture().get_image()
	var output_dir := ProjectSettings.globalize_path(OUTPUT_DIR)
	DirAccess.make_dir_recursive_absolute(output_dir)
	var output_path := "%s/%s.png" % [output_dir, card_id]
	var err := image.save_png(output_path)

	viewport.queue_free()
	await process_frame
	print("rendered ", output_path)
	return err
