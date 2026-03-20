extends Panel
class_name Card

static var shared_texture_cache: Dictionary = {}

@onready var cost_label = $MarginContainer/VBoxContainer/TopRow/CostLabel
@onready var rarity_label = $MarginContainer/VBoxContainer/TopRow/RarityLabel
@onready var name_label = $MarginContainer/VBoxContainer/NameLabel
@onready var keyword_label = $MarginContainer/VBoxContainer/KeywordLabel
@onready var status_label = $MarginContainer/VBoxContainer/StatusLabel
@onready var attack_label = $MarginContainer/VBoxContainer/BottomRow/AttackLabel
@onready var health_label = $MarginContainer/VBoxContainer/BottomRow/HealthLabel
@onready var background = $CardBackground
@onready var art_attack_gem = $ArtAttackGem
@onready var art_attack_label = $ArtAttackGem/ArtAttackLabel
@onready var art_health_gem = $ArtHealthGem
@onready var art_health_label = $ArtHealthGem/ArtHealthLabel
@onready var fallback_art = $FallbackArt
@onready var fallback_cost_plate = $FallbackArt/FallbackCostPlate
@onready var fallback_cost_glow = $FallbackArt/FallbackCostGlow
@onready var fallback_class_gem = $FallbackArt/FallbackClassGem
@onready var fallback_class_glow = $FallbackArt/FallbackClassGlow
@onready var fallback_class_rune = $FallbackArt/FallbackClassGem/FallbackClassRune
@onready var fallback_frame = $FallbackArt/FallbackFrame
@onready var fallback_inner_glow = $FallbackArt/FallbackInnerGlow
@onready var fallback_vignette = $FallbackArt/FallbackVignette
@onready var fallback_ready_overlay = $FallbackArt/FallbackReadyOverlay
@onready var fallback_frozen_overlay = $FallbackArt/FallbackFrozenOverlay
@onready var fallback_damage_overlay = $FallbackArt/FallbackDamageOverlay
@onready var fallback_shield_overlay = $FallbackArt/FallbackShieldOverlay
@onready var fallback_windfury_overlay = $FallbackArt/FallbackWindfuryOverlay
@onready var fallback_rare_pip_left = $FallbackArt/FallbackRarePipLeft
@onready var fallback_rare_pip_right = $FallbackArt/FallbackRarePipRight
@onready var fallback_accent_bar = $FallbackArt/FallbackAccentBar
@onready var fallback_pattern = $FallbackArt/FallbackPattern
@onready var fallback_sigil_label = $FallbackArt/FallbackSigil
@onready var fallback_sigil_echo = $FallbackArt/FallbackSigilEcho
@onready var fallback_corner_badge = $FallbackArt/FallbackCornerBadge
@onready var fallback_corner_label = $FallbackArt/FallbackCornerBadge/FallbackCornerLabel
@onready var fallback_school_label = $FallbackArt/FallbackOverlay/FallbackVBox/FallbackSchool
@onready var fallback_school_badge = $FallbackArt/FallbackOverlay/FallbackVBox/FallbackSchoolBadge
@onready var fallback_school_ring = $FallbackArt/FallbackOverlay/FallbackVBox/FallbackSchoolBadge/FallbackSchoolRing
@onready var fallback_school_rune = $FallbackArt/FallbackOverlay/FallbackVBox/FallbackSchoolBadge/FallbackSchoolRune
@onready var fallback_title_label = $FallbackArt/FallbackOverlay/FallbackVBox/FallbackTitle
@onready var fallback_title_ornament_left = $FallbackArt/FallbackOverlay/FallbackVBox/FallbackTitleOrnamentLeft
@onready var fallback_title_ornament_right = $FallbackArt/FallbackOverlay/FallbackVBox/FallbackTitleOrnamentRight
@onready var fallback_subtitle_label = $FallbackArt/FallbackOverlay/FallbackVBox/FallbackSubtitle
@onready var fallback_text_plate = $FallbackArt/FallbackOverlay/FallbackVBox/FallbackTextPlate
@onready var fallback_description_label = $FallbackArt/FallbackOverlay/FallbackVBox/FallbackTextPlate/FallbackDescription
@onready var fallback_keywords_label = $FallbackArt/FallbackOverlay/FallbackVBox/FallbackKeywords
@onready var fallback_keyword_plate = $FallbackArt/FallbackOverlay/FallbackVBox/FallbackKeywordPlate
@onready var fallback_keyword_badge_1 = $FallbackArt/FallbackOverlay/FallbackVBox/FallbackKeywordPlate/FallbackKeywordRow/FallbackKeywordBadge1
@onready var fallback_keyword_badge_2 = $FallbackArt/FallbackOverlay/FallbackVBox/FallbackKeywordPlate/FallbackKeywordRow/FallbackKeywordBadge2
@onready var fallback_keyword_badge_3 = $FallbackArt/FallbackOverlay/FallbackVBox/FallbackKeywordPlate/FallbackKeywordRow/FallbackKeywordBadge3
@onready var fallback_footer_label = $FallbackArt/FallbackOverlay/FallbackVBox/FallbackFooter
@onready var fallback_type_plate = $FallbackArt/FallbackTypePlate
@onready var fallback_attack_gem = $FallbackArt/FallbackAttackGem
@onready var fallback_attack_icon = $FallbackArt/FallbackAttackGem/FallbackAttackIcon
@onready var fallback_attack_value = $FallbackArt/FallbackAttackGem/FallbackAttackValue
@onready var fallback_health_gem = $FallbackArt/FallbackHealthGem
@onready var fallback_health_icon = $FallbackArt/FallbackHealthGem/FallbackHealthIcon
@onready var fallback_health_value = $FallbackArt/FallbackHealthGem/FallbackHealthValue
@onready var fallback_spell_gem = $FallbackArt/FallbackSpellGem
@onready var fallback_spell_icon = $FallbackArt/FallbackSpellGem/FallbackSpellIcon
@onready var fallback_spell_value = $FallbackArt/FallbackSpellGem/FallbackSpellValue
@onready var fallback_type_label = $FallbackArt/FallbackTypePlate/FallbackTypeLabel

var card_id: String = ""
var card_name: String = "Test Card"
var card_type: String = "minion"
var cost: int = 1
var attack: int = 1
var health: int = 1
var is_taunt: bool = false
var has_charge: bool = false
var has_divine_shield: bool = false
var has_windfury: bool = false
var freeze_on_damage: bool = false
var battlecry_draw: int = 0
var battlecry_damage: int = 0
var battlecry_armor: int = 0
var battlecry_destroy_weapon: bool = false
var deathrattle_draw: int = 0
var spell_damage: int = 0
var spell_aoe_damage: int = 0
var armor_gain: int = 0
var weapon_attack: int = 0
var weapon_durability: int = 0
var card_class: String = ""
var rarity: String = ""
var draw_cards_count: int = 0
var target_required: bool = false
var aoe_hits_both_sides: bool = false
var freeze_target: bool = false
var spell_school: String = ""
var summon_cards: Array = []
var description: String = ""
var on_board: bool = false
var owner_side: String = "player"
var can_attack: bool = false
var summoning_sick: bool = false
var attacks_performed_this_turn: int = 0
var frozen_for_turns: int = 0

var is_hovered: bool = false
var original_z_index: int = 0
var highlight_state: String = ""
var pulse_time: float = 0.0
var last_display_attack: int = -999
var last_display_health: int = -999
var fallback_intro_played: bool = false
var damage_flash_time: float = 0.0
var hand_state_hint: String = ""
var fallback_tail_nodes: Array = []
var current_art_path: String = ""
var board_name_plate: Panel
var board_name_label: Label
var board_status_row: HBoxContainer
var board_badges: Dictionary = {}
var board_ground_shadow: ColorRect
var board_contact_glow: ColorRect
var board_ready_ring: Panel
var board_frozen_ring: Panel
var board_frozen_core: Panel
var board_frozen_haze: ColorRect
var board_frozen_shards: Array = []
var board_taunt_ring: Panel
var board_taunt_core: Panel
var board_taunt_banner: Panel
var board_taunt_banner_label: Label
var board_taunt_left_cap: Panel
var board_taunt_right_cap: Panel
var board_taunt_top_gem: Panel
var board_divine_shell: Panel
var board_divine_halo: Panel
var board_divine_core: Panel
var board_divine_sparkles: Array = []
var thaw_flash_time: float = 0.0

func _ready():
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)
	_ensure_board_overlay()
	_ensure_visual_layers_ignore_input()
	_sync_visual_rects()
	_ensure_spell_tail_nodes()
	_style_art_stat_gems()
	update_ui()

func _ensure_visual_layers_ignore_input() -> void:
	_set_mouse_ignore_recursive(self)
	mouse_filter = Control.MOUSE_FILTER_PASS

func _set_mouse_ignore_recursive(node: Node) -> void:
	for child in node.get_children():
		if child is Control:
			child.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_set_mouse_ignore_recursive(child)

func setup_from_data(card_data: Dictionary):
	card_id = str(card_data.get("id", ""))
	card_name = str(card_data.get("name", "Unknown"))
	name = card_id if card_id != "" else card_name.to_snake_case()
	card_type = str(card_data.get("type", "minion"))
	cost = int(card_data.get("cost", 0))
	attack = int(card_data.get("attack", 0))
	health = int(card_data.get("health", 0))
	is_taunt = bool(card_data.get("is_taunt", false))
	has_charge = bool(card_data.get("has_charge", false))
	has_divine_shield = bool(card_data.get("has_divine_shield", false))
	has_windfury = bool(card_data.get("has_windfury", false))
	freeze_on_damage = bool(card_data.get("freeze_on_damage", false))
	battlecry_draw = int(card_data.get("battlecry_draw", 0))
	battlecry_damage = int(card_data.get("battlecry_damage", 0))
	battlecry_armor = int(card_data.get("battlecry_armor", 0))
	battlecry_destroy_weapon = bool(card_data.get("battlecry_destroy_weapon", false))
	deathrattle_draw = int(card_data.get("deathrattle_draw", 0))
	spell_damage = int(card_data.get("spell_damage", 0))
	spell_aoe_damage = int(card_data.get("spell_aoe_damage", 0))
	armor_gain = int(card_data.get("armor_gain", 0))
	weapon_attack = int(card_data.get("weapon_attack", 0))
	weapon_durability = int(card_data.get("weapon_durability", 0))
	card_class = str(card_data.get("card_class", _infer_card_class()))
	rarity = str(card_data.get("rarity", _infer_rarity()))
	draw_cards_count = int(card_data.get("draw_cards", 0))
	target_required = bool(card_data.get("target_required", false))
	aoe_hits_both_sides = bool(card_data.get("aoe_hits_both_sides", false))
	freeze_target = bool(card_data.get("freeze_target", false))
	spell_school = str(card_data.get("spell_school", ""))
	summon_cards = card_data.get("summon_cards", []).duplicate()
	description = str(card_data.get("description", ""))
	update_ui()

func update_ui():
	if not is_inside_tree():
		return
	_sync_visual_rects()
	var attack_changed = attack != last_display_attack
	var health_changed = health != last_display_health
	if name_label:
		name_label.text = card_name
		name_label.add_theme_color_override("font_color", _get_class_color())
	if keyword_label:
		keyword_label.text = _build_keyword_badges()
		keyword_label.visible = keyword_label.text != ""
		keyword_label.add_theme_color_override("font_color", _get_rarity_color())
	if status_label:
		status_label.text = _build_status_badges()
		status_label.visible = status_label.text != ""
		status_label.add_theme_color_override("font_color", _get_status_color())
	if rarity_label:
		rarity_label.text = "%s %s" % [card_class.left(1).to_upper(), rarity.left(1).to_upper()]
		rarity_label.add_theme_color_override("font_color", _get_rarity_color())
	if cost_label:
		cost_label.text = str(cost)
	if attack_label:
		attack_label.text = str(attack) if card_type == "minion" else "S"
	if health_label:
		health_label.text = str(health) if card_type == "minion" else "*"
	if art_attack_label:
		art_attack_label.text = str(attack) if card_type == "minion" else ""
	if art_health_label:
		art_health_label.text = str(health) if card_type == "minion" else ""
	if art_attack_gem:
		art_attack_gem.visible = false
	if art_health_gem:
		art_health_gem.visible = false
	if board_name_plate:
		board_name_plate.visible = false
	if board_status_row:
		board_status_row.visible = false
	if board_ready_ring:
		board_ready_ring.visible = false
	if board_taunt_ring:
		board_taunt_ring.visible = false
	if board_taunt_core:
		board_taunt_core.visible = false
	if board_taunt_banner:
		board_taunt_banner.visible = false
	if board_divine_shell:
		board_divine_shell.visible = false
	if board_divine_halo:
		board_divine_halo.visible = false
	for sparkle in board_divine_sparkles:
		if is_instance_valid(sparkle):
			sparkle.visible = false
	if fallback_art:
		fallback_art.visible = false
	if background:
		background.self_modulate = Color(1.0, 1.0, 1.0, 1.0)
		background.visible = false
	$MarginContainer.visible = false
	
	if background:
		var card_texture: Texture2D = null
		var selected_path := ""
		for path in _get_card_art_candidates():
			card_texture = background.texture if current_art_path == path and background.texture else _load_card_texture(path)
			if card_texture:
				selected_path = path
				break
		if card_texture:
			current_art_path = selected_path
			background.texture = card_texture
			background.visible = true
			if art_attack_gem:
				art_attack_gem.visible = on_board and card_type == "minion"
			if art_health_gem:
				art_health_gem.visible = on_board and card_type == "minion"
		else:
			current_art_path = ""
			if on_board and card_type == "minion":
				background.texture = _build_board_placeholder_texture()
				background.visible = true
				if art_attack_gem:
					art_attack_gem.visible = true
				if art_health_gem:
					art_health_gem.visible = true
			else:
				_render_fallback_art()
				if art_attack_gem:
					art_attack_gem.visible = false
				if art_health_gem:
					art_health_gem.visible = false
				$MarginContainer.visible = false

	if on_board and board_name_plate and card_type == "minion":
		board_name_plate.visible = true
		if board_name_label:
			board_name_label.text = card_name
	if on_board and card_type == "minion":
		_update_board_badges()

	_apply_state_visuals()
	_maybe_animate_stat_gems(attack_changed, health_changed)
	last_display_attack = attack
	last_display_health = health

