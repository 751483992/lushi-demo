extends SceneTree

const CARD_DIR := "res://assets/cards"
const OUTPUT_PATH := "res://artifacts/card_gallery.png"
const TILE_WIDTH := 140
const TILE_HEIGHT := 196
const LABEL_HEIGHT := 28
const COLS := 4
const GAP := 12
const BG := Color(0.08, 0.08, 0.09, 1.0)
const SLOT := Color(0.16, 0.16, 0.18, 1.0)
const BORDER := Color(0.92, 0.82, 0.58, 1.0)

func _initialize():
	var dir := DirAccess.open(CARD_DIR)
	if dir == null:
		push_error("failed to open card dir")
		quit(1)
		return

	var files: PackedStringArray = dir.get_files()
	var pngs: Array[String] = []
	for file_name in files:
		if file_name.to_lower().ends_with(".png"):
			pngs.append(file_name)
	pngs.sort()

	if pngs.is_empty():
		push_error("no card png files found")
		quit(1)
		return

	var rows: int = int(ceil(float(pngs.size()) / float(COLS)))
	var width: int = GAP + COLS * (TILE_WIDTH + GAP)
	var height: int = GAP + rows * (TILE_HEIGHT + LABEL_HEIGHT + GAP)
	var canvas := Image.create(width, height, false, Image.FORMAT_RGBA8)
	canvas.fill(BG)

	for i in range(pngs.size()):
		var file_name: String = pngs[i]
		var row: int = i / COLS
		var col: int = i % COLS
		var x: int = GAP + col * (TILE_WIDTH + GAP)
		var y: int = GAP + row * (TILE_HEIGHT + LABEL_HEIGHT + GAP)
		_draw_slot(canvas, Rect2i(x, y, TILE_WIDTH, TILE_HEIGHT + LABEL_HEIGHT))
		_draw_card(canvas, "%s/%s" % [CARD_DIR, file_name], x, y)
		_draw_name_bar(canvas, file_name, x, y + TILE_HEIGHT)

	var absolute_output: String = ProjectSettings.globalize_path(OUTPUT_PATH)
	var output_dir := absolute_output.get_base_dir()
	DirAccess.make_dir_recursive_absolute(output_dir)
	var err := canvas.save_png(absolute_output)
	if err != OK:
		push_error("failed to save gallery: %s" % err)
		quit(1)
		return

	print("gallery=", absolute_output)
	quit()

func _draw_slot(canvas: Image, rect: Rect2i) -> void:
	canvas.fill_rect(rect, SLOT)
	canvas.fill_rect(Rect2i(rect.position.x, rect.position.y, rect.size.x, 3), BORDER)
	canvas.fill_rect(Rect2i(rect.position.x, rect.position.y + rect.size.y - 3, rect.size.x, 3), BORDER.darkened(0.35))
	canvas.fill_rect(Rect2i(rect.position.x, rect.position.y, 3, rect.size.y), BORDER)
	canvas.fill_rect(Rect2i(rect.position.x + rect.size.x - 3, rect.position.y, 3, rect.size.y), BORDER.darkened(0.35))

func _draw_card(canvas: Image, path: String, x: int, y: int) -> void:
	var image := Image.new()
	if image.load(path) != OK or image.is_empty():
		canvas.fill_rect(Rect2i(x + 8, y + 8, TILE_WIDTH - 16, TILE_HEIGHT - 16), Color(0.28, 0.12, 0.12, 1.0))
		return

	image.resize(TILE_WIDTH - 16, TILE_HEIGHT - 16, Image.INTERPOLATE_LANCZOS)
	canvas.blit_rect(image, Rect2i(0, 0, image.get_width(), image.get_height()), Vector2i(x + 8, y + 8))

func _draw_name_bar(canvas: Image, file_name: String, x: int, y: int) -> void:
	var hue_seed := float(file_name.length() % 7) / 7.0
	var accent := Color.from_hsv(hue_seed, 0.45, 0.88, 1.0)
	canvas.fill_rect(Rect2i(x + 6, y + 6, TILE_WIDTH - 12, LABEL_HEIGHT - 12), Color(0.10, 0.10, 0.11, 1.0))
	canvas.fill_rect(Rect2i(x + 6, y + 6, TILE_WIDTH - 12, 4), accent)
