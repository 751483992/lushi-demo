extends Node

@onready var ui_root = $".."
@onready var end_turn_btn = $"../PlayerUI/EndTurnButton"
@onready var mana_tray = $"../PlayerUI/ManaTray"
@onready var mana_label = $"../PlayerUI/ManaTray/ManaVBox/ManaContainer/ManaLabel"
@onready var mana_spent_label = $"../PlayerUI/ManaTray/ManaVBox/SpentLabel"
@onready var enemy_mana_tray = $"../EnemyUI/ManaTray"
@onready var enemy_mana_label = $"../EnemyUI/ManaTray/ManaVBox/ManaContainer/ManaLabel"
@onready var enemy_mana_spent_label = $"../EnemyUI/ManaTray/ManaVBox/SpentLabel"
@onready var turn_label = $"../PlayerUI/TurnLabel"
@onready var event_banner = $"../EventBanner"
@onready var event_banner_label = $"../EventBanner/BannerLabel"
@onready var history_panel = $"../HistoryPanel"
@onready var history_title = $"../HistoryPanel/MarginContainer/VBoxContainer/HistoryTitle"
@onready var history_log = $"../HistoryPanel/MarginContainer/VBoxContainer/HistoryLog"
@onready var graveyard_panel = $"../GraveyardPanel"
@onready var graveyard_title = $"../GraveyardPanel/MarginContainer/VBoxContainer/GraveyardTitle"
@onready var player_graveyard_label = $"../GraveyardPanel/MarginContainer/VBoxContainer/PlayerGraveyardLabel"
@onready var enemy_graveyard_label = $"../GraveyardPanel/MarginContainer/VBoxContainer/EnemyGraveyardLabel"
@onready var deck_identity_panel = $"../DeckIdentityPanel"
@onready var identity_title = $"../DeckIdentityPanel/MarginContainer/VBoxContainer/IdentityTitle"
@onready var player_identity_label = $"../DeckIdentityPanel/MarginContainer/VBoxContainer/PlayerIdentityLabel"
@onready var enemy_identity_label = $"../DeckIdentityPanel/MarginContainer/VBoxContainer/EnemyIdentityLabel"
@onready var lethal_panel = $"../LethalPanel"
@onready var lethal_label = $"../LethalPanel/LethalLabel"
@onready var enemy_intent_panel = $"../EnemyIntentPanel"
@onready var enemy_intent_label = $"../EnemyIntentPanel/EnemyIntentLabel"
@onready var damage_replay_panel = $"../DamageReplayPanel"
@onready var damage_replay_label = $"../DamageReplayPanel/DamageReplayLabel"
@onready var player_ui = $"../PlayerUI"
@onready var enemy_ui = $"../EnemyUI"

var board_shell: Control
var player_turn_well: PanelContainer
var enemy_corner_well: PanelContainer
var player_mana_rack: VBoxContainer
var player_mana_gems: Array[Panel] = []
var left_status_slots: Dictionary = {}

func _ready():
	_enable_info_panels()
	_style_end_turn_button()
	_style_mana_tray(mana_tray)
	_style_mana_tray(enemy_mana_tray)
	_style_mana_label(mana_label)
	_style_mana_label(enemy_mana_label)
	_style_spent_label(mana_spent_label)
	_style_spent_label(enemy_mana_spent_label)
	_style_turn_label()
	_style_event_banner()
	_style_history_panel()
	_style_graveyard_panel()
	_style_identity_panel()
	_style_lethal_panel()
	_style_enemy_intent_panel()
	_style_damage_replay_panel()
	call_deferred("_build_shell_and_layout")

func _build_shell_and_layout():
	_build_board_shell()
	_reposition_embedded_ui()

