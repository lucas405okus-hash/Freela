extends Node3D

# Outdoor rural arena: open fields, a tree line, farm buildings and natural cover.
# Kept lightweight for Godot's mobile renderer; replace primitives with licensed assets later.

var ground_mat: StandardMaterial3D
var grass_mat: StandardMaterial3D
var wood_mat: StandardMaterial3D
var stone_mat: StandardMaterial3D
var leaf_mat: StandardMaterial3D
var roof_mat: StandardMaterial3D
var accent_mat: StandardMaterial3D

func _ready() -> void:
	_setup_environment()
	_create_materials()
	_build_ground()
	_build_map_edges()
	_build_center_structures()
	_build_natural_cover()
	_build_lighting()
	_build_spawn_markers()

func _setup_environment() -> void:
	var world := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.18, 0.34, 0.52)
	sky_mat.sky_horizon_color = Color(0.72, 0.76, 0.69)
	sky_mat.ground_bottom_color = Color(0.16, 0.21, 0.13)
	sky_mat.ground_horizon_color = Color(0.49, 0.53, 0.39)
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.75, 0.78, 0.69)
	env.ambient_light_energy = 0.72
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.62, 0.68, 0.61)
	env.fog_density = 0.0025
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.08
	env.adjustment_saturation = 0.92
	world.environment = env
	add_child(world)

func _create_materials() -> void:
	ground_mat = _mat(Color(0.29, 0.25, 0.17), 1.0)
	grass_mat = _mat(Color(0.22, 0.34, 0.17), 1.0)
	wood_mat = _mat(Color(0.29, 0.19, 0.11), 0.92)
	stone_mat = _mat(Color(0.34, 0.35, 0.31), 0.96)
	leaf_mat = _mat(Color(0.12, 0.25, 0.12), 0.95)
	roof_mat = _mat(Color(0.22, 0.19, 0.16), 0.85)
	accent_mat = _mat(Color(0.72, 0.55, 0.27), 0.75)

