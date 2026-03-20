extends SceneTree

const SOURCE_PATH := "res://assets/board.jpg"
const OUTPUT_PATH := "res://assets/board_soft.png"
const BAND_TOP := 300
const BAND_BOTTOM := 372
const INNER_LEFT := 84
const INNER_RIGHT := 556

func _initialize() -> void:
	var image := Image.new()
	if image.load(SOURCE_PATH) != OK or image.is_empty():
		push_error("failed to load %s" % SOURCE_PATH)
		quit(1)
		return

	image.convert(Image.FORMAT_RGBA8)
	var result := image.duplicate()
	_soften_center_band(result)

	var out_path: String = ProjectSettings.globalize_path(OUTPUT_PATH)
	var err: int = result.save_png(out_path)
	if err != OK:
		push_error("failed to save %s: %s" % [out_path, err])
		quit(1)
		return

	print("generated ", out_path)
	quit()

func _soften_center_band(image: Image) -> void:
	var height := image.get_height()
	var width := image.get_width()
	var top_y: int = clamp(BAND_TOP, 0, height - 1)
	var bottom_y: int = clamp(BAND_BOTTOM, 0, height - 1)
	var left_x: int = clamp(INNER_LEFT, 0, width - 1)
	var right_x: int = clamp(INNER_RIGHT, 0, width - 1)

	for y in range(top_y, bottom_y + 1):
		var blend_t: float = inverse_lerp(float(top_y), float(bottom_y), float(y))
		var feather: float = _smoothstep(0.0, 0.16, blend_t) * (1.0 - _smoothstep(0.84, 1.0, blend_t))
		for x in range(left_x, right_x + 1):
			var sample_top := image.get_pixel(x, max(top_y - 34, 0))
			var sample_mid_top := image.get_pixel(x, max(top_y - 10, 0))
			var sample_bottom := image.get_pixel(x, min(bottom_y + 34, height - 1))
			var sample_mid_bottom := image.get_pixel(x, min(bottom_y + 10, height - 1))
			var source := image.get_pixel(x, y)
			var fill := sample_top.lerp(sample_bottom, blend_t)
			fill = fill.lerp(sample_mid_top.lerp(sample_mid_bottom, blend_t), 0.55)
			var grain := sin(float(x) * 0.11 + float(y) * 0.07) * 0.02 + cos(float(x) * 0.05 - float(y) * 0.09) * 0.015
			fill = Color(
				clampf(fill.r + grain, 0.0, 1.0),
				clampf(fill.g + grain * 0.85, 0.0, 1.0),
				clampf(fill.b + grain * 0.7, 0.0, 1.0),
				1.0
			)
			image.set_pixel(x, y, source.lerp(fill, 0.9 * feather + 0.1))

func _smoothstep(edge0: float, edge1: float, value: float) -> float:
	var t := clampf((value - edge0) / max(edge1 - edge0, 0.0001), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)