func _build_board_shell():
	if not ui_root:
		return
	board_shell = Control.new()
	board_shell.name = "BoardShell"
	board_shell.set_anchors_preset(Control.PRESET_FULL_RECT)
	board_shell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.add_child(board_shell)
	ui_root.move_child(board_shell, 0)

	var top_rope := ColorRect.new()
	top_rope.color = Color(0.8, 0.63, 0.36, 0.0)
	top_rope.anchor_left = 0.14
	top_rope.anchor_right = 0.86
	top_rope.anchor_top = 0.5
	top_rope.anchor_bottom = 0.5
	top_rope.offset_top = -2.0
	top_rope.offset_bottom = 2.0
	board_shell.add_child(top_rope)

	var mid_rope_glow := ColorRect.new()
	mid_rope_glow.color = Color(1.0, 0.86, 0.55, 0.0)
	mid_rope_glow.anchor_left = 0.14
	mid_rope_glow.anchor_right = 0.86
	mid_rope_glow.anchor_top = 0.5
	mid_rope_glow.anchor_bottom = 0.5
	mid_rope_glow.offset_top = -6.0
	mid_rope_glow.offset_bottom = 6.0
	board_shell.add_child(mid_rope_glow)

	_build_side_rail(true)
	_build_side_rail(false)

	player_turn_well = _make_shell_panel(Color(0.3, 0.2, 0.1, 0.88), Color(0.74, 0.62, 0.42, 0.9), 34)
	player_turn_well.name = "PlayerTurnWell"
	player_turn_well.anchor_left = 1.0
	player_turn_well.anchor_top = 0.5
	player_turn_well.anchor_right = 1.0
	player_turn_well.anchor_bottom = 1.0
	player_turn_well.offset_left = -180.0
	player_turn_well.offset_top = -22.0
	player_turn_well.offset_right = -12.0
	player_turn_well.offset_bottom = -10.0
	board_shell.add_child(player_turn_well)

	var player_turn_inner := MarginContainer.new()
	player_turn_inner.set_anchors_preset(Control.PRESET_FULL_RECT)
	player_turn_inner.add_theme_constant_override("margin_left", 8)
	player_turn_inner.add_theme_constant_override("margin_top", 10)
	player_turn_inner.add_theme_constant_override("margin_right", 8)
	player_turn_inner.add_theme_constant_override("margin_bottom", 10)
	player_turn_well.add_child(player_turn_inner)

	var player_turn_slot := VBoxContainer.new()
	player_turn_slot.alignment = BoxContainer.ALIGNMENT_END
	player_turn_slot.add_theme_constant_override("separation", 4)
	player_turn_inner.add_child(player_turn_slot)

	var player_plaque := Label.new()
	player_plaque.text = "玩家"
	player_plaque.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	player_plaque.add_theme_font_size_override("font_size", 14)
	player_plaque.add_theme_color_override("font_color", Color(1.0, 0.9, 0.72, 0.92))
	player_turn_slot.add_child(player_plaque)

	var turn_inset := PanelContainer.new()
	turn_inset.custom_minimum_size = Vector2(0, 82)
	var inset_style := StyleBoxFlat.new()
	inset_style.bg_color = Color(0.16, 0.11, 0.07, 0.95)
	inset_style.border_color = Color(0.18, 0.12, 0.05, 1.0)
	inset_style.border_width_left = 3
	inset_style.border_width_right = 3
	inset_style.border_width_top = 3
	inset_style.border_width_bottom = 3
	inset_style.corner_radius_top_left = 24
	inset_style.corner_radius_top_right = 24
	inset_style.corner_radius_bottom_left = 24
	inset_style.corner_radius_bottom_right = 24
	turn_inset.add_theme_stylebox_override("panel", inset_style)
	player_turn_slot.add_child(turn_inset)

	player_mana_rack = VBoxContainer.new()
	player_mana_rack.alignment = BoxContainer.ALIGNMENT_END
	player_mana_rack.add_theme_constant_override("separation", 2)
	player_mana_rack.anchor_left = 1.0
	player_mana_rack.anchor_top = 0.32
	player_mana_rack.anchor_right = 1.0
	player_mana_rack.anchor_bottom = 0.82
	player_mana_rack.offset_left = -62.0
	player_mana_rack.offset_right = -20.0
	board_shell.add_child(player_mana_rack)
	for i in range(10):
		var gem_slot := Panel.new()
		gem_slot.custom_minimum_size = Vector2(38, 18)
		var gem_style := StyleBoxFlat.new()
		gem_style.bg_color = Color(0.12, 0.16, 0.22, 0.95)
		gem_style.border_color = Color(0.42, 0.5, 0.62, 0.9)
		gem_style.border_width_left = 2
		gem_style.border_width_right = 2
		gem_style.border_width_top = 2
		gem_style.border_width_bottom = 2
		gem_style.corner_radius_top_left = 12
		gem_style.corner_radius_top_right = 12
		gem_style.corner_radius_bottom_left = 12
		gem_style.corner_radius_bottom_right = 12
		gem_slot.add_theme_stylebox_override("panel", gem_style)
		player_mana_rack.add_child(gem_slot)
		player_mana_gems.append(gem_slot)

		var gem_core := ColorRect.new()
		gem_core.name = "GemCore"
		gem_core.anchor_left = 0.5
		gem_core.anchor_top = 0.5
		gem_core.anchor_right = 0.5
		gem_core.anchor_bottom = 0.5
		gem_core.offset_left = -12.0
		gem_core.offset_top = -8.0
		gem_core.offset_right = 12.0
		gem_core.offset_bottom = 8.0
		gem_core.color = Color(0.24, 0.46, 0.72, 0.6)
		gem_slot.add_child(gem_core)

	enemy_corner_well = _make_shell_panel(Color(0.18, 0.15, 0.12, 0.82), Color(0.62, 0.56, 0.46, 0.82), 26)
	enemy_corner_well.name = "EnemyCornerWell"
	enemy_corner_well.anchor_left = 1.0
	enemy_corner_well.anchor_top = 0.0
	enemy_corner_well.anchor_right = 1.0
	enemy_corner_well.anchor_bottom = 0.0
	enemy_corner_well.offset_left = -216.0
	enemy_corner_well.offset_top = 10.0
	enemy_corner_well.offset_right = -12.0
	enemy_corner_well.offset_bottom = 84.0
	board_shell.add_child(enemy_corner_well)

