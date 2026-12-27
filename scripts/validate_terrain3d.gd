extends SceneTree

func _initialize() -> void:
	call_deferred("_validate_terrain3d")

func _validate_terrain3d() -> void:
	if not ClassDB.class_exists("Terrain3D"):
		push_error("TERRAIN3D_EXTENSION_MISSING: ClassDB does not contain Terrain3D")
		quit(1)
		return
	print("TERRAIN3D_EXTENSION_OK: Terrain3D class registered")
	quit(0)