func _mat(color: Color, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

func _build_ground() -> void:
	_static_box("DirtField", Vector3(54, 1, 54), Vector3(0, -0.55, 0), ground_mat)
	# Grass patches break up the dirt and make lanes readable.
	for p in [Vector3(-15, 0.015, -12), Vector3(15, 0.015, -12), Vector3(-15, 0.015, 12), Vector3(15, 0.015, 12), Vector3(0, 0.015, 20)]:
		_box("GrassPatch", Vector3(12, 0.025, 8), p, grass_mat, false)

func _build_map_edges() -> void:
	# Tree line and rock ridges provide a natural map boundary.
	for x in range(-24, 25, 6):
		_tree(Vector3(float(x), 0, -24), 1.0 + float(abs(x) % 3) * 0.08)
		_tree(Vector3(float(x), 0, 24), 0.9 + float(abs(x) % 4) * 0.07)
	for z in [-18, -9, 0, 9, 18]:
		_tree(Vector3(-25, 0, float(z)), 0.9)
		_tree(Vector3(25, 0, float(z)), 1.05)
	for p in [Vector3(-22, 0.6, -15), Vector3(22, 0.7, -15), Vector3(-22, 0.7, 15), Vector3(22, 0.6, 15)]:
		_rock(p, Vector3(3.0, 1.4, 2.2))

func _build_center_structures() -> void:
	# Small farm shed, not an urban building.
	_static_box("ShedBody", Vector3(7, 3.5, 5), Vector3(-13, 1.75, -8), wood_mat)
	_static_box("ShedRoof", Vector3(7.8, 0.35, 5.8), Vector3(-13, 3.7, -8), roof_mat)
	_static_box("ShedDoor", Vector3(1.6, 2.4, 0.12), Vector3(-13, 1.2, -5.43), roof_mat)
	# Open-sided wooden shelter at the opposite lane.
	_static_box("ShelterRoof", Vector3(7, 0.35, 5), Vector3(13, 3.1, 8), roof_mat)
	for x in [10.0, 16.0]:
		for z in [6.0, 10.0]:
			_static_box("ShelterPost", Vector3(0.25, 3.1, 0.25), Vector3(x, 1.55, z), wood_mat)
	# Low stone wall and hay bales create fair cover on both sides.
	_static_box("StoneWallA", Vector3(7, 1.15, 1.0), Vector3(-5, 0.575, -7), stone_mat)
	_static_box("StoneWallB", Vector3(7, 1.15, 1.0), Vector3(5, 0.575, 7), stone_mat)
	for p in [Vector3(-8, 0.65, 12), Vector3(8, 0.65, -12), Vector3(0, 0.65, 0), Vector3(18, 0.65, -2), Vector3(-18, 0.65, 3)]:
		_hay_bale(p)

func _build_natural_cover() -> void:
	for p in [Vector3(-18, 0, -2), Vector3(18, 0, 2), Vector3(-7, 0, 18), Vector3(7, 0, -18), Vector3(0, 0, 15), Vector3(0, 0, -15)]:
		_tree(p, 0.72)
	for p in [Vector3(-20, 0.45, 7), Vector3(20, 0.45, -7), Vector3(-3, 0.45, -18), Vector3(3, 0.45, 18)]:
		_rock(p, Vector3(2.0, 0.9, 1.7))
	# Wooden fence segments along the outside of each spawn approach.
	for x in [-18, -14, 14, 18]:
		_static_box("FenceRail", Vector3(3.5, 0.12, 0.12), Vector3(float(x), 0.85, 18), wood_mat)
		_static_box("FencePost", Vector3(0.16, 1.1, 0.16), Vector3(float(x) - 1.6, 0.55, 18), wood_mat)

func _build_lighting() -> void:
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_color = Color(1.0, 0.88, 0.72)
	sun.light_energy = 1.0
	sun.shadow_enabled = true
	add_child(sun)

func _build_spawn_markers() -> void:
	for z in [-20.0, 20.0]:
		var marker := MeshInstance3D.new()
		var ring := CylinderMesh.new()
		ring.top_radius = 1.5
		ring.bottom_radius = 1.5
		ring.height = 0.035
		marker.mesh = ring
		marker.position = Vector3(0, 0.025, z)
		marker.material_override = accent_mat
		add_child(marker)

func _tree(pos: Vector3, scale_factor: float) -> void:
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.18 * scale_factor
	trunk.bottom_radius = 0.28 * scale_factor
	trunk.height = 2.8 * scale_factor
	var trunk_visual := MeshInstance3D.new()
	trunk_visual.mesh = trunk
	trunk_visual.position = pos + Vector3(0, 1.4 * scale_factor, 0)
	trunk_visual.material_override = wood_mat
	add_child(trunk_visual)
	var crown := SphereMesh.new()
	crown.radius = 1.45 * scale_factor
	crown.height = 2.4 * scale_factor
	var crown_visual := MeshInstance3D.new()
	crown_visual.mesh = crown
	crown_visual.position = pos + Vector3(0, 3.0 * scale_factor, 0)
	crown_visual.material_override = leaf_mat
	add_child(crown_visual)
	var body := StaticBody3D.new()
	body.position = pos + Vector3(0, 1.4 * scale_factor, 0)
	var shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = 0.28 * scale_factor
	cylinder.height = 2.8 * scale_factor
	shape.shape = cylinder
	body.add_child(shape)
	add_child(body)

func _rock(pos: Vector3, size: Vector3) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = 0.5
	mesh.height = 1.0
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.scale = size
	visual.position = pos
	visual.material_override = stone_mat
	add_child(visual)
	var body := StaticBody3D.new()
	body.position = pos
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = size
	shape.shape = box
	body.add_child(shape)
	add_child(body)

func _hay_bale(pos: Vector3) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.62
	mesh.bottom_radius = 0.62
	mesh.height = 1.25
	var visual := MeshInstance3D.new()
	visual.mesh = mesh
	visual.rotation_degrees.z = 90
	visual.position = pos + Vector3(0, 0.62, 0)
	visual.material_override = accent_mat
	add_child(visual)
	var body := StaticBody3D.new()
	body.position = pos + Vector3(0, 0.62, 0)
	var shape := CollisionShape3D.new()
	var cylinder := CylinderShape3D.new()
	cylinder.radius = 0.62
	cylinder.height = 1.25
	shape.shape = cylinder
	body.add_child(shape)
	add_child(body)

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