func _build_side_rail(is_left: bool):
	var rail := _make_shell_panel(Color(0.16, 0.12, 0.08, 0.88), Color(0.68, 0.56, 0.34, 0.84), 28)
	rail.name = "LeftRail" if is_left else "RightRail"
	rail.anchor_left = 0.0 if is_left else 1.0
	rail.anchor_right = 0.0 if is_left else 1.0
	rail.anchor_top = 0.08
	rail.anchor_bottom = 0.92
	if is_left:
		rail.offset_left = 6.0
		rail.offset_right = 58.0
	else:
		rail.offset_left = -58.0
		rail.offset_right = -6.0
	board_shell.add_child(rail)

	var inner := MarginContainer.new()
	inner.set_anchors_preset(Control.PRESET_FULL_RECT)
	inner.add_theme_constant_override("margin_left", 4)
	inner.add_theme_constant_override("margin_top", 8)
	inner.add_theme_constant_override("margin_right", 4)
	inner.add_theme_constant_override("margin_bottom", 8)
	rail.add_child(inner)

	var stack := VBoxContainer.new()
	stack.alignment = BoxContainer.ALIGNMENT_CENTER
	stack.size_flags_vertical = Control.SIZE_EXPAND_FILL
	stack.add_theme_constant_override("separation", 6)
	inner.add_child(stack)

	if is_left:
		_build_left_status_stack(stack)
		return

	for i in range(10):
		var slot := Panel.new()
		slot.custom_minimum_size = Vector2(0, 22)
		var slot_style := StyleBoxFlat.new()
		slot_style.bg_color = Color(0.1, 0.08, 0.06, 0.9)
		slot_style.border_color = Color(0.42, 0.34, 0.2, 0.88)
		slot_style.border_width_left = 2
		slot_style.border_width_right = 2
		slot_style.border_width_top = 2
		slot_style.border_width_bottom = 2
		slot_style.corner_radius_top_left = 10
		slot_style.corner_radius_top_right = 10
		slot_style.corner_radius_bottom_left = 10
		slot_style.corner_radius_bottom_right = 10
		slot.add_theme_stylebox_override("panel", slot_style)
		stack.add_child(slot)

		var gem := ColorRect.new()
		gem.set_anchors_preset(Control.PRESET_CENTER)
		gem.offset_left = -8.0
		gem.offset_top = -8.0
		gem.offset_right = 8.0
		gem.offset_bottom = 8.0
		gem.color = Color(0.3, 0.68, 1.0, 0.56)
		slot.add_child(gem)

