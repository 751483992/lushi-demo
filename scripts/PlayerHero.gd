extends Control
class_name PlayerHero

@onready var portrait = $Portrait
@onready var name_label = $NameLabel
@onready var hp_badge = $HPBadge
@onready var hp_label = $HPBadge/HPLabel
@onready var hero_power_btn = $HeroPowerBtn

var hp: int = 30
var armor: int = 0
var hero_power_used: bool = false
var weapon_attack: int = 0
var weapon_durability: int = 0
var attacks_performed_this_turn: int = 0
var frozen_for_turns: int = 0
var default_power_texture = preload("res://assets/fireblast.png")

var armor_badge: Panel
var armor_label: Label
var weapon_badge: Panel
var weapon_label: Label
var status_label: Label
var hp_badge_icon: Label
var armor_badge_icon: Label
var weapon_badge_icon: Label
var highlight_state: String = ""
var hero_pulse_time: float = 0.0
var hero_power_inner: TextureRect
var hero_power_glow: ColorRect
var hero_power_backplate: Panel
var hero_power_charge_ring: Panel
var hero_power_charge_core: Panel
var hero_power_icon_mask: Panel
var hero_power_hover_sweep: ColorRect
var hero_power_hovered: bool = false
var portrait_halo: Panel
var portrait_inner_glow: Panel
var portrait_frozen_shell: Panel
var portrait_frozen_haze: ColorRect
var portrait_frozen_cracks: Array = []
var portrait_nameplate: Panel
var portrait_nameplate_label: Label
var portrait_crown_gem: Panel
var thaw_flash_time: float = 0.0

func _ready():
	_apply_round_style()
	_style_hero_power()
	update_ui()
	add_to_group("player_hero")

func _raise_portrait_overlays() -> void:
	if portrait_inner_glow and portrait_inner_glow.get_parent() == portrait:
		portrait.move_child(portrait_inner_glow, portrait.get_child_count() - 1)
	if portrait_frozen_shell and portrait_frozen_shell.get_parent() == portrait:
		portrait.move_child(portrait_frozen_shell, portrait.get_child_count() - 1)
	if portrait_frozen_haze and portrait_frozen_haze.get_parent() == portrait:
		portrait.move_child(portrait_frozen_haze, portrait.get_child_count() - 1)
	for crack in portrait_frozen_cracks:
		if is_instance_valid(crack) and crack.get_parent() == portrait:
			portrait.move_child(crack, portrait.get_child_count() - 1)

func _process(delta):
	hero_pulse_time += delta
	thaw_flash_time = max(thaw_flash_time - delta, 0.0)
	_update_hero_power_fx(delta)

