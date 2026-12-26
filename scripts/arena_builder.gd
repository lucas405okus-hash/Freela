extends Node3D

# Procedural, mobile-friendly industrial training arena.
# Geometry is deliberately low-poly; replace meshes with licensed assets as the project grows.

var concrete: StandardMaterial3D
var dark_metal: StandardMaterial3D
var hazard: StandardMaterial3D
var emissive: StandardMaterial3D

func _ready() -> void:
	_setup_environment()
	_create_materials()
	_build_ground()
	_build_perimeter()
	_build_cover()
	_build_lighting()
	_build_details()

func _setup_environment() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.035, 0.065, 0.09)
	sky_material.sky_horizon_color = Color(0.22, 0.27, 0.28)
	sky_material.ground_bottom_color = Color(0.025, 0.035, 0.04)
	sky_material.ground_horizon_color = Color(0.12, 0.15, 0.15)
	sky.sky_material = sky_material
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.42, 0.49, 0.53)
	env.ambient_light_energy = 0.48
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.18, 0.23, 0.25)
	env.fog_density = 0.006
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.12
	env.adjustment_saturation = 0.82
	world.environment = env
	add_child(world)

func _create_materials() -> void:
	concrete = _mat(Color(0.19, 0.22, 0.22), 0.94)
	dark_metal = _mat(Color(0.045, 0.065, 0.07), 0.58, 0.25)
	hazard = _mat(Color(0.78, 0.43, 0.10), 0.8)
	emissive = _mat(Color(0.12, 0.75, 0.58), 0.35, 0.0)
	emissive.emission_enabled = true
	emissive.emission = Color(0.08, 0.55, 0.38)
	emissive.emission_energy_multiplier = 1.6

func _mat(color: Color, roughness: float, metallic: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	m.metallic = metallic
	return m

func _build_ground() -> void:
	_static_box("ArenaFloor", Vector3(48, 1, 48), Vector3(0, -0.55, 0), concrete)
	for x in range(-22, 24, 4):
		_box("FloorStripe", Vector3(0.035, 0.012, 44), Vector3(x, -0.035, 0), dark_metal, false)
	for z in range(-22, 24, 4):
		_box("FloorStripe", Vector3(44, 0.012, 0.035), Vector3(0, -0.034, z), dark_metal, false)

func _build_perimeter() -> void:
	_static_box("NorthWall", Vector3(48, 7, 1), Vector3(0, 3, -24), concrete)
	_static_box("SouthWall", Vector3(48, 7, 1), Vector3(0, 3, 24), concrete)
	_static_box("WestWall", Vector3(1, 7, 48), Vector3(-24, 3, 0), concrete)
	_static_box("EastWall", Vector3(1, 7, 48), Vector3(24, 3, 0), concrete)
	for x in [-16, -8, 0, 8, 16]:
		_box("WallPillar", Vector3(0.5, 7.2, 0.65), Vector3(x, 3.0, -23.35), dark_metal)
		_box("WallPillar", Vector3(0.5, 7.2, 0.65), Vector3(x, 3.0, 23.35), dark_metal)
	_box("RearSign", Vector3(8, 1.2, 0.16), Vector3(0, 5.3, -23.35), dark_metal)
	_box("SignGlow", Vector3(6.8, 0.045, 0.04), Vector3(0, 5.05, -23.24), emissive, false)

func _build_cover() -> void:
	# Main lanes and staggered waist-high cover.
	_static_box("CoverA", Vector3(4.8, 1.35, 1.0), Vector3(-7, 0.675, -5), dark_metal)
	_static_box("CoverB", Vector3(4.8, 1.35, 1.0), Vector3(7, 0.675, -5), dark_metal)
	_static_box("CoverC", Vector3(1.2, 1.35, 5.0), Vector3(0, 0.675, -11), dark_metal)
	_static_box("CoverD", Vector3(5.0, 1.1, 1.0), Vector3(-11, 0.55, 7), concrete)
	_static_box("CoverE", Vector3(5.0, 1.1, 1.0), Vector3(11, 0.55, 7), concrete)
	# Shipping containers.
	_static_box("ContainerBlue", Vector3(6.5, 2.7, 2.5), Vector3(-15, 1.35, -13), _mat(Color(0.055, 0.16, 0.22), 0.72, 0.35))
	_static_box("ContainerOlive", Vector3(6.5, 2.7, 2.5), Vector3(15, 1.35, 13), _mat(Color(0.17, 0.21, 0.14), 0.8, 0.25))
	for i in range(7):
		var z := -14.0 + float(i) * 0.42
		_box("ContainerRib", Vector3(0.07, 2.55, 0.08), Vector3(-11.72, 1.35, z), dark_metal)
		_box("ContainerRib", Vector3(0.07, 2.55, 0.08), Vector3(18.28, 1.35, z + 27.0), dark_metal)
	# Concrete blocks and barrels.
	for p in [Vector3(-17, 0.6, 2), Vector3(17, 0.6, -2), Vector3(-3, 0.6, 15), Vector3(4, 0.6, -17)]:
		_static_box("ConcreteBlock", Vector3(2.2, 1.2, 2.2), p, concrete)
	for p in [Vector3(-19, 0, -5), Vector3(19, 0, 5), Vector3(-9, 0, 18), Vector3(9, 0, -18)]:
		_cylinder("Drum", 0.42, 1.0, p + Vector3(0, 0.5, 0), hazard, true)

func _build_lighting() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -28, 0)
	sun.light_color = Color(0.73, 0.82, 0.86)
	sun.light_energy = 0.72
	sun.shadow_enabled = true
	add_child(sun)
	for x in [-15, -5, 5, 15]:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(x, 5.8, -1)
		lamp.light_color = Color(0.48, 0.76, 0.72)
		lamp.light_energy = 1.25
		lamp.omni_range = 10
		lamp.shadow_enabled = false
		add_child(lamp)
		_box("CeilingLamp", Vector3(1.5, 0.08, 0.32), Vector3(x, 6.65, -1), emissive, false)

func _build_details() -> void:
	for x in [-20, 20]:
		for z in [-18, -9, 0, 9, 18]:
			_box("WallPanel", Vector3(0.08, 2.5, 3.5), Vector3(x, 2.3, z), dark_metal, false)
	for z in [-19, 19]:
		for x in [-19, -9, 1, 11, 21]:
			_box("HazardMark", Vector3(2.0, 0.018, 0.18), Vector3(x, 0.02, z), hazard, false)

func _box(node_name: String, size: Vector3, pos: Vector3, material: Material, collision: bool = false) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = material
	add_child(instance)
	if collision:
		var body := StaticBody3D.new()
		body.position = pos
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = size
		shape.shape = box
		body.add_child(shape)
		add_child(body)

func _static_box(node_name: String, size: Vector3, pos: Vector3, material: Material) -> void:
	var body := StaticBody3D.new()
	body.name = node_name
	body.position = pos
	var mesh := BoxMesh.new()
	mesh.size = size
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.material_override = material
	body.add_child(visual)
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	add_child(body)

func _cylinder(node_name: String, radius: float, height: float, pos: Vector3, material: Material, collision: bool) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = height
	var visual := MeshInstance3D.new()
	visual.name = node_name
	visual.mesh = mesh
	visual.position = pos
	visual.material_override = material
	add_child(visual)
	if collision:
		var body := StaticBody3D.new()
		body.position = pos
		var shape := CollisionShape3D.new()
		var cylinder := CylinderShape3D.new()
		cylinder.radius = radius
		cylinder.height = height
		shape.shape = cylinder
		body.add_child(shape)
		add_child(body)