func _build_left_status_stack(stack: VBoxContainer):
	var defs = [
		{"key":"damage","icon":"伤","color":Color(1.0, 0.78, 0.42, 0.9), "label":"伤害"},
		{"key":"history","icon":"记","color":Color(0.96, 0.88, 0.66, 0.9), "label":"历史"},
		{"key":"graveyard","icon":"墓","color":Color(0.84, 0.76, 1.0, 0.9), "label":"墓地"}
	]
	for def in defs:
		var slot := PanelContainer.new()
		slot.custom_minimum_size = Vector2(0, 42)
		var slot_style := StyleBoxFlat.new()
		slot_style.bg_color = Color(0.1, 0.08, 0.06, 0.94)
		slot_style.border_color = Color(0.42, 0.34, 0.2, 0.9)
		slot_style.border_width_left = 2
		slot_style.border_width_right = 2
		slot_style.border_width_top = 2
		slot_style.border_width_bottom = 2
		slot_style.corner_radius_top_left = 12
		slot_style.corner_radius_top_right = 12
		slot_style.corner_radius_bottom_left = 12
		slot_style.corner_radius_bottom_right = 12
		slot.add_theme_stylebox_override("panel", slot_style)
		stack.add_child(slot)

		var margin := MarginContainer.new()
		margin.set_anchors_preset(Control.PRESET_FULL_RECT)
		margin.add_theme_constant_override("margin_left", 3)
		margin.add_theme_constant_override("margin_top", 3)
		margin.add_theme_constant_override("margin_right", 3)
		margin.add_theme_constant_override("margin_bottom", 3)
		slot.add_child(margin)

		var col := VBoxContainer.new()
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		col.add_theme_constant_override("separation", 2)
		margin.add_child(col)

		var icon := Label.new()
		icon.name = "Icon"
		icon.text = str(def["icon"])
		icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		icon.add_theme_font_size_override("font_size", 16)
		icon.add_theme_color_override("font_color", def["color"])
		icon.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
		icon.add_theme_constant_override("outline_size", 3)
		col.add_child(icon)

		var value := Label.new()
		value.name = "Value"
		value.text = "--"
		value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		value.add_theme_font_size_override("font_size", 9)
		value.add_theme_color_override("font_color", Color(0.95, 0.93, 0.88, 0.92))
		value.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		col.add_child(value)

		left_status_slots[str(def["key"])] = {
			"panel": slot,
			"value": value,
			"icon": icon,
			"base_color": def["color"]
		}

func _make_shell_panel(bg_color: Color, border_color: Color, radius: int) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var style := StyleBoxFlat.new()
	style.bg_color = bg_color
	style.border_color = border_color
	style.border_width_left = 4
	style.border_width_right = 4
	style.border_width_top = 4
	style.border_width_bottom = 4
	style.corner_radius_top_left = radius
	style.corner_radius_top_right = radius
	style.corner_radius_bottom_left = radius
	style.corner_radius_bottom_right = radius
	style.shadow_color = Color(0, 0, 0, 0.5)
	style.shadow_size = 12
	panel.add_theme_stylebox_override("panel", style)
	return panel

func _reposition_embedded_ui():
	if enemy_ui:
		enemy_ui.offset_left = -176.0
		enemy_ui.offset_top = 12.0
		enemy_ui.offset_right = -22.0
		enemy_ui.offset_bottom = 86.0
	if player_ui:
		player_ui.offset_left = -156.0
		player_ui.offset_top = -132.0
		player_ui.offset_right = -18.0
		player_ui.offset_bottom = -14.0
	if end_turn_btn:
		end_turn_btn.custom_minimum_size = Vector2(118, 58)
	if mana_tray:
		mana_tray.visible = false
	if mana_label:
		mana_label.visible = false
	if mana_spent_label:
		mana_spent_label.visible = false

func _enable_info_panels():
	if history_panel:
		history_panel.visible = true
		history_panel.modulate.a = 0.78
	if graveyard_panel:
		graveyard_panel.visible = true
		graveyard_panel.modulate.a = 0.74
	if deck_identity_panel:
		deck_identity_panel.visible = true
		deck_identity_panel.modulate.a = 0.72
	if lethal_panel:
		lethal_panel.visible = false
	if enemy_intent_panel:
		enemy_intent_panel.visible = false
	if damage_replay_panel:
		damage_replay_panel.visible = true
		damage_replay_panel.modulate.a = 0.84