func _apply_round_style():
	var hp_badge_style = _build_hero_badge_style(Color(0.68, 0.12, 0.16, 1.0), Color(0.22, 0.12, 0.08, 1.0), 24, 40)
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.08, 0.08, 0.1, 1)
	style.corner_radius_top_left = 120
	style.corner_radius_top_right = 120
	style.corner_radius_bottom_left = 22
	style.corner_radius_bottom_right = 22
	
	style.border_width_left = 10
	style.border_width_right = 10
	style.border_width_top = 14
	style.border_width_bottom = 10
	style.border_color = Color(0.74, 0.64, 0.38, 1.0)
	style.corner_detail = 20
	style.shadow_color = Color(0, 0, 0, 0.55)
	style.shadow_size = 12
	
	portrait.add_theme_stylebox_override("panel", style)
	portrait.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW

	portrait_halo = Panel.new()
	portrait_halo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait_halo.set_anchors_preset(Control.PRESET_FULL_RECT)
	portrait_halo.offset_left = -10
	portrait_halo.offset_top = -12
	portrait_halo.offset_right = 10
	portrait_halo.offset_bottom = 14
	var halo_style = StyleBoxFlat.new()
	halo_style.bg_color = Color(0.22, 0.52, 1.0, 0.08)
	halo_style.border_color = Color(0.82, 0.72, 0.4, 0.35)
	halo_style.border_width_left = 3
	halo_style.border_width_right = 3
	halo_style.border_width_top = 3
	halo_style.border_width_bottom = 3
	halo_style.corner_radius_top_left = 124
	halo_style.corner_radius_top_right = 124
	halo_style.corner_radius_bottom_left = 26
	halo_style.corner_radius_bottom_right = 26
	portrait_halo.add_theme_stylebox_override("panel", halo_style)
	add_child(portrait_halo)
	move_child(portrait_halo, 0)

	portrait_inner_glow = Panel.new()
	portrait_inner_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait_inner_glow.set_anchors_preset(Control.PRESET_FULL_RECT)
	portrait_inner_glow.offset_left = 8
	portrait_inner_glow.offset_top = 10
	portrait_inner_glow.offset_right = -8
	portrait_inner_glow.offset_bottom = -10
	var inner_style = StyleBoxFlat.new()
	inner_style.bg_color = Color(0.48, 0.72, 1.0, 0.08)
	inner_style.corner_radius_top_left = 100
	inner_style.corner_radius_top_right = 100
	inner_style.corner_radius_bottom_left = 18
	inner_style.corner_radius_bottom_right = 18
	portrait_inner_glow.add_theme_stylebox_override("panel", inner_style)
	portrait.add_child(portrait_inner_glow)

	portrait_frozen_shell = Panel.new()
	portrait_frozen_shell.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait_frozen_shell.set_anchors_preset(Control.PRESET_FULL_RECT)
	portrait_frozen_shell.offset_left = 3
	portrait_frozen_shell.offset_top = 3
	portrait_frozen_shell.offset_right = -3
	portrait_frozen_shell.offset_bottom = -3
	portrait_frozen_shell.visible = false
	var frozen_style = StyleBoxFlat.new()
	frozen_style.bg_color = Color(0.7, 0.88, 1.0, 0.28)
	frozen_style.border_width_left = 3
	frozen_style.border_width_right = 3
	frozen_style.border_width_top = 3
	frozen_style.border_width_bottom = 3
	frozen_style.border_color = Color(0.72, 0.94, 1.0, 1.0)
	frozen_style.corner_radius_top_left = 104
	frozen_style.corner_radius_top_right = 104
	frozen_style.corner_radius_bottom_left = 18
	frozen_style.corner_radius_bottom_right = 18
	frozen_style.shadow_color = Color(0.12, 0.46, 0.98, 0.78)
	frozen_style.shadow_size = 18
	portrait_frozen_shell.add_theme_stylebox_override("panel", frozen_style)
	portrait.add_child(portrait_frozen_shell)

	portrait_frozen_haze = ColorRect.new()
	portrait_frozen_haze.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait_frozen_haze.set_anchors_preset(Control.PRESET_FULL_RECT)
	portrait_frozen_haze.offset_left = 10
	portrait_frozen_haze.offset_top = 12
	portrait_frozen_haze.offset_right = -10
	portrait_frozen_haze.offset_bottom = -12
	portrait_frozen_haze.visible = false
	portrait_frozen_haze.color = Color(0.58, 0.86, 1.0, 0.0)
	portrait.add_child(portrait_frozen_haze)

	for i in range(4):
		var crack = ColorRect.new()
		crack.mouse_filter = Control.MOUSE_FILTER_IGNORE
		crack.visible = false
		crack.color = Color(0.96, 1.0, 1.0, 0.0)
		crack.pivot_offset = Vector2(0, 2)
		match i:
			0:
				crack.position = Vector2(20, 34)
				crack.size = Vector2(62, 4)
				crack.rotation_degrees = -24
			1:
				crack.position = Vector2(84, 28)
				crack.size = Vector2(44, 3)
				crack.rotation_degrees = 18
			2:
				crack.position = Vector2(28, 104)
				crack.size = Vector2(54, 3)
				crack.rotation_degrees = 12
			_:
				crack.position = Vector2(90, 100)
				crack.size = Vector2(34, 4)
				crack.rotation_degrees = -30
		portrait.add_child(crack)
		portrait_frozen_cracks.append(crack)
	
	var image_loaded = false
	var tex_rect = TextureRect.new()
	tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tex_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	
	if ResourceLoader.exists("res://assets/jaina.png"):
		var tex = load("res://assets/jaina.png")
		if tex is Texture2D and tex.get_width() > 100:
			tex_rect.texture = tex
			portrait.add_child(tex_rect)
			_raise_portrait_overlays()
			image_loaded = true
			
	if not image_loaded:
		# Fallback if download failed: Generate a solid blue texture to fill the frame
		var fb_img = Image.create(256, 256, false, Image.FORMAT_RGBA8)
		fb_img.fill(Color(0.2, 0.4, 0.8)) # Mage Blue
		tex_rect.texture = ImageTexture.create_from_image(fb_img)
		portrait.add_child(tex_rect)
		_raise_portrait_overlays()
	
	portrait_nameplate = Panel.new()
	portrait_nameplate.custom_minimum_size = Vector2(116, 28)
	var plate_style = StyleBoxFlat.new()
	plate_style.bg_color = Color(0.16, 0.11, 0.08, 0.96)
	plate_style.border_color = Color(0.74, 0.64, 0.38, 1.0)
	plate_style.border_width_left = 3
	plate_style.border_width_right = 3
	plate_style.border_width_top = 3
	plate_style.border_width_bottom = 3
	plate_style.corner_radius_top_left = 14
	plate_style.corner_radius_top_right = 14
	plate_style.corner_radius_bottom_left = 14
	plate_style.corner_radius_bottom_right = 14
	portrait_nameplate.add_theme_stylebox_override("panel", plate_style)
	add_child(portrait_nameplate)
	portrait_nameplate.z_index = 2

	portrait_nameplate_label = Label.new()
	portrait_nameplate_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	portrait_nameplate_label.text = "吉安娜"
	portrait_nameplate_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	portrait_nameplate_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	portrait_nameplate_label.add_theme_font_size_override("font_size", 13)
	portrait_nameplate_label.add_theme_color_override("font_color", Color(1.0, 0.94, 0.82, 1.0))
	portrait_nameplate_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	portrait_nameplate_label.add_theme_constant_override("outline_size", 3)
	portrait_nameplate.add_child(portrait_nameplate_label)

	portrait_crown_gem = Panel.new()
	portrait_crown_gem.custom_minimum_size = Vector2(24, 24)
	var crown_style = StyleBoxFlat.new()
	crown_style.bg_color = Color(0.34, 0.7, 1.0, 0.95)
	crown_style.border_color = Color(0.92, 0.88, 0.62, 1.0)
	crown_style.border_width_left = 3
	crown_style.border_width_right = 3
	crown_style.border_width_top = 3
	crown_style.border_width_bottom = 3
	crown_style.corner_radius_top_left = 12
	crown_style.corner_radius_top_right = 12
	crown_style.corner_radius_bottom_left = 12
	crown_style.corner_radius_bottom_right = 12
	portrait_crown_gem.add_theme_stylebox_override("panel", crown_style)
	add_child(portrait_crown_gem)
	portrait_crown_gem.z_index = 2

	hp_badge.add_theme_stylebox_override("panel", hp_badge_style)
	hp_badge_icon = Label.new()
	hp_badge_icon.text = "生命"
	hp_badge_icon.position = Vector2(6, 4)
	hp_badge_icon.custom_minimum_size = Vector2(18, 12)
	hp_badge_icon.add_theme_font_size_override("font_size", 9)
	hp_badge_icon.add_theme_color_override("font_color", Color(1.0, 0.9, 0.84, 0.92))
	hp_badge_icon.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	hp_badge_icon.add_theme_constant_override("outline_size", 2)
	hp_badge.add_child(hp_badge_icon)
	
	if name_label:
		name_label.visible = false
		
	armor_badge = Panel.new()
	armor_badge.custom_minimum_size = Vector2(44, 48)
	armor_badge.add_theme_stylebox_override("panel", _build_hero_badge_style(Color(0.74, 0.79, 0.86, 1.0), Color(0.24, 0.26, 0.3, 1.0), 12, 24, 3, 4))
	
	armor_label = Label.new()
	armor_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	armor_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	armor_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	armor_label.add_theme_font_size_override("font_size", 24)
	armor_label.add_theme_color_override("font_outline_color", Color(0,0,0,1))
	armor_label.add_theme_constant_override("outline_size", 4)
	armor_badge.add_child(armor_label)
	armor_badge_icon = Label.new()
	armor_badge_icon.text = "甲"
	armor_badge_icon.position = Vector2(7, 4)
	armor_badge_icon.custom_minimum_size = Vector2(18, 12)
	armor_badge_icon.add_theme_font_size_override("font_size", 9)
	armor_badge_icon.add_theme_color_override("font_color", Color(0.96, 0.98, 1.0, 0.9))
	armor_badge_icon.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	armor_badge_icon.add_theme_constant_override("outline_size", 2)
	armor_badge.add_child(armor_badge_icon)
	
	add_child(armor_badge)
	armor_badge.z_index = 1

	weapon_badge = Panel.new()
	weapon_badge.custom_minimum_size = Vector2(56, 34)
	weapon_badge.add_theme_stylebox_override("panel", _build_hero_badge_style(Color(0.62, 0.42, 0.18, 1.0), Color(0.18, 0.12, 0.08, 1.0), 12, 12, 3, 4))
	weapon_label = Label.new()
	weapon_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	weapon_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	weapon_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	weapon_label.add_theme_font_size_override("font_size", 18)
	weapon_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	weapon_label.add_theme_constant_override("outline_size", 4)
	weapon_badge.add_child(weapon_label)
	weapon_badge_icon = Label.new()
	weapon_badge_icon.text = "武"
	weapon_badge_icon.position = Vector2(8, 3)
	weapon_badge_icon.custom_minimum_size = Vector2(20, 12)
	weapon_badge_icon.add_theme_font_size_override("font_size", 9)
	weapon_badge_icon.add_theme_color_override("font_color", Color(1.0, 0.92, 0.78, 0.9))
	weapon_badge_icon.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	weapon_badge_icon.add_theme_constant_override("outline_size", 2)
	weapon_badge.add_child(weapon_badge_icon)
	add_child(weapon_badge)
	weapon_badge.z_index = 1

	status_label = Label.new()
	status_label.custom_minimum_size = Vector2(150, 20)
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.add_theme_font_size_override("font_size", 12)
	status_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	status_label.add_theme_constant_override("outline_size", 3)
	add_child(status_label)
	status_label.z_index = 1
	_layout_badges()

