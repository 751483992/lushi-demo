extends Control

const INTRO_DURATION := 4.8
const BLUE_ACCENT := Color(0.22, 0.56, 1.0, 1.0)
const RED_ACCENT := Color(0.94, 0.24, 0.16, 1.0)
const GOLD_ACCENT := Color(1.0, 0.82, 0.34, 1.0)

var content_root: Control
var backdrop: ColorRect
var edge_vignette: Control
var title_label: Label
var subtitle_label: Label
var player_panel: PanelContainer
var enemy_panel: PanelContainer
var player_portrait: TextureRect
var enemy_portrait: TextureRect
var player_energy: CPUParticles2D
var enemy_energy: CPUParticles2D
var center_burst: CPUParticles2D
var ring_a: ColorRect
var ring_b: ColorRect
var versus_label: Label
var battle_label: Label
var flash_rect: ColorRect
var slash_left: ColorRect
var slash_right: ColorRect
var accent_bars: Array[ColorRect] = []
var pulse_time := 0.0
var battle_pulse_enabled := false
var shake_strength := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	anchors_preset = Control.PRESET_FULL_RECT
	offset_left = 0
	offset_top = 0
	offset_right = 0
	offset_bottom = 0
	visible = true
	modulate.a = 1.0
	_build_ui()
	await get_tree().process_frame
	_run_intro()

func _process(delta: float) -> void:
	pulse_time += delta

	if battle_label and battle_pulse_enabled:
		battle_label.modulate.a = 0.76 + sin(pulse_time * 3.4) * 0.16
	if title_label:
		title_label.rotation = sin(pulse_time * 1.8) * 0.012
	if versus_label:
		versus_label.scale = Vector2.ONE * (1.0 + sin(pulse_time * 4.0) * 0.035)
	if ring_a:
		ring_a.rotation += delta * 0.65
	if ring_b:
		ring_b.rotation -= delta * 0.42
	if player_portrait:
		player_portrait.rotation = sin(pulse_time * 1.7) * 0.02
	if enemy_portrait:
		enemy_portrait.rotation = -sin(pulse_time * 1.6) * 0.02

	if content_root:
		if shake_strength > 0.0:
			content_root.position = Vector2(randf_range(-shake_strength, shake_strength), randf_range(-shake_strength, shake_strength))
			shake_strength = maxf(0.0, shake_strength - delta * 24.0)
		else:
			content_root.position = content_root.position.lerp(Vector2.ZERO, minf(1.0, delta * 10.0))

func _build_ui() -> void:
	backdrop = ColorRect.new()
	backdrop.color = Color(0.01, 0.01, 0.02, 0.0)
	backdrop.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	content_root = Control.new()
	content_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(content_root)

	edge_vignette = Control.new()
	edge_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	content_root.add_child(edge_vignette)
	_add_glow(edge_vignette, Vector2(-40.0, -10.0), Vector2(420.0, 920.0), Color(0.15, 0.42, 0.95, 0.38))
	_add_glow(edge_vignette, Vector2(1220.0, -10.0), Vector2(420.0, 920.0), Color(0.92, 0.22, 0.12, 0.34))
	_add_glow(edge_vignette, Vector2(470.0, -120.0), Vector2(660.0, 280.0), Color(0.96, 0.74, 0.24, 0.15))

	_build_center_sigils()
	_build_title_area()
	_build_duel_layout()
	_build_overlay_labels()

	flash_rect = ColorRect.new()
	flash_rect.color = Color(1, 1, 1, 0)
	flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(flash_rect)

func _build_title_area() -> void:
	var title_wrap := CenterContainer.new()
	title_wrap.set_anchors_preset(Control.PRESET_TOP_WIDE)
	title_wrap.offset_top = 48.0
	title_wrap.offset_bottom = 250.0
	content_root.add_child(title_wrap)

	var title_box := VBoxContainer.new()
	title_box.alignment = BoxContainer.ALIGNMENT_CENTER
	title_box.add_theme_constant_override("separation", 10)
	title_wrap.add_child(title_box)

	subtitle_label = Label.new()
	subtitle_label.text = "奥术对决协议"
	subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle_label.add_theme_font_size_override("font_size", 22)
	subtitle_label.add_theme_color_override("font_color", Color(1.0, 0.84, 0.48, 0.0))
	subtitle_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	subtitle_label.add_theme_constant_override("outline_size", 4)
	title_box.add_child(subtitle_label)

	title_label = Label.new()
	title_label.text = "炉石演示"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 60)
	title_label.add_theme_color_override("font_color", Color(1.0, 0.95, 0.85, 0.0))
	title_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	title_label.add_theme_constant_override("outline_size", 8)
	title_label.scale = Vector2(0.84, 0.84)
	title_box.add_child(title_label)

