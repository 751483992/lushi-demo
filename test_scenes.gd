extends SceneTree

func _init():
	var file = FileAccess.open("res://scenes/Main.tscn", FileAccess.READ)
	if file:
		print("SUCCESS: Main.tscn found!")
	else:
		print("ERROR: Could not read Main.tscn")
	quit()