func _style_end_turn_button():
	var normal_style = StyleBoxFlat.new()
	normal_style.bg_color = Color(0.94, 0.78, 0.28, 1.0)
	normal_style.corner_radius_top_left = 24
	normal_style.corner_radius_top_right = 24
	normal_style.corner_radius_bottom_left = 24
	normal_style.corner_radius_bottom_right = 24
	normal_style.border_width_left = 4
	normal_style.border_width_right = 4
	normal_style.border_width_top = 4
	normal_style.border_width_bottom = 4
	normal_style.border_color = Color(0.46, 0.28, 0.08, 1.0)
	
	var hover_style = normal_style.duplicate()
	hover_style.bg_color = Color(1.0, 0.84, 0.36, 1.0)
	
	var pressed_style = normal_style.duplicate()
	pressed_style.bg_color = Color(0.72, 0.5, 0.14, 1.0)
	
	end_turn_btn.add_theme_stylebox_override("normal", normal_style)
	end_turn_btn.add_theme_stylebox_override("hover", hover_style)
	end_turn_btn.add_theme_stylebox_override("pressed", pressed_style)
	end_turn_btn.add_theme_color_override("font_color", Color(0.16, 0.08, 0.02, 1.0))
	end_turn_btn.add_theme_font_size_override("font_size", 24)
	
	# Add a shadow
	normal_style.shadow_color = Color(0,0,0,0.5)
	normal_style.shadow_size = 12

func _style_mana_tray(target: PanelContainer):
	if not target:
		return
	var tray_style = StyleBoxFlat.new()
	tray_style.bg_color = Color(0.14, 0.11, 0.09, 0.9)
	tray_style.border_width_left = 3
	tray_style.border_width_right = 3
	tray_style.border_width_top = 3
	tray_style.border_width_bottom = 3
	tray_style.border_color = Color(0.54, 0.44, 0.28, 1.0)
	tray_style.corner_radius_top_left = 22
	tray_style.corner_radius_bottom_left = 22
	tray_style.corner_radius_top_right = 22
	tray_style.corner_radius_bottom_right = 22
	
	target.add_theme_stylebox_override("panel", tray_style)

func sync_player_mana_rack(available_mana: int, max_available_mana: int):
	if player_mana_gems.is_empty():
		return
	for i in range(player_mana_gems.size()):
		var gem_slot := player_mana_gems[i]
		if not is_instance_valid(gem_slot):
			continue
		var gem_core: ColorRect = gem_slot.get_node_or_null("GemCore")
		var is_unlocked := i < max_available_mana
		var is_filled := i < available_mana
		var style := gem_slot.get_theme_stylebox("panel")
		if style is StyleBoxFlat:
			var slot_style := style.duplicate()
			slot_style.bg_color = Color(0.14, 0.18, 0.26, 0.96) if is_unlocked else Color(0.08, 0.08, 0.1, 0.92)
			slot_style.border_color = Color(0.64, 0.82, 1.0, 0.96) if is_filled else (Color(0.34, 0.44, 0.56, 0.88) if is_unlocked else Color(0.2, 0.24, 0.28, 0.8))
			gem_slot.add_theme_stylebox_override("panel", slot_style)
		if gem_core:
			if is_filled:
				gem_core.color = Color(0.34, 0.82, 1.0, 0.95)
			elif is_unlocked:
				gem_core.color = Color(0.24, 0.42, 0.68, 0.5)
			else:
				gem_core.color = Color(0.12, 0.16, 0.2, 0.28)

func sync_left_status_rail(damage_text: String, history_count: int, player_gy: int, enemy_gy: int):
	_update_status_slot("damage", _compact_status_text(damage_text))
	_update_status_slot("history", "记录%d" % history_count)
	_update_status_slot("graveyard", "我%d 敌%d" % [player_gy, enemy_gy])

func _compact_status_text(text: String) -> String:
	if text == "":
		return "--"
	var compact := text.replace("敌方意图：", "").replace("场面压力：", "压力 ").replace("最近伤害：", "")
	if compact.length() > 18:
		compact = compact.substr(0, 18)
	return compact