func _style_hero_power():
	if not hero_power_btn: return
	
	hero_power_btn.ignore_texture_size = true
	hero_power_btn.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	hero_power_btn.pivot_offset = hero_power_btn.size * 0.5
	hero_power_btn.modulate = Color(1.0, 1.0, 1.0, 1.0)

	hero_power_backplate = Panel.new()
	hero_power_backplate.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero_power_backplate.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hero_power_backplate.offset_left = -10
	hero_power_backplate.offset_top = -10
	hero_power_backplate.offset_right = 10
	hero_power_backplate.offset_bottom = 10
	var plate_style = StyleBoxFlat.new()
	plate_style.bg_color = Color(0.08, 0.1, 0.16, 0.96)
	plate_style.border_width_left = 4
	plate_style.border_width_right = 4
	plate_style.border_width_top = 4
	plate_style.border_width_bottom = 4
	plate_style.border_color = Color(0.92, 0.78, 0.42, 0.95)
	plate_style.corner_radius_top_left = 28
	plate_style.corner_radius_top_right = 28
	plate_style.corner_radius_bottom_left = 28
	plate_style.corner_radius_bottom_right = 28
	plate_style.shadow_color = Color(0, 0, 0, 0.55)
	plate_style.shadow_size = 10
	plate_style.shadow_offset = Vector2(0, 3)
	hero_power_backplate.add_theme_stylebox_override("panel", plate_style)
	hero_power_btn.add_child(hero_power_backplate)
	hero_power_btn.move_child(hero_power_backplate, 0)

	hero_power_charge_ring = Panel.new()
	hero_power_charge_ring.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero_power_charge_ring.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hero_power_charge_ring.offset_left = 4
	hero_power_charge_ring.offset_top = 4
	hero_power_charge_ring.offset_right = -4
	hero_power_charge_ring.offset_bottom = -4
	var ring_style = StyleBoxFlat.new()
	ring_style.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	ring_style.draw_center = false
	ring_style.border_width_left = 5
	ring_style.border_width_right = 5
	ring_style.border_width_top = 5
	ring_style.border_width_bottom = 5
	ring_style.border_color = Color(0.58, 0.82, 1.0, 0.28)
	ring_style.corner_radius_top_left = 24
	ring_style.corner_radius_top_right = 24
	ring_style.corner_radius_bottom_left = 24
	ring_style.corner_radius_bottom_right = 24
	hero_power_charge_ring.add_theme_stylebox_override("panel", ring_style)
	hero_power_btn.add_child(hero_power_charge_ring)

	hero_power_charge_core = Panel.new()
	hero_power_charge_core.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero_power_charge_core.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hero_power_charge_core.offset_left = 16
	hero_power_charge_core.offset_top = 16
	hero_power_charge_core.offset_right = -16
	hero_power_charge_core.offset_bottom = -16
	var core_style = StyleBoxFlat.new()
	core_style.bg_color = Color(0.4, 0.72, 1.0, 0.12)
	core_style.corner_radius_top_left = 18
	core_style.corner_radius_top_right = 18
	core_style.corner_radius_bottom_left = 18
	core_style.corner_radius_bottom_right = 18
	hero_power_charge_core.add_theme_stylebox_override("panel", core_style)
	hero_power_btn.add_child(hero_power_charge_core)

	hero_power_icon_mask = Panel.new()
	hero_power_icon_mask.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero_power_icon_mask.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hero_power_icon_mask.offset_left = 12
	hero_power_icon_mask.offset_top = 12
	hero_power_icon_mask.offset_right = -12
	hero_power_icon_mask.offset_bottom = -12
	hero_power_icon_mask.clip_children = CanvasItem.CLIP_CHILDREN_AND_DRAW
	var mask_style = StyleBoxFlat.new()
	mask_style.bg_color = Color(0.08, 0.12, 0.2, 0.88)
	mask_style.border_width_left = 2
	mask_style.border_width_right = 2
	mask_style.border_width_top = 2
	mask_style.border_width_bottom = 2
	mask_style.border_color = Color(0.82, 0.9, 1.0, 0.32)
	mask_style.corner_radius_top_left = 24
	mask_style.corner_radius_top_right = 24
	mask_style.corner_radius_bottom_left = 24
	mask_style.corner_radius_bottom_right = 24
	hero_power_icon_mask.add_theme_stylebox_override("panel", mask_style)
	hero_power_btn.add_child(hero_power_icon_mask)
	
	if ResourceLoader.exists("res://assets/hero_power_frame.png"):
		hero_power_btn.texture_normal = load("res://assets/hero_power_frame.png")
		
		# Add inner picture
		if ResourceLoader.exists("res://assets/fireblast.png"):
			hero_power_inner = TextureRect.new()
			hero_power_inner.texture = default_power_texture
			hero_power_inner.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			hero_power_inner.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
			hero_power_inner.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
			hero_power_inner.offset_left = -4
			hero_power_inner.offset_top = -4
			hero_power_inner.offset_right = 4
			hero_power_inner.offset_bottom = 4
			hero_power_inner.show_behind_parent = false
			if hero_power_icon_mask:
				hero_power_icon_mask.add_child(hero_power_inner)
			else:
				hero_power_btn.add_child(hero_power_inner)
			
	elif ResourceLoader.exists("res://assets/fireblast.png"):
		hero_power_btn.texture_normal = default_power_texture
	
	# Create a circular background for the cost badge
	var cost_badge = hero_power_btn.get_node_or_null("CostBadge")
	if cost_badge:
		var cb_style = StyleBoxFlat.new()
		cb_style.bg_color = Color(0.08, 0.26, 0.62, 0.98)
		cb_style.corner_radius_top_left = 15
		cb_style.corner_radius_top_right = 15
		cb_style.corner_radius_bottom_left = 15
		cb_style.corner_radius_bottom_right = 15
		cb_style.border_width_left = 3
		cb_style.border_width_right = 3
		cb_style.border_width_top = 3
		cb_style.border_width_bottom = 3
		cb_style.border_color = Color(0.8, 0.92, 1.0, 1.0)
		cb_style.shadow_color = Color(0, 0, 0, 0.45)
		cb_style.shadow_size = 4
		cost_badge.add_theme_stylebox_override("panel", cb_style)
		cost_badge.position += Vector2(-3, -2)
		var cost_label = cost_badge.get_node_or_null("CostLabel")
		if cost_label:
			cost_label.add_theme_color_override("font_color", Color(1.0, 0.98, 0.92, 1.0))

	hero_power_glow = ColorRect.new()
	hero_power_glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero_power_glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hero_power_glow.offset_left = 10
	hero_power_glow.offset_top = 10
	hero_power_glow.offset_right = -10
	hero_power_glow.offset_bottom = -10
	hero_power_glow.color = Color(1.0, 0.7, 0.2, 0.0)
	hero_power_glow.show_behind_parent = true
	hero_power_btn.add_child(hero_power_glow)

	hero_power_hover_sweep = ColorRect.new()
	hero_power_hover_sweep.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hero_power_hover_sweep.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hero_power_hover_sweep.offset_left = -28
	hero_power_hover_sweep.offset_top = 8
	hero_power_hover_sweep.offset_right = -52
	hero_power_hover_sweep.offset_bottom = -8
	hero_power_hover_sweep.color = Color(1.0, 0.96, 0.82, 0.0)
	hero_power_hover_sweep.rotation_degrees = -12.0
	hero_power_hover_sweep.show_behind_parent = false
	hero_power_btn.add_child(hero_power_hover_sweep)
		
	# Connect the press signal
	hero_power_btn.pressed.connect(_on_hero_power_pressed)
	hero_power_btn.button_down.connect(_on_hero_power_button_down)
	hero_power_btn.button_up.connect(_on_hero_power_button_up)
	hero_power_btn.mouse_entered.connect(func(): hero_power_hovered = true)
	hero_power_btn.mouse_exited.connect(func(): hero_power_hovered = false)

