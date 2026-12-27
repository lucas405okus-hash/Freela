extends SceneTree

func _initialize() -> void:
	call_deferred("_validate_terrain3d")


func _validate_terrain3d() -> void:
	if not ClassDB.class_exists("Terrain3D"):
		push_error("TERRAIN3D_EXTENSION_MISSING: ClassDB does not contain Terrain3D")
		quit(1)
		return
	if not ClassDB.can_instantiate("Terrain3D"):
		push_error("TERRAIN3D_EXTENSION_NOT_INSTANTIABLE")
		quit(1)
		return
	var terrain: Object = ClassDB.instantiate("Terrain3D")
	if terrain == null:
		push_error("TERRAIN3D_INSTANTIATION_FAILED")
		quit(1)
		return
	var version: String = str(terrain.call("get_version"))
	print("TERRAIN3D_EXTENSION_OK: version=", version)
	terrain.free()
	quit(0)
