extends Node3D

func _ready() -> void:
	_setup_stage()
	var paths := [
		"res://assets/characters/generated/civilian_01.glb",
		"res://assets/characters/generated/civilian_02.glb",
		"res://assets/characters/generated/civilian_03.glb",
		"res://assets/characters/generated/civilian_04.glb"
	]
	var labels := ["01  GAMER", "02  DJ", "03  FOTÓGRAFO", "04  RESORT"]
	for i in range(paths.size()):
		var packed := load(paths[i]) as PackedScene
		if packed == null:
			push_error("Não foi possível carregar: " + paths[i])
			continue
		var model := packed.instantiate() as Node3D
		if model == null:
			continue
		model.position = Vector3((i - 1.5) * 2.5, -0.9, 0)
		model.rotation.y = PI
		model.scale = Vector3.ONE
		add_child(model)
		var label := Label3D.new()
		label.text = labels[i]
		label.position = Vector3((i - 1.5) * 2.5, 0.12, 0.9)
		label.font_size = 48
		label.modulate = Color(0.9, 0.94, 0.9)
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		add_child(label)

func _setup_stage() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.075, 0.105, 0.12)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.68, 0.76, 0.72)
	env.ambient_light_energy = 0.8
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, -28, 0)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	add_child(sun)
	var floor := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(18, 12)
	floor.mesh = plane
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.13, 0.19, 0.17)
	mat.roughness = 0.92
	floor.material_override = mat
	floor.position = Vector3(0, -0.94, 0)
	add_child(floor)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 2.25, 12.8)
	camera.fov = 48
	add_child(camera)
	camera.look_at(Vector3(0, 0.15, 0), Vector3.UP)
	camera.current = true
