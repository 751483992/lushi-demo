extends Control
class_name EnemyHero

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
var default_power_texture = preload("res://assets/armor_up.png")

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
	add_to_group("enemy_hero")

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
	var hp_badge_style = _build_hero_badge_style(Color(0.68, 0.12, 0.16, 1.0), Color(0.18, 0.1, 0.1, 1.0), 24, 40)
	var style = StyleBoxFlat.new()
	style.bg_color = Color(0.1, 0.08, 0.08, 1)
	style.corner_radius_top_left = 120
	style.corner_radius_top_right = 120
	style.corner_radius_bottom_left = 22
	style.corner_radius_bottom_right = 22
	
	style.border_width_left = 10
	style.border_width_right = 10
	style.border_width_top = 14
	style.border_width_bottom = 10
	style.border_color = Color(0.74, 0.58, 0.34, 1.0)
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
	halo_style.bg_color = Color(1.0, 0.34, 0.24, 0.08)
	halo_style.border_color = Color(0.82, 0.64, 0.34, 0.35)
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
	inner_style.bg_color = Color(1.0, 0.46, 0.24, 0.08)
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
	
	# Load Garrosh image
	var image_loaded = false
	var tex_rect = TextureRect.new()
	tex_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tex_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	tex_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	
	if ResourceLoader.exists("res://assets/garrosh.png"):
		var tex = load("res://assets/garrosh.png")
		if tex is Texture2D and tex.get_width() > 100:
			tex_rect.texture = tex
			portrait.add_child(tex_rect)
			_raise_portrait_overlays()
			image_loaded = true

			
	if not image_loaded:
		# Fallback if download failed: Generate a solid red texture to fill the frame
		var fb_img = Image.create(256, 256, false, Image.FORMAT_RGBA8)
		fb_img.fill(Color(0.6, 0.2, 0.2)) # Warrior Red
		tex_rect.texture = ImageTexture.create_from_image(fb_img)
		portrait.add_child(tex_rect)
		_raise_portrait_overlays()
		
		var fb_label = Label.new()
		fb_label.text = "战士"
		fb_label.set_anchors_preset(Control.PRESET_FULL_RECT)
		fb_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		fb_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		fb_label.add_theme_font_size_override("font_size", 28)
		fb_label.add_theme_color_override("font_outline_color", Color(0,0,0,1))
		fb_label.add_theme_constant_override("outline_size", 4)
		portrait.add_child(fb_label)
	
	portrait_nameplate = Panel.new()
	portrait_nameplate.custom_minimum_size = Vector2(126, 28)
	var plate_style = StyleBoxFlat.new()
	plate_style.bg_color = Color(0.18, 0.1, 0.08, 0.96)
	plate_style.border_color = Color(0.74, 0.58, 0.34, 1.0)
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
	portrait_nameplate_label.text = "加尔鲁什"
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
	crown_style.bg_color = Color(1.0, 0.46, 0.24, 0.95)
	crown_style.border_color = Color(0.92, 0.82, 0.56, 1.0)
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
		
	# Armor Badge (Silver Shield-like)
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
	plate_style.bg_color = Color(0.16, 0.1, 0.08, 0.96)
	plate_style.border_width_left = 4
	plate_style.border_width_right = 4
	plate_style.border_width_top = 4
	plate_style.border_width_bottom = 4
	plate_style.border_color = Color(0.92, 0.72, 0.38, 0.95)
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
	ring_style.border_color = Color(0.86, 0.82, 0.64, 0.26)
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
	core_style.bg_color = Color(1.0, 0.82, 0.58, 0.1)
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
	mask_style.bg_color = Color(0.18, 0.12, 0.08, 0.88)
	mask_style.border_width_left = 2
	mask_style.border_width_right = 2
	mask_style.border_width_top = 2
	mask_style.border_width_bottom = 2
	mask_style.border_color = Color(1.0, 0.88, 0.68, 0.3)
	mask_style.corner_radius_top_left = 24
	mask_style.corner_radius_top_right = 24
	mask_style.corner_radius_bottom_left = 24
	mask_style.corner_radius_bottom_right = 24
	hero_power_icon_mask.add_theme_stylebox_override("panel", mask_style)
	hero_power_btn.add_child(hero_power_icon_mask)
	
	if ResourceLoader.exists("res://assets/hero_power_frame.png"):
		hero_power_btn.texture_normal = load("res://assets/hero_power_frame.png")
		
		if ResourceLoader.exists("res://assets/armor_up.png"):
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
			
	elif ResourceLoader.exists("res://assets/armor_up.png"):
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
	hero_power_glow.color = Color(0.65, 0.86, 1.0, 0.0)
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
	hero_power_btn.add_child(hero_power_hover_sweep)
		
	# Connect the press signal
	hero_power_btn.pressed.connect(_on_hero_power_pressed)
	hero_power_btn.button_down.connect(_on_hero_power_button_down)
	hero_power_btn.button_up.connect(_on_hero_power_button_up)
	hero_power_btn.mouse_entered.connect(func(): hero_power_hovered = true)
	hero_power_btn.mouse_exited.connect(func(): hero_power_hovered = false)