func _load_card_texture(path: String) -> Texture2D:
	var fs_path = ProjectSettings.globalize_path(path)
	var exists = FileAccess.file_exists(fs_path)
	if exists:
		var bytes = FileAccess.get_file_as_bytes(fs_path)
		if bytes.size() == 0:
			shared_texture_cache.erase(path)
			return null
		var image = Image.new()
		var err = image.load_png_from_buffer(bytes)
		if err == OK and not image.is_empty():
			var texture = ImageTexture.create_from_image(image)
			shared_texture_cache[path] = texture
			return texture
		shared_texture_cache.erase(path)
		return null
	if ResourceLoader.exists(path):
		var loaded = load(path)
		if loaded is Texture2D:
			shared_texture_cache[path] = loaded
			return loaded
	shared_texture_cache.erase(path)
	return null

func _get_card_art_candidates() -> Array[String]:
	var candidates: Array[String] = []
	var id_safe := _to_asset_safe_name(card_id)
	if id_safe != "":
		candidates.append("res://assets/cards/%s.png" % id_safe)
	if card_id.ends_with("_token"):
		return candidates
	var name_safe := _to_asset_safe_name(card_name)
	if name_safe != "" and name_safe != id_safe:
		candidates.append("res://assets/cards/%s.png" % name_safe)
	return candidates

func _to_asset_safe_name(value: String) -> String:
	if value == "":
		return ""
	var safe := value
	if value == "Sen'jin Shieldmasta":
		return "Sen_jin_Shieldmasta"
	safe = safe.replace("'", "")
	var parts := safe.split("_") if safe.contains("_") else safe.split(" ")
	var normalized: Array[String] = []
	for part in parts:
		if part == "":
			continue
		normalized.append(part.left(1).to_upper() + part.substr(1).to_lower())
	return "_".join(normalized)

func _build_board_placeholder_texture() -> Texture2D:
	var image := Image.create(264, 192, false, Image.FORMAT_RGBA8)
	var fill := _get_fallback_fill_color()
	var accent := _get_fallback_accent_color()
	image.fill(fill)
	image.fill_rect(Rect2i(6, 6, 252, 180), Color(fill.r * 0.8, fill.g * 0.8, fill.b * 0.8, 1.0))
	image.fill_rect(Rect2i(0, 0, 264, 14), accent)
	image.fill_rect(Rect2i(0, 178, 264, 14), accent.darkened(0.25))
	image.fill_rect(Rect2i(10, 26, 244, 20), Color(accent.r, accent.g, accent.b, 0.32))
	image.fill_rect(Rect2i(10, 56, 244, 92), Color(0.04, 0.04, 0.05, 0.3))
	image.fill_rect(Rect2i(18, 64, 228, 12), Color(accent.r, accent.g, accent.b, 0.18))
	image.fill_rect(Rect2i(18, 84, 184, 10), Color(1.0, 1.0, 1.0, 0.08))
	image.fill_rect(Rect2i(18, 102, 210, 10), Color(1.0, 1.0, 1.0, 0.06))
	image.fill_rect(Rect2i(18, 120, 160, 10), Color(1.0, 1.0, 1.0, 0.05))
	image.fill_rect(Rect2i(0, 0, 264, 4), Color(0.94, 0.9, 0.72, 0.95))
	image.fill_rect(Rect2i(0, 188, 264, 4), Color(0.12, 0.08, 0.04, 0.95))
	image.fill_rect(Rect2i(0, 0, 4, 192), Color(0.94, 0.9, 0.72, 0.95))
	image.fill_rect(Rect2i(260, 0, 4, 192), Color(0.12, 0.08, 0.04, 0.95))
	return ImageTexture.create_from_image(image)

func _sync_visual_rects():
	var target_card_size = Vector2(122, 136) if on_board else Vector2(136, 190)
	custom_minimum_size = target_card_size
	size = target_card_size
	if background:
		background.custom_minimum_size = Vector2.ZERO
		var art_inset = Vector2(2, 2) if on_board else Vector2(4, 4)
		background.offset_left = art_inset.x
		background.offset_top = art_inset.y
		background.offset_right = -art_inset.x
		background.offset_bottom = -art_inset.y
		background.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		background.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	if fallback_art:
		fallback_art.custom_minimum_size = Vector2.ZERO
		fallback_art.offset_left = 0.0
		fallback_art.offset_top = 0.0
		fallback_art.offset_right = 0.0
		fallback_art.offset_bottom = 0.0
	if $MarginContainer:
		$MarginContainer.custom_minimum_size = Vector2.ZERO
	if art_attack_gem:
		art_attack_gem.position = Vector2(-2, size.y - 34) if on_board else Vector2(-4, size.y - 42)
		art_attack_gem.size = Vector2(38, 30) if on_board else Vector2(40, 40)
	if art_health_gem:
		art_health_gem.position = Vector2(size.x - 36, size.y - 34) if on_board else Vector2(size.x - 36, size.y - 42)
		art_health_gem.size = Vector2(38, 30) if on_board else Vector2(40, 40)
	if board_name_plate:
		if on_board:
			board_name_plate.position = Vector2(18, size.y - 50)
			board_name_plate.size = Vector2(size.x - 36, 18)
		else:
			board_name_plate.position = Vector2(10, size.y - 28)
			board_name_plate.size = Vector2(size.x - 20, 22)
	if board_status_row:
		board_status_row.position = Vector2(10, 6)
		board_status_row.size = Vector2(size.x - 20, 18)
	if board_ground_shadow:
		board_ground_shadow.position = Vector2(size.x * 0.5 - 38.0, size.y - 14.0)
		board_ground_shadow.size = Vector2(76, 16)
	if board_contact_glow:
		board_contact_glow.position = Vector2(size.x * 0.5 - 28.0, size.y - 10.0)
		board_contact_glow.size = Vector2(56, 8)
	if board_ready_ring:
		board_ready_ring.position = Vector2(-4, -4)
		board_ready_ring.size = size + Vector2(8, 8)
	if board_frozen_ring:
		board_frozen_ring.position = Vector2(-10, -10)
		board_frozen_ring.size = size + Vector2(20, 20)
	if board_frozen_core:
		board_frozen_core.position = Vector2(4, 4)
		board_frozen_core.size = size - Vector2(8, 8)
	if board_frozen_haze:
		board_frozen_haze.position = Vector2(6, 8)
		board_frozen_haze.size = size - Vector2(12, 20)
	for i in range(board_frozen_shards.size()):
		var shard = board_frozen_shards[i]
		if not is_instance_valid(shard):
			continue
		match i:
			0:
				shard.position = Vector2(10, 24)
				shard.size = Vector2(size.x * 0.42, 4)
				shard.rotation_degrees = -24
			1:
				shard.position = Vector2(size.x * 0.48, 20)
				shard.size = Vector2(size.x * 0.28, 3)
				shard.rotation_degrees = 18
			2:
				shard.position = Vector2(18, size.y * 0.58)
				shard.size = Vector2(size.x * 0.34, 3)
				shard.rotation_degrees = 14
			3:
				shard.position = Vector2(size.x * 0.54, size.y * 0.56)
				shard.size = Vector2(size.x * 0.22, 4)
				shard.rotation_degrees = -28
	if board_taunt_ring:
		board_taunt_ring.position = Vector2(-12, -12)
		board_taunt_ring.size = size + Vector2(24, 24)
	if board_taunt_core:
		board_taunt_core.position = Vector2(-7, -6)
		board_taunt_core.size = size + Vector2(14, 12)
	if board_taunt_banner:
		board_taunt_banner.position = Vector2(size.x * 0.5 - 24.0, -10.0)
		board_taunt_banner.size = Vector2(48, 14)
	if board_taunt_left_cap:
		board_taunt_left_cap.position = Vector2(-16, size.y * 0.5 - 18.0)
		board_taunt_left_cap.size = Vector2(22, 36)
	if board_taunt_right_cap:
		board_taunt_right_cap.position = Vector2(size.x - 6, size.y * 0.5 - 18.0)
		board_taunt_right_cap.size = Vector2(22, 36)
	if board_taunt_top_gem:
		board_taunt_top_gem.position = Vector2(size.x * 0.5 - 12.0, -18.0)
		board_taunt_top_gem.size = Vector2(24, 18)
	if board_divine_shell:
		board_divine_shell.position = Vector2(-6, -8)
		board_divine_shell.size = size + Vector2(12, 16)
	if board_divine_halo:
		board_divine_halo.position = Vector2(-14, -16)
		board_divine_halo.size = size + Vector2(28, 32)
	if board_divine_core:
		board_divine_core.position = Vector2(-2, -4)
		board_divine_core.size = size + Vector2(4, 8)
	for i in range(board_divine_sparkles.size()):
		var sparkle = board_divine_sparkles[i]
		if not is_instance_valid(sparkle):
			continue
		sparkle.size = Vector2(10, 10) if i % 2 == 0 else Vector2(7, 7)

