extends Node3D

func _ready() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.055, 0.075, 0.085)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.72, 0.78, 0.76)
	env.ambient_light_energy = 1.0
	world.environment = env
	add_child(world)

	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-34, -32, 0)
	key.light_energy = 1.5
	key.shadow_enabled = true
	add_child(key)

	var fill := OmniLight3D.new()
	fill.position = Vector3(2.8, 2.2, 3.5)
	fill.light_color = Color(0.72, 0.84, 1.0)
	fill.light_energy = 2.0
	fill.omni_range = 9.0
	add_child(fill)

	var camera := Camera3D.new()
	camera.position = Vector3(3.0, 1.9, 4.8)
	camera.fov = 42.0
	add_child(camera)
	camera.look_at(Vector3(0.0, 0.0, 0.0), Vector3.UP)
	camera.current = true

	var rifle_scene := load("res://assets/weapons/first_person_rifle.glb") as PackedScene
	if rifle_scene == null:
		push_error("RiflePreview: o modelo GLB real não foi importado.")
		return
	var rifle := rifle_scene.instantiate() as Node3D
	if rifle == null:
		push_error("RiflePreview: não foi possível instanciar o rifle GLB.")
		return
	rifle.name = "ImportedCC0Rifle"
	rifle.rotation.y = PI
	rifle.position = Vector3.ZERO
	add_child(rifle)

	var floor := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(12.0, 12.0)
	floor.mesh = plane
	var floor_material := StandardMaterial3D.new()
	floor_material.albedo_color = Color(0.11, 0.14, 0.14)
	floor_material.roughness = 0.92
	floor.material_override = floor_material
	floor.position.y = -0.85
	add_child(floor)