func _on_hero_power_pressed():
	if hero_power_used:
		print("敌方本回合英雄技能已经用过了")
		return
		
	# Simplification: Enemy uses its own mana (borrow from game_manager for now to test)
	hero_power_used = true
	hero_power_btn.modulate = Color(0.5, 0.5, 0.5, 1.0)
	_bounce_hero_power(1.18)
	_pulse_hero_power_charge(Color(0.86, 0.92, 1.0, 0.88))
	_pulse_portrait_cast_glow(Color(0.82, 0.94, 1.0, 0.76))
	
	print("加尔鲁什施放了全副武装！（+2护甲）")
	# Gain Armor
	armor += 2
	update_ui()
	var gm = get_tree().get_first_node_in_group("game_manager")
	if gm:
		if gm.has_method("trigger_feedback_cue"):
			gm.trigger_feedback_cue("hero_power")
		if gm.has_method("camera_bump"):
			gm.camera_bump(Vector2(0.0, -1.0), 10.0, 0.14)
		if gm.has_method("screen_flash"):
			gm.screen_flash(Color(0.65, 0.8, 1.0, 1.0), 0.06, 0.1)
	
	# Armor Up Visual Effect: A shield that pops up over the hero
	if ResourceLoader.exists("res://assets/armor_up.png"):
		var shield_fx = TextureRect.new()
		shield_fx.texture = load("res://assets/armor_up.png")
		shield_fx.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		shield_fx.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		shield_fx.custom_minimum_size = Vector2(100, 100)
		
		# Center it over the Hero's portrait
		portrait.add_child(shield_fx)
		shield_fx.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		
		# Animation
		shield_fx.scale = Vector2(0.1, 0.1)
		shield_fx.pivot_offset = shield_fx.size / 2.0
		shield_fx.modulate.a = 0.8
		
		var tween = get_tree().create_tween()
		# Pop out and grow
		tween.tween_property(shield_fx, "scale", Vector2(1.5, 1.5), 0.3).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		# Hold
		tween.tween_interval(0.2)
		# Fade and shrink away
		tween.tween_property(shield_fx, "scale", Vector2(2.0, 2.0), 0.3).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(shield_fx, "modulate:a", 0.0, 0.3)
		tween.tween_callback(shield_fx.queue_free)
	
	# Green flash for heal (Classic feedback)
	var flash_tween = get_tree().create_tween()
	var orig_color = modulate
	flash_tween.tween_property(self, "modulate", Color(0.3, 1.0, 0.3, 1), 0.1)
	flash_tween.tween_property(self, "modulate", orig_color, 0.3)

func reset_hero_power():
	hero_power_used = false
	if hero_power_btn:
		hero_power_btn.modulate = Color(1.0, 1.0, 1.0, 1.0)

func begin_turn():
	attacks_performed_this_turn = 0
	if frozen_for_turns > 0:
		frozen_for_turns -= 1
		attacks_performed_this_turn = 1
		if frozen_for_turns <= 0:
			_play_thaw_feedback()
			thaw_flash_time = 0.24
	update_ui()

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

func can_make_weapon_attack() -> bool:
	return weapon_attack > 0 and weapon_durability > 0 and frozen_for_turns <= 0 and attacks_performed_this_turn < 1

func freeze():
	var was_frozen := frozen_for_turns > 0
	frozen_for_turns = max(frozen_for_turns, 1)
	if not was_frozen:
		_play_freeze_feedback()
	update_ui()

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
	if gm and gm.current_turn == "enemy" and not gm.is_game_over and not hero_power_used:
		hero_power_ready = true
	if hero_power_btn:
		hero_power_btn.disabled = true
		if hero_power_used:
			hero_power_btn.modulate = Color(0.52, 0.52, 0.56, 0.94)
		elif hero_power_ready:
			hero_power_btn.modulate = Color(0.96, 0.98, 1.0, 1.0)
		else:
			hero_power_btn.modulate = Color(0.8, 0.84, 0.9, 0.96)
	var weapon_text = ""
	if weapon_attack > 0 and weapon_durability > 0:
		weapon_text = "\n武器 %d/%d" % [weapon_attack, weapon_durability]
	var frozen_text = "\n已冻结" if frozen_for_turns > 0 else ""
	tooltip_text = "敌方英雄%s%s%s%s" % [weapon_text, frozen_text, warning, critical]