func _ensure_board_overlay():
	board_name_plate = Panel.new()
	board_name_plate.visible = false
	board_name_plate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var name_style = StyleBoxFlat.new()
	name_style.bg_color = Color(0.08, 0.07, 0.05, 0.84)
	name_style.border_width_left = 1
	name_style.border_width_right = 1
	name_style.border_width_top = 1
	name_style.border_width_bottom = 1
	name_style.border_color = Color(0.92, 0.84, 0.58, 0.9)
	name_style.corner_radius_top_left = 8
	name_style.corner_radius_top_right = 8
	name_style.corner_radius_bottom_left = 8
	name_style.corner_radius_bottom_right = 8
	board_name_plate.add_theme_stylebox_override("panel", name_style)
	add_child(board_name_plate)
	board_name_plate.z_index = 2

	board_name_label = Label.new()
	board_name_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_name_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	board_name_label.offset_left = 5.0
	board_name_label.offset_right = -5.0
	board_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	board_name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	board_name_label.autowrap_mode = TextServer.AUTOWRAP_OFF
	board_name_label.clip_text = true
	board_name_label.add_theme_font_size_override("font_size", 10)
	board_name_label.add_theme_color_override("font_color", Color(1.0, 0.96, 0.88, 1.0))
	board_name_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	board_name_label.add_theme_constant_override("outline_size", 2)
	board_name_plate.add_child(board_name_label)

	board_status_row = HBoxContainer.new()
	board_status_row.visible = false
	board_status_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_status_row.alignment = BoxContainer.ALIGNMENT_CENTER
	board_status_row.add_theme_constant_override("separation", 4)
	add_child(board_status_row)
	board_status_row.z_index = 3

	board_ground_shadow = ColorRect.new()
	board_ground_shadow.visible = false
	board_ground_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_ground_shadow.color = Color(0.0, 0.0, 0.0, 0.34)
	add_child(board_ground_shadow)
	move_child(board_ground_shadow, 0)

	board_contact_glow = ColorRect.new()
	board_contact_glow.visible = false
	board_contact_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_contact_glow.color = Color(1.0, 0.86, 0.38, 0.0)
	add_child(board_contact_glow)
	move_child(board_contact_glow, 1)

	for badge_id in ["taunt", "shield", "frozen", "windfury", "spellpower"]:
		var badge_panel = Panel.new()
		badge_panel.visible = false
		badge_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge_panel.custom_minimum_size = Vector2(24, 18)
		var badge_label = Label.new()
		badge_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		badge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		badge_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge_label.add_theme_font_size_override("font_size", 9)
		badge_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
		badge_label.add_theme_constant_override("outline_size", 2)
		badge_panel.add_child(badge_label)
		board_status_row.add_child(badge_panel)
		board_badges[badge_id] = {"panel": badge_panel, "label": badge_label}

	board_ready_ring = Panel.new()
	board_ready_ring.visible = false
	board_ready_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var ring_style = StyleBoxFlat.new()
	ring_style.bg_color = Color(0, 0, 0, 0)
	ring_style.border_width_left = 3
	ring_style.border_width_right = 3
	ring_style.border_width_top = 3
	ring_style.border_width_bottom = 3
	ring_style.border_color = Color(0.56, 1.0, 0.56, 0.92)
	ring_style.corner_radius_top_left = 14
	ring_style.corner_radius_top_right = 14
	ring_style.corner_radius_bottom_left = 14
	ring_style.corner_radius_bottom_right = 14
	ring_style.shadow_color = Color(0.42, 1.0, 0.42, 0.35)
	ring_style.shadow_size = 6
	board_ready_ring.add_theme_stylebox_override("panel", ring_style)
	add_child(board_ready_ring)
	move_child(board_ready_ring, 0)

	board_frozen_ring = Panel.new()
	board_frozen_ring.visible = false
	board_frozen_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var frozen_ring_style = StyleBoxFlat.new()
	frozen_ring_style.bg_color = Color(0, 0, 0, 0)
	frozen_ring_style.border_width_left = 5
	frozen_ring_style.border_width_right = 5
	frozen_ring_style.border_width_top = 5
	frozen_ring_style.border_width_bottom = 5
	frozen_ring_style.border_color = Color(0.7, 0.93, 1.0, 1.0)
	frozen_ring_style.corner_radius_top_left = 22
	frozen_ring_style.corner_radius_top_right = 22
	frozen_ring_style.corner_radius_bottom_left = 22
	frozen_ring_style.corner_radius_bottom_right = 22
	frozen_ring_style.shadow_color = Color(0.12, 0.44, 0.98, 0.82)
	frozen_ring_style.shadow_size = 22
	board_frozen_ring.add_theme_stylebox_override("panel", frozen_ring_style)
	add_child(board_frozen_ring)
	move_child(board_frozen_ring, 1)

	board_frozen_core = Panel.new()
	board_frozen_core.visible = false
	board_frozen_core.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var frozen_core_style = StyleBoxFlat.new()
	frozen_core_style.bg_color = Color(0.74, 0.9, 1.0, 0.34)
	frozen_core_style.border_width_left = 2
	frozen_core_style.border_width_right = 2
	frozen_core_style.border_width_top = 2
	frozen_core_style.border_width_bottom = 2
	frozen_core_style.border_color = Color(0.9, 1.0, 1.0, 0.78)
	frozen_core_style.corner_radius_top_left = 18
	frozen_core_style.corner_radius_top_right = 18
	frozen_core_style.corner_radius_bottom_left = 18
	frozen_core_style.corner_radius_bottom_right = 18
	board_frozen_core.add_theme_stylebox_override("panel", frozen_core_style)
	add_child(board_frozen_core)
	move_child(board_frozen_core, 2)

	board_frozen_haze = ColorRect.new()
	board_frozen_haze.visible = false
	board_frozen_haze.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_frozen_haze.color = Color(0.58, 0.86, 1.0, 0.0)
	add_child(board_frozen_haze)
	move_child(board_frozen_haze, 2)

	for _i in range(4):
		var shard = ColorRect.new()
		shard.visible = false
		shard.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shard.pivot_offset = Vector2(0, 2)
		shard.color = Color(0.96, 1.0, 1.0, 0.0)
		add_child(shard)
		move_child(shard, 3)
		board_frozen_shards.append(shard)

	board_taunt_ring = Panel.new()
	board_taunt_ring.visible = false
	board_taunt_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var taunt_ring_style = StyleBoxFlat.new()
	taunt_ring_style.bg_color = Color(0, 0, 0, 0)
	taunt_ring_style.border_width_left = 6
	taunt_ring_style.border_width_right = 6
	taunt_ring_style.border_width_top = 7
	taunt_ring_style.border_width_bottom = 7
	taunt_ring_style.border_color = Color(1.0, 0.83, 0.22, 0.98)
	taunt_ring_style.corner_radius_top_left = 24
	taunt_ring_style.corner_radius_top_right = 24
	taunt_ring_style.corner_radius_bottom_left = 24
	taunt_ring_style.corner_radius_bottom_right = 24
	taunt_ring_style.shadow_color = Color(1.0, 0.76, 0.12, 0.45)
	taunt_ring_style.shadow_size = 12
	board_taunt_ring.add_theme_stylebox_override("panel", taunt_ring_style)
	add_child(board_taunt_ring)
	move_child(board_taunt_ring, 0)

	board_taunt_core = Panel.new()
	board_taunt_core.visible = false
	board_taunt_core.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var taunt_core_style = StyleBoxFlat.new()
	taunt_core_style.bg_color = Color(0.78, 0.52, 0.08, 0.08)
	taunt_core_style.border_width_left = 2
	taunt_core_style.border_width_right = 2
	taunt_core_style.border_width_top = 2
	taunt_core_style.border_width_bottom = 2
	taunt_core_style.border_color = Color(1.0, 0.92, 0.6, 0.36)
	taunt_core_style.corner_radius_top_left = 18
	taunt_core_style.corner_radius_top_right = 18
	taunt_core_style.corner_radius_bottom_left = 18
	taunt_core_style.corner_radius_bottom_right = 18
	board_taunt_core.add_theme_stylebox_override("panel", taunt_core_style)
	add_child(board_taunt_core)
	move_child(board_taunt_core, 1)

	board_taunt_banner = Panel.new()
	board_taunt_banner.visible = false
	board_taunt_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var taunt_banner_style = StyleBoxFlat.new()
	taunt_banner_style.bg_color = Color(0.78, 0.54, 0.1, 0.88)
	taunt_banner_style.border_width_left = 2
	taunt_banner_style.border_width_right = 2
	taunt_banner_style.border_width_top = 2
	taunt_banner_style.border_width_bottom = 2
	taunt_banner_style.border_color = Color(1.0, 0.92, 0.66, 0.98)
	taunt_banner_style.corner_radius_top_left = 10
	taunt_banner_style.corner_radius_top_right = 10
	taunt_banner_style.corner_radius_bottom_left = 10
	taunt_banner_style.corner_radius_bottom_right = 10
	taunt_banner_style.shadow_color = Color(0.25, 0.12, 0.02, 0.34)
	taunt_banner_style.shadow_size = 4
	board_taunt_banner.add_theme_stylebox_override("panel", taunt_banner_style)
	add_child(board_taunt_banner)
	board_taunt_banner.z_index = 4

	board_taunt_banner_label = Label.new()
	board_taunt_banner_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	board_taunt_banner_label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	board_taunt_banner_label.text = ""
	board_taunt_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	board_taunt_banner_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	board_taunt_banner_label.add_theme_font_size_override("font_size", 7)
	board_taunt_banner_label.add_theme_color_override("font_color", Color(1.0, 0.97, 0.86, 0.0))
	board_taunt_banner_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	board_taunt_banner_label.add_theme_constant_override("outline_size", 2)
	board_taunt_banner.add_child(board_taunt_banner_label)

	board_taunt_left_cap = Panel.new()
	board_taunt_left_cap.visible = false
	board_taunt_left_cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var taunt_cap_style = StyleBoxFlat.new()
	taunt_cap_style.bg_color = Color(0.72, 0.48, 0.08, 0.92)
	taunt_cap_style.border_width_left = 2
	taunt_cap_style.border_width_right = 2
	taunt_cap_style.border_width_top = 2
	taunt_cap_style.border_width_bottom = 2
	taunt_cap_style.border_color = Color(1.0, 0.92, 0.58, 0.95)
	taunt_cap_style.corner_radius_top_left = 14
	taunt_cap_style.corner_radius_top_right = 6
	taunt_cap_style.corner_radius_bottom_left = 14
	taunt_cap_style.corner_radius_bottom_right = 6
	taunt_cap_style.shadow_color = Color(0.22, 0.1, 0.02, 0.32)
	taunt_cap_style.shadow_size = 5
	board_taunt_left_cap.add_theme_stylebox_override("panel", taunt_cap_style)
	add_child(board_taunt_left_cap)
	board_taunt_left_cap.z_index = 3

	board_taunt_right_cap = Panel.new()
	board_taunt_right_cap.visible = false
	board_taunt_right_cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var taunt_cap_right_style = taunt_cap_style.duplicate()
	taunt_cap_right_style.corner_radius_top_left = 6
	taunt_cap_right_style.corner_radius_top_right = 14
	taunt_cap_right_style.corner_radius_bottom_left = 6
	taunt_cap_right_style.corner_radius_bottom_right = 14
	board_taunt_right_cap.add_theme_stylebox_override("panel", taunt_cap_right_style)
	add_child(board_taunt_right_cap)
	board_taunt_right_cap.z_index = 3

	board_taunt_top_gem = Panel.new()
	board_taunt_top_gem.visible = false
	board_taunt_top_gem.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var taunt_gem_style = StyleBoxFlat.new()
	taunt_gem_style.bg_color = Color(1.0, 0.92, 0.46, 0.96)
	taunt_gem_style.border_width_left = 2
	taunt_gem_style.border_width_right = 2
	taunt_gem_style.border_width_top = 2
	taunt_gem_style.border_width_bottom = 2
	taunt_gem_style.border_color = Color(0.44, 0.22, 0.02, 0.95)
	taunt_gem_style.corner_radius_top_left = 8
	taunt_gem_style.corner_radius_top_right = 8
	taunt_gem_style.corner_radius_bottom_left = 10
	taunt_gem_style.corner_radius_bottom_right = 10
	board_taunt_top_gem.add_theme_stylebox_override("panel", taunt_gem_style)
	add_child(board_taunt_top_gem)
	board_taunt_top_gem.z_index = 4

	board_divine_shell = Panel.new()
	board_divine_shell.visible = false
	board_divine_shell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var shell_style = StyleBoxFlat.new()
	shell_style.bg_color = Color(0.94, 0.97, 1.0, 0.14)
	shell_style.border_width_left = 2
	shell_style.border_width_right = 2
	shell_style.border_width_top = 2
	shell_style.border_width_bottom = 2
	shell_style.border_color = Color(1.0, 0.96, 0.72, 0.92)
	shell_style.corner_radius_top_left = 20
	shell_style.corner_radius_top_right = 20
	shell_style.corner_radius_bottom_left = 20
	shell_style.corner_radius_bottom_right = 20
	shell_style.shadow_color = Color(1.0, 0.95, 0.62, 0.3)
	shell_style.shadow_size = 14
	board_divine_shell.add_theme_stylebox_override("panel", shell_style)
	add_child(board_divine_shell)
	move_child(board_divine_shell, 2)

	board_divine_halo = Panel.new()
	board_divine_halo.visible = false
	board_divine_halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var halo_style = StyleBoxFlat.new()
	halo_style.bg_color = Color(0.92, 0.98, 1.0, 0.06)
	halo_style.border_width_left = 4
	halo_style.border_width_right = 4
	halo_style.border_width_top = 4
	halo_style.border_width_bottom = 4
	halo_style.border_color = Color(1.0, 0.95, 0.68, 0.78)
	halo_style.corner_radius_top_left = 24
	halo_style.corner_radius_top_right = 24
	halo_style.corner_radius_bottom_left = 24
	halo_style.corner_radius_bottom_right = 24
	halo_style.shadow_color = Color(1.0, 0.95, 0.62, 0.44)
	halo_style.shadow_size = 16
	board_divine_halo.add_theme_stylebox_override("panel", halo_style)
	add_child(board_divine_halo)
	move_child(board_divine_halo, 1)

	board_divine_core = Panel.new()
	board_divine_core.visible = false
	board_divine_core.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var divine_core_style = StyleBoxFlat.new()
	divine_core_style.bg_color = Color(0.98, 1.0, 1.0, 0.09)
	divine_core_style.border_width_left = 1
	divine_core_style.border_width_right = 1
	divine_core_style.border_width_top = 1
	divine_core_style.border_width_bottom = 1
	divine_core_style.border_color = Color(1.0, 0.98, 0.78, 0.42)
	divine_core_style.corner_radius_top_left = 18
	divine_core_style.corner_radius_top_right = 18
	divine_core_style.corner_radius_bottom_left = 18
	divine_core_style.corner_radius_bottom_right = 18
	board_divine_core.add_theme_stylebox_override("panel", divine_core_style)
	add_child(board_divine_core)
	move_child(board_divine_core, 2)

	for _i in range(7):
		var sparkle = ColorRect.new()
		sparkle.visible = false
		sparkle.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sparkle.color = Color(1.0, 0.98, 0.84, 0.92)
		add_child(sparkle)
		board_divine_sparkles.append(sparkle)

func _update_board_badges():
	if not board_status_row:
		return
	board_status_row.visible = true
	if board_ready_ring:
		board_ready_ring.visible = can_attack and frozen_for_turns <= 0
		var ready_style = board_ready_ring.get_theme_stylebox("panel")
		if ready_style is StyleBoxFlat:
			ready_style = ready_style.duplicate()
			ready_style.border_color = Color(0.56, 1.0, 0.56, 0.92) if can_attack else Color(0, 0, 0, 0)
			board_ready_ring.add_theme_stylebox_override("panel", ready_style)
	_set_board_badge("taunt", false, "嘲", Color(0.34, 0.22, 0.08, 0.94), Color(1.0, 0.84, 0.3, 0.96))
	_set_board_badge("shield", false, "盾", Color(0.36, 0.3, 0.08, 0.96), Color(1.0, 0.96, 0.58, 0.96))
	_set_board_badge("frozen", frozen_for_turns > 0, "冻", Color(0.1, 0.2, 0.34, 0.96), Color(0.72, 0.92, 1.0, 0.98))
	_set_board_badge("windfury", has_windfury, "风", Color(0.12, 0.26, 0.16, 0.96), Color(0.72, 1.0, 0.84, 0.98))
	_set_board_badge("spellpower", spell_damage > 0 and card_type == "minion", "法", Color(0.22, 0.16, 0.38, 0.96), Color(0.82, 0.62, 1.0, 0.98))

func _set_board_badge(badge_id: String, visible: bool, text: String, fill: Color, border: Color):
	if not board_badges.has(badge_id):
		return
	var badge_data = board_badges[badge_id]
	var badge_panel: Panel = badge_data["panel"]
	var badge_label: Label = badge_data["label"]
	badge_panel.visible = visible
	if not visible:
		return
	var badge_style = StyleBoxFlat.new()
	badge_style.bg_color = fill
	badge_style.border_width_left = 1
	badge_style.border_width_right = 1
	badge_style.border_width_top = 1
	badge_style.border_width_bottom = 1
	badge_style.border_color = border
	badge_style.corner_radius_top_left = 8
	badge_style.corner_radius_top_right = 8
	badge_style.corner_radius_bottom_left = 8
	badge_style.corner_radius_bottom_right = 8
	badge_panel.add_theme_stylebox_override("panel", badge_style)
	badge_label.text = text
	badge_label.add_theme_color_override("font_color", Color(1.0, 0.98, 0.92, 1.0))

