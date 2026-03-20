extends SceneTree

func _init():
	_make_image(Color(0.2, 0.4, 0.8), "res://assets/jaina.png")
	_make_image(Color(0.8, 0.3, 0.3), "res://assets/garrosh.png")
	print("Images generated.")
	quit()

func _make_image(color: Color, path: String):
	var img = Image.create(256, 256, false, Image.FORMAT_RGBA8)
	img.fill(color)
	img.save_png(path.replace("res://", "user://")) # Godot 4 script execution context limitation
	# Just an alternative, let's write absolute path for CLI runner
