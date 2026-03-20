extends PanelContainer
class_name DropZone

signal card_played(card)
@export_enum("player", "enemy") var board_side: String = "player"
@export var board_margin_left: int = 10
@export var board_margin_top: int = 44
@export var board_margin_right: int = 10
@export var board_margin_bottom: int = 36
@export var board_separation: int = 6

func _ready() -> void:
	_ensure_board_container()
	_apply_board_spacing()

func _can_drop_data(at_position: Vector2, data: Variant) -> bool:
	if board_side != "player":
		return false
	if typeof(data) == TYPE_DICTIONARY and data.has("type") and data["type"] == "card":
		var card = data["card_node"]
		var game_manager = get_tree().get_first_node_in_group("game_manager")
		var container := get_node_or_null("MarginContainer/HBoxContainer")
		if game_manager and container and card.card_type == "minion" and game_manager.current_turn == "player" and game_manager.current_mana >= card.cost and container.get_child_count() < 7:
			return true
	return false

func _drop_data(at_position: Vector2, data: Variant) -> void:
	if typeof(data) == TYPE_DICTIONARY and data.has("type") and data["type"] == "card":
		var card = data["card_node"] as Card
		var container := get_node_or_null("MarginContainer/HBoxContainer")
		if not container:
			return
		card.get_parent().remove_child(card)
		container.add_child(card)
		card.set_board_state(board_side)
		emit_signal("card_played", card)
		
		# Set pivot to center for scaling animation
		card.pivot_offset = card.size / 2.0
		card.scale = Vector2(1.5, 1.5)
		
		# Create a slam/bounce effect using Godot 4 Tweens
		var tween = get_tree().create_tween()
		tween.set_trans(Tween.TRANS_SPRING)
		tween.set_ease(Tween.EASE_OUT)
		tween.tween_property(card, "scale", Vector2(1.0, 1.0), 0.4)
		
		# Add a subtle camera shake or board flash
		var board_tween = get_tree().create_tween()
		var original_modulate = modulate
		board_tween.tween_property(self, "modulate", Color(2.0, 2.0, 2.0, 1.0), 0.05)
		board_tween.tween_property(self, "modulate", original_modulate, 0.2)

func _ensure_board_container() -> void:
	var margin := get_node_or_null("MarginContainer") as MarginContainer
	if margin == null:
		margin = MarginContainer.new()
		margin.name = "MarginContainer"
		margin.layout_mode = 2
		add_child(margin)
	var row := margin.get_node_or_null("HBoxContainer") as HBoxContainer
	if row == null:
		row = HBoxContainer.new()
		row.name = "HBoxContainer"
		row.layout_mode = 2
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		margin.add_child(row)

func _apply_board_spacing() -> void:
	var margin := get_node_or_null("MarginContainer") as MarginContainer
	if margin:
		margin.add_theme_constant_override("margin_left", board_margin_left)
		margin.add_theme_constant_override("margin_top", board_margin_top)
		margin.add_theme_constant_override("margin_right", board_margin_right)
		margin.add_theme_constant_override("margin_bottom", board_margin_bottom)
	var row := get_node_or_null("MarginContainer/HBoxContainer") as HBoxContainer
	if row:
		row.add_theme_constant_override("separation", board_separation)