func _layout_badges():
	if not hp_badge:
		return
	if portrait_nameplate:
		portrait_nameplate.position = Vector2(size.x * 0.5 - 63.0, size.y - 18.0)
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
		tween.tween_property(self, "position", orig_pos + Vector2(18, -6), 0.06).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(self, "scale", Vector2(1.05, 0.96), 0.06).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.tween_property(self, "position", orig_pos + Vector2(-8, 2), 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.parallel().tween_property(self, "scale", Vector2(0.98, 1.02), 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		tween.tween_property(self, "position", orig_pos, 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tween.parallel().tween_property(self, "scale", orig_scale, 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	
	# Flash red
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
	print("胜利！敌方英雄被击败。")
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var death_start = global_position
	var tween = get_tree().create_tween()
	tween.tween_property(self, "global_position", death_start + Vector2(0, 34), 0.24).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.parallel().tween_property(self, "modulate", Color(0.2, 0.2, 0.2, 0.0), 0.24)
	tween.parallel().tween_property(self, "scale", Vector2(0.88, 0.88), 0.24)
	tween.tween_callback(func():
		var gm = get_tree().get_first_node_in_group("game_manager")
		if gm and gm.has_method("game_over"):
			gm.game_over("Player")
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
	tween.parallel().tween_property(self, "global_position", start_pos + (target_pos - start_pos) * 0.35 + Vector2(0, 18), 0.08).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "global_position", target_pos, 0.1).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	tween.tween_callback(func():
		var gm = get_tree().get_first_node_in_group("game_manager")
		if gm and gm.has_method("spawn_attack_impact"):
			gm.spawn_attack_impact(target_node)
		if gm and gm.has_method("update_damage_replay"):
			var target_name = target_node.name
			if gm.has_method("_get_target_display_name"):
				target_name = gm._get_target_display_name(target_node)
			gm.update_damage_replay("敌方武器", target_name, weapon_attack)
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
	var ready: bool = gm != null and gm.current_turn == "enemy" and not gm.is_game_over and not hero_power_used
	var pulse = 0.5 + 0.5 * sin(hero_pulse_time * 4.2)
	var target_scale := Vector2.ONE
	if ready:
		target_scale = Vector2.ONE * (1.0 + pulse * 0.045)
	hero_power_btn.scale = hero_power_btn.scale.lerp(target_scale, 10.0 * delta)
	if hero_power_glow:
		var alpha := 0.0
		if ready:
			alpha = 0.16 + pulse * 0.16
		elif hero_power_used:
			alpha = 0.04
		hero_power_glow.color = Color(0.72, 0.88, 1.0, alpha)
	if hero_power_backplate:
		var plate_modulate := Color(1.0, 1.0, 1.0, 1.0)
		if hero_power_used:
			plate_modulate = Color(0.68, 0.68, 0.72, 0.92)
		elif ready:
			plate_modulate = Color(1.02 + pulse * 0.04, 1.0, 0.94, 1.0)
		else:
			plate_modulate = Color(0.86, 0.88, 0.92, 0.98)
		hero_power_backplate.modulate = plate_modulate
	if hero_power_charge_ring:
		var ring_alpha := 0.08
		if ready:
			ring_alpha = 0.24 + pulse * 0.18
		elif hero_power_used:
			ring_alpha = 0.03
		hero_power_charge_ring.modulate = Color(0.86, 0.88, 0.74, ring_alpha)
	if hero_power_charge_core:
		var core_alpha := 0.05
		if ready:
			core_alpha = 0.12 + pulse * 0.1
		elif hero_power_used:
			core_alpha = 0.02
		hero_power_charge_core.modulate = Color(1.0, 0.88, 0.64, core_alpha)
	if hero_power_inner:
		var inner_modulate := Color(1.0, 1.0, 1.0, 1.0)
		if hero_power_used:
			inner_modulate = Color(0.68, 0.72, 0.76, 0.96)
		elif ready:
			inner_modulate = Color(0.92 + pulse * 0.04, 0.98, 1.0, 1.0)
		else:
			inner_modulate = Color(0.88, 0.92, 0.96, 0.98)
		hero_power_inner.modulate = inner_modulate
	if hero_power_icon_mask:
		hero_power_icon_mask.modulate = Color(1.0, 1.0, 1.0, 0.9 + (pulse * 0.06 if ready else 0.0))
	if hero_power_hover_sweep:
		var hover_alpha := 0.0
		if hero_power_hovered and not hero_power_used:
			hover_alpha = 0.12 + pulse * 0.06
			var sweep_width: float = hero_power_btn.size.x + 80.0
			var cycle: float = fposmod(hero_pulse_time * 110.0, sweep_width)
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
		portrait_crown_gem.scale = portrait_crown_gem.scale.lerp(Vector2.ONE * (1.0 + sin(hero_pulse_time * 3.2) * 0.04), 8.0 * delta)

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
	tween.tween_property(flare, "modulate:a", 0.46, 0.08)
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

func _gui_input(event):
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var gm = get_tree().get_first_node_in_group("game_manager")
		if gm and gm.targeting_mode:
			gm.resolve_targeting(self)
			accept_event()

func _can_drop_data(at_position: Vector2, data: Variant) -> bool:
	if typeof(data) == TYPE_DICTIONARY and data.has("type") and data["type"] == "attack":
		var gm = get_tree().get_first_node_in_group("game_manager")
		if gm and gm.has_method("has_taunt_minions"):
			if gm.has_taunt_minions("enemy"):
				return false
		return true
	return false

func _drop_data(at_position: Vector2, data: Variant) -> void:
	if _can_drop_data(at_position, data):
		var attacker = data["attacker"]
		# Tell the attacker to animate striking this global position
		attacker.execute_attack(self)