func _update_board_status_fx(delta: float):
	if not on_board or card_type != "minion":
		return
	var pulse = 0.5 + 0.5 * sin(pulse_time * 3.4)
	var combat_bias = 0.0 if owner_side == "enemy" else 0.35
	var bias_pulse = 0.5 + 0.5 * sin(pulse_time * 2.6 + combat_bias)
	var freeze_active := frozen_for_turns > 0
	var thaw_alpha: float = clamp(thaw_flash_time / 0.26, 0.0, 1.0)
	if board_ground_shadow:
		board_ground_shadow.visible = true
		var shadow_width = 70.0 + (12.0 if is_taunt else 0.0) + (6.0 if can_attack else 0.0)
		var shadow_alpha = 0.24 + (0.06 if can_attack else 0.0) + (0.08 if is_taunt else 0.0)
		board_ground_shadow.size = board_ground_shadow.size.lerp(Vector2(shadow_width, 16.0), 8.0 * delta)
		board_ground_shadow.position = board_ground_shadow.position.lerp(Vector2(size.x * 0.5 - shadow_width * 0.5, size.y - 12.0), 8.0 * delta)
		board_ground_shadow.color = board_ground_shadow.color.lerp(Color(0.0, 0.0, 0.0, shadow_alpha), 7.0 * delta)
	if background and background.visible:
		var freeze_tint := Color(1.0, 1.0, 1.0, 1.0)
		if freeze_active:
			freeze_tint = Color(0.76, 0.9, 1.0, 1.0)
		elif thaw_alpha > 0.0:
			freeze_tint = Color(0.9, 0.96, 1.0, 1.0)
		background.self_modulate = background.self_modulate.lerp(freeze_tint, 8.0 * delta)
	if board_contact_glow:
		var glow_color := Color(1.0, 0.86, 0.38, 0.0)
		if can_attack:
			glow_color = Color(0.62, 1.0, 0.58, 0.24 + bias_pulse * 0.12)
		elif is_taunt:
			glow_color = Color(1.0, 0.82, 0.24, 0.18 + bias_pulse * 0.08)
		elif spell_damage > 0:
			glow_color = Color(0.76, 0.58, 1.0, 0.18 + bias_pulse * 0.08)
		elif freeze_active:
			glow_color = Color(0.34, 0.8, 1.0, 0.46 + bias_pulse * 0.14)
		board_contact_glow.visible = glow_color.a > 0.01
		board_contact_glow.color = board_contact_glow.color.lerp(glow_color, 8.0 * delta)
	if board_frozen_ring:
		board_frozen_ring.visible = freeze_active or thaw_alpha > 0.0
		var target_scale := Vector2.ONE
		var target_modulate := Color(1.0, 1.0, 1.0, 0.0)
		if freeze_active:
			target_scale = Vector2.ONE * (1.0 + pulse * 0.016)
			target_modulate = Color(0.8, 0.96, 1.0, 1.0)
		elif thaw_alpha > 0.0:
			target_scale = Vector2.ONE * (1.02 + thaw_alpha * 0.14)
			target_modulate = Color(1.0, 1.0, 1.0, thaw_alpha * 0.82)
		board_frozen_ring.scale = board_frozen_ring.scale.lerp(target_scale, 8.0 * delta)
		board_frozen_ring.modulate = target_modulate
	if board_frozen_core:
		board_frozen_core.visible = freeze_active or thaw_alpha > 0.0
		var core_scale := Vector2.ONE
		var core_modulate := Color(1.0, 1.0, 1.0, 0.0)
		if freeze_active:
			core_scale = Vector2.ONE * (1.0 + pulse * 0.01)
			core_modulate = Color(0.84, 0.97, 1.0, 0.58 + pulse * 0.1)
		elif thaw_alpha > 0.0:
			core_scale = Vector2.ONE * (1.0 + thaw_alpha * 0.08)
			core_modulate = Color(1.0, 1.0, 1.0, thaw_alpha * 0.24)
		board_frozen_core.scale = board_frozen_core.scale.lerp(core_scale, 8.0 * delta)
		board_frozen_core.modulate = core_modulate
	if board_frozen_haze:
		board_frozen_haze.visible = freeze_active or thaw_alpha > 0.0
		if freeze_active:
			board_frozen_haze.modulate = Color(0.52, 0.82, 1.0, 0.48 + pulse * 0.12)
		elif thaw_alpha > 0.0:
			board_frozen_haze.modulate = Color(1.0, 1.0, 1.0, thaw_alpha * 0.18)
		else:
			board_frozen_haze.modulate = Color(1.0, 1.0, 1.0, 0.0)
	for i in range(board_frozen_shards.size()):
		var shard = board_frozen_shards[i]
		if not is_instance_valid(shard):
			continue
		shard.visible = freeze_active or thaw_alpha > 0.0
		if freeze_active:
			var shard_pulse := 0.5 + 0.5 * sin(pulse_time * (3.0 + i * 0.4) + i * 0.9)
			shard.modulate = Color(1.0, 1.0, 1.0, 0.68 + shard_pulse * 0.2)
			shard.scale = shard.scale.lerp(Vector2(1.0 + shard_pulse * 0.04, 1.0), 8.0 * delta)
		elif thaw_alpha > 0.0:
			shard.modulate = Color(1.0, 1.0, 1.0, thaw_alpha * 0.28)
			shard.scale = shard.scale.lerp(Vector2.ONE * (1.0 + thaw_alpha * 0.06), 8.0 * delta)
		else:
			shard.scale = shard.scale.lerp(Vector2.ONE, 10.0 * delta)
	if board_taunt_ring:
		board_taunt_ring.visible = is_taunt
		if is_taunt:
			board_taunt_ring.scale = board_taunt_ring.scale.lerp(Vector2.ONE * (1.01 + pulse * 0.04), 9.0 * delta)
			board_taunt_ring.modulate = Color(1.0, 0.95, 0.78, 0.96 + pulse * 0.1)
		else:
			board_taunt_ring.scale = board_taunt_ring.scale.lerp(Vector2.ONE, 10.0 * delta)
	if board_taunt_core:
		board_taunt_core.visible = is_taunt
		if is_taunt:
			board_taunt_core.modulate = Color(1.0, 0.92, 0.72, 0.1 + pulse * 0.08)
	if board_taunt_banner:
		board_taunt_banner.visible = is_taunt
		if is_taunt:
			board_taunt_banner.scale = board_taunt_banner.scale.lerp(Vector2.ONE * (1.0 + pulse * 0.015), 9.0 * delta)
			board_taunt_banner.modulate = Color(1.0, 0.96, 0.84, 0.95)
		else:
			board_taunt_banner.scale = board_taunt_banner.scale.lerp(Vector2.ONE, 10.0 * delta)
	if board_taunt_left_cap:
		board_taunt_left_cap.visible = is_taunt
		if is_taunt:
			board_taunt_left_cap.modulate = Color(1.0, 0.94, 0.76, 0.86 + pulse * 0.08)
			board_taunt_left_cap.scale = board_taunt_left_cap.scale.lerp(Vector2.ONE * (1.0 + pulse * 0.01), 9.0 * delta)
	if board_taunt_right_cap:
		board_taunt_right_cap.visible = is_taunt
		if is_taunt:
			board_taunt_right_cap.modulate = Color(1.0, 0.94, 0.76, 0.86 + pulse * 0.08)
			board_taunt_right_cap.scale = board_taunt_right_cap.scale.lerp(Vector2.ONE * (1.0 + pulse * 0.01), 9.0 * delta)
	if board_taunt_top_gem:
		board_taunt_top_gem.visible = is_taunt
		if is_taunt:
			board_taunt_top_gem.modulate = Color(1.0, 0.96, 0.78, 0.92 + pulse * 0.06)
			board_taunt_top_gem.scale = board_taunt_top_gem.scale.lerp(Vector2.ONE * (1.0 + pulse * 0.02), 10.0 * delta)
	if board_divine_shell:
		board_divine_shell.visible = has_divine_shield
		if has_divine_shield:
			board_divine_shell.modulate = Color(0.96, 0.99, 1.0, 0.34 + pulse * 0.1)
			board_divine_shell.scale = board_divine_shell.scale.lerp(Vector2.ONE * (1.0 + pulse * 0.028), 8.0 * delta)
		else:
			board_divine_shell.scale = board_divine_shell.scale.lerp(Vector2.ONE, 10.0 * delta)
	if board_divine_halo:
		board_divine_halo.visible = has_divine_shield
		if has_divine_shield:
			board_divine_halo.modulate = Color(1.0, 0.98, 0.82, 0.52 + pulse * 0.12)
			board_divine_halo.scale = board_divine_halo.scale.lerp(Vector2.ONE * (1.0 + pulse * 0.038), 7.0 * delta)
		else:
			board_divine_halo.scale = board_divine_halo.scale.lerp(Vector2.ONE, 10.0 * delta)
	if board_divine_core:
		board_divine_core.visible = has_divine_shield
		if has_divine_shield:
			board_divine_core.modulate = Color(0.96, 1.0, 1.0, 0.16 + pulse * 0.06)
			board_divine_core.scale = board_divine_core.scale.lerp(Vector2.ONE * (1.0 + pulse * 0.02), 8.0 * delta)
		else:
			board_divine_core.scale = board_divine_core.scale.lerp(Vector2.ONE, 10.0 * delta)
	for i in range(board_divine_sparkles.size()):
		var sparkle = board_divine_sparkles[i]
		if not is_instance_valid(sparkle):
			continue
		sparkle.visible = has_divine_shield
		if not has_divine_shield:
			continue
		var orbit = pulse_time * (1.0 + i * 0.18)
		var orbit_radius_x = size.x * (0.42 + i * 0.015)
		var orbit_radius_y = size.y * (0.34 + i * 0.012)
		var center = Vector2(size.x * 0.5, size.y * 0.44)
		sparkle.position = center + Vector2(cos(orbit + i) * orbit_radius_x, sin(orbit * 1.2 + i * 0.8) * orbit_radius_y) - sparkle.size / 2.0
		sparkle.rotation = orbit
		sparkle.modulate = Color(1.0, 0.98, 0.88, 0.42 + 0.34 * (0.5 + 0.5 * sin(orbit * 2.0)))
	var spellpower_panel: Panel = null
	if board_badges.has("spellpower"):
		spellpower_panel = board_badges["spellpower"]["panel"]
	if spellpower_panel:
		spellpower_panel.visible = spell_damage > 0 and card_type == "minion"
		if spellpower_panel.visible:
			spellpower_panel.scale = spellpower_panel.scale.lerp(Vector2.ONE * (1.0 + bias_pulse * 0.08), 8.0 * delta)
			spellpower_panel.modulate = Color(1.0, 1.0, 1.0, 0.9 + bias_pulse * 0.1)

func _style_art_stat_gems():
	if art_attack_gem:
		var attack_style = StyleBoxFlat.new()
		attack_style.bg_color = Color(0.28, 0.18, 0.08, 0.94)
		attack_style.border_width_left = 2
		attack_style.border_width_right = 2
		attack_style.border_width_top = 2
		attack_style.border_width_bottom = 2
		attack_style.border_color = Color(0.95, 0.72, 0.24, 0.95)
		attack_style.corner_radius_top_left = 16
		attack_style.corner_radius_top_right = 16
		attack_style.corner_radius_bottom_left = 16
		attack_style.corner_radius_bottom_right = 16
		attack_style.shadow_color = Color(0, 0, 0, 0.55)
		attack_style.shadow_size = 3
		attack_style.shadow_offset = Vector2(1, 1)
		art_attack_gem.add_theme_stylebox_override("panel", attack_style)
	if art_health_gem:
		var health_style = StyleBoxFlat.new()
		health_style.bg_color = Color(0.28, 0.08, 0.08, 0.94)
		health_style.border_width_left = 2
		health_style.border_width_right = 2
		health_style.border_width_top = 2
		health_style.border_width_bottom = 2
		health_style.border_color = Color(0.96, 0.28, 0.28, 0.95)
		health_style.corner_radius_top_left = 16
		health_style.corner_radius_top_right = 16
		health_style.corner_radius_bottom_left = 16
		health_style.corner_radius_bottom_right = 16
		health_style.shadow_color = Color(0, 0, 0, 0.55)
		health_style.shadow_size = 3
		health_style.shadow_offset = Vector2(1, 1)
		art_health_gem.add_theme_stylebox_override("panel", health_style)