func _update_status_slot(key: String, value_text: String):
	if not left_status_slots.has(key):
		return
	var slot: Dictionary = left_status_slots[key]
	var value: Label = slot["value"]
	var icon: Label = slot["icon"]
	var panel: PanelContainer = slot["panel"]
	var base_color: Color = slot["base_color"]
	if value:
		value.text = value_text
	if icon:
		icon.modulate = Color(1, 1, 1, 1)
	if panel:
		var slot_style = panel.get_theme_stylebox("panel")
		if slot_style is StyleBoxFlat:
			var style: StyleBoxFlat = slot_style.duplicate()
			var active := value_text != "--"
			style.border_color = base_color if active else Color(0.42, 0.34, 0.2, 0.9)
			style.bg_color = Color(0.14, 0.11, 0.08, 0.96) if active else Color(0.1, 0.08, 0.06, 0.94)
			panel.add_theme_stylebox_override("panel", style)

func _style_mana_label(target: Label):
	if not target:
		return
	var style = StyleBoxFlat.new()
	# Blue oval background matches Hearthstone text capsule
	style.bg_color = Color(0.1, 0.4, 0.8, 1.0)
	style.corner_radius_top_left = 20
	style.corner_radius_top_right = 20
	style.corner_radius_bottom_left = 20
	style.corner_radius_bottom_right = 20
	
	style.border_width_left = 2
	style.border_width_right = 2
	style.border_width_top = 2
	style.border_width_bottom = 2
	style.border_color = Color(0.6, 0.8, 1.0, 1) # Light blue edge
	
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 4
	style.content_margin_bottom = 4
	
	target.add_theme_stylebox_override("normal", style)
	target.add_theme_color_override("font_color", Color(1, 1, 1, 1))
	target.add_theme_font_size_override("font_size", 18)

func _style_spent_label(target: Label):
	if not target:
		return
	target.add_theme_color_override("font_color", Color(0.86, 0.93, 1.0, 1.0))
	target.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	target.add_theme_constant_override("outline_size", 3)

func _style_turn_label():
	turn_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.8, 1.0))
	turn_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	turn_label.add_theme_constant_override("outline_size", 4)

func _style_event_banner():
	var banner_style = StyleBoxFlat.new()
	banner_style.bg_color = Color(0.08, 0.06, 0.02, 0.86)
	banner_style.border_width_left = 4
	banner_style.border_width_right = 4
	banner_style.border_width_top = 4
	banner_style.border_width_bottom = 4
	banner_style.border_color = Color(0.86, 0.72, 0.34, 1.0)
	banner_style.corner_radius_top_left = 18
	banner_style.corner_radius_top_right = 18
	banner_style.corner_radius_bottom_left = 18
	banner_style.corner_radius_bottom_right = 18
	banner_style.shadow_color = Color(0, 0, 0, 0.55)
	banner_style.shadow_size = 10
	event_banner.add_theme_stylebox_override("panel", banner_style)
	event_banner.modulate.a = 0.0
	event_banner.scale = Vector2(0.85, 0.85)
	event_banner_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.85, 1.0))
	event_banner_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	event_banner_label.add_theme_constant_override("outline_size", 6)

func _style_history_panel():
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.05, 0.05, 0.04, 0.82)
	panel_style.border_width_left = 2
	panel_style.border_width_right = 2
	panel_style.border_width_top = 2
	panel_style.border_width_bottom = 2
	panel_style.border_color = Color(0.58, 0.5, 0.34, 1.0)
	panel_style.corner_radius_top_left = 14
	panel_style.corner_radius_top_right = 14
	panel_style.corner_radius_bottom_left = 14
	panel_style.corner_radius_bottom_right = 14
	history_panel.add_theme_stylebox_override("panel", panel_style)
	history_title.add_theme_color_override("font_color", Color(1.0, 0.94, 0.82, 1.0))
	history_log.add_theme_color_override("default_color", Color(0.95, 0.92, 0.86, 1.0))
	history_log.add_theme_font_size_override("normal_font_size", 14)

