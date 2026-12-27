extends Node3D
# Freela FPS - mountainous forest combat map, tuned for Android.
var rng := RandomNumberGenerator.new()
var terrain_noise := FastNoiseLite.new()
const MAP_EXTENT := 62.0
const TERRAIN_RESOLUTION := 192

func _ready() -> void:
	rng.seed = 270126
	terrain_noise.seed = 270126
	terrain_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	terrain_noise.frequency = 0.035
	terrain_noise.fractal_octaves = 4
	terrain_noise.fractal_gain = 0.48
	terrain_noise.fractal_lacunarity = 2.1
	_build_environment()
	_build_terrain()
	_build_rock_fields()
	_build_imported_vegetation()
	_build_ground_cover()
	_build_cover()

func _height(x: float, z: float) -> float:
	var broad := sin(x * 0.052 + z * 0.026) * 1.5 + cos(z * 0.071 - x * 0.034) * 1.15
	var detail := terrain_noise.get_noise_2d(x, z) * 2.2
	# Two broken mountain ridges frame a lower combat valley.
	var ridge_a := 18.0 + sin(z * 0.052) * 7.0 + sin(z * 0.13) * 2.2
	var ridge_b := -27.0 + sin(z * 0.067 + 1.4) * 5.5
	var mountain_a := exp(-pow((x - ridge_a) / 8.5, 2.0)) * 12.0
	var mountain_b := exp(-pow((x - ridge_b) / 10.5, 2.0)) * 8.0
	var ridge_detail := absf(terrain_noise.get_noise_2d(x * 1.7, z * 1.7)) * 1.25
	var valley := -1.4 * exp(-((x * x + (z - 3.0) * (z - 3.0)) / 430.0))
	return broad + detail + mountain_a + mountain_b + ridge_detail + valley

func _slope(x: float, z: float) -> float:
	var dx := _height(x + 0.8, z) - _height(x - 0.8, z)
	var dz := _height(x, z + 0.8) - _height(x, z - 0.8)
	return Vector2(dx, dz).length() * 0.5

func _build_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.075, 0.15, 0.23)
	sm.sky_horizon_color = Color(0.62, 0.66, 0.62)
	sm.ground_bottom_color = Color(0.10, 0.13, 0.11)
	sm.ground_horizon_color = Color(0.30, 0.36, 0.30)
	sky.sky_material = sm
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = 0.72
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_exposure = 0.96
	env.fog_enabled = true
	env.fog_light_color = Color(0.48, 0.57, 0.55)
	env.fog_density = 0.0018
	env.fog_sky_affect = 0.8
	env.glow_enabled = true
	env.glow_intensity = 0.42
	env.glow_strength = 0.68
	env.glow_bloom = 0.045
	env.glow_hdr_threshold = 1.45
	env.adjustment_enabled = true
	env.adjustment_contrast = 1.10
	env.adjustment_saturation = 0.94
	var world := WorldEnvironment.new()
	world.environment = env
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.name = "MountainForestSun"
	sun.rotation_degrees = Vector3(-38.0, -32.0, 0.0)
	sun.light_color = Color(1.0, 0.88, 0.75)
	sun.light_energy = 1.12
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 85.0
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	add_child(sun)

func _build_terrain() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var step := (MAP_EXTENT * 2.0) / float(TERRAIN_RESOLUTION)
	for z in range(TERRAIN_RESOLUTION):
		for x in range(TERRAIN_RESOLUTION):
			var x0 := -MAP_EXTENT + float(x) * step
			var x1 := x0 + step
			var z0 := -MAP_EXTENT + float(z) * step
			var z1 := z0 + step
			var a := Vector3(x0, _height(x0, z0), z0)
			var b := Vector3(x1, _height(x1, z0), z0)
			var c := Vector3(x0, _height(x0, z1), z1)
			var d := Vector3(x1, _height(x1, z1), z1)
			_terrain_vertex(st, a)
			_terrain_vertex(st, c)
			_terrain_vertex(st, b)
			_terrain_vertex(st, b)
			_terrain_vertex(st, c)
			_terrain_vertex(st, d)
	st.generate_normals()
	var mesh := st.commit()
	var visual := MeshInstance3D.new()
	visual.name = "SculptedMountainForestTerrain"
	visual.mesh = mesh
	visual.material_override = _ground_material()
	visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(visual)
	var body := StaticBody3D.new()
	body.name = "MountainTerrainCollision"
	var shape := CollisionShape3D.new()
	shape.shape = mesh.create_trimesh_shape()
	body.add_child(shape)
	add_child(body)