func _render_fallback_art():
	if not fallback_art:
		return
	fallback_art.visible = true
	fallback_art.color = _get_fallback_fill_color()
	if fallback_cost_glow:
		fallback_cost_glow.color = _get_cost_glow_color()
	if fallback_cost_plate:
		var cost_style = StyleBoxFlat.new()
		cost_style.bg_color = Color(0.08, 0.18, 0.34, 0.95)
		cost_style.border_width_left = 2
		cost_style.border_width_right = 2
		cost_style.border_width_top = 2
		cost_style.border_width_bottom = 2
		cost_style.border_color = Color(0.7, 0.9, 1.0, 0.9)
		cost_style.corner_radius_top_left = 16
		cost_style.corner_radius_top_right = 16
		cost_style.corner_radius_bottom_left = 16
		cost_style.corner_radius_bottom_right = 16
		fallback_cost_plate.add_theme_stylebox_override("panel", cost_style)
	if fallback_class_glow:
		fallback_class_glow.color = _get_class_glow_color()
	if fallback_class_gem:
		var gem_style = StyleBoxFlat.new()
		gem_style.bg_color = _get_class_gem_fill_color()
		gem_style.border_width_left = 2
		gem_style.border_width_right = 2
		gem_style.border_width_top = 2
		gem_style.border_width_bottom = 2
		gem_style.border_color = _get_fallback_accent_color()
		gem_style.corner_radius_top_left = 12
		gem_style.corner_radius_top_right = 12
		gem_style.corner_radius_bottom_left = 12
		gem_style.corner_radius_bottom_right = 12
		fallback_class_gem.add_theme_stylebox_override("panel", gem_style)
	if fallback_class_rune:
		fallback_class_rune.text = _get_class_rune()
		fallback_class_rune.add_theme_color_override("font_color", Color(1.0, 0.97, 0.93, 1.0))
		fallback_class_rune.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
		fallback_class_rune.add_theme_constant_override("outline_size", 2)
	if fallback_frame:
		var frame_style = StyleBoxFlat.new()
		frame_style.bg_color = Color(0.0, 0.0, 0.0, 0.0)
		frame_style.border_width_left = 3
		frame_style.border_width_right = 3
		frame_style.border_width_top = 3
		frame_style.border_width_bottom = 3
		frame_style.border_color = _get_fallback_accent_color()
		frame_style.corner_radius_top_left = 10
		frame_style.corner_radius_top_right = 10
		frame_style.corner_radius_bottom_left = 10
		frame_style.corner_radius_bottom_right = 10
		fallback_frame.add_theme_stylebox_override("panel", frame_style)
	if fallback_inner_glow:
		fallback_inner_glow.color = _get_inner_glow_color()
	if fallback_vignette:
		fallback_vignette.color = _get_vignette_color()
	if fallback_rare_pip_left:
		var left_pip_style = StyleBoxFlat.new()
		left_pip_style.bg_color = _get_rarity_pip_color()
		left_pip_style.corner_radius_top_left = 6
		left_pip_style.corner_radius_top_right = 6
		left_pip_style.corner_radius_bottom_left = 6
		left_pip_style.corner_radius_bottom_right = 6
		fallback_rare_pip_left.add_theme_stylebox_override("panel", left_pip_style)
	if fallback_rare_pip_right:
		var right_pip_style = StyleBoxFlat.new()
		right_pip_style.bg_color = _get_rarity_pip_color()
		right_pip_style.corner_radius_top_left = 6
		right_pip_style.corner_radius_top_right = 6
		right_pip_style.corner_radius_bottom_left = 6
		right_pip_style.corner_radius_bottom_right = 6
		fallback_rare_pip_right.add_theme_stylebox_override("panel", right_pip_style)
	if fallback_accent_bar:
		fallback_accent_bar.color = _get_fallback_accent_color()
	if fallback_pattern:
		fallback_pattern.color = _get_fallback_pattern_color()
	if fallback_sigil_label:
		fallback_sigil_label.text = _get_fallback_sigil()
		fallback_sigil_label.add_theme_color_override("font_color", Color(1.0, 0.98, 0.94, 0.24))
		fallback_sigil_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.2))
		fallback_sigil_label.add_theme_constant_override("outline_size", 2)
	if fallback_sigil_echo:
		fallback_sigil_echo.text = _get_fallback_sigil_echo()
		fallback_sigil_echo.add_theme_color_override("font_color", _get_fallback_accent_color())
		fallback_sigil_echo.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.4))
		fallback_sigil_echo.add_theme_constant_override("outline_size", 1)
	if fallback_corner_badge:
		var corner_style = StyleBoxFlat.new()
		corner_style.bg_color = Color(0.04, 0.04, 0.05, 0.88)
		corner_style.border_width_left = 1
		corner_style.border_width_right = 1
		corner_style.border_width_top = 1
		corner_style.border_width_bottom = 1
		corner_style.border_color = _get_fallback_accent_color()
		corner_style.corner_radius_top_left = 7
		corner_style.corner_radius_top_right = 7
		corner_style.corner_radius_bottom_left = 7
		corner_style.corner_radius_bottom_right = 7
		fallback_corner_badge.add_theme_stylebox_override("panel", corner_style)
	if fallback_corner_label:
		fallback_corner_label.text = _get_fallback_corner_tag()
		fallback_corner_label.add_theme_color_override("font_color", Color(0.98, 0.95, 0.9, 1.0))
		fallback_corner_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
		fallback_corner_label.add_theme_constant_override("outline_size", 2)
	if fallback_school_label:
		fallback_school_label.text = _get_fallback_header_text()
		fallback_school_label.add_theme_color_override("font_color", _get_fallback_accent_color())
		fallback_school_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
		fallback_school_label.add_theme_constant_override("outline_size", 2)
	if fallback_school_badge:
		var school_style = StyleBoxFlat.new()
		school_style.bg_color = Color(0.02, 0.02, 0.03, 0.78)
		school_style.border_width_left = 1
		school_style.border_width_right = 1
		school_style.border_width_top = 1
		school_style.border_width_bottom = 1
		school_style.border_color = _get_fallback_accent_color()
		school_style.corner_radius_top_left = 9
		school_style.corner_radius_top_right = 9
		school_style.corner_radius_bottom_left = 9
		school_style.corner_radius_bottom_right = 9
		fallback_school_badge.add_theme_stylebox_override("panel", school_style)
		fallback_school_badge.visible = card_type == "spell"
	if fallback_school_ring:
		fallback_school_ring.color = _get_school_ring_color()
		fallback_school_ring.visible = card_type == "spell"
	if fallback_school_rune:
		fallback_school_rune.text = _get_school_rune_text()
		fallback_school_rune.add_theme_color_override("font_color", _get_fallback_accent_color())
	if fallback_title_label:
		fallback_title_label.text = card_name
		fallback_title_label.add_theme_color_override("font_color", Color(1.0, 0.98, 0.94, 1.0))
		fallback_title_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
		fallback_title_label.add_theme_constant_override("outline_size", 3)
	if fallback_title_ornament_left:
		fallback_title_ornament_left.text = _get_title_ornament()
		fallback_title_ornament_left.add_theme_color_override("font_color", _get_rarity_color())
	if fallback_title_ornament_right:
		fallback_title_ornament_right.text = _get_title_ornament()
		fallback_title_ornament_right.add_theme_color_override("font_color", _get_rarity_color())
	if fallback_subtitle_label:
		fallback_subtitle_label.text = _get_fallback_subtitle()
		fallback_subtitle_label.add_theme_color_override("font_color", Color(0.92, 0.9, 0.86, 0.95))
	if fallback_text_plate:
		var text_style = StyleBoxFlat.new()
		text_style.bg_color = Color(0.06, 0.05, 0.04, 0.68)
		text_style.border_width_left = 1
		text_style.border_width_right = 1
		text_style.border_width_top = 1
		text_style.border_width_bottom = 1
		text_style.border_color = Color(0.95, 0.9, 0.78, 0.16)
		text_style.corner_radius_top_left = 7
		text_style.corner_radius_top_right = 7
		text_style.corner_radius_bottom_left = 7
		text_style.corner_radius_bottom_right = 7
		fallback_text_plate.add_theme_stylebox_override("panel", text_style)
		fallback_text_plate.visible = _get_fallback_rules_text() != ""
	if fallback_description_label:
		fallback_description_label.text = _get_fallback_rules_text_segments().get("full_text", "")
		fallback_description_label.add_theme_color_override("font_color", _get_description_text_color())
	if fallback_attack_gem:
		var attack_style = StyleBoxFlat.new()
		attack_style.bg_color = Color(0.46, 0.16, 0.12, 0.96)
		attack_style.border_width_left = 2
		attack_style.border_width_right = 2
		attack_style.border_width_top = 2
		attack_style.border_width_bottom = 2
		attack_style.border_color = Color(1.0, 0.74, 0.62, 0.9)
		attack_style.corner_radius_top_left = 14
		attack_style.corner_radius_top_right = 14
		attack_style.corner_radius_bottom_left = 14
		attack_style.corner_radius_bottom_right = 14
		fallback_attack_gem.add_theme_stylebox_override("panel", attack_style)
		fallback_attack_gem.visible = card_type == "minion" or weapon_attack > 0
	if fallback_attack_value:
		fallback_attack_value.text = str(_get_fallback_left_value())
		fallback_attack_value.add_theme_color_override("font_color", Color(1.0, 0.96, 0.92, 1.0))
		fallback_attack_value.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
		fallback_attack_value.add_theme_constant_override("outline_size", 2)
	if fallback_attack_icon:
		fallback_attack_icon.text = _get_left_gem_icon()
		fallback_attack_icon.add_theme_color_override("font_color", Color(1.0, 0.88, 0.82, 0.95))
	if fallback_health_gem:
		var health_style = StyleBoxFlat.new()
		health_style.bg_color = Color(0.44, 0.1, 0.14, 0.96)
		health_style.border_width_left = 2
		health_style.border_width_right = 2
		health_style.border_width_top = 2
		health_style.border_width_bottom = 2
		health_style.border_color = Color(1.0, 0.7, 0.76, 0.9)
		health_style.corner_radius_top_left = 14
		health_style.corner_radius_top_right = 14
		health_style.corner_radius_bottom_left = 14
		health_style.corner_radius_bottom_right = 14
		fallback_health_gem.add_theme_stylebox_override("panel", health_style)
		fallback_health_gem.visible = card_type == "minion" or weapon_attack > 0
	if fallback_health_value:
		fallback_health_value.text = str(_get_fallback_right_value())
		fallback_health_value.add_theme_color_override("font_color", Color(1.0, 0.96, 0.92, 1.0))
		fallback_health_value.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
		fallback_health_value.add_theme_constant_override("outline_size", 2)
	if fallback_health_icon:
		fallback_health_icon.text = _get_right_gem_icon()
		fallback_health_icon.add_theme_color_override("font_color", Color(1.0, 0.84, 0.88, 0.95))
	if fallback_spell_gem:
		var spell_style = StyleBoxFlat.new()
		spell_style.bg_color = _get_spell_power_gem_fill()
		spell_style.border_width_left = 2
		spell_style.border_width_right = 2
		spell_style.border_width_top = 2
		spell_style.border_width_bottom = 2
		spell_style.border_color = _get_fallback_accent_color()
		spell_style.corner_radius_top_left = 14
		spell_style.corner_radius_top_right = 14
		spell_style.corner_radius_bottom_left = 14
		spell_style.corner_radius_bottom_right = 14
		fallback_spell_gem.add_theme_stylebox_override("panel", spell_style)
		fallback_spell_gem.visible = card_type == "spell"
	if fallback_spell_value:
		fallback_spell_value.text = _get_spell_power_label()
		fallback_spell_value.add_theme_color_override("font_color", Color(1.0, 0.97, 0.92, 1.0))
		fallback_spell_value.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
		fallback_spell_value.add_theme_constant_override("outline_size", 2)
	if fallback_spell_icon:
		fallback_spell_icon.text = _get_spell_gem_icon()
		fallback_spell_icon.add_theme_color_override("font_color", Color(1.0, 0.94, 0.86, 0.95))
	if fallback_keywords_label:
		fallback_keywords_label.text = _build_keyword_badges()
		fallback_keywords_label.add_theme_color_override("font_color", _get_fallback_accent_color())
		fallback_keywords_label.visible = false
	if fallback_keyword_plate:
		var badge_style = StyleBoxFlat.new()
		badge_style.bg_color = Color(0.04, 0.04, 0.05, 0.82)
		badge_style.border_width_left = 1
		badge_style.border_width_right = 1
		badge_style.border_width_top = 1
		badge_style.border_width_bottom = 1
		badge_style.border_color = _get_fallback_accent_color()
		badge_style.corner_radius_top_left = 7
		badge_style.corner_radius_top_right = 7
		badge_style.corner_radius_bottom_left = 7
		badge_style.corner_radius_bottom_right = 7
		fallback_keyword_plate.add_theme_stylebox_override("panel", badge_style)
		fallback_keyword_plate.visible = _get_keyword_badge_list().size() > 0
	_apply_keyword_badges()
	if fallback_footer_label:
		fallback_footer_label.text = _get_fallback_footer()
		fallback_footer_label.add_theme_color_override("font_color", Color(0.9, 0.88, 0.84, 0.85))
	if fallback_type_plate:
		var type_style = StyleBoxFlat.new()
		type_style.bg_color = Color(0.05, 0.05, 0.06, 0.82)
		type_style.border_width_left = 2
		type_style.border_width_right = 2
		type_style.border_width_top = 2
		type_style.border_width_bottom = 2
		type_style.border_color = _get_fallback_accent_color()
		type_style.corner_radius_top_left = 8
		type_style.corner_radius_top_right = 8
		type_style.corner_radius_bottom_left = 8
		type_style.corner_radius_bottom_right = 8
		fallback_type_plate.add_theme_stylebox_override("panel", type_style)
	if fallback_type_label:
		fallback_type_label.text = _get_fallback_type_text()
		fallback_type_label.add_theme_color_override("font_color", Color(0.96, 0.94, 0.9, 1.0))
		fallback_type_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
		fallback_type_label.add_theme_constant_override("outline_size", 2)
	_play_fallback_intro_if_needed()

func _build_keyword_badges() -> String:
	var badges: Array[String] = []
	if is_taunt:
		badges.append("嘲讽")
	if has_divine_shield:
		badges.append("圣盾")
	if has_windfury:
		badges.append("风怒")
	if has_charge:
		badges.append("冲锋")
	if freeze_on_damage or freeze_target:
		badges.append("冻结")
	if spell_damage > 0 and card_type == "minion":
		badges.append("法强+%d" % spell_damage)
	if battlecry_destroy_weapon:
		badges.append("软泥")
	if spell_aoe_damage > 0:
		badges.append("群伤")
	if summon_cards.size() > 0:
		badges.append("召唤")
	return " • ".join(badges)

func _build_status_badges() -> String:
	var badges: Array[String] = []
	if frozen_for_turns > 0:
		badges.append("[已冻结]")
	if has_divine_shield:
		badges.append("[圣盾]")
	if on_board and can_attack:
		badges.append("[可攻击]")
	elif on_board and summoning_sick:
		badges.append("[刚上场]")
	if has_windfury and on_board and attacks_performed_this_turn == 1 and can_attack:
		badges.append("[可二连击]")
	return " ".join(badges)

func _infer_card_class() -> String:
	if spell_school in ["arcane", "fire", "frost"]:
		return "mage"
	if spell_school == "warrior" or battlecry_armor > 0 or weapon_attack > 0 or battlecry_destroy_weapon:
		return "warrior"
	return "neutral"

func _infer_rarity() -> String:
	if card_id in ["fireball", "water_elemental", "arcanite_reaper", "bomb_lobber"]:
		return "rare"
	if card_id in ["argent_squire", "fiery_war_axe", "shield_block"]:
		return "uncommon"
	return "common"

func _get_class_color() -> Color:
	match card_class:
		"mage":
			return Color(0.78, 0.9, 1.0, 1.0)
		"warrior":
			return Color(1.0, 0.82, 0.74, 1.0)
		_:
			return Color(0.95, 0.94, 0.9, 1.0)

func _get_rarity_color() -> Color:
	match rarity:
		"rare":
			return Color(0.66, 0.8, 1.0, 1.0)
		"uncommon":
			return Color(0.72, 1.0, 0.76, 1.0)
		_:
			return Color(0.92, 0.92, 0.92, 1.0)

func _get_status_color() -> Color:
	if frozen_for_turns > 0:
		return Color(0.74, 0.94, 1.0, 1.0)
	if has_divine_shield:
		return Color(1.0, 0.96, 0.7, 1.0)
	if on_board and can_attack:
		return Color(0.72, 1.0, 0.78, 1.0)
	return Color(0.86, 0.86, 0.9, 1.0)

func _get_rarity_pip_color() -> Color:
	match rarity:
		"rare":
			return Color(0.58, 0.8, 1.0, 0.95)
		"uncommon":
			return Color(0.68, 1.0, 0.72, 0.9)
		_:
			return Color(0.88, 0.8, 0.64, 0.82)

func _get_fallback_fill_color() -> Color:
	if card_type == "spell":
		match spell_school:
			"fire":
				return Color(0.32, 0.14, 0.1, 1.0)
			"frost":
				return Color(0.12, 0.22, 0.3, 1.0)
			"arcane":
				return Color(0.18, 0.12, 0.28, 1.0)
			"warrior":
				return Color(0.24, 0.17, 0.12, 1.0)
			_:
				return Color(0.16, 0.16, 0.2, 1.0)
	if card_class == "mage":
		return Color(0.14, 0.2, 0.3, 1.0)
	if card_class == "warrior":
		return Color(0.28, 0.16, 0.12, 1.0)
	return Color(0.22, 0.2, 0.16, 1.0)

func _get_class_gem_fill_color() -> Color:
	match card_class:
		"mage":
			return Color(0.12, 0.24, 0.38, 0.95)
		"warrior":
			return Color(0.38, 0.2, 0.12, 0.95)
		_:
			return Color(0.24, 0.22, 0.18, 0.95)

func _get_cost_glow_color() -> Color:
	if cost <= 1:
		return Color(0.74, 0.94, 1.0, 0.18)
	if cost <= 3:
		return Color(0.66, 0.84, 1.0, 0.16)
	if cost <= 5:
		return Color(0.9, 0.76, 1.0, 0.16)
	return Color(1.0, 0.72, 0.46, 0.18)

func _get_class_glow_color() -> Color:
	match card_class:
		"mage":
			return Color(0.62, 0.86, 1.0, 0.16)
		"warrior":
			return Color(1.0, 0.76, 0.52, 0.16)
		_:
			return Color(0.9, 0.84, 0.72, 0.12)

func _get_fallback_accent_color() -> Color:
	match spell_school:
		"fire":
			return Color(1.0, 0.68, 0.34, 1.0)
		"frost":
			return Color(0.74, 0.94, 1.0, 1.0)
		"arcane":
			return Color(0.82, 0.66, 1.0, 1.0)
		"warrior":
			return Color(1.0, 0.84, 0.68, 1.0)
		_:
			return _get_rarity_color()

func _get_fallback_pattern_color() -> Color:
	var accent = _get_fallback_accent_color()
	return Color(accent.r, accent.g, accent.b, 0.08)

func _get_school_ring_color() -> Color:
	var accent = _get_fallback_accent_color()
	return Color(accent.r, accent.g, accent.b, 0.12)

func _get_inner_glow_color() -> Color:
	var accent = _get_fallback_accent_color()
	return Color(accent.r, accent.g, accent.b, 0.06)

func _get_vignette_color() -> Color:
	return Color(0.01, 0.01, 0.02, 0.12)

func _get_fallback_header_text() -> String:
	if card_type == "spell":
		match spell_school:
			"fire":
				return "火焰法术"
			"frost":
				return "冰霜法术"
			"arcane":
				return "奥术法术"
			"warrior":
				return "战士法术"
			_:
				return "法术"
	if card_class == "mage":
		return "法师随从"
	if card_class == "warrior":
		return "战士随从"
	return "中立随从"

func _get_class_rune() -> String:
	match card_class:
		"mage":
			return "法"
		"warrior":
			return "战"
		_:
			return "中"

