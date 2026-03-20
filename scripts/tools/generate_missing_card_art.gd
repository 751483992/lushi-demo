extends SceneTree

const CARD_SIZE := Vector2i(480, 680)

func _initialize():
	var output_dir := ProjectSettings.globalize_path("res://assets/cards")
	var specs := [
		{
			"file": "Mirror_Image.png",
			"title": "MIRROR",
			"subtitle": "Image",
			"base": Color(0.08, 0.12, 0.24, 1.0),
			"accent": Color(0.74, 0.82, 1.0, 1.0),
			"glow": Color(0.86, 0.94, 1.0, 0.72),
			"sigil": "SPELL",
			"motif": "spell_mirror"
		},
		{
			"file": "Sen_jin_Shieldmasta.png",
			"title": "SEN'JIN",
			"subtitle": "Shieldmasta",
			"base": Color(0.40, 0.21, 0.10, 1.0),
			"accent": Color(0.98, 0.80, 0.28, 1.0),
			"glow": Color(1.0, 0.92, 0.64, 0.65),
			"sigil": "TAUNT",
			"motif": "shield"
		},
		{
			"file": "Booty_Bay_Bodyguard.png",
			"title": "BOOTY BAY",
			"subtitle": "Bodyguard",
			"base": Color(0.25, 0.20, 0.10, 1.0),
			"accent": Color(0.92, 0.72, 0.28, 1.0),
			"glow": Color(1.0, 0.86, 0.52, 0.58),
			"sigil": "GUARD",
			"motif": "blade"
		},
		{
			"file": "River_Crocolisk.png",
			"title": "RIVER",
			"subtitle": "Crocolisk",
			"base": Color(0.08, 0.24, 0.18, 1.0),
			"accent": Color(0.44, 0.90, 0.70, 1.0),
			"glow": Color(0.74, 1.0, 0.88, 0.56),
			"sigil": "BEAST",
			"motif": "eye"
		},
		{
			"file": "Mirror_Image_Token.png",
			"title": "MIRROR",
			"subtitle": "Image",
			"base": Color(0.10, 0.14, 0.28, 1.0),
			"accent": Color(0.72, 0.82, 1.0, 1.0),
			"glow": Color(0.84, 0.92, 1.0, 0.68),
			"sigil": "TAUNT",
			"motif": "mirror"
		},
		{
			"file": "Frostwolf_Grunt.png",
			"title": "FROSTWOLF",
			"subtitle": "Grunt",
			"base": Color(0.18, 0.12, 0.10, 1.0),
			"accent": Color(0.92, 0.78, 0.32, 1.0),
			"glow": Color(1.0, 0.92, 0.68, 0.60),
			"sigil": "TAUNT",
			"motif": "shield"
		},
		{
			"file": "Wolfrider.png",
			"title": "WOLF",
			"subtitle": "Rider",
			"base": Color(0.20, 0.10, 0.08, 1.0),
			"accent": Color(0.96, 0.60, 0.24, 1.0),
			"glow": Color(1.0, 0.84, 0.58, 0.58),
			"sigil": "CHARGE",
			"motif": "blade"
		},
		{
			"file": "Dalaran_Mage.png",
			"title": "DALARAN",
			"subtitle": "Mage",
			"base": Color(0.10, 0.08, 0.22, 1.0),
			"accent": Color(0.76, 0.58, 1.0, 1.0),
			"glow": Color(0.90, 0.82, 1.0, 0.66),
			"sigil": "SPELL+1",
			"motif": "spell_mirror"
		},
		{
			"file": "Stormwind_Knight.png",
			"title": "STORMWIND",
			"subtitle": "Knight",
			"base": Color(0.12, 0.16, 0.24, 1.0),
			"accent": Color(0.84, 0.88, 0.96, 1.0),
			"glow": Color(1.0, 0.98, 0.84, 0.56),
			"sigil": "CHARGE",
			"motif": "blade"
		},
		{
			"file": "Oasis_Snapjaw.png",
			"title": "OASIS",
			"subtitle": "Snapjaw",
			"base": Color(0.08, 0.22, 0.18, 1.0),
			"accent": Color(0.42, 0.90, 0.68, 1.0),
			"glow": Color(0.76, 1.0, 0.88, 0.54),
			"sigil": "BEAST",
			"motif": "eye"
		},
		{
			"file": "Flamestrike.png",
			"title": "FLAME",
			"subtitle": "Strike",
			"base": Color(0.24, 0.08, 0.05, 1.0),
			"accent": Color(1.0, 0.52, 0.18, 1.0),
			"glow": Color(1.0, 0.86, 0.56, 0.68),
			"sigil": "AOE",
			"motif": "blade"
		}
	]

	for spec in specs:
		var image := _build_card_art(spec)
		var output_path: String = "%s/%s" % [output_dir, spec["file"]]
		var err := image.save_png(output_path)
		if err != OK:
			push_error("failed to write %s: %s" % [output_path, err])
			quit(1)
			return
		print("generated ", output_path)

	quit()