func _on_hero_power_pressed():
	var gm = get_tree().get_first_node_in_group("game_manager")
	if not gm or gm.current_turn != "player" or gm.is_game_over:
		return
	if hero_power_used:
		print("本回合英雄技能已经用过了")
		return
	
	if gm and gm.current_mana >= 2:
		_bounce_hero_power()
		_pulse_hero_power_charge(Color(1.0, 0.58, 0.14, 0.8))
		# Start targeting mode instead of auto-casting
		gm.start_targeting(self, "fireblast")
	else:
		print("法力值不足，无法使用英雄技能")

func set_target_highlight(state: String):
	highlight_state = state
	if state == "valid":
		modulate = Color(1.1, 1.05, 1.05, 1.0)
	elif state == "invalid":
		modulate = Color(0.8, 0.65, 0.65, 1.0)
	elif state == "threat":
		modulate = Color(1.12, 0.88, 0.8, 1.0)
	elif frozen_for_turns > 0:
		modulate = Color(0.72, 0.88, 1.0, 1.0)
	else:
		modulate = Color(1.0, 1.0, 1.0, 1.0)

func begin_turn():
	attacks_performed_this_turn = 0
	if frozen_for_turns > 0:
		frozen_for_turns -= 1
		attacks_performed_this_turn = 1
		if frozen_for_turns <= 0:
			_play_thaw_feedback()
			thaw_flash_time = 0.24
	update_ui()

func can_make_weapon_attack() -> bool:
	return weapon_attack > 0 and weapon_durability > 0 and frozen_for_turns <= 0 and attacks_performed_this_turn < 1

func freeze():
	var was_frozen := frozen_for_turns > 0
	frozen_for_turns = max(frozen_for_turns, 1)
	if not was_frozen:
		_play_freeze_feedback()
	update_ui()