func _get_school_rune_text() -> String:
	match spell_school:
		"fire":
			return "火"
		"frost":
			return "冰"
		"arcane":
			return "奥"
		"warrior":
			return "战"
		_:
			return "术"

func _get_fallback_subtitle() -> String:
	if card_type == "spell":
		return _get_spell_subtitle()
	if weapon_attack > 0:
		return "%s武器" % _get_class_title()
	return "%s随从" % _get_class_title()

func _get_class_title() -> String:
	match card_class:
		"mage":
			return "法师"
		"warrior":
			return "战士"
		_:
			return "中立"

func _get_spell_subtitle() -> String:
	match spell_school:
		"fire":
			return "火焰法术"
		"frost":
			return "冰霜法术"
		"arcane":
			return "奥术法术"
		"warrior":
			return "战斗法术"
		_:
			return "法术"

func _get_fallback_rules_text() -> String:
	if description != "":
		return description
	if card_type == "spell":
		if spell_damage > 0 and freeze_target:
			return "造成%d点伤害并冻结目标。" % spell_damage
		if spell_damage > 0:
			return "造成%d点伤害。" % spell_damage
		if spell_aoe_damage > 0 and aoe_hits_both_sides:
			return "对所有随从造成%d点伤害。" % spell_aoe_damage
		if spell_aoe_damage > 0:
			return "对所有敌方随从造成%d点伤害。" % spell_aoe_damage
		if armor_gain > 0 and draw_cards_count > 0:
			return "获得%d点护甲。抽%d张牌。" % [armor_gain, draw_cards_count]
		if summon_cards.size() > 0:
			return "召唤%d个随从。" % summon_cards.size()
		if draw_cards_count > 0:
			return "抽%d张牌。" % draw_cards_count
	if battlecry_damage > 0:
		return "战吼：造成%d点伤害。" % battlecry_damage
	if battlecry_draw > 0:
		return "战吼：抽%d张牌。" % battlecry_draw
	if battlecry_armor > 0:
		return "战吼：获得%d点护甲。" % battlecry_armor
	if battlecry_destroy_weapon:
		return "战吼：摧毁对手的武器。"
	if spell_damage > 0 and card_type == "minion":
		return "法术伤害+%d。" % spell_damage
	if deathrattle_draw > 0:
		return "亡语：抽%d张牌。" % deathrattle_draw
	return ""

func _get_fallback_rules_text_segments() -> Dictionary:
	var text = _get_fallback_rules_text()
	var accent = _get_description_text_color()
	if text == "":
		return {"full_text": "", "accent": accent}
	return {
		"full_text": _prefix_rules_text(text),
		"accent": accent
	}

func _get_keyword_badge_list() -> Array[String]:
	var raw_badges: PackedStringArray = _build_keyword_badges().split(" • ", false)
	var badges: Array[String] = []
	for badge in raw_badges:
		badges.append(badge)
		if badges.size() >= 3:
			break
	return badges

func _apply_keyword_badges():
	var labels = [fallback_keyword_badge_1, fallback_keyword_badge_2, fallback_keyword_badge_3]
	var badges = _get_keyword_badge_list()
	for i in range(labels.size()):
		var label = labels[i]
		if not label:
			continue
		if i < badges.size():
			label.visible = true
			label.text = badges[i]
			label.add_theme_color_override("font_color", _get_keyword_badge_color(badges[i]))
			label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
			label.add_theme_constant_override("outline_size", 1)
		else:
			label.visible = false

func _get_keyword_badge_color(badge: String) -> Color:
	match badge:
		"冻结":
			return Color(0.78, 0.96, 1.0, 1.0)
		"嘲讽":
			return Color(1.0, 0.86, 0.4, 1.0)
		"圣盾":
			return Color(1.0, 0.95, 0.65, 1.0)
		"风怒":
			return Color(0.74, 1.0, 0.82, 1.0)
		"群伤":
			return Color(1.0, 0.72, 0.68, 1.0)
		"召唤":
			return Color(0.84, 1.0, 0.84, 1.0)
		"软泥":
			return Color(0.82, 1.0, 0.68, 1.0)
		"冲锋":
			return Color(1.0, 0.82, 0.62, 1.0)
		_:
			return _get_fallback_accent_color()

func _get_hover_school_drift() -> Vector2:
	match spell_school:
		"fire":
			return Vector2(sin(pulse_time * 4.2) * 0.25, cos(pulse_time * 3.4) * 0.45)
		"frost":
			return Vector2(cos(pulse_time * 2.8) * 0.2, sin(pulse_time * 2.2) * 0.25)
		"arcane":
			return Vector2(sin(pulse_time * 5.0) * 0.4, cos(pulse_time * 4.0) * 0.3)
		"warrior":
			return Vector2(sin(pulse_time * 2.0) * 0.15, 0.0)
		_:
			return Vector2(0.0, sin(pulse_time * 2.8) * 0.12)

func _prefix_rules_text(text: String) -> String:
	var lower = text.to_lower()
	if "冻结" in text:
		return "[冰霜] " + text
	if "护甲" in text:
		return "[护甲] " + text
	if "抽" in text:
		return "[过牌] " + text
	if "召唤" in text:
		return "[召唤] " + text
	if "伤害" in text:
		return "[伤害] " + text
	return text

func _get_fallback_left_value() -> int:
	if weapon_attack > 0:
		return weapon_attack
	return attack

func _get_left_gem_icon() -> String:
	if weapon_attack > 0:
		return "伤"
	return "攻"

func _get_fallback_right_value() -> int:
	if weapon_attack > 0:
		return weapon_durability
	return health

func _get_right_gem_icon() -> String:
	if weapon_attack > 0:
		return "耐"
	return "血"

func _get_spell_power_value() -> int:
	if spell_damage > 0:
		return spell_damage
	if spell_aoe_damage > 0:
		return spell_aoe_damage
	if armor_gain > 0:
		return armor_gain
	if draw_cards_count > 0:
		return draw_cards_count
	if summon_cards.size() > 0:
		return summon_cards.size()
	return cost

func _get_spell_power_label() -> String:
	var prefix = "法"
	if armor_gain > 0:
		prefix = "甲"
	elif draw_cards_count > 0:
		prefix = "抽"
	elif summon_cards.size() > 0:
		prefix = "召"
	return "%s%d" % [prefix, _get_spell_power_value()]

func _get_spell_gem_icon() -> String:
	if armor_gain > 0:
		return "甲"
	if draw_cards_count > 0:
		return "抽"
	if summon_cards.size() > 0:
		return "召"
	if spell_aoe_damage > 0:
		return "群"
	return "伤"

func _get_spell_power_gem_fill() -> Color:
	match spell_school:
		"fire":
			return Color(0.42, 0.16, 0.08, 0.95)
		"frost":
			return Color(0.12, 0.24, 0.38, 0.95)
		"arcane":
			return Color(0.24, 0.14, 0.42, 0.95)
		"warrior":
			return Color(0.32, 0.22, 0.1, 0.95)
		_:
			return Color(0.2, 0.2, 0.26, 0.95)

func _get_description_text_color() -> Color:
	var text = _get_fallback_rules_text().to_lower()
	if "冻结" in text:
		return Color(0.78, 0.96, 1.0, 0.98)
	if "护甲" in text:
		return Color(1.0, 0.9, 0.7, 0.96)
	if "抽" in text:
		return Color(0.9, 0.84, 1.0, 0.96)
	if "召唤" in text:
		return Color(0.86, 1.0, 0.86, 0.96)
	if "伤害" in text:
		return Color(1.0, 0.84, 0.72, 0.98)
	return Color(0.94, 0.9, 0.84, 0.94)

func _get_fallback_sigil() -> String:
	match spell_school:
		"fire":
			return "*"
		"frost":
			return "o"
		"arcane":
			return "O"
		"warrior":
			return "#"
		_:
			if has_divine_shield:
				return "@"
			if is_taunt:
				return "[ ]"
			return "~"

func _get_fallback_sigil_echo() -> String:
	match spell_school:
		"fire":
			return "^"
		"frost":
			return "*"
		"arcane":
			return "+"
		"warrior":
			return "="
		_:
			if has_divine_shield:
				return "+"
			if is_taunt:
				return "-"
			return "."

func _get_title_ornament() -> String:
	match rarity:
		"rare":
			return "<>"
		"uncommon":
			return "<"
		_:
			return "."

func _get_fallback_footer() -> String:
	if rarity == "rare":
		return "稀有"
	if rarity == "uncommon":
		return "优秀"
	return "普通"

func _get_fallback_type_text() -> String:
	if card_type == "spell":
		return "法术"
	if weapon_attack > 0:
		return "武器"
	if has_divine_shield:
		return "圣盾随从"
	if has_windfury:
		return "风怒随从"
	if is_taunt:
		return "嘲讽随从"
	return "随从"

func _get_fallback_corner_tag() -> String:
	if card_type == "spell":
		match spell_school:
			"fire":
				return "火"
			"frost":
				return "冰"
			"arcane":
				return "奥"
			"warrior":
				return "战"
			_:
				return "术"
	if weapon_attack > 0:
		return "武"
	if has_divine_shield:
		return "盾"
	if has_windfury:
		return "风"
	if is_taunt:
		return "嘲"
	return "随"

func set_board_state(side: String):
	owner_side = side
	on_board = true
	attacks_performed_this_turn = 0
	can_attack = has_charge
	summoning_sick = not has_charge
	update_ui()

func begin_turn():
	if not on_board:
		return
	attacks_performed_this_turn = 0
	if frozen_for_turns > 0:
		frozen_for_turns -= 1
		can_attack = false
		summoning_sick = false
		if frozen_for_turns <= 0:
			_play_thaw_feedback()
			thaw_flash_time = 0.26
		update_ui()
		return
	summoning_sick = false
	can_attack = true
	update_ui()

func exhaust():
	attacks_performed_this_turn += 1
	can_attack = attacks_performed_this_turn < (2 if has_windfury else 1)
	update_ui()

func freeze():
	var was_frozen := frozen_for_turns > 0
	frozen_for_turns = max(frozen_for_turns, 1)
	can_attack = false
	if not was_frozen:
		_play_freeze_feedback()
	update_ui()

func set_target_highlight(state: String):
	highlight_state = state
	update_ui()

func _set_card_surface_tint(color: Color):
	var safe_color = Color(color.r, color.g, color.b, 1.0)
	if background:
		background.self_modulate = safe_color
	if fallback_art:
		fallback_art.self_modulate = safe_color

func _apply_state_visuals():
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0, 0, 0, 0)
	panel_style.border_width_left = 6
	panel_style.border_width_right = 6
	panel_style.border_width_top = 6
	panel_style.border_width_bottom = 6
	panel_style.corner_radius_top_left = 12
	panel_style.corner_radius_top_right = 12
	panel_style.corner_radius_bottom_left = 12
	panel_style.corner_radius_bottom_right = 12
	
	if highlight_state == "invalid":
		panel_style.border_color = Color(0.95, 0.2, 0.2)
	elif highlight_state == "valid":
		panel_style.border_color = Color(0.2, 1.0, 0.45)
	elif highlight_state == "taunt":
		panel_style.border_color = Color(1.0, 0.82, 0.25)
	elif highlight_state == "threat":
		panel_style.border_color = Color(1.0, 0.54, 0.22)
	elif frozen_for_turns > 0:
		panel_style.border_color = Color(0.55, 0.85, 1.0)
	elif has_divine_shield:
		panel_style.border_color = Color(1.0, 0.95, 0.55)
	elif is_taunt:
		panel_style.border_color = Color(0.8, 0.7, 0.2)
	elif on_board and can_attack:
		panel_style.border_color = Color(0.35, 1.0, 0.35)
	elif not on_board and _is_hand_playable():
		panel_style.border_color = Color(0.48, 0.96, 0.7)
	elif not on_board and hand_state_hint == "not_enough_mana":
		panel_style.border_color = Color(0.42, 0.64, 0.98)
	elif card_type == "spell":
		panel_style.border_color = Color(0.3, 0.7, 1.0)
	else:
		panel_style.border_color = Color(0.45, 0.45, 0.45)
	
	add_theme_stylebox_override("panel", panel_style)
	
	if on_board:
		if can_attack:
			_set_card_surface_tint(Color(1.0, 1.0, 1.0, 1.0))
			tooltip_text = "%s\n可以攻击%s" % [card_name, "两次" if has_windfury else ""]
		elif frozen_for_turns > 0:
			_set_card_surface_tint(Color(0.84, 0.92, 1.0, 1.0))
			tooltip_text = "%s\n已冻结" % card_name
		elif summoning_sick:
			_set_card_surface_tint(Color(0.9, 0.9, 0.96, 1.0))
			tooltip_text = "%s\n本回合不能攻击" % card_name
		else:
			_set_card_surface_tint(Color(0.82, 0.82, 0.82, 1.0))
			tooltip_text = "%s\n本回合已攻击" % card_name
	else:
		_update_hand_state_hint()
		var hand_tint := Color(1.0, 1.0, 1.0, 1.0)
		if hand_state_hint == "not_enough_mana":
			hand_tint = Color(0.8, 0.86, 0.98, 1.0)
		elif hand_state_hint == "board_full":
			hand_tint = Color(0.9, 0.88, 0.82, 1.0)
		elif hand_state_hint == "enemy_turn":
			hand_tint = Color(0.84, 0.84, 0.88, 1.0)
		_set_card_surface_tint(hand_tint)
		var keywords: Array[String] = []
		if has_divine_shield:
			keywords.append("圣盾")
		if has_windfury:
			keywords.append("风怒")
		if freeze_on_damage:
			keywords.append("冻结")
		var card_text = description if description != "" else "法力值消耗 %d" % cost
		if keywords.size() > 0:
			card_text = "%s\n%s" % [card_text, ", ".join(keywords)]
		if hand_state_hint == "playable":
			card_text = "%s\n现在可以使用" % card_text
		elif hand_state_hint == "not_enough_mana":
			card_text = "%s\n需要%d点法力值" % [card_text, cost]
		elif hand_state_hint == "board_full":
			card_text = "%s\n战场已满" % card_text
		elif hand_state_hint == "enemy_turn":
			card_text = "%s\n请等待你的回合" % card_text
		tooltip_text = "%s\n%s" % [card_name, card_text]
	
	if highlight_state == "valid":
		_set_card_surface_tint(Color(1.02, 1.02, 1.02, 1.0))
	elif highlight_state == "taunt":
		_set_card_surface_tint(Color(1.0, 0.98, 0.94, 1.0))
	elif highlight_state == "threat":
		_set_card_surface_tint(Color(1.0, 0.97, 0.94, 1.0))
	elif highlight_state == "invalid":
		_set_card_surface_tint(Color(1.0, 1.0, 1.0, 1.0))