func _build_card_art(spec: Dictionary) -> Image:
	if str(spec.get("file", "")) == "Sen_jin_Shieldmasta.png":
		return _build_senjin_composite(spec)
	if str(spec.get("file", "")) == "Mirror_Image.png":
		return _build_mirror_image_spell()
	if str(spec.get("file", "")) == "Mirror_Image_Token.png":
		return _build_mirror_image_token()
	var image := Image.create(CARD_SIZE.x, CARD_SIZE.y, false, Image.FORMAT_RGBA8)
	var base: Color = spec["base"]
	var accent: Color = spec["accent"]
	var glow: Color = spec["glow"]

	for y in range(CARD_SIZE.y):
		var t := float(y) / float(CARD_SIZE.y - 1)
		var row := base.lerp(accent.darkened(0.7), t * 0.45)
		image.fill_rect(Rect2i(0, y, CARD_SIZE.x, 1), row)

	_draw_frame(image, accent)
	_draw_header_band(image, accent, spec["title"], spec["subtitle"])
	_draw_centerpiece(image, base, accent, glow, spec["sigil"], str(spec.get("motif", "orb")))
	_draw_footer_band(image, accent)
	_draw_border_glyphs(image, accent)

	return image

func _build_senjin_composite(spec: Dictionary) -> Image:
	var image := Image.create(CARD_SIZE.x, CARD_SIZE.y, false, Image.FORMAT_RGBA8)
	var base: Color = spec["base"]
	var accent: Color = spec["accent"]
	image.fill(base.darkened(0.35))

	var garrosh := Image.new()
	if garrosh.load("res://assets/garrosh.png") == OK and not garrosh.is_empty():
		garrosh.convert(Image.FORMAT_RGBA8)
		garrosh.resize(560, 560, Image.INTERPOLATE_LANCZOS)
		image.blit_rect(garrosh, Rect2i(40, 10, 400, 560), Vector2i(40, 72))

	var shield := Image.new()
	if shield.load("res://assets/armor_up.png") == OK and not shield.is_empty():
		shield.convert(Image.FORMAT_RGBA8)
		shield.resize(248, 248, Image.INTERPOLATE_LANCZOS)
		image.blend_rect(shield, Rect2i(0, 0, shield.get_width(), shield.get_height()), Vector2i(186, 236))

	_draw_frame(image, accent)
	_draw_header_band(image, accent, spec["title"], spec["subtitle"])
	image.fill_rect(Rect2i(102, 214, 276, 286), Color(0.06, 0.03, 0.02, 0.26))
	image.fill_rect(Rect2i(84, 518, 312, 18), Color(accent.r, accent.g, accent.b, 0.22))
	_draw_sigil_plate(image, accent, str(spec.get("sigil", "TAUNT")))
	_draw_footer_band(image, accent)
	_draw_border_glyphs(image, accent)
	return image

