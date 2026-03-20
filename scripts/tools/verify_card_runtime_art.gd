extends SceneTree

const CARD_SCENE := preload("res://scenes/Card.tscn")

func _init() -> void:
	var cards := _load_card_library()
	for card_id in ["dalaran_mage", "frostwolf_grunt"]:
		var viewport := SubViewport.new()
		viewport.size = Vector2i(180, 240)
		viewport.disable_3d = true
		viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
		root.add_child(viewport)

		var holder := Control.new()
		holder.size = viewport.size
		viewport.add_child(holder)

		var card = CARD_SCENE.instantiate()
		holder.add_child(card)
		card.setup_from_data(cards[card_id].duplicate(true))
		await process_frame
		await process_frame

		print("verify_runtime_art:", card_id, " current_art_path=", card.current_art_path)
		print("verify_runtime_art:", card_id, " background_visible=", card.background.visible, " fallback_visible=", card.fallback_art.visible)
		viewport.queue_free()
		await process_frame
	quit()

func _load_card_library() -> Dictionary:
	var file := FileAccess.open("res://data/cards.json", FileAccess.READ)
	var parsed = JSON.parse_string(file.get_as_text())
	var result: Dictionary = {}
	for item in parsed["cards"]:
		result[str(item["id"])] = item
	return result