func _terrain_vertex(st: SurfaceTool, point: Vector3) -> void:
	st.set_uv(Vector2(point.x / 5.5, point.z / 5.5))
	st.add_vertex(point)

func _ground_material() -> Material:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.88, 0.86, 0.78)
	mat.roughness = 1.0
	var albedo_path := "res://assets/pbr/forest_ground/albedo.jpg"
	var normal_path := "res://assets/pbr/forest_ground/normal_gl.jpg"
	var roughness_path := "res://assets/pbr/forest_ground/roughness.jpg"
	if ResourceLoader.exists(albedo_path):
		mat.albedo_texture = load(albedo_path) as Texture2D
	if ResourceLoader.exists(normal_path):
		mat.normal_enabled = true
		mat.normal_texture = load(normal_path) as Texture2D
		mat.normal_scale = 0.72
	if ResourceLoader.exists(roughness_path):
		mat.roughness_texture = load(roughness_path) as Texture2D
	mat.uv1_triplanar = true
	mat.uv1_world_triplanar = true
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return mat

func _build_rock_fields() -> void:
	var rock_mesh := SphereMesh.new()
	rock_mesh.radius = 1.0
	rock_mesh.height = 1.65
	rock_mesh.radial_segments = 10
	rock_mesh.rings = 6
	var rock_mat := StandardMaterial3D.new()
	rock_mat.albedo_color = Color(0.34, 0.35, 0.33)
	rock_mat.roughness = 0.98
	rock_mat.uv1_triplanar = true
	rock_mat.uv1_world_triplanar = true
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = rock_mesh
	multi.instance_count = 210
	for i in range(multi.instance_count):
		var x := rng.randf_range(-57.0, 57.0)
		var z := rng.randf_range(-57.0, 57.0)
		var scale := Vector3(rng.randf_range(0.35, 1.7), rng.randf_range(0.25, 1.0), rng.randf_range(0.35, 1.55))
		var basis := Basis().rotated(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(scale)
		multi.set_instance_transform(i, Transform3D(basis, Vector3(x, _height(x, z) + scale.y * 0.45, z)))
		var tint := rng.randf_range(0.78, 1.12)
		multi.set_instance_color(i, Color(tint, tint, tint, 1.0))
	var rocks := MultiMeshInstance3D.new()
	rocks.name = "InstancedRockOutcrops"
	rocks.multimesh = multi
	rocks.material_override = rock_mat
	add_child(rocks)

func _build_imported_vegetation() -> void:
	var tree_paths := [
		"res://assets/nature/realistic_trees/fir_tree.glb",
		"res://assets/nature/realistic_trees/pine_tree.glb",
		"res://assets/nature/realistic_trees/aspen_tree.glb"
	]
	var tree_scenes: Array[PackedScene] = []
	for path in tree_paths:
		if ResourceLoader.exists(path):
			var packed := load(path) as PackedScene
			if packed != null:
				tree_scenes.append(packed)
	var bush_scene: PackedScene
	var bush_path := "res://assets/nature/realistic_bushes/blueberry_bush.glb"
	if ResourceLoader.exists(bush_path):
		bush_scene = load(bush_path) as PackedScene

	# Forest belts, with a playable clearing around the spawn and combat lanes.
	var placed := 0
	var attempts := 0
	while placed < 118 and attempts < 650:
		attempts += 1
		var x := rng.randf_range(-56.0, 56.0)
		var z := rng.randf_range(-56.0, 56.0)
		var distance := Vector2(x, z - 5.0).length()
		if distance < 14.0 or _slope(x, z) > 1.05:
			continue
		if tree_scenes.is_empty():
			break
		var tree := tree_scenes[rng.randi_range(0, tree_scenes.size() - 1)].instantiate() as Node3D
		if tree == null:
			continue
		var tree_scale := rng.randf_range(3.0, 4.6)
		tree.scale = Vector3.ONE * tree_scale
		tree.position = Vector3(x, _height(x, z), z)
		tree.rotation.y = rng.randf_range(0.0, TAU)
		tree.visibility_range_end = 105.0
		tree.visibility_range_end_margin = 12.0
		for visual in tree.find_children("*", "GeometryInstance3D", true, false):
			var part := visual as GeometryInstance3D
			part.visibility_range_end = 105.0
			part.visibility_range_end_margin = 12.0
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if placed % 5 == 0 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(tree)
		placed += 1

	if bush_scene == null:
		return
	placed = 0
	attempts = 0
	while placed < 190 and attempts < 900:
		attempts += 1
		var x := rng.randf_range(-55.0, 55.0)
		var z := rng.randf_range(-55.0, 55.0)
		if Vector2(x, z - 5.0).length() < 8.0 or _slope(x, z) > 1.25:
			continue
		var bush := bush_scene.instantiate() as Node3D
		if bush == null:
			continue
		var bush_scale := rng.randf_range(0.58, 1.25)
		bush.scale = Vector3.ONE * bush_scale
		bush.position = Vector3(x, _height(x, z), z)
		bush.rotation.y = rng.randf_range(0.0, TAU)
		bush.visibility_range_end = 62.0
		for visual in bush.find_children("*", "GeometryInstance3D", true, false):
			var part := visual as GeometryInstance3D
			part.visibility_range_end = 62.0
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(bush)
		placed += 1

func _build_ground_cover() -> void:
	# Crossed grass blades are drawn as one MultiMesh instead of thousands of nodes.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for angle in [0.0, PI / 3.0, 2.0 * PI / 3.0]:
		var left := Vector3(-0.10, 0.0, 0.0).rotated(Vector3.UP, angle)
		var right := Vector3(0.10, 0.0, 0.0).rotated(Vector3.UP, angle)
		var top_left := left + Vector3(-0.025, 0.48, 0.0)
		var top_right := right + Vector3(0.025, 0.40, 0.0)
		surface.add_vertex(left)
		surface.add_vertex(right)
		surface.add_vertex(top_left)
		surface.add_vertex(top_left)
		surface.add_vertex(right)
		surface.add_vertex(top_right)
	surface.generate_normals()
	var blade_mesh := surface.commit()
	var grass_material := StandardMaterial3D.new()
	grass_material.albedo_color = Color(0.43, 0.53, 0.30)
	grass_material.roughness = 1.0
	grass_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	blade_mesh.surface_set_material(0, grass_material)
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = blade_mesh
	multi.instance_count = 7200
	for i in range(multi.instance_count):
		var x := rng.randf_range(-59.0, 59.0)
		var z := rng.randf_range(-59.0, 59.0)
		if Vector2(x, z - 5.0).length() < 7.5:
			multi.set_instance_transform(i, Transform3D(Basis(), Vector3(0.0, -120.0, 0.0)))
			continue
		var scale := rng.randf_range(0.55, 1.25)
		var basis := Basis().rotated(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(scale, scale, scale))
		multi.set_instance_transform(i, Transform3D(basis, Vector3(x, _height(x, z) + 0.025, z)))
		var shade := rng.randf_range(0.72, 1.12)
		multi.set_instance_color(i, Color(0.62 * shade, 0.72 * shade, 0.46 * shade, 1.0))
	var grass := MultiMeshInstance3D.new()
	grass.name = "DenseInstancedForestGrass"
	grass.multimesh = multi
	grass.visibility_range_end = 42.0
	grass.visibility_range_end_margin = 8.0
	add_child(grass)

func _build_cover() -> void:
	var cover_mat := StandardMaterial3D.new()
	cover_mat.albedo_color = Color(0.29, 0.31, 0.29)
	cover_mat.roughness = 0.98
	for i in range(16):
		var x := rng.randf_range(-43.0, 43.0)
		var z := rng.randf_range(-43.0, 43.0)
		if Vector2(x, z - 5.0).length() < 10.0:
			continue
		var cover := MeshInstance3D.new()
		var mesh := SphereMesh.new()
		mesh.radial_segments = 10
		mesh.rings = 6
		cover.mesh = mesh
		cover.position = Vector3(x, _height(x, z) + 0.45, z)
		cover.scale = Vector3(rng.randf_range(1.6, 3.4), rng.randf_range(0.65, 1.15), rng.randf_range(1.0, 2.1))
		cover.material_override = cover_mat
		add_child(cover)