func _build_mirror_image_token() -> Image:
	var image := Image.create(CARD_SIZE.x, CARD_SIZE.y, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.08, 0.10, 0.20, 1.0))
	for y in range(CARD_SIZE.y):
		var t := float(y) / float(CARD_SIZE.y - 1)
		var band := Color(0.08 + 0.06 * t, 0.10 + 0.08 * t, 0.20 + 0.1 * t, 1.0)
		image.fill_rect(Rect2i(0, y, CARD_SIZE.x, 1), band)

	var frame := Color(0.72, 0.82, 1.0, 1.0)
	_draw_frame(image, frame)
	_draw_header_band(image, frame, "MIRROR", "Image")
	image.fill_rect(Rect2i(92, 184, 296, 324), Color(0.06, 0.08, 0.16, 0.34))
	image.fill_rect(Rect2i(118, 210, 244, 272), Color(0.10, 0.16, 0.32, 0.2))
	_draw_taunt_mirror_token(image, frame, Color(0.86, 0.94, 1.0, 0.74))
	image.fill_rect(Rect2i(84, 518, 312, 18), Color(frame.r, frame.g, frame.b, 0.24))
	_draw_sigil_plate(image, frame, "TAUNT")
	_draw_footer_band(image, frame)
	_draw_border_glyphs(image, frame)
	return image

func _build_mirror_image_spell() -> Image:
	var image := Image.create(CARD_SIZE.x, CARD_SIZE.y, false, Image.FORMAT_RGBA8)
	image.fill(Color(0.06, 0.09, 0.20, 1.0))

	for y in range(CARD_SIZE.y):
		var t := float(y) / float(CARD_SIZE.y - 1)
		var band := Color(0.06 + 0.08 * t, 0.10 + 0.08 * t, 0.22 + 0.12 * t, 1.0)
		image.fill_rect(Rect2i(0, y, CARD_SIZE.x, 1), band)

	var accent := Color(0.74, 0.82, 1.0, 1.0)
	var glow := Color(0.86, 0.94, 1.0, 0.68)
	_draw_frame(image, accent)
	_draw_header_band(image, accent, "MIRROR", "Image")
	image.fill_rect(Rect2i(92, 184, 296, 324), Color(0.06, 0.08, 0.16, 0.44))
	image.fill_rect(Rect2i(118, 210, 244, 272), Color(0.10, 0.16, 0.32, 0.28))
	image.fill_rect(Rect2i(168, 238, 144, 196), Color(glow.r, glow.g, glow.b, 0.18))
	_draw_arcane_mirror_spell(image, accent, glow)
	_draw_sigil_plate(image, accent, "ARCANE")
	_draw_footer_band(image, accent)
	_draw_border_glyphs(image, accent)
	return image

func _draw_frame(image: Image, accent: Color) -> void:
	image.fill_rect(Rect2i(0, 0, CARD_SIZE.x, 18), accent.lightened(0.2))
	image.fill_rect(Rect2i(0, CARD_SIZE.y - 18, CARD_SIZE.x, 18), accent.darkened(0.45))
	image.fill_rect(Rect2i(0, 0, 18, CARD_SIZE.y), accent.lightened(0.1))
	image.fill_rect(Rect2i(CARD_SIZE.x - 18, 0, 18, CARD_SIZE.y), accent.darkened(0.35))
	image.fill_rect(Rect2i(18, 18, CARD_SIZE.x - 36, CARD_SIZE.y - 36), Color(0.05, 0.04, 0.03, 0.18))

func _draw_header_band(image: Image, accent: Color, title: String, subtitle: String) -> void:
	image.fill_rect(Rect2i(42, 34, CARD_SIZE.x - 84, 82), Color(accent.r, accent.g, accent.b, 0.24))
	image.fill_rect(Rect2i(56, 50, CARD_SIZE.x - 112, 14), accent.lightened(0.18))
	image.fill_rect(Rect2i(56, 72, CARD_SIZE.x - 112, 8), Color(1, 1, 1, 0.16))
	image.fill_rect(Rect2i(56, 90, CARD_SIZE.x - 112, 6), Color(1, 1, 1, 0.12))
	var seed := title.length() * 17 + subtitle.length() * 11
	for i in range(7):
		var x := 66 + i * 52 + (seed % 9)
		image.fill_rect(Rect2i(x, 42, 20, 54), Color(1.0, 0.98, 0.92, 0.10 + 0.02 * float(i % 3)))

