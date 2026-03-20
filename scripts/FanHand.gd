extends HBoxContainer
class_name FanHand

@export var overlap: float = 72.0
@export var arc_height: float = 14.0
@export var center_lift: float = 2.0
@export var side_padding: float = 10.0
@export var invert_arc: bool = false
@export var anchor_to_bottom: bool = false
@export var bottom_inset: float = 0.0

func _ready() -> void:
	sort_children.connect(queue_sort)
	resized.connect(queue_sort)

func _notification(what: int) -> void:
	if what == NOTIFICATION_SORT_CHILDREN:
		_layout_cards()

func _layout_cards() -> void:
	var cards: Array[Control] = []
	for child in get_children():
		if child is Control and child.visible:
			cards.append(child)

	if cards.is_empty():
		return

	var total := cards.size()
	var card_size := cards[0].custom_minimum_size
	if card_size == Vector2.ZERO:
		card_size = cards[0].size
	if card_size == Vector2.ZERO:
		card_size = Vector2(136.0, 190.0)

	var usable_width: float = maxf(size.x - side_padding * 2.0, card_size.x)
	var spacing: float = 0.0
	if total > 1:
		var max_spacing: float = (usable_width - card_size.x) / float(total - 1)
		spacing = minf(overlap, max_spacing)
	var spread: float = spacing * float(total - 1)
	var start_x: float = (size.x - (card_size.x + spread)) * 0.5
	var center: float = (float(total) - 1.0) * 0.5

	for index in range(total):
		var card := cards[index]
		var dist: float = float(index) - center
		var normalized: float = 0.0 if center == 0.0 else dist / center
		var arc_sign := -1.0 if invert_arc else 1.0
		var arc_offset: float = center_lift + abs(normalized) * abs(normalized) * arc_height
		var y_offset: float = -arc_offset if anchor_to_bottom else arc_offset * arc_sign
		if anchor_to_bottom:
			y_offset += size.y - card_size.y + bottom_inset
		var rect := Rect2(Vector2(start_x + spacing * float(index), y_offset), card_size)
		fit_child_in_rect(card, rect)
