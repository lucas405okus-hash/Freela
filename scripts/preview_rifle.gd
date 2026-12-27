extends Node3D

func _ready() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.075, 0.105, 0.12)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.78, 0.76)
	env.ambient_light_energy = 0.9
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38, -32, 0)
	sun.light_energy = 1.5
	sun.shadow_enabled = true
	add_child(sun)
	var camera := Camera3D.new()
	camera.position = Vector3(2.7, 1.7, 4.8)
	camera.look_at(Vector3(0, 0.15, 0), Vector3.UP)
	camera.current = true
	camera.fov = 42
	add_child(camera)
	var packed := load("res://assets/weapons/first_person_rifle.glb") as PackedScene
	if packed == null:
		push_error("Não foi possível carregar o GLB da arma.")
		return
	var rifle := packed.instantiate() as Node3D
	if rifle == null:
		return
	rifle.position = Vector3.ZERO
	rifle.rotation_degrees = Vector3(0, 180, 0)
	rifle.scale = Vector3.ONE * 1.25
	add_child(rifle)
	var pedestal := MeshInstance3D.new()
	var cylinder := CylinderMesh.new()
	cylinder.top_radius = 0.75
	cylinder.bottom_radius = 0.9
	cylinder.height = 0.28
	pedestal.mesh = cylinder
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.17, 0.22, 0.21)
	mat.metallic = 0.45
	mat.roughness = 0.35
	pedestal.material_override = mat
	pedestal.position = Vector3(0, -1.1, 0)
	add_child(pedestal)