func _draw_centerpiece(image: Image, base: Color, accent: Color, glow: Color, sigil: String, motif: String) -> void:
	var center := Vector2(CARD_SIZE.x / 2.0, CARD_SIZE.y / 2.0 + 16.0)
	for y in range(180, 530):
		for x in range(56, 424):
			var pos := Vector2(x, y)
			var dist := pos.distance_to(center)
			if dist < 154.0:
				var alpha: float = clamp(1.0 - dist / 154.0, 0.0, 1.0)
				var color := Color(
					lerp(base.r, glow.r, alpha * 0.85),
					lerp(base.g, glow.g, alpha * 0.85),
					lerp(base.b, glow.b, alpha * 0.85),
					1.0
				)
				image.set_pixel(x, y, color)

	for i in range(5):
		var inset := 46 + i * 18
		var shade := Color(accent.r, accent.g, accent.b, 0.24 - i * 0.03)
		image.fill_rect(Rect2i(inset, 170 + i * 4, CARD_SIZE.x - inset * 2, 2), shade)
		image.fill_rect(Rect2i(inset, 510 - i * 4, CARD_SIZE.x - inset * 2, 2), shade)

	_draw_motif(image, accent, glow, motif)
	_draw_sigil_plate(image, accent, sigil)
	_draw_corner_marks(image, accent)

func _draw_motif(image: Image, accent: Color, glow: Color, motif: String) -> void:
	match motif:
		"shield":
			_draw_shield_motif(image, accent, glow)
		"blade":
			_draw_blade_motif(image, accent, glow)
		"eye":
			_draw_eye_motif(image, accent, glow)
		"mirror":
			_draw_mirror_motif(image, accent, glow)
		"spell_mirror":
			_draw_spell_mirror(image, accent, glow)
		_:
			pass

func _draw_shield_motif(image: Image, accent: Color, glow: Color) -> void:
	image.fill_rect(Rect2i(150, 238, 180, 168), Color(0.12, 0.07, 0.03, 0.92))
	image.fill_rect(Rect2i(162, 250, 156, 144), accent)
	image.fill_rect(Rect2i(184, 272, 112, 100), Color(glow.r, glow.g, glow.b, 0.78))
	image.fill_rect(Rect2i(232, 250, 16, 144), Color(0.22, 0.12, 0.02, 0.85))
	image.fill_rect(Rect2i(176, 316, 128, 14), Color(0.16, 0.09, 0.02, 0.84))
	image.fill_rect(Rect2i(204, 220, 72, 30), Color(accent.r, accent.g, accent.b, 0.82))
	image.fill_rect(Rect2i(196, 404, 88, 34), accent.darkened(0.22))

func _draw_blade_motif(image: Image, accent: Color, glow: Color) -> void:
	image.fill_rect(Rect2i(216, 206, 48, 252), Color(glow.r, glow.g, glow.b, 0.92))
	image.fill_rect(Rect2i(226, 188, 28, 36), Color(1.0, 0.96, 0.88, 0.95))
	image.fill_rect(Rect2i(176, 364, 128, 28), accent)
	image.fill_rect(Rect2i(194, 392, 92, 18), Color(0.18, 0.08, 0.02, 0.88))
	image.fill_rect(Rect2i(204, 410, 72, 58), Color(accent.r, accent.g, accent.b, 0.76))
	image.fill_rect(Rect2i(160, 252, 40, 104), Color(accent.r, accent.g, accent.b, 0.24))
	image.fill_rect(Rect2i(280, 252, 40, 104), Color(accent.r, accent.g, accent.b, 0.24))

func _draw_eye_motif(image: Image, accent: Color, glow: Color) -> void:
	image.fill_rect(Rect2i(116, 264, 248, 108), Color(0.06, 0.18, 0.14, 0.94))
	image.fill_rect(Rect2i(132, 282, 216, 72), Color(accent.r, accent.g, accent.b, 0.54))
	image.fill_rect(Rect2i(176, 296, 128, 44), Color(0.02, 0.05, 0.04, 0.92))
	image.fill_rect(Rect2i(212, 288, 56, 60), Color(glow.r, glow.g, glow.b, 0.94))
	image.fill_rect(Rect2i(230, 286, 20, 64), Color(0.0, 0.0, 0.0, 0.96))
	image.fill_rect(Rect2i(158, 376, 164, 20), Color(accent.r, accent.g, accent.b, 0.22))
	image.fill_rect(Rect2i(146, 404, 188, 14), Color(1.0, 1.0, 1.0, 0.06))

