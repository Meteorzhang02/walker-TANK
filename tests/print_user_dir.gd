extends SceneTree
# Prints where user:// points, to verify the APPDATA backstop on Windows (CHANGE-BRIEF F2).
func _init() -> void:
	print("USER_DATA_DIR=", OS.get_user_data_dir())
	print("APPDATA_ENV=", OS.get_environment("APPDATA"))
	quit(0)