func fireblast_visuals(target: Node):
	hero_power_used = true
	hero_power_btn.modulate = Color(0.5, 0.5, 0.5, 1.0) # Grey out
	_bounce_hero_power(1.22)
	print("吉安娜施放了火焰冲击")
	var start_pos = hero_power_btn.global_position + (hero_power_btn.size / 2.0)
	var gm = get_tree().get_first_node_in_group("game_manager")
	if gm:
		if gm.has_method("trigger_feedback_cue"):
			gm.trigger_feedback_cue("hero_power")
		if gm.has_method("camera_bump"):
			gm.camera_bump(Vector2(0.0, -1.0), 12.0, 0.18)
		if gm.has_method("screen_flash"):
			gm.screen_flash(Color(1.0, 0.55, 0.15, 1.0), 0.08, 0.12)
		if gm.has_method("_spawn_mage_spell_burst"):
			gm._spawn_mage_spell_burst(start_pos)
	_pulse_hero_power_charge(Color(1.0, 0.48, 0.1, 0.95))
	_pulse_portrait_cast_glow(Color(1.0, 0.62, 0.22, 0.88))
	
	var target_pos = target.global_position + (target.size / 2.0)
	var effect_duration = 0.5
	var travel_time = 0.6 # Slower travel time to make the trajectory clear
	
	# Create a container for the fireball
	var projectile = Node2D.new()
	projectile.global_position = start_pos
	
	# Light trailing Ribbon/Line (The distinct track)
	var line = Line2D.new()
	line.width = 12.0
	var line_grad = Gradient.new()
	line_grad.add_point(0.0, Color(1.0, 0.4, 0.0, 0.0)) # Tail disappears
	line_grad.add_point(0.8, Color(1.0, 0.8, 0.2, 0.7)) # Bright middle
	line_grad.add_point(1.0, Color(1.0, 1.0, 0.8, 1.0)) # Super bright head
	line.gradient = line_grad
	line.joint_mode = Line2D.LINE_JOINT_ROUND
	line.begin_cap_mode = Line2D.LINE_CAP_ROUND
	line.end_cap_mode = Line2D.LINE_CAP_ROUND
	line.z_index = -1
	projectile.add_child(line)
	
	# Core of the fireball
	var core = ColorRect.new()
	core.custom_minimum_size = Vector2(25, 25)
	core.position = -Vector2(12.5, 12.5) # Center it
	var core_style = StyleBoxFlat.new()
	core_style.bg_color = Color(1.0, 1.0, 0.8, 1.0) # Whitest yellow core
	core_style.corner_radius_top_left = 12
	core_style.corner_radius_top_right = 12
	core_style.corner_radius_bottom_left = 12
	core_style.corner_radius_bottom_right = 12
	core_style.shadow_color = Color(1.0, 0.3, 0.0, 1.0) # Dark orange halo
	core_style.shadow_size = 20
	core.add_theme_stylebox_override("panel", core_style)
	projectile.add_child(core)
	
	# Trail particles streaming off the projectile
	var trail_particles = CPUParticles2D.new()
	trail_particles.amount = 60
	trail_particles.lifetime = 0.8
	trail_particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	trail_particles.emission_sphere_radius = 8.0
	trail_particles.spread = 15.0
	var dir = (target_pos - start_pos).normalized()
	trail_particles.direction = dir * -1 # Opposite to velocity
	trail_particles.gravity = Vector2(0, -60) # Smoke rises
	trail_particles.initial_velocity_min = 40.0
	trail_particles.initial_velocity_max = 80.0
	
	var trail_grad = Gradient.new()
	trail_grad.add_point(0.0, Color(1.0, 0.8, 0.2, 1.0)) # Yellow
	trail_grad.add_point(0.2, Color(1.0, 0.4, 0.0, 0.8)) # Orange
	trail_grad.add_point(0.6, Color(0.4, 0.1, 0.0, 0.5)) # Dark Red
	trail_grad.add_point(1.0, Color(0.1, 0.1, 0.1, 0.0)) # Smoke fade
	trail_particles.color_ramp = trail_grad
	
	var trail_curve = Curve.new()
	trail_curve.add_point(Vector2(0.0, 1.0))
	trail_curve.add_point(Vector2(1.0, 0.0))
	trail_particles.scale_amount_min = 6.0
	trail_particles.scale_amount_max = 14.0
	trail_particles.scale_amount_curve = trail_curve
	
	projectile.add_child(trail_particles)
	get_tree().root.add_child(projectile)
	
	# Animate the flight
	var tween = get_tree().create_tween()
	tween.tween_property(projectile, "global_position", target_pos, travel_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	
	# Update Line2D points dynamically to draw the trail track
	var track_points = [start_pos]
	var flight_timer = get_tree().create_timer(travel_time)
	
	while flight_timer.time_left > 0:
		track_points.append(projectile.global_position)
		# Keep trail length reasonable
		if track_points.size() > 15:
			track_points.pop_front()
			
		line.clear_points()
		for p in track_points:
			# Line coordinates are local to projectile, so offset
			line.add_point(p - projectile.global_position)
			
		await get_tree().process_frame
		
		# Break out if projectile deleted early
		if not is_instance_valid(projectile):
			return
			
	# Impact Effect
	if is_instance_valid(projectile):
		# Hide flying parts
		core.visible = false
		line.visible = false
		trail_particles.emitting = false
		
		projectile.global_position = target_pos # Ensure exact landing
		
		# 1. Shockwave/Flash ring
		var ring = ColorRect.new()
		ring.custom_minimum_size = Vector2(50, 50)
		ring.global_position = target_pos - Vector2(25, 25)
		ring.pivot_offset = Vector2(25, 25)
		
		var r_style = StyleBoxFlat.new()
		r_style.bg_color = Color(1.0, 0.8, 0.2, 0.5) 
		r_style.corner_radius_top_left = 25
		r_style.corner_radius_top_right = 25
		r_style.corner_radius_bottom_left = 25
		r_style.corner_radius_bottom_right = 25
		r_style.draw_center = false
		r_style.border_width_left = 10
		r_style.border_width_right = 10
		r_style.border_width_top = 10
		r_style.border_width_bottom = 10
		r_style.border_color = Color(1.0, 0.5, 0.0, 1.0) 
		ring.add_theme_stylebox_override("panel", r_style)
		
		get_tree().root.add_child(ring)
		
		var ring_tween = get_tree().create_tween()
		ring_tween.tween_property(ring, "scale", Vector2(3.0, 3.0), effect_duration * 0.8).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		ring_tween.parallel().tween_property(ring, "modulate:a", 0.0, effect_duration * 0.8)
		ring_tween.tween_callback(ring.queue_free)
		
		# 2. Main Particle Explosion
		var explosion = CPUParticles2D.new()
		explosion.global_position = target_pos
		explosion.amount = 80
		explosion.lifetime = effect_duration
		explosion.explosiveness = 1.0
		explosion.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
		explosion.emission_sphere_radius = 15.0
		explosion.spread = 180.0
		explosion.direction = Vector2(0, -1)
		explosion.gravity = Vector2(0, -100) 
		explosion.initial_velocity_min = 50.0
		explosion.initial_velocity_max = 200.0
		explosion.damping_min = 100.0 
		explosion.damping_max = 200.0
		
		var exp_gradient = Gradient.new()
		exp_gradient.add_point(0.0, Color(1.0, 1.0, 1.0, 1.0)) 
		exp_gradient.add_point(0.1, Color(1.0, 0.9, 0.2, 1.0)) 
		exp_gradient.add_point(0.4, Color(1.0, 0.4, 0.0, 1.0)) 
		exp_gradient.add_point(0.7, Color(0.6, 0.1, 0.0, 0.8)) 
		exp_gradient.add_point(1.0, Color(0.1, 0.1, 0.1, 0.0)) 
		explosion.color_ramp = exp_gradient
		
		var exp_curve = Curve.new()
		exp_curve.add_point(Vector2(0.0, 0.5))
		exp_curve.add_point(Vector2(0.2, 1.5)) 
		exp_curve.add_point(Vector2(1.0, 0.0)) 
		explosion.scale_amount_min = 8.0
		explosion.scale_amount_max = 16.0
		explosion.scale_amount_curve = exp_curve
		
		get_tree().root.add_child(explosion)
		
		# Damage Application
		if gm and gm.has_method("update_damage_replay"):
			var target_name = target.name
			if gm.has_method("_get_target_display_name"):
				target_name = gm._get_target_display_name(target)
			gm.update_damage_replay("火焰冲击", target_name, 1)
		target.take_damage(1)
		
		# Cleanup
		get_tree().create_timer(1.0).timeout.connect(explosion.queue_free)
		# Ensure trailing particles finish fading before removing container
		get_tree().create_timer(1.5).timeout.connect(projectile.queue_free)

func _gui_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var gm = get_tree().get_first_node_in_group("game_manager")
		if gm and gm.targeting_mode:
			gm.resolve_targeting(self)
			accept_event()

func reset_hero_power():
	hero_power_used = false
	if hero_power_btn:
		hero_power_btn.modulate = Color(1.0, 1.0, 1.0, 1.0)

func update_ui():
	_layout_badges()
	if hp_label:
		hp_label.text = str(hp)
	if armor_badge and armor_label:
		if armor > 0:
			armor_badge.visible = true
			armor_label.text = str(armor)
		else:
			armor_badge.visible = false
	if weapon_badge and weapon_label:
		if weapon_attack > 0 and weapon_durability > 0:
			weapon_badge.visible = true
			weapon_label.text = "%d/%d" % [weapon_attack, weapon_durability]
		else:
			weapon_badge.visible = false
	var warning = "\n血量较低" if hp <= 12 else ""
	var critical = "\n危险" if hp <= 8 else ""
	if hp <= 8:
		hp_badge.modulate = Color(1.2, 0.75, 0.75, 1.0)
	elif hp <= 12:
		hp_badge.modulate = Color(1.08, 0.88, 0.88, 1.0)
	else:
		hp_badge.modulate = Color(1.0, 1.0, 1.0, 1.0)
	if status_label:
		var states: Array[String] = []
		if frozen_for_turns > 0:
			states.append("[已冻结]")
		if weapon_attack > 0 and weapon_durability > 0 and can_make_weapon_attack():
			states.append("[可攻击]")
		elif weapon_attack > 0 and weapon_durability > 0:
			states.append("[已疲劳]")
		status_label.text = " ".join(states)
		status_label.visible = status_label.text != ""
		if frozen_for_turns > 0:
			status_label.add_theme_color_override("font_color", Color(0.76, 0.94, 1.0, 1.0))
		else:
			status_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.72, 1.0))
	var gm = get_tree().get_first_node_in_group("game_manager")
	var hero_power_ready := false
	if gm and gm.current_turn == "player" and not gm.is_game_over and not hero_power_used and gm.current_mana >= 2:
		hero_power_ready = true
	if hero_power_btn:
		hero_power_btn.disabled = not hero_power_ready
		if hero_power_used:
			hero_power_btn.modulate = Color(0.52, 0.52, 0.56, 0.94)
		elif hero_power_ready:
			hero_power_btn.modulate = Color(1.0, 1.0, 1.0, 1.0)
		else:
			hero_power_btn.modulate = Color(0.78, 0.82, 0.9, 0.96)
	var weapon_text = ""
	if weapon_attack > 0 and weapon_durability > 0:
		weapon_text = "\n武器 %d/%d" % [weapon_attack, weapon_durability]
	var frozen_text = "\n已冻结" if frozen_for_turns > 0 else ""
	tooltip_text = "英雄%s%s%s%s" % [weapon_text, frozen_text, warning, critical]