func _style_graveyard_panel():
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.05, 0.04, 0.05, 0.82)
	panel_style.border_width_left = 2
	panel_style.border_width_right = 2
	panel_style.border_width_top = 2
	panel_style.border_width_bottom = 2
	panel_style.border_color = Color(0.48, 0.44, 0.56, 1.0)
	panel_style.corner_radius_top_left = 14
	panel_style.corner_radius_top_right = 14
	panel_style.corner_radius_bottom_left = 14
	panel_style.corner_radius_bottom_right = 14
	graveyard_panel.add_theme_stylebox_override("panel", panel_style)
	graveyard_title.add_theme_color_override("font_color", Color(0.92, 0.88, 1.0, 1.0))
	player_graveyard_label.add_theme_color_override("font_color", Color(0.92, 0.92, 0.96, 1.0))
	enemy_graveyard_label.add_theme_color_override("font_color", Color(0.92, 0.92, 0.96, 1.0))

func _style_identity_panel():
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.05, 0.05, 0.04, 0.84)
	panel_style.border_width_left = 2
	panel_style.border_width_right = 2
	panel_style.border_width_top = 2
	panel_style.border_width_bottom = 2
	panel_style.border_color = Color(0.72, 0.64, 0.42, 1.0)
	panel_style.corner_radius_top_left = 14
	panel_style.corner_radius_top_right = 14
	panel_style.corner_radius_bottom_left = 14
	panel_style.corner_radius_bottom_right = 14
	deck_identity_panel.add_theme_stylebox_override("panel", panel_style)
	identity_title.add_theme_color_override("font_color", Color(1.0, 0.94, 0.82, 1.0))
	player_identity_label.add_theme_color_override("font_color", Color(0.9, 0.95, 1.0, 1.0))
	enemy_identity_label.add_theme_color_override("font_color", Color(1.0, 0.88, 0.8, 1.0))

func _style_lethal_panel():
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.15, 0.05, 0.05, 0.82)
	panel_style.border_width_left = 3
	panel_style.border_width_right = 3
	panel_style.border_width_top = 3
	panel_style.border_width_bottom = 3
	panel_style.border_color = Color(0.86, 0.32, 0.24, 1.0)
	panel_style.corner_radius_top_left = 16
	panel_style.corner_radius_top_right = 16
	panel_style.corner_radius_bottom_left = 16
	panel_style.corner_radius_bottom_right = 16
	lethal_panel.add_theme_stylebox_override("panel", panel_style)
	lethal_label.add_theme_color_override("font_color", Color(1.0, 0.93, 0.9, 1.0))
	lethal_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	lethal_label.add_theme_constant_override("outline_size", 4)
	lethal_label.add_theme_font_size_override("font_size", 24)

func _style_enemy_intent_panel():
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.06, 0.08, 0.12, 0.9)
	panel_style.border_width_left = 2
	panel_style.border_width_right = 2
	panel_style.border_width_top = 2
	panel_style.border_width_bottom = 2
	panel_style.border_color = Color(0.56, 0.72, 0.9, 1.0)
	panel_style.corner_radius_top_left = 14
	panel_style.corner_radius_top_right = 14
	panel_style.corner_radius_bottom_left = 14
	panel_style.corner_radius_bottom_right = 14
	enemy_intent_panel.add_theme_stylebox_override("panel", panel_style)
	enemy_intent_label.add_theme_color_override("font_color", Color(0.92, 0.96, 1.0, 1.0))
	enemy_intent_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	enemy_intent_label.add_theme_constant_override("outline_size", 3)
	enemy_intent_label.add_theme_font_size_override("font_size", 20)

func _style_damage_replay_panel():
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = Color(0.12, 0.06, 0.04, 0.72)
	panel_style.border_width_left = 2
	panel_style.border_width_right = 2
	panel_style.border_width_top = 2
	panel_style.border_width_bottom = 2
	panel_style.border_color = Color(0.88, 0.58, 0.34, 1.0)
	panel_style.corner_radius_top_left = 14
	panel_style.corner_radius_top_right = 14
	panel_style.corner_radius_bottom_left = 14
	panel_style.corner_radius_bottom_right = 14
	damage_replay_panel.add_theme_stylebox_override("panel", panel_style)
	damage_replay_label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.88, 1.0))
	damage_replay_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	damage_replay_label.add_theme_constant_override("outline_size", 3)