func _build_center_sigils() -> void:
	ring_a = _make_ring(Color(GOLD_ACCENT.r, GOLD_ACCENT.g, GOLD_ACCENT.b, 0.14), Vector2(310.0, 310.0), 3)
	ring_a.position = Vector2(645.0, 293.0)
	content_root.add_child(ring_a)

	ring_b = _make_ring(Color(0.9, 0.96, 1.0, 0.08), Vector2(250.0, 250.0), 2)
	ring_b.position = Vector2(675.0, 323.0)
	content_root.add_child(ring_b)

	center_burst = _make_particles(GOLD_ACCENT, 48, 0.85, Vector2(800.0, 450.0), Vector2(55.0, 150.0), Vector2(0.0, -90.0))
	center_burst.emitting = false
	content_root.add_child(center_burst)

	slash_left = _make_slash(BLUE_ACCENT)
	slash_left.position = Vector2(280.0, 420.0)
	slash_left.rotation_degrees = -13.0
	slash_left.modulate.a = 0.0
	content_root.add_child(slash_left)

	slash_right = _make_slash(RED_ACCENT)
	slash_right.position = Vector2(860.0, 460.0)
	slash_right.rotation_degrees = -13.0
	slash_right.modulate.a = 0.0
	content_root.add_child(slash_right)

	for bar_index in range(3):
		var bar := ColorRect.new()
		bar.color = Color(1.0, 0.76, 0.3, 0.0)
		bar.size = Vector2(500.0, 10.0)
		bar.position = Vector2(550.0, 394.0 + float(bar_index * 24))
		bar.rotation_degrees = -16.0
		bar.scale.x = 0.0
		bar.pivot_offset = Vector2(0.0, 5.0)
		content_root.add_child(bar)
		accent_bars.append(bar)

func _build_duel_layout() -> void:
	player_energy = _make_particles(BLUE_ACCENT, 64, 1.4, Vector2(290.0, 460.0), Vector2(35.0, 100.0), Vector2(30.0, -80.0))
	player_energy.emitting = true
	content_root.add_child(player_energy)

	enemy_energy = _make_particles(RED_ACCENT, 64, 1.4, Vector2(1310.0, 440.0), Vector2(35.0, 100.0), Vector2(-30.0, -80.0))
	enemy_energy.emitting = true
	content_root.add_child(enemy_energy)

	player_panel = _build_hero_panel("吉安娜", "冰霜法师", BLUE_ACCENT, "法术节奏已就绪", "res://assets/jaina.png", false)
	player_panel.position = Vector2(110.0, 260.0)
	player_panel.modulate.a = 0.0
	player_panel.scale = Vector2(0.82, 0.82)
	content_root.add_child(player_panel)

	enemy_panel = _build_hero_panel("加尔鲁什", "钢铁战将", RED_ACCENT, "护甲与武器的压迫", "res://assets/garrosh.png", true)
	enemy_panel.position = Vector2(940.0, 250.0)
	enemy_panel.modulate.a = 0.0
	enemy_panel.scale = Vector2(0.82, 0.82)
	content_root.add_child(enemy_panel)

func _build_overlay_labels() -> void:
	versus_label = Label.new()
	versus_label.text = "对决"
	versus_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	versus_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	versus_label.custom_minimum_size = Vector2(170, 170)
	versus_label.position = Vector2(715.0, 350.0)
	versus_label.add_theme_font_size_override("font_size", 84)
	versus_label.add_theme_color_override("font_color", Color(GOLD_ACCENT.r, GOLD_ACCENT.g, GOLD_ACCENT.b, 0.0))
	versus_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	versus_label.add_theme_constant_override("outline_size", 10)
	content_root.add_child(versus_label)

	battle_label = Label.new()
	battle_label.text = "准备开战"
	battle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	battle_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	battle_label.add_theme_font_size_override("font_size", 28)
	battle_label.add_theme_color_override("font_color", Color(1.0, 0.92, 0.82, 0.0))
	battle_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	battle_label.add_theme_constant_override("outline_size", 4)
	battle_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	battle_label.offset_left = -240.0
	battle_label.offset_top = -118.0
	battle_label.offset_right = 240.0
	battle_label.offset_bottom = -72.0
	content_root.add_child(battle_label)