func _draw_mirror_motif(image: Image, accent: Color, glow: Color) -> void:
	image.fill_rect(Rect2i(138, 220, 204, 222), Color(0.08, 0.08, 0.16, 0.96))
	image.fill_rect(Rect2i(152, 234, 176, 194), accent)
	image.fill_rect(Rect2i(166, 248, 148, 166), Color(glow.r, glow.g, glow.b, 0.86))
	image.fill_rect(Rect2i(176, 258, 128, 146), Color(0.68, 0.84, 1.0, 0.52))
	image.fill_rect(Rect2i(206, 222, 68, 20), Color(1.0, 0.96, 0.88, 0.92))
	image.fill_rect(Rect2i(218, 442, 44, 52), accent.darkened(0.2))
	image.fill_rect(Rect2i(182, 278, 20, 90), Color(1.0, 1.0, 1.0, 0.18))
	image.fill_rect(Rect2i(222, 292, 14, 102), Color(1.0, 1.0, 1.0, 0.12))
	image.fill_rect(Rect2i(256, 270, 18, 118), Color(1.0, 1.0, 1.0, 0.16))

func _draw_spell_mirror(image: Image, accent: Color, glow: Color) -> void:
	image.fill_rect(Rect2i(136, 206, 208, 236), Color(0.08, 0.10, 0.20, 0.94))
	image.fill_rect(Rect2i(152, 222, 176, 204), Color(accent.r, accent.g, accent.b, 0.76))
	image.fill_rect(Rect2i(166, 236, 148, 176), Color(glow.r, glow.g, glow.b, 0.74))
	image.fill_rect(Rect2i(182, 252, 116, 144), Color(0.58, 0.80, 1.0, 0.36))
	image.fill_rect(Rect2i(206, 222, 68, 18), Color(1.0, 0.97, 0.92, 0.92))
	image.fill_rect(Rect2i(204, 442, 72, 54), accent.darkened(0.28))
	image.fill_rect(Rect2i(182, 268, 22, 112), Color(1.0, 1.0, 1.0, 0.14))
	image.fill_rect(Rect2i(222, 282, 14, 120), Color(1.0, 1.0, 1.0, 0.10))
	image.fill_rect(Rect2i(258, 266, 20, 114), Color(1.0, 1.0, 1.0, 0.14))
	image.fill_rect(Rect2i(112, 252, 40, 126), Color(accent.r, accent.g, accent.b, 0.18))
	image.fill_rect(Rect2i(328, 252, 40, 126), Color(accent.r, accent.g, accent.b, 0.18))
	image.fill_rect(Rect2i(96, 292, 56, 12), Color(glow.r, glow.g, glow.b, 0.36))
	image.fill_rect(Rect2i(328, 350, 56, 12), Color(glow.r, glow.g, glow.b, 0.32))

func _draw_arcane_mirror_spell(image: Image, accent: Color, glow: Color) -> void:
	image.fill_rect(Rect2i(124, 208, 232, 228), Color(0.08, 0.10, 0.22, 0.92))
	image.fill_rect(Rect2i(144, 228, 192, 188), Color(accent.r, accent.g, accent.b, 0.18))
	image.fill_rect(Rect2i(172, 256, 136, 132), Color(glow.r, glow.g, glow.b, 0.14))
	image.fill_rect(Rect2i(156, 236, 168, 12), Color(1.0, 0.96, 0.9, 0.8))
	image.fill_rect(Rect2i(212, 252, 56, 128), Color(0.84, 0.92, 1.0, 0.82))
	image.fill_rect(Rect2i(188, 276, 24, 84), Color(0.72, 0.84, 1.0, 0.6))
	image.fill_rect(Rect2i(268, 276, 24, 84), Color(0.72, 0.84, 1.0, 0.6))
	for i in range(4):
		var offset := i * 18
		image.fill_rect(Rect2i(126 + offset, 306 - offset / 2, 34, 8), Color(accent.r, accent.g, accent.b, 0.32))
		image.fill_rect(Rect2i(320 - offset, 334 + offset / 2, 34, 8), Color(accent.r, accent.g, accent.b, 0.32))
	image.fill_rect(Rect2i(152, 404, 176, 16), Color(1.0, 1.0, 1.0, 0.08))
	image.fill_rect(Rect2i(118, 286, 28, 96), Color(glow.r, glow.g, glow.b, 0.18))
	image.fill_rect(Rect2i(334, 250, 22, 118), Color(glow.r, glow.g, glow.b, 0.16))