func _get_drag_data(at_position: Vector2):
	var gm = get_tree().get_first_node_in_group("game_manager")
	if gm and gm.is_game_over:
		return null
	
	if on_board:
		if owner_side != "player" or not can_attack:
			return null
		if gm and gm.current_turn != "player":
			return null
		if fallback_art and fallback_art.visible:
			_spawn_fallback_micro_particles("attack_start")
		if gm and gm.has_method("show_attack_target_highlights"):
			gm.show_attack_target_highlights(self)
		
		var preview = Control.new()
		var aim_label = Label.new()
		aim_label.text = "目标"
		aim_label.add_theme_color_override("font_color", Color(1, 0, 0))
		aim_label.add_theme_font_size_override("font_size", 32)
		preview.add_child(aim_label)
		aim_label.position = -aim_label.size / 2
		set_drag_preview(preview)
		
		return {"type": "attack", "attacker": self}
	
	if card_type != "minion":
		return null
	if gm and gm.current_turn != "player":
		return null
	
	var preview = Control.new()
	var preview_card = load("res://scenes/Card.tscn").instantiate()
	preview.add_child(preview_card)
	preview_card.setup_from_data({
		"id": card_id,
		"name": card_name,
		"type": card_type,
		"cost": cost,
		"attack": attack,
		"health": health,
		"is_taunt": is_taunt,
		"has_charge": has_charge,
		"has_divine_shield": has_divine_shield,
		"has_windfury": has_windfury,
		"freeze_on_damage": freeze_on_damage,
		"battlecry_draw": battlecry_draw,
		"battlecry_damage": battlecry_damage,
		"battlecry_armor": battlecry_armor,
		"battlecry_destroy_weapon": battlecry_destroy_weapon,
		"deathrattle_draw": deathrattle_draw,
		"spell_damage": spell_damage,
		"spell_aoe_damage": spell_aoe_damage,
		"armor_gain": armor_gain,
		"weapon_attack": weapon_attack,
		"weapon_durability": weapon_durability,
		"draw_cards": draw_cards_count,
		"target_required": target_required,
		"aoe_hits_both_sides": aoe_hits_both_sides,
		"freeze_target": freeze_target,
		"spell_school": spell_school,
		"summon_cards": summon_cards,
		"description": description
	})
	preview_card.modulate.a = 0.5
	preview_card.position = -size / 2
	
	set_drag_preview(preview)
	return {"type": "card", "card_node": self}

func _notification(what):
	if what == NOTIFICATION_DRAG_END:
		var gm = get_tree().get_first_node_in_group("game_manager")
		if gm and gm.has_method("clear_target_highlights"):
			gm.clear_target_highlights()

func _on_mouse_entered():
	if not on_board and not top_level:
		is_hovered = true
		original_z_index = z_index
		z_index = 50

func _on_mouse_exited():
	if not on_board and not top_level:
		is_hovered = false
		z_index = original_z_index

func _process(delta):
	pulse_time += delta
	thaw_flash_time = max(thaw_flash_time - delta, 0.0)
	if not on_board:
		_update_hand_state_hint()
	_update_fallback_glow()
	_update_spell_tail_effect(delta)
	_update_board_status_fx(delta)
	if top_level:
		return

	if not on_board:
		var parent = get_parent()
		if parent and parent is HBoxContainer:
			var total = parent.get_child_count()
			var index = get_index()
			pivot_offset = Vector2(size.x / 2.0, size.y)
			
			var target_rot = 0.0
			var target_scale = Vector2.ONE if _is_hand_playable() else Vector2(0.97, 0.97)
			var target_y_offset = 0.0
			
			if is_hovered:
				target_scale = Vector2(1.2, 1.2) if _is_hand_playable() else Vector2(1.08, 1.08)
				target_y_offset = -72.0 if _is_hand_playable() else -42.0
			elif total > 0:
				var center = (total - 1) / 2.0
				var dist_from_center = index - center
				var spread_factor = clamp(7.0 - max(total - 5, 0) * 0.45, 3.2, 7.0)
				target_rot = clamp(dist_from_center * spread_factor, -16.0, 16.0)
				target_y_offset = 0.0
			
			rotation_degrees = lerp(rotation_degrees, target_rot, 15.0 * delta)
			scale = scale.lerp(target_scale, 15.0 * delta)
			$MarginContainer.position.y = lerp($MarginContainer.position.y, target_y_offset, 15.0 * delta)
			$CardBackground.position.y = lerp($CardBackground.position.y, target_y_offset, 15.0 * delta)
			var fallback_target_y = target_y_offset
			if fallback_art and fallback_art.visible and is_hovered:
				fallback_target_y += _get_hover_school_drift().y
			$FallbackArt.position.y = lerp($FallbackArt.position.y, fallback_target_y, 15.0 * delta)
			if fallback_art:
				var fallback_target_x = _get_hover_school_drift().x if fallback_art.visible and is_hovered else 0.0
				$FallbackArt.position.x = lerp($FallbackArt.position.x, fallback_target_x, 15.0 * delta)
	else:
		var stance_dir := -1.0 if owner_side == "player" else 1.0
		var stance_bias := 0.4 if owner_side == "player" else 0.0
		var stance_pulse := sin(pulse_time * (3.1 if can_attack else 1.8) + stance_bias)
		var target_x := 0.0
		var target_y := stance_dir * 6.0
		var target_rot := stance_dir * 0.55
		var target_scale := Vector2.ONE
		if can_attack:
			target_y += stance_dir * 5.0
			target_rot += stance_dir * 1.3
			target_scale = Vector2.ONE * 1.024
		else:
			target_y += stance_dir * 1.5
		target_y += stance_pulse * (2.2 if can_attack else 1.1)
		target_rot += stance_pulse * (0.95 if can_attack else 0.35)
		if is_taunt:
			target_y = lerp(target_y, stance_dir * 5.0, 0.5)
			target_rot *= 0.35
			target_scale = target_scale.lerp(Vector2.ONE * 1.016, 0.7)
		if spell_damage > 0 and card_type == "minion":
			target_x = sin(pulse_time * 2.1 + stance_bias) * 3.8
			target_rot += cos(pulse_time * 1.8 + stance_bias) * 0.45
		if frozen_for_turns > 0:
			target_x *= 0.2
			target_y *= 0.35
			target_rot *= 0.18
			target_scale = target_scale.lerp(Vector2.ONE * 0.992, 0.8)
		rotation_degrees = lerp(rotation_degrees, target_rot, 8.0 * delta)
		scale = scale.lerp(target_scale, 8.0 * delta)
		$MarginContainer.position.x = lerp($MarginContainer.position.x, target_x, 8.0 * delta)
		$CardBackground.position.x = lerp($CardBackground.position.x, target_x, 8.0 * delta)
		$FallbackArt.position.x = lerp($FallbackArt.position.x, target_x, 8.0 * delta)
		$MarginContainer.position.y = lerp($MarginContainer.position.y, target_y, 8.0 * delta)
		$CardBackground.position.y = lerp($CardBackground.position.y, target_y, 8.0 * delta)
		$FallbackArt.position.y = lerp($FallbackArt.position.y, target_y, 8.0 * delta)

func _play_freeze_feedback() -> void:
	var gm = get_tree().get_first_node_in_group("game_manager")
	if gm and gm.has_method("play_freeze_feedback"):
		gm.play_freeze_feedback(global_position + size / 2.0, on_board)

func _play_thaw_feedback() -> void:
	var gm = get_tree().get_first_node_in_group("game_manager")
	if gm and gm.has_method("play_thaw_feedback"):
		gm.play_thaw_feedback(global_position + size / 2.0)

func _update_fallback_glow():
	var has_fallback_visuals = fallback_art and fallback_art.visible
	var has_art_gems = art_attack_gem and art_attack_gem.visible and art_health_gem and art_health_gem.visible
	if not has_fallback_visuals and not has_art_gems:
		return
	var hover_bonus = 0.08 if is_hovered and not on_board else 0.0
	var ready_bonus = 0.12 if on_board and can_attack else 0.0
	var pulse = 0.5 + 0.5 * sin(pulse_time * 3.2)
	var badge_scale = Vector2.ONE * (1.0 + hover_bonus * 0.45 + ready_bonus * 0.28)
	var sigil_scale = Vector2.ONE * (1.0 + hover_bonus * 0.18 + ready_bonus * 0.1)
	var echo_scale = Vector2.ONE * (1.0 + hover_bonus * 0.12 + ready_bonus * 0.08)
	damage_flash_time = max(0.0, damage_flash_time - get_process_delta_time())
	if has_art_gems:
		var art_scale = Vector2.ONE * (1.0 + hover_bonus * 0.12 + ready_bonus * 0.14)
		var frozen_bonus = 1.0 if frozen_for_turns > 0 else 0.0
		var shield_bonus = 1.0 if has_divine_shield else 0.0
		var windfury_bonus = 1.0 if has_windfury and on_board and attacks_performed_this_turn == 1 and can_attack else 0.0
		if art_attack_gem:
			var attack_scale = art_scale * (1.0 + windfury_bonus * 0.08)
			art_attack_gem.scale = art_attack_gem.scale.lerp(attack_scale, 10.0 * get_process_delta_time())
			art_attack_gem.modulate = Color(
				1.0,
				1.0 - frozen_bonus * 0.12 + windfury_bonus * 0.04,
				1.0 - frozen_bonus * 0.2,
				0.92 + ready_bonus * 0.45 + windfury_bonus * 0.14 + pulse * 0.04
			)
		if art_health_gem:
			var health_red = min(1.0, damage_flash_time * 2.2)
			var health_scale = Vector2.ONE * (1.0 + health_red * 0.08 + shield_bonus * 0.03)
			art_health_gem.scale = art_health_gem.scale.lerp(health_scale, 12.0 * get_process_delta_time())
			art_health_gem.modulate = Color(
				1.0,
				1.0 - health_red * 0.28 + shield_bonus * 0.04 - frozen_bonus * 0.08,
				1.0 - health_red * 0.28 - frozen_bonus * 0.16,
				0.92 + health_red * 0.22 + shield_bonus * 0.1 + pulse * 0.03
			)
	if not has_fallback_visuals:
		return
	if fallback_cost_glow:
		var cost_base = _get_cost_glow_color()
		if not on_board:
			if hand_state_hint == "playable":
				cost_base = Color(0.42, 1.0, 0.68, 1.0)
			elif hand_state_hint == "not_enough_mana":
				cost_base = Color(0.42, 0.64, 1.0, 1.0)
		fallback_cost_glow.color = Color(
			cost_base.r,
			cost_base.g,
			cost_base.b,
			0.08 + hover_bonus + pulse * 0.08 + (0.1 if not on_board and hand_state_hint == "playable" else 0.0)
		)
	if fallback_class_glow:
		var class_base = _get_class_glow_color()
		fallback_class_glow.color = Color(
			class_base.r,
			class_base.g,
			class_base.b,
			0.06 + hover_bonus + ready_bonus * 1.25 + pulse * 0.09
		)
	if fallback_inner_glow:
		var inner_base = _get_inner_glow_color()
		fallback_inner_glow.color = Color(
			inner_base.r,
			inner_base.g,
			inner_base.b,
			0.03 + hover_bonus * 0.5 + ready_bonus * 0.4 + pulse * 0.05
		)
	if fallback_vignette:
		var vignette_alpha = 0.08 + hover_bonus * 0.15 + ready_bonus * 0.08
		fallback_vignette.color = Color(0.01, 0.01, 0.02, vignette_alpha)
	if fallback_ready_overlay:
		fallback_ready_overlay.color = Color(0.45, 1.0, 0.45, ready_bonus * 0.22 + hover_bonus * 0.08)
	if fallback_frozen_overlay:
		var frozen_alpha = 0.22 if frozen_for_turns > 0 else 0.0
		fallback_frozen_overlay.color = Color(0.62, 0.88, 1.0, frozen_alpha)
	if fallback_damage_overlay:
		fallback_damage_overlay.color = Color(1.0, 0.22, 0.22, damage_flash_time)
	if fallback_shield_overlay:
		var shield_alpha = 0.18 if has_divine_shield else 0.0
		fallback_shield_overlay.color = Color(1.0, 0.95, 0.55, shield_alpha)
	if fallback_windfury_overlay:
		var windfury_alpha = 0.0
		if has_windfury and on_board and attacks_performed_this_turn == 1 and can_attack:
			windfury_alpha = 0.18 + pulse * 0.08
		fallback_windfury_overlay.color = Color(0.72, 1.0, 0.82, windfury_alpha)
	var pip_alpha = 0.5 + pulse * 0.35
	if fallback_rare_pip_left:
		fallback_rare_pip_left.modulate.a = pip_alpha
	if fallback_rare_pip_right:
		fallback_rare_pip_right.modulate.a = pip_alpha
	if fallback_school_ring and card_type == "spell":
		var ring_base = _get_school_ring_color()
		fallback_school_ring.color = Color(
			ring_base.r,
			ring_base.g,
			ring_base.b,
			0.05 + hover_bonus + pulse * 0.1
		)
	if fallback_spell_gem and fallback_spell_gem.visible:
		fallback_spell_gem.scale = fallback_spell_gem.scale.lerp(badge_scale, 10.0 * get_process_delta_time())
	if fallback_attack_gem and fallback_attack_gem.visible:
		fallback_attack_gem.scale = fallback_attack_gem.scale.lerp(badge_scale, 10.0 * get_process_delta_time())
	if fallback_health_gem and fallback_health_gem.visible:
		fallback_health_gem.scale = fallback_health_gem.scale.lerp(badge_scale, 10.0 * get_process_delta_time())
	if fallback_keyword_plate and fallback_keyword_plate.visible:
		fallback_keyword_plate.scale = fallback_keyword_plate.scale.lerp(badge_scale, 10.0 * get_process_delta_time())
		fallback_keyword_plate.modulate.a = 0.88 + hover_bonus * 1.2 + ready_bonus * 0.65
	if fallback_sigil_label:
		fallback_sigil_label.scale = fallback_sigil_label.scale.lerp(sigil_scale, 8.0 * get_process_delta_time())
	if fallback_sigil_echo:
		fallback_sigil_echo.scale = fallback_sigil_echo.scale.lerp(echo_scale, 8.0 * get_process_delta_time())

func _update_hand_state_hint():
	hand_state_hint = ""
	if on_board:
		return
	var gm = get_tree().get_first_node_in_group("game_manager")
	if not gm:
		return
	if owner_side != "player":
		hand_state_hint = "enemy_turn"
		return
	if gm.is_game_over or gm.current_turn != "player":
		hand_state_hint = "enemy_turn"
		return
	if cost > gm.current_mana:
		hand_state_hint = "not_enough_mana"
		return
	if card_type == "minion" and gm.has_method("get_board_cards") and gm.get_board_cards("player").size() >= 7:
		hand_state_hint = "board_full"
		return
	hand_state_hint = "playable"