func _layout_badges():
	if not hp_badge:
		return
	if portrait_nameplate:
		portrait_nameplate.position = Vector2(size.x * 0.5 - 58.0, size.y - 18.0)
	if portrait_crown_gem:
		portrait_crown_gem.position = Vector2(size.x * 0.5 - 12.0, -10.0)
	if armor_badge:
		armor_badge.position = Vector2(hp_badge.position.x + 38.0, hp_badge.position.y - 20.0)
	if weapon_badge:
		weapon_badge.position = Vector2(hp_badge.position.x - 36.0, hp_badge.position.y - 38.0)
	if status_label:
		status_label.position = Vector2(-2.0, size.y + 10.0)

func take_damage(amount: int):
	# Calculate hit first against armor
	var remaining_damage = amount
	var armor_before = armor
	
	if armor > 0:
		if remaining_damage >= armor:
			remaining_damage -= armor
			armor = 0
		else:
			armor -= remaining_damage
			remaining_damage = 0
			
	# Apply remaining damage to health
	if remaining_damage > 0:
		hp -= remaining_damage
		
	update_ui()
	
	var gm = get_tree().get_first_node_in_group("game_manager")
	if gm and gm.has_method("spawn_damage_text"):
		gm.spawn_damage_text(self, amount)
		gm.shake_screen(15.0)
		if gm.has_method("spawn_attack_impact"):
			gm.spawn_attack_impact(self)
		if armor_before > armor and gm.has_method("spawn_armor_spark"):
			gm.spawn_armor_spark(global_position + size / 2.0)
	
	# Avoid fighting the weapon-attack return tween while the hero is top-level.
	if not top_level:
		var orig_pos = position
		var orig_scale = scale
		var tween = get_tree().create_tween()
		tween.tween_property(self, "position", orig_pos + Vector2(-18, 6), 0.06).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(self, "scale", Vector2(1.05, 0.96), 0.06).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.tween_property(self, "position", orig_pos + Vector2(8, -2), 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.parallel().tween_property(self, "scale", Vector2(0.98, 1.02), 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(self, "position", orig_pos, 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(self, "scale", orig_scale, 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	
	var flash_tween = get_tree().create_tween()
	var orig_color = modulate
	flash_tween.tween_property(self, "modulate", Color(10, 0, 0, 1), 0.05)
	flash_tween.tween_property(self, "modulate", orig_color, 0.2)
	var scale_tween = get_tree().create_tween()
	scale_tween.tween_property(self, "scale", Vector2(1.08, 1.08), 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	scale_tween.tween_property(self, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	if armor_before > armor and armor_before > 0:
		var armor_tween = get_tree().create_tween()
		armor_tween.tween_property(armor_badge, "scale", Vector2(1.22, 1.22), 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		armor_tween.tween_property(armor_badge, "scale", Vector2(1.0, 1.0), 0.12)
	
	if hp <= 0:
		die()

func die():
	print("失败！玩家英雄被击败。")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var death_start = global_position
	var tween = get_tree().create_tween()
	tween.tween_property(self, "global_position", death_start + Vector2(0, -34), 0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, "modulate", Color(0.2, 0.2, 0.2, 0.0), 0.24)
	tween.parallel().tween_property(self, "scale", Vector2(0.88, 0.88), 0.24)
	tween.tween_callback(func():
		var gm = get_tree().get_first_node_in_group("game_manager")
		if gm and gm.has_method("game_over"):
			gm.game_over("Enemy")
	)

func execute_attack(target_node: Node):
	if not can_make_weapon_attack():
		return
	attacks_performed_this_turn += 1
	var start_local_pos = position
	var start_pos = global_position
	var target_pos = target_node.global_position + (target_node.size / 2.0) - (size / 2.0)
	top_level = true
	global_position = start_pos
	z_index = 100
	var tween = get_tree().create_tween()
	tween.tween_property(self, "scale", Vector2(1.06, 1.06), 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, "global_position", start_pos + (target_pos - start_pos) * 0.35 + Vector2(0, -18), 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "global_position", target_pos, 0.1).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	tween.tween_callback(func():
		var gm = get_tree().get_first_node_in_group("game_manager")
		if gm and gm.has_method("spawn_attack_impact"):
			gm.spawn_attack_impact(target_node)
		if gm and gm.has_method("update_damage_replay"):
			var target_name = target_node.name
			if gm.has_method("_get_target_display_name"):
				target_name = gm._get_target_display_name(target_node)
			gm.update_damage_replay("英雄武器", target_name, weapon_attack)
		if target_node.has_method("take_damage"):
			target_node.take_damage(weapon_attack)
		if target_node is Card:
			take_damage(target_node.attack)
		weapon_durability -= 1
		if weapon_durability <= 0:
			weapon_attack = 0
		update_ui()
	)
	tween.tween_property(self, "global_position", start_pos, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_callback(func():
		top_level = false
		position = start_local_pos
		z_index = 0
	)

func _update_hero_power_fx(delta: float):
	if not hero_power_btn:
		return
	var gm = get_tree().get_first_node_in_group("game_manager")
	var ready: bool = gm != null and gm.current_turn == "player" and not gm.is_game_over and not hero_power_used and gm.current_mana >= 2
	var pulse = 0.5 + 0.5 * sin(hero_pulse_time * 4.6)
	var target_scale := Vector2.ONE
	if ready:
		target_scale = Vector2.ONE * (1.0 + pulse * 0.06)
	if highlight_state == "valid":
		target_scale *= 1.04
	hero_power_btn.scale = hero_power_btn.scale.lerp(target_scale, 10.0 * delta)
	if hero_power_glow:
		var alpha := 0.0
		if ready:
			alpha = 0.2 + pulse * 0.22
		elif hero_power_used:
			alpha = 0.04
		hero_power_glow.color = Color(1.0, 0.68 + pulse * 0.06, 0.18, alpha)
	if hero_power_backplate:
		var plate_modulate := Color(1.0, 1.0, 1.0, 1.0)
		if hero_power_used:
			plate_modulate = Color(0.68, 0.68, 0.72, 0.92)
		elif ready:
			plate_modulate = Color(1.04, 1.02 + pulse * 0.03, 0.96, 1.0)
		else:
			plate_modulate = Color(0.84, 0.88, 0.96, 0.98)
		hero_power_backplate.modulate = plate_modulate
	if hero_power_charge_ring:
		var ring_alpha := 0.08
		if ready:
			ring_alpha = 0.28 + pulse * 0.24
		elif hero_power_used:
			ring_alpha = 0.03
		hero_power_charge_ring.modulate = Color(0.72, 0.88, 1.0, ring_alpha)
	if hero_power_charge_core:
		var core_alpha := 0.06
		if ready:
			core_alpha = 0.14 + pulse * 0.12
		elif hero_power_used:
			core_alpha = 0.02
		hero_power_charge_core.modulate = Color(0.56, 0.8, 1.0, core_alpha)
	if hero_power_inner:
		var inner_modulate := Color(1.0, 1.0, 1.0, 1.0)
		if hero_power_used:
			inner_modulate = Color(0.68, 0.68, 0.72, 0.96)
		elif ready:
			inner_modulate = Color(1.0, 0.96 + pulse * 0.04, 0.88 + pulse * 0.08, 1.0)
		else:
			inner_modulate = Color(0.86, 0.9, 0.98, 0.98)
		hero_power_inner.modulate = inner_modulate
	if hero_power_icon_mask:
		hero_power_icon_mask.modulate = Color(1.0, 1.0, 1.0, 0.9 + (pulse * 0.08 if ready else 0.0))
	if hero_power_hover_sweep:
		var hover_alpha := 0.0
		if hero_power_hovered and not hero_power_used:
			hover_alpha = 0.14 + pulse * 0.08
			var sweep_width: float = hero_power_btn.size.x + 80.0
			var cycle: float = fposmod(hero_pulse_time * 120.0, sweep_width)
			hero_power_hover_sweep.position.x = -40.0 + cycle
		else:
			hero_power_hover_sweep.position.x = -28.0
		hero_power_hover_sweep.color = Color(1.0, 0.96, 0.82, hover_alpha)
	if portrait_halo:
		var halo_alpha = 0.12 + (0.5 + 0.5 * sin(hero_pulse_time * 2.1)) * 0.06
		if highlight_state == "valid":
			halo_alpha += 0.14
		elif frozen_for_turns > 0:
			halo_alpha += 0.08
		var halo_tint := Color(1.0, 1.0, 1.0, halo_alpha)
		if frozen_for_turns > 0:
			halo_tint = Color(0.74, 0.92, 1.0, halo_alpha + 0.06)
		elif thaw_flash_time > 0.0:
			halo_tint = Color(1.0, 1.0, 1.0, halo_alpha + thaw_flash_time * 0.4)
		portrait_halo.modulate = halo_tint
	if portrait_frozen_shell:
		var freeze_pulse: float = 0.5 + 0.5 * sin(hero_pulse_time * 3.1)
		var thaw_alpha: float = clamp(thaw_flash_time / 0.24, 0.0, 1.0)
		portrait_frozen_shell.visible = frozen_for_turns > 0 or thaw_alpha > 0.0
		if frozen_for_turns > 0:
			portrait_frozen_shell.modulate = Color(0.82, 0.96, 1.0, 0.72 + freeze_pulse * 0.12)
			portrait_frozen_shell.scale = portrait_frozen_shell.scale.lerp(Vector2.ONE * (1.0 + freeze_pulse * 0.01), 8.0 * delta)
		elif thaw_alpha > 0.0:
			portrait_frozen_shell.modulate = Color(1.0, 1.0, 1.0, thaw_alpha * 0.48)
			portrait_frozen_shell.scale = portrait_frozen_shell.scale.lerp(Vector2.ONE * (1.0 + thaw_alpha * 0.06), 8.0 * delta)
		else:
			portrait_frozen_shell.scale = portrait_frozen_shell.scale.lerp(Vector2.ONE, 10.0 * delta)
	if portrait_frozen_haze:
		portrait_frozen_haze.visible = frozen_for_turns > 0 or thaw_flash_time > 0.0
		if frozen_for_turns > 0:
			portrait_frozen_haze.modulate = Color(0.52, 0.82, 1.0, 0.42 + (0.5 + 0.5 * sin(hero_pulse_time * 2.7)) * 0.12)
		else:
			portrait_frozen_haze.modulate = Color(1.0, 1.0, 1.0, thaw_flash_time * 0.22)
	for i in range(portrait_frozen_cracks.size()):
		var crack = portrait_frozen_cracks[i]
		if not is_instance_valid(crack):
			continue
		crack.visible = frozen_for_turns > 0 or thaw_flash_time > 0.0
		if frozen_for_turns > 0:
			var crack_pulse := 0.5 + 0.5 * sin(hero_pulse_time * (2.9 + i * 0.35) + i)
			crack.modulate = Color(1.0, 1.0, 1.0, 0.66 + crack_pulse * 0.2)
		else:
			crack.modulate = Color(1.0, 1.0, 1.0, thaw_flash_time * 0.24)
	if portrait_crown_gem:
		portrait_crown_gem.scale = portrait_crown_gem.scale.lerp(Vector2.ONE * (1.0 + sin(hero_pulse_time * 3.4) * 0.04), 8.0 * delta)

func _play_freeze_feedback() -> void:
	var gm = get_tree().get_first_node_in_group("game_manager")
	if gm and gm.has_method("play_freeze_feedback"):
		gm.play_freeze_feedback(global_position + size / 2.0, false)

func _play_thaw_feedback() -> void:
	var gm = get_tree().get_first_node_in_group("game_manager")
	if gm and gm.has_method("play_thaw_feedback"):
		gm.play_thaw_feedback(global_position + size / 2.0)

func _bounce_hero_power(peak: float = 1.12):
	if not hero_power_btn:
		return
	hero_power_btn.pivot_offset = hero_power_btn.size * 0.5
	var tween = get_tree().create_tween()
	tween.tween_property(hero_power_btn, "scale", Vector2.ONE * peak, 0.08).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(hero_power_btn, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

func _pulse_hero_power_charge(color: Color) -> void:
	if not hero_power_btn:
		return
	var burst := Panel.new()
	burst.mouse_filter = Control.MOUSE_FILTER_IGNORE
	burst.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	burst.offset_left = 10
	burst.offset_top = 10
	burst.offset_right = -10
	burst.offset_bottom = -10
	var burst_style := StyleBoxFlat.new()
	burst_style.bg_color = Color(0.0, 0.0, 0.0, 0.0)
	burst_style.draw_center = false
	burst_style.border_width_left = 6
	burst_style.border_width_right = 6
	burst_style.border_width_top = 6
	burst_style.border_width_bottom = 6
	burst_style.border_color = color
	burst_style.corner_radius_top_left = 22
	burst_style.corner_radius_top_right = 22
	burst_style.corner_radius_bottom_left = 22
	burst_style.corner_radius_bottom_right = 22
	burst.add_theme_stylebox_override("panel", burst_style)
	hero_power_btn.add_child(burst)
	burst.scale = Vector2(0.82, 0.82)
	burst.modulate.a = 0.0
	var tween := get_tree().create_tween()
	tween.tween_property(burst, "modulate:a", 1.0, 0.08)
	tween.parallel().tween_property(burst, "scale", Vector2(1.16, 1.16), 0.22).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(burst, "modulate:a", 0.0, 0.16)
	tween.tween_callback(burst.queue_free)

func _pulse_portrait_cast_glow(color: Color) -> void:
	if not portrait:
		return
	var flare := Panel.new()
	flare.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flare.set_anchors_preset(Control.PRESET_FULL_RECT)
	flare.offset_left = 10
	flare.offset_top = 10
	flare.offset_right = -10
	flare.offset_bottom = -10
	var flare_style := StyleBoxFlat.new()
	flare_style.bg_color = color
	flare_style.corner_radius_top_left = 100
	flare_style.corner_radius_top_right = 100
	flare_style.corner_radius_bottom_left = 18
	flare_style.corner_radius_bottom_right = 18
	flare.add_theme_stylebox_override("panel", flare_style)
	flare.modulate.a = 0.0
	portrait.add_child(flare)
	var tween := get_tree().create_tween()
	tween.tween_property(flare, "modulate:a", 0.52, 0.08)
	tween.parallel().tween_property(flare, "scale", Vector2(1.04, 1.04), 0.12).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(flare, "modulate:a", 0.0, 0.18)
	tween.tween_callback(flare.queue_free)

func _build_hero_badge_style(fill: Color, border: Color, top_radius: int, bottom_radius: int, border_width: int = 4, shadow_size: int = 5) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.border_width_left = border_width
	style.border_width_right = border_width
	style.border_width_top = border_width
	style.border_width_bottom = border_width
	style.corner_radius_top_left = top_radius
	style.corner_radius_top_right = top_radius + 8
	style.corner_radius_bottom_left = bottom_radius
	style.corner_radius_bottom_right = bottom_radius
	style.shadow_color = Color(0, 0, 0, 0.55)
	style.shadow_size = shadow_size
	style.shadow_offset = Vector2(1, 2)
	return style

func _on_hero_power_button_down() -> void:
	if not hero_power_btn:
		return
	hero_power_btn.position += Vector2(0, 2)
	if hero_power_backplate:
		hero_power_backplate.scale = Vector2(0.97, 0.97)
	if hero_power_icon_mask:
		hero_power_icon_mask.position += Vector2(0, 1)
	if hero_power_hover_sweep:
		hero_power_hover_sweep.modulate.a = 0.0

func _on_hero_power_button_up() -> void:
	if not hero_power_btn:
		return
	hero_power_btn.position -= Vector2(0, 2)
	if hero_power_backplate:
		hero_power_backplate.scale = Vector2.ONE
	if hero_power_icon_mask:
		hero_power_icon_mask.position -= Vector2(0, 1)

func _get_drag_data(_at_position: Vector2):
	var gm = get_tree().get_first_node_in_group("game_manager")
	if not gm or gm.current_turn != "player" or gm.is_game_over:
		return null
	if not can_make_weapon_attack():
		return null
	if gm.has_method("show_attack_target_highlights"):
		gm.show_attack_target_highlights(self)
	var preview = Control.new()
	var aim_label = Label.new()
	aim_label.text = "武器"
	aim_label.add_theme_color_override("font_color", Color(1.0, 0.9, 0.5))
	aim_label.add_theme_font_size_override("font_size", 28)
	preview.add_child(aim_label)
	set_drag_preview(preview)
	return {"type": "attack", "attacker": self}

func _notification(what):
	if what == NOTIFICATION_DRAG_END:
		var gm = get_tree().get_first_node_in_group("game_manager")
		if gm and gm.has_method("clear_target_highlights"):
			gm.clear_target_highlights()
func _can_drop_data(_at_position: Vector2, data: Variant) -> bool:
	if typeof(data) == TYPE_DICTIONARY and data.has("type") and data["type"] == "attack":
		var gm = get_tree().get_first_node_in_group("game_manager")
		if gm and gm.has_method("has_taunt_minions"):
			if gm.has_taunt_minions("player"):
				return false
		return true
	return false

func _drop_data(_at_position: Vector2, data: Variant) -> void:
	if _can_drop_data(_at_position, data):
		var attacker = data["attacker"]
		attacker.execute_attack(self)