func _draw_taunt_mirror_token(image: Image, accent: Color, glow: Color) -> void:
	image.fill_rect(Rect2i(126, 214, 228, 220), Color(0.08, 0.10, 0.20, 0.92))
	image.fill_rect(Rect2i(152, 238, 176, 168), accent)
	image.fill_rect(Rect2i(170, 256, 140, 132), Color(glow.r, glow.g, glow.b, 0.78))
	image.fill_rect(Rect2i(194, 278, 28, 92), Color(1.0, 1.0, 1.0, 0.82))
	image.fill_rect(Rect2i(258, 268, 28, 110), Color(1.0, 1.0, 1.0, 0.78))
	image.fill_rect(Rect2i(222, 294, 16, 102), Color(1.0, 1.0, 1.0, 0.7))
	image.fill_rect(Rect2i(146, 426, 188, 18), Color(accent.r, accent.g, accent.b, 0.74))
	image.fill_rect(Rect2i(182, 446, 116, 44), accent.darkened(0.24))
	image.fill_rect(Rect2i(110, 286, 42, 78), Color(accent.r, accent.g, accent.b, 0.22))
	image.fill_rect(Rect2i(328, 286, 42, 78), Color(accent.r, accent.g, accent.b, 0.22))
	image.fill_rect(Rect2i(100, 322, 24, 20), Color(1.0, 0.96, 0.9, 0.42))
	image.fill_rect(Rect2i(356, 322, 24, 20), Color(1.0, 0.96, 0.9, 0.42))

func _draw_sigil_plate(image: Image, accent: Color, sigil: String) -> void:
	image.fill_rect(Rect2i(120, 534, 240, 58), Color(0.06, 0.05, 0.04, 0.82))
	image.fill_rect(Rect2i(126, 540, 228, 46), Color(accent.r, accent.g, accent.b, 0.18))
	var count: int = maxi(4, sigil.length())
	for i in range(count):
		var width: int = 18 if i % 2 == 0 else 12
		var x := 142 + i * 34
		image.fill_rect(Rect2i(x, 552, width, 18), accent.lightened(0.12))

func _draw_footer_band(image: Image, accent: Color) -> void:
	image.fill_rect(Rect2i(54, 606, CARD_SIZE.x - 108, 34), Color(0.08, 0.07, 0.06, 0.88))
	image.fill_rect(Rect2i(64, 616, CARD_SIZE.x - 128, 6), Color(1.0, 1.0, 1.0, 0.12))
	image.fill_rect(Rect2i(64, 628, CARD_SIZE.x - 196, 4), Color(accent.r, accent.g, accent.b, 0.26))

func _draw_border_glyphs(image: Image, accent: Color) -> void:
	for i in range(8):
		var y := 138 + i * 58
		var left_color := Color(accent.r, accent.g, accent.b, 0.16 + 0.03 * float(i % 2))
		var right_color := Color(accent.r, accent.g, accent.b, 0.12 + 0.02 * float((i + 1) % 2))
		image.fill_rect(Rect2i(26, y, 16, 24), left_color)
		image.fill_rect(Rect2i(CARD_SIZE.x - 42, y + 10, 16, 24), right_color)

func _draw_corner_marks(image: Image, accent: Color) -> void:
	image.fill_rect(Rect2i(72, 188, 42, 42), accent.lightened(0.08))
	image.fill_rect(Rect2i(CARD_SIZE.x - 114, 188, 42, 42), accent.darkened(0.12))
	image.fill_rect(Rect2i(72, 470, 42, 42), accent.darkened(0.18))
	image.fill_rect(Rect2i(CARD_SIZE.x - 114, 470, 42, 42), accent.lightened(0.02))