func _is_hand_playable() -> bool:
	return not on_board and hand_state_hint == "playable"

func _ensure_spell_tail_nodes():
	if fallback_tail_nodes.size() > 0:
		return
	for i in range(3):
		var tail = ColorRect.new()
		tail.name = "FallbackSpellTail%d" % i
		tail.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tail.color = Color(1, 1, 1, 0)
		tail.size = Vector2(24 - i * 5, 54 - i * 10)
		tail.position = Vector2(18 + i * 6, 48 + i * 5)
		tail.rotation = deg_to_rad(-28 + i * 6)
		tail.pivot_offset = tail.size / 2.0
		tail.visible = false
		fallback_art.add_child(tail)
		fallback_art.move_child(tail, 0)
		fallback_tail_nodes.append(tail)

func _update_spell_tail_effect(delta: float):
	if fallback_tail_nodes.is_empty():
		return
	var should_show = fallback_art and fallback_art.visible and card_type == "spell" and is_hovered and not on_board
	for i in range(fallback_tail_nodes.size()):
		var tail: ColorRect = fallback_tail_nodes[i]
		if not is_instance_valid(tail):
			continue
		if not should_show:
			tail.modulate.a = lerp(tail.modulate.a, 0.0, 12.0 * delta)
			tail.visible = tail.modulate.a > 0.01
			continue
		tail.visible = true
		var school_color = _get_spell_tail_color()
		var pulse = 0.5 + 0.5 * sin(pulse_time * (4.2 + i))
		var alpha = 0.08 + 0.1 * pulse - i * 0.018
		tail.color = Color(school_color.r, school_color.g, school_color.b, alpha)
		var x_offset = 16.0 + i * 7.0 + sin(pulse_time * (3.5 + i)) * (2.0 + i)
		var y_offset = 44.0 + i * 8.0 + cos(pulse_time * (2.8 + i)) * 2.0
		tail.position = Vector2(x_offset, y_offset)
		tail.rotation = deg_to_rad(-34 + i * 8 + sin(pulse_time * (2.0 + i)) * 4.0)
		tail.scale = tail.scale.lerp(Vector2.ONE * (1.0 + pulse * 0.06), 10.0 * delta)
		tail.modulate.a = lerp(tail.modulate.a, 1.0, 10.0 * delta)

func _get_spell_tail_color() -> Color:
	match spell_school:
		"fire":
			return Color(1.0, 0.52, 0.18, 1.0)
		"frost":
			return Color(0.58, 0.88, 1.0, 1.0)
		"arcane":
			return Color(0.84, 0.58, 1.0, 1.0)
		"battle":
			return Color(0.84, 0.76, 0.5, 1.0)
		_:
			return _get_fallback_accent_color()

func _maybe_animate_stat_gems(attack_changed: bool, health_changed: bool):
	var has_fallback_gems = fallback_art and fallback_art.visible
	var has_art_gems = background and background.visible
	if not has_fallback_gems and not has_art_gems:
		return
	if fallback_attack_gem and has_fallback_gems and attack_changed and last_display_attack != -999:
		_pulse_node(fallback_attack_gem, Vector2(1.22, 1.22))
	if fallback_health_gem and has_fallback_gems and health_changed and last_display_health != -999:
		_pulse_node(fallback_health_gem, Vector2(1.22, 1.22))
	if fallback_spell_gem and has_fallback_gems and card_type == "spell" and (attack_changed or health_changed):
		_pulse_node(fallback_spell_gem, Vector2(1.16, 1.16))
	if art_attack_gem and has_art_gems and attack_changed and last_display_attack != -999:
		_pulse_node(art_attack_gem, Vector2(1.16, 1.16))
	if art_health_gem and has_art_gems and health_changed and last_display_health != -999:
		_pulse_node(art_health_gem, Vector2(1.16, 1.16))

func _pulse_node(node: Control, peak_scale: Vector2):
	node.pivot_offset = node.size / 2.0
	var tween = get_tree().create_tween()
	tween.tween_property(node, "scale", peak_scale, 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(node, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _play_fallback_intro_if_needed():
	if fallback_intro_played or not fallback_art or not fallback_art.visible:
		return
	fallback_intro_played = true
	fallback_art.modulate.a = 0.0
	var intro_peak := _get_intro_peak_scale()
	var intro_duration := _get_intro_duration()
	if fallback_inner_glow:
		fallback_inner_glow.modulate.a = 0.0
	var tween = get_tree().create_tween()
	tween.tween_property(fallback_art, "modulate:a", 1.0, intro_duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if fallback_inner_glow:
		tween.parallel().tween_property(fallback_inner_glow, "modulate:a", 1.0, intro_duration * 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(fallback_inner_glow, "scale", intro_peak, intro_duration * 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(fallback_inner_glow, "scale", Vector2.ONE, intro_duration * 0.6).set_delay(intro_duration * 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _get_intro_peak_scale() -> Vector2:
	match rarity:
		"rare":
			return Vector2(1.1, 1.1)
		"uncommon":
			return Vector2(1.07, 1.07)
		_:
			return Vector2(1.04, 1.04)

func _get_intro_duration() -> float:
	match rarity:
		"rare":
			return 0.28
		"uncommon":
			return 0.22
		_:
			return 0.18

func execute_attack(target_node: Node):
	if not is_inside_tree() or not on_board or not can_attack:
		return
	
	exhaust()
	var start_local_pos = position
	var start_pos = global_position
	var target_pos = target_node.global_position + (target_node.size / 2.0) - (size / 2.0)
	var windup_dir = (start_pos - target_pos).normalized()
	top_level = true
	global_position = start_pos
	z_index = 100
	
	var tween = get_tree().create_tween()
	tween.tween_property(self, "scale", Vector2(0.96, 1.06), 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, "global_position", start_pos + windup_dir * 26.0 + Vector2(0, 12), 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "global_position", target_pos, 0.12).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(self, "scale", Vector2(1.06, 0.98), 0.1).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.tween_callback(func():
		var gm = get_tree().get_first_node_in_group("game_manager")
		if gm and gm.has_method("spawn_attack_impact"):
			gm.spawn_attack_impact(target_node)
		if gm and gm.has_method("update_damage_replay"):
			var target_name = target_node.name
			if gm.has_method("_get_target_display_name"):
				target_name = gm._get_target_display_name(target_node)
			gm.update_damage_replay(card_name, target_name, attack)
		if target_node.has_method("take_damage"):
			target_node.take_damage(attack)
		if freeze_on_damage and target_node.has_method("freeze"):
			target_node.freeze()
		if target_node is Card:
			take_damage(target_node.attack)
	)
	tween.tween_property(self, "global_position", start_pos, 0.2).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_callback(func():
		top_level = false
		position = start_local_pos
		z_index = 0
		if get_parent() and get_parent().has_method("queue_sort"):
			get_parent().queue_sort()
	)

func take_damage(amount: int):
	if amount <= 0:
		return
	if has_divine_shield:
		has_divine_shield = false
		if fallback_art and fallback_art.visible:
			_spawn_fallback_micro_particles("shield_break")
		var gm_shield = get_tree().get_first_node_in_group("game_manager")
		if gm_shield and gm_shield.has_method("spawn_divine_shield_break"):
			gm_shield.spawn_divine_shield_break(global_position + size / 2.0)
		update_ui()
		return
	health -= amount
	damage_flash_time = 0.28
	update_ui()
	
	var gm = get_tree().get_first_node_in_group("game_manager")
	if gm and gm.has_method("spawn_damage_text"):
		gm.spawn_damage_text(self, amount)
	
	var orig_pos = position
	var orig_scale = scale
	var hit_dir := Vector2.LEFT if owner_side == "player" else Vector2.RIGHT
	var tween = get_tree().create_tween()
	tween.tween_property(self, "position", orig_pos + hit_dir * 16.0 + Vector2(0, 4), 0.055).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, "scale", Vector2(1.04, 0.96), 0.05).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "position", orig_pos - hit_dir * 8.0, 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.parallel().tween_property(self, "scale", Vector2(0.98, 1.02), 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(self, "position", orig_pos, 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, "scale", orig_scale, 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	
	if health <= 0:
		die()

func die():
	var gm = get_tree().get_first_node_in_group("game_manager")
	if gm and gm.has_method("resolve_deathrattle"):
		gm.resolve_deathrattle(self)
	if gm and gm.has_method("register_minion_death"):
		gm.register_minion_death(self)
	if fallback_art and fallback_art.visible:
		_spawn_fallback_micro_particles("death")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_level = true
	z_index = 200
	var burst = CPUParticles2D.new()
	burst.amount = 28
	burst.lifetime = 0.45
	burst.explosiveness = 1.0
	burst.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	burst.emission_sphere_radius = 12.0
	burst.spread = 180.0
	burst.initial_velocity_min = 40.0
	burst.initial_velocity_max = 130.0
	burst.gravity = Vector2(0, -80)
	var grad = Gradient.new()
	grad.add_point(0.0, Color(1.0, 0.95, 0.75, 1.0))
	grad.add_point(0.4, Color(0.95, 0.5, 0.15, 0.9))
	grad.add_point(1.0, Color(0.2, 0.2, 0.2, 0.0))
	burst.color_ramp = grad
	burst.emitting = true
	add_child(burst)
	var death_start = global_position
	var death_dir := Vector2(0.0, -28.0 if owner_side == "player" else 28.0)
	var tween = get_tree().create_tween()
	tween.tween_property(self, "global_position", death_start + death_dir, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, "scale", Vector2(0.82, 0.82), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	tween.parallel().tween_property(self, "modulate:a", 0.0, 0.18)
	tween.parallel().tween_property(self, "rotation_degrees", rotation_degrees + randf_range(-12.0, 12.0), 0.18)
	tween.tween_callback(queue_free)

func _spawn_fallback_micro_particles(effect_kind: String):
	var host = get_tree().current_scene
	if host == null:
		host = get_tree().root
	if host == null:
		return
	var burst = CPUParticles2D.new()
	burst.top_level = true
	burst.global_position = global_position + size / 2.0
	burst.z_index = 250
	burst.one_shot = true
	burst.emitting = false
	burst.local_coords = false
	burst.explosiveness = 1.0
	burst.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	burst.emission_sphere_radius = 8.0
	burst.spread = 180.0
	burst.gravity = Vector2.ZERO
	var gradient = Gradient.new()
	match effect_kind:
		"attack_start":
			burst.amount = 14
			burst.lifetime = 0.22
			burst.initial_velocity_min = 60.0
			burst.initial_velocity_max = 110.0
			burst.direction = Vector2(0.9, -0.2)
			burst.spread = 24.0
			var rush = _get_fallback_accent_color()
			gradient.add_point(0.0, Color(1.0, 0.98, 0.9, 1.0))
			gradient.add_point(0.35, Color(rush.r, rush.g, rush.b, 0.85))
			gradient.add_point(1.0, Color(rush.r, rush.g, rush.b, 0.0))
		"spell_cast":
			burst.amount = 20
			burst.lifetime = 0.28
			burst.initial_velocity_min = 42.0
			burst.initial_velocity_max = 96.0
			burst.direction = Vector2(0.55, -0.85)
			burst.spread = 38.0
			var cast_color = _get_spell_tail_color()
			gradient.add_point(0.0, Color(1.0, 0.98, 0.94, 1.0))
			gradient.add_point(0.3, Color(cast_color.r, cast_color.g, cast_color.b, 0.95))
			gradient.add_point(1.0, Color(cast_color.r, cast_color.g, cast_color.b, 0.0))
		"shield_break":
			burst.amount = 18
			burst.lifetime = 0.32
			burst.initial_velocity_min = 24.0
			burst.initial_velocity_max = 72.0
			gradient.add_point(0.0, Color(1.0, 0.96, 0.66, 1.0))
			gradient.add_point(0.45, Color(1.0, 0.84, 0.36, 0.9))
			gradient.add_point(1.0, Color(1.0, 1.0, 0.82, 0.0))
		_:
			var accent = _get_fallback_accent_color()
			burst.amount = 24
			burst.lifetime = 0.42
			burst.initial_velocity_min = 30.0
			burst.initial_velocity_max = 96.0
			gradient.add_point(0.0, Color(1.0, 0.98, 0.92, 1.0))
			gradient.add_point(0.35, Color(accent.r, accent.g, accent.b, 0.9))
			gradient.add_point(1.0, Color(accent.r * 0.4, accent.g * 0.4, accent.b * 0.4, 0.0))
	burst.color_ramp = gradient
	host.add_child(burst)
	burst.emitting = true
	var cleanup = get_tree().create_tween()
	cleanup.tween_interval(burst.lifetime + 0.08)
	cleanup.tween_callback(burst.queue_free)

func _gui_input(event):
	if not on_board and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var gm = get_tree().get_first_node_in_group("game_manager")
		if gm and card_type == "minion" and event.double_click:
			print("点击手牌随从: ", card_name, " 费用=", cost)
			if gm.play_hand_minion(self):
				accept_event()
				return
		if gm and card_type == "spell":
			if fallback_art and fallback_art.visible:
				_spawn_fallback_micro_particles("spell_cast")
			gm.play_hand_spell(self)
			accept_event()
			return
	
	if on_board and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var gm = get_tree().get_first_node_in_group("game_manager")
		if gm and gm.targeting_mode:
			gm.resolve_targeting(self)
			accept_event()

func _can_drop_data(at_position: Vector2, data: Variant) -> bool:
	if not on_board:
		return false
	if typeof(data) != TYPE_DICTIONARY or not data.has("type") or data["type"] != "attack":
		return false
	
	var attacker = data["attacker"]
	if attacker == null or attacker == self:
		return false
	var attacker_side = ""
	if "owner_side" in attacker:
		attacker_side = attacker.owner_side
	elif attacker.is_in_group("player_hero"):
		attacker_side = "player"
	elif attacker.is_in_group("enemy_hero"):
		attacker_side = "enemy"
	var attacker_can_attack = false
	if "can_attack" in attacker:
		attacker_can_attack = attacker.can_attack
	elif attacker.has_method("can_make_weapon_attack"):
		attacker_can_attack = attacker.can_make_weapon_attack()
	if not attacker_can_attack or attacker_side == owner_side:
		return false
	
	if not is_taunt:
		var gm = get_tree().get_first_node_in_group("game_manager")
		if gm and gm.has_method("has_taunt_minions") and gm.has_taunt_minions(owner_side):
			return false
	
	return true

func _drop_data(at_position: Vector2, data: Variant) -> void:
	if _can_drop_data(at_position, data):
		var attacker = data["attacker"]
		attacker.execute_attack(self)
