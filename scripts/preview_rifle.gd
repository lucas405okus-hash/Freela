extends Node3D

func _ready() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.075, 0.105, 0.12)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.78, 0.76)
	env.ambient_light_energy = 1.2
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, -32, 0)
	sun.light_energy = 1.15
	sun.shadow_enabled = true
	add_child(sun)
	var fill := OmniLight3D.new()
	fill.position = Vector3(3.5, 2.2, 3.2)
	fill.light_energy = 2.2
	fill.omni_range = 8.0
	add_child(fill)
	var camera := Camera3D.new()
	camera.position = Vector3(3.4, 2.4, 5.5)
	camera.fov = 48
	add_child(camera)
	camera.look_at(Vector3(0, 0.05, 0), Vector3.UP)
	camera.current = true

	# Showcase uses the same lightweight, fully 3D fallback geometry as gameplay.
	var rifle := Node3D.new()
	rifle.name = "ShowcaseRifle"
	add_child(rifle)
	var dark := _mat(Color(0.045, 0.055, 0.06), 0.48, 0.65)
	var polymer := _mat(Color(0.12, 0.14, 0.13), 0.82)
	var steel := _mat(Color(0.28, 0.31, 0.30), 0.3, 0.85)
	var accent := _mat(Color(0.055, 0.065, 0.06), 0.4, 0.3)
	_box(rifle, "Upper receiver", Vector3(0.22, 0.19, 0.78), Vector3(0, 0, 0), dark)
	_box(rifle, "Lower receiver", Vector3(0.19, 0.17, 0.46), Vector3(0, -0.13, 0.06), steel)
	_box(rifle, "Handguard", Vector3(0.19, 0.2, 0.62), Vector3(0, 0.015, -0.61), polymer)
	_box(rifle, "Barrel", Vector3(0.075, 0.075, 0.62), Vector3(0, 0.025, -1.19), steel)
	_box(rifle, "Muzzle brake", Vector3(0.12, 0.11, 0.16), Vector3(0, 0.025, -1.56), dark)
	_box(rifle, "Stock", Vector3(0.18, 0.22, 0.56), Vector3(0, 0.015, 0.65), polymer)
	_box(rifle, "Cheek rest", Vector3(0.17, 0.07, 0.28), Vector3(0, 0.15, 0.62), dark)
	_box(rifle, "Pistol grip", Vector3(0.15, 0.34, 0.2), Vector3(0, -0.27, 0.22), polymer)
	_box(rifle, "Magazine", Vector3(0.17, 0.38, 0.22), Vector3(0, -0.31, -0.05), dark)
	_box(rifle, "Magazine base", Vector3(0.18, 0.045, 0.23), Vector3(0, -0.52, -0.05), steel)
	_box(rifle, "Top rail", Vector3(0.09, 0.045, 0.88), Vector3(0, 0.13, -0.34), steel)
	_box(rifle, "Optic body", Vector3(0.18, 0.18, 0.28), Vector3(0, 0.27, -0.23), dark)
	_box(rifle, "Optic glass", Vector3(0.13, 0.11, 0.018), Vector3(0, 0.27, -0.385), _mat(Color(0.12, 0.34, 0.37), 0.12, 0.55))
	_box(rifle, "Front sight", Vector3(0.055, 0.16, 0.06), Vector3(0, 0.16, -1.12), steel)
	_box(rifle, "Trigger guard", Vector3(0.12, 0.035, 0.22), Vector3(0, -0.23, 0.05), steel)
	rifle.rotation_degrees = Vector3(-8, -24, 0)
	rifle.position.y = 0.12
	var pedestal := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.75
	cylinder.bottom_radius = 0.9
	cylinder.height = 0.28
	pedestal.mesh = cylinder
	pedestal.material_override = _mat(Color(0.17, 0.22, 0.21), 0.35, 0.45)
	pedestal.position = Vector3(0, -1.1, 0)
	add_child(pedestal)

func _mat(color: Color, roughness: float, metallic: float = 0.0) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	material.metallic = metallic
	return material

func _box(parent: Node3D, node_name: String, size: Vector3, pos: Vector3, material: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var visual := MeshInstance3D.new()
	visual.name = node_name
	visual.mesh = mesh
	visual.position = pos
	visual.material_override = material
	parent.add_child(visual)
