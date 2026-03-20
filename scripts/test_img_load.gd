extends SceneTree

func _init():
	var path = ProjectSettings.globalize_path("res://assets/jaina.png")
	print("Global path: ", path)
	var exists = FileAccess.file_exists(path)
	print("File exists: ", exists)
	if exists:
		var img = Image.load_from_file(path)
		if img:
			print("Image loaded! Size: ", img.get_size())
		else:
			print("Image loaded returned null!")
	quit()