func _build_hero_panel(hero_name: String, archetype: String, accent: Color, tag_line: String, portrait_path: String, portrait_on_left: bool) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(550, 310)

	var style := StyleBoxFlat.new()
	style.bg_color = Color(accent.r * 0.14, accent.g * 0.13, accent.b * 0.14, 0.78)
	style.border_color = accent
	style.border_width_left = 4
	style.border_width_right = 4
	style.border_width_top = 4
	style.border_width_bottom = 4
	style.corner_radius_top_left = 30
	style.corner_radius_top_right = 30
	style.corner_radius_bottom_left = 30
	style.corner_radius_bottom_right = 30
	style.shadow_color = Color(0, 0, 0, 0.55)
	style.shadow_size = 18
	panel.add_theme_stylebox_override("panel", style)

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_top", 18)
	margin.add_theme_constant_override("margin_right", 18)
	margin.add_theme_constant_override("margin_bottom", 18)
	panel.add_child(margin)

	var row := HBoxContainer.new()
	row.set_anchors_preset(Control.PRESET_FULL_RECT)
	row.add_theme_constant_override("separation", 16)
	margin.add_child(row)

	var portrait := TextureRect.new()
	portrait.custom_minimum_size = Vector2(220, 260)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	portrait.texture = load(portrait_path)
	portrait.modulate = Color(1, 1, 1, 0.94)

	var frame := PanelContainer.new()
	frame.custom_minimum_size = Vector2(220, 260)
	var frame_style := StyleBoxFlat.new()
	frame_style.bg_color = Color(0.04, 0.05, 0.07, 0.66)
	frame_style.border_color = Color(accent.r, accent.g, accent.b, 0.8)
	frame_style.border_width_left = 2
	frame_style.border_width_right = 2
	frame_style.border_width_top = 2
	frame_style.border_width_bottom = 2
	frame_style.corner_radius_top_left = 24
	frame_style.corner_radius_top_right = 24
	frame_style.corner_radius_bottom_left = 24
	frame_style.corner_radius_bottom_right = 24
	frame.add_theme_stylebox_override("panel", frame_style)
	frame.add_child(portrait)

	var text_col := VBoxContainer.new()
	text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text_col.add_theme_constant_override("separation", 12)

	var crest := ColorRect.new()
	crest.custom_minimum_size = Vector2(0, 14)
	crest.color = accent
	text_col.add_child(crest)

	var name_label := Label.new()
	name_label.text = hero_name
	name_label.add_theme_font_size_override("font_size", 38)
	name_label.add_theme_color_override("font_color", Color(1.0, 0.97, 0.92, 1.0))
	name_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	name_label.add_theme_constant_override("outline_size", 5)
	text_col.add_child(name_label)

	var archetype_label := Label.new()
	archetype_label.text = archetype
	archetype_label.add_theme_font_size_override("font_size", 18)
	archetype_label.add_theme_color_override("font_color", accent.lightened(0.22))
	text_col.add_child(archetype_label)

	var divider := ColorRect.new()
	divider.custom_minimum_size = Vector2(0, 2)
	divider.color = Color(accent.r, accent.g, accent.b, 0.55)
	text_col.add_child(divider)

	var tag_label := Label.new()
	tag_label.text = tag_line
	tag_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	tag_label.add_theme_font_size_override("font_size", 24)
	tag_label.add_theme_color_override("font_color", Color(0.92, 0.92, 0.95, 1.0))
	tag_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1))
	tag_label.add_theme_constant_override("outline_size", 3)
	text_col.add_child(tag_label)

	var stat_label := Label.new()
	stat_label.text = "法力就绪，对局开始。"
	stat_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stat_label.add_theme_font_size_override("font_size", 17)
	stat_label.add_theme_color_override("font_color", Color(0.88, 0.9, 0.96, 0.9))
	text_col.add_child(stat_label)

	if portrait_on_left:
		row.add_child(text_col)
		row.add_child(frame)
		enemy_portrait = portrait
	else:
		row.add_child(frame)
		row.add_child(text_col)
		player_portrait = portrait

	return panel

func _make_ring(color: Color, size: Vector2, border_width: int) -> ColorRect:
	var ring := ColorRect.new()
	ring.size = size
	ring.pivot_offset = size / 2.0
	ring.color = Color(0, 0, 0, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0, 0, 0, 0)
	style.border_color = color
	style.border_width_left = border_width
	style.border_width_right = border_width
	style.border_width_top = border_width
	style.border_width_bottom = border_width
	style.corner_radius_top_left = 200
	style.corner_radius_top_right = 200
	style.corner_radius_bottom_left = 200
	style.corner_radius_bottom_right = 200
	ring.add_theme_stylebox_override("normal", style)
	return ring

func _make_slash(color: Color) -> ColorRect:
	var slash := ColorRect.new()
	slash.size = Vector2(360.0, 14.0)
	slash.pivot_offset = slash.size / 2.0
	slash.color = Color(color.r, color.g, color.b, 0.9)
	return slash

func _make_particles(color: Color, amount: int, lifetime: float, world_pos: Vector2, velocity_range: Vector2, gravity: Vector2) -> CPUParticles2D:
	var particles := CPUParticles2D.new()
	particles.position = world_pos
	particles.amount = amount
	particles.lifetime = lifetime
	particles.emitting = false
	particles.one_shot = false
	particles.explosiveness = 0.15
	particles.spread = 40.0
	particles.emission_shape = CPUParticles2D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = 22.0
	particles.initial_velocity_min = velocity_range.x
	particles.initial_velocity_max = velocity_range.y
	particles.gravity = gravity
	particles.scale_amount_min = 3.0
	particles.scale_amount_max = 9.0

	var grad := Gradient.new()
	grad.add_point(0.0, Color(color.r, color.g, color.b, 0.95))
	grad.add_point(0.6, Color(color.r, color.g, color.b, 0.42))
	grad.add_point(1.0, Color(color.r, color.g, color.b, 0.0))
	particles.color_ramp = grad
	return particles

func _add_glow(parent: Control, pos: Vector2, dimensions: Vector2, color: Color) -> void:
	var glow := Panel.new()
	glow.position = pos
	glow.size = dimensions
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 220
	style.corner_radius_top_right = 220
	style.corner_radius_bottom_left = 220
	style.corner_radius_bottom_right = 220
	glow.add_theme_stylebox_override("panel", style)
	parent.add_child(glow)

func _run_intro() -> void:
	player_energy.emitting = true
	enemy_energy.emitting = true

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(backdrop, "color", Color(0.01, 0.01, 0.02, 0.92), 0.5)
	tween.tween_property(title_label, "scale", Vector2.ONE, 0.6).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(title_label, "modulate:a", 1.0, 0.45).set_delay(0.16)
	tween.tween_property(subtitle_label, "modulate:a", 1.0, 0.35).set_delay(0.06)
	tween.tween_property(player_panel, "scale", Vector2.ONE, 0.65).set_delay(0.45).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(player_panel, "modulate:a", 1.0, 0.46).set_delay(0.45)
	tween.tween_property(enemy_panel, "scale", Vector2.ONE, 0.65).set_delay(0.68).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(enemy_panel, "modulate:a", 1.0, 0.46).set_delay(0.68)
	tween.tween_property(versus_label, "modulate:a", 1.0, 0.36).set_delay(1.08)
	tween.tween_property(battle_label, "modulate:a", 1.0, 0.45).set_delay(1.5)
	tween.tween_property(ring_a, "scale", Vector2.ONE * 1.08, 0.8).set_delay(0.95).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween.tween_property(ring_b, "scale", Vector2.ONE * 0.96, 0.8).set_delay(0.95).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)

	for index in accent_bars.size():
		var bar: ColorRect = accent_bars[index]
		tween.tween_property(bar, "scale:x", 1.0, 0.32).set_delay(1.14 + float(index) * 0.08).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
		tween.tween_property(bar, "color:a", 0.92 - float(index) * 0.18, 0.24).set_delay(1.14 + float(index) * 0.08)

	var clash_tween := create_tween()
	clash_tween.tween_interval(1.72)
	clash_tween.tween_callback(func() -> void:
		center_burst.one_shot = true
		center_burst.restart()
		center_burst.emitting = true
		shake_strength = 16.0
	)
	clash_tween.tween_property(slash_left, "modulate:a", 1.0, 0.08)
	clash_tween.parallel().tween_property(slash_right, "modulate:a", 1.0, 0.08)
	clash_tween.parallel().tween_property(flash_rect, "color:a", 0.95, 0.08)
	clash_tween.parallel().tween_property(versus_label, "scale", Vector2.ONE * 1.28, 0.12)
	clash_tween.tween_property(slash_left, "position", Vector2(430.0, 410.0), 0.18).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	clash_tween.parallel().tween_property(slash_right, "position", Vector2(700.0, 470.0), 0.18).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
	clash_tween.parallel().tween_property(flash_rect, "color:a", 0.0, 0.24)
	clash_tween.parallel().tween_property(slash_left, "modulate:a", 0.0, 0.2)
	clash_tween.parallel().tween_property(slash_right, "modulate:a", 0.0, 0.2)
	clash_tween.parallel().tween_property(versus_label, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	clash_tween.finished.connect(func() -> void: battle_pulse_enabled = true)

	var exit_tween := create_tween()
	exit_tween.tween_interval(INTRO_DURATION)
	exit_tween.tween_property(self, "modulate:a", 0.0, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	exit_tween.finished.connect(queue_free)
