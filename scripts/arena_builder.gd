extends Node3D

# Outdoor rural arena: open fields, a tree line, farm buildings and natural cover.
# Mobile-friendly rural arena using imported CC0 GLB assets and instanced vegetation.

var ground_mat: StandardMaterial3D
var grass_mat: StandardMaterial3D
var wood_mat: StandardMaterial3D
var stone_mat: StandardMaterial3D
var leaf_mat: StandardMaterial3D
var roof_mat: StandardMaterial3D
var accent_mat: StandardMaterial3D
var bark_mat: StandardMaterial3D
var bark_light_mat: StandardMaterial3D
var foliage_palette: Array[StandardMaterial3D] = []
var imported_tree_scenes: Array[PackedScene] = []

func _ready() -> void:
	_setup_environment()
	_create_materials()
	_load_nature_assets()
	_build_ground()
	_build_dirt_track()
	_build_map_edges()
	_build_distant_hills()
	_build_center_structures()
	_build_natural_cover()
	_build_bushes()
	_build_procedural_scatter()
	_build_lighting()
	_build_planar_reflection_surfaces()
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
	bark_mat = _mat(Color(0.20, 0.12, 0.065), 1.0)
	bark_light_mat = _mat(Color(0.29, 0.19, 0.105), 1.0)
	foliage_palette = [
		_mat(Color(0.075, 0.17, 0.055), 1.0),
		_mat(Color(0.105, 0.22, 0.065), 1.0),
		_mat(Color(0.14, 0.25, 0.075), 1.0),
		_mat(Color(0.19, 0.28, 0.09), 1.0)
	]

func _mat(color: Color, roughness: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

func _build_ground() -> void:
	# A real subdivided heightfield mesh: gentle rolling farmland instead of a flat box.
	var resolution := 112
	var extent := 28.0
	var vertices := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for z in range(resolution + 1):
		for x in range(resolution + 1):
			var px := -extent + (float(x) / float(resolution)) * extent * 2.0
			var pz := -extent + (float(z) / float(resolution)) * extent * 2.0
			var h := _terrain_height(px, pz)
			vertices.append(Vector3(px, h, pz))
			colors.append(Color.WHITE) # PBR albedo must not be multiplied by the old green vertex tint.
	for z in range(resolution):
		for x in range(resolution):
			var a := z * (resolution + 1) + x
			var b := a + 1
			var c := a + resolution + 1
			var d := c + 1
			indices.append_array(PackedInt32Array([a, c, b, b, c, d]))
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in indices:
		surface.set_color(colors[index])
		var vertex_position: Vector3 = vertices[index]
		surface.set_uv(Vector2(vertex_position.x / 5.0, vertex_position.z / 5.0))
		surface.add_vertex(vertex_position)
	surface.generate_normals()
	var terrain := surface.commit()
	var terrain_visual := MeshInstance3D.new()
	terrain_visual.name = "RollingFarmlandTerrain"
	terrain_visual.mesh = terrain
	terrain_visual.material_override = _terrain_material()
	terrain_visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(terrain_visual)
	var terrain_body := StaticBody3D.new()
	terrain_body.name = "TerrainCollision"
	var terrain_collision := CollisionShape3D.new()
	terrain_collision.shape = terrain.create_trimesh_shape()
	terrain_body.add_child(terrain_collision)
	add_child(terrain_body)
	_build_grass_detail()

func _terrain_height(x: float, z: float) -> float:
	var edge: float = clampf((maxf(absf(x), absf(z)) - 13.0) / 15.0, 0.0, 1.0)
	var rolling := sin(x * 0.105 + z * 0.045) * 0.48 + cos(z * 0.13 - x * 0.035) * 0.32
	var small_detail := sin(x * 0.29) * cos(z * 0.23) * 0.12
	return (rolling + small_detail) * (0.18 + edge * 0.82) + edge * 1.05

func _load_nature_assets() -> void:
	# Prefer higher-detail, textured CC0 GLB models; use the older pack only as fallback.
	imported_tree_scenes.clear()
	var folders := ["res://assets/nature/realistic_trees", "res://assets/nature/trees"]
	for folder in folders:
		var directory := DirAccess.open(folder)
		if directory == null:
			continue
		directory.list_dir_begin()
		var file_name: String = directory.get_next()
		while file_name != "":
			if not directory.current_is_dir() and file_name.to_lower().ends_with(".glb"):
				var packed: PackedScene = load(folder + "/" + file_name) as PackedScene
				if packed != null:
					imported_tree_scenes.append(packed)
			file_name = directory.get_next()
		directory.list_dir_end()
		if not imported_tree_scenes.is_empty():
			break

func _terrain_material() -> Material:
	var albedo_path := "res://assets/pbr/forest_ground/albedo.jpg"
	var normal_path := "res://assets/pbr/forest_ground/normal_gl.jpg"
	var roughness_path := "res://assets/pbr/forest_ground/roughness.jpg"
	if ResourceLoader.exists(albedo_path) and ResourceLoader.exists(normal_path) and ResourceLoader.exists(roughness_path):
		var albedo: Texture2D = load(albedo_path) as Texture2D
		var normal: Texture2D = load(normal_path) as Texture2D
		var roughness_map: Texture2D = load(roughness_path) as Texture2D
		if albedo != null and normal != null and roughness_map != null:
			var material := StandardMaterial3D.new()
			material.albedo_color = Color(0.88, 0.86, 0.76, 1.0)
			material.albedo_texture = albedo
			material.normal_enabled = true
			material.normal_texture = normal
			material.normal_scale = 0.48
			material.roughness_texture = roughness_map
			material.roughness = 1.0
			material.uv1_triplanar = true
			material.uv1_world_triplanar = true
			material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
			return material
		push_warning("PBR ground maps exist but one or more textures failed to load.")
	# Visible fallback: never leave the play area without an opaque ground material.
	var fallback := StandardMaterial3D.new()
	fallback.albedo_color = Color(0.31, 0.35, 0.23, 1.0)
	fallback.roughness = 1.0
	return fallback

func _build_grass_detail() -> void:
	# Three crossed textured-style blades per clump; MultiMesh keeps the draw-call count low.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for angle in [0.0, PI / 3.0, 2.0 * PI / 3.0]:
		var left := Vector3(-0.075, 0.0, 0.0).rotated(Vector3.UP, angle)
		var right := Vector3(0.075, 0.0, 0.0).rotated(Vector3.UP, angle)
		var top_left := left + Vector3(0.0, 0.42, 0.0)
		var top_right := right + Vector3(0.0, 0.34, 0.0)
		surface.add_vertex(left)
		surface.add_vertex(right)
		surface.add_vertex(top_left)
		surface.add_vertex(top_left)
		surface.add_vertex(right)
		surface.add_vertex(top_right)
	surface.generate_normals()
	var blade_mesh := surface.commit()
	var blade_shader := Shader.new()
	blade_shader.code = """
shader_type spatial;
render_mode cull_disabled;
void vertex() {
	float height_factor = clamp(VERTEX.y / 0.42, 0.0, 1.0);
	float phase = TIME * 1.45 + float(INSTANCE_ID) * 0.17 + VERTEX.z * 2.0;
	VERTEX.x += sin(phase) * 0.032 * height_factor;
	VERTEX.z += cos(phase * 0.83) * 0.018 * height_factor;
}
void fragment() {
	ALBEDO = COLOR.rgb * vec3(0.38, 0.48, 0.27);
	ROUGHNESS = 1.0;
}
"""
	var blade_mat := ShaderMaterial.new()
	blade_mat.shader = blade_shader
	blade_mesh.surface_set_material(0, blade_mat)

	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = blade_mesh
	multi.instance_count = 2600
	var rng := RandomNumberGenerator.new()
	rng.seed = 81427
	for i in range(multi.instance_count):
		var x := rng.randf_range(-25.0, 25.0)
		var z := rng.randf_range(-25.0, 25.0)
		var near_barn := Vector2(x + 13.0, z + 8.0).length() < 7.0
		var near_hay_barn := Vector2(x - 13.0, z - 8.0).length() < 5.5
		var road_center_z := -0.34 * x - 2.5
		if near_barn or near_hay_barn or absf(z - road_center_z) < 2.4:
			multi.set_instance_transform(i, Transform3D(Basis(), Vector3(0.0, -100.0, 0.0)))
			continue
		var pos := Vector3(x, _terrain_height(x, z) + 0.015, z)
		var height_scale := rng.randf_range(0.55, 1.0)
		var width_scale := rng.randf_range(0.65, 1.0)
		var basis := Basis().rotated(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(Vector3(width_scale, height_scale, width_scale))
		multi.set_instance_transform(i, Transform3D(basis, pos))
		var green := rng.randf_range(0.72, 1.0)
		multi.set_instance_color(i, Color(0.42 * green, 0.58 * green, 0.28 * green, 1.0))
	var grass := MultiMeshInstance3D.new()
	grass.name = "DenseWildGrassInstances"
	grass.multimesh = multi
	add_child(grass)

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

func _build_distant_hills() -> void:
	# Soft, layered silhouettes make the small playable field feel part of a larger countryside.
	var hill_materials: Array[StandardMaterial3D] = [
		_mat(Color(0.25, 0.34, 0.22), 1.0),
		_mat(Color(0.30, 0.38, 0.25), 1.0),
		_mat(Color(0.34, 0.40, 0.29), 1.0)
	]
	var hill_specs: Array[Vector4] = [
		Vector4(-34.0, -24.0, 13.0, 7.0),
		Vector4(-17.0, -35.0, 17.0, 9.0),
		Vector4(8.0, -37.0, 19.0, 10.0),
		Vector4(32.0, -27.0, 15.0, 8.0),
		Vector4(-36.0, 4.0, 17.0, 9.0),
		Vector4(37.0, 8.0, 18.0, 9.0),
		Vector4(-29.0, 34.0, 15.0, 8.0),
		Vector4(20.0, 36.0, 18.0, 9.0)
	]
	for i in range(hill_specs.size()):
		var spec: Vector4 = hill_specs[i]
		var hill_mesh := SphereMesh.new()
		hill_mesh.radius = 1.0
		hill_mesh.height = 2.0
		var hill := MeshInstance3D.new()
		hill.name = "DistantCountrysideHill"
		hill.mesh = hill_mesh
		hill.position = Vector3(spec.x, -1.0, spec.y)
		hill.scale = Vector3(spec.z, spec.w, spec.z * 0.72)
		hill.material_override = hill_materials[i % hill_materials.size()]
		add_child(hill)

func _build_center_structures() -> void:
	# Replace the old box-shaped shed and roof with complete textured CC0 GLB buildings.
	var barn_loaded := _spawn_imported_structure(
		"res://assets/structures/red_wooden_barn.glb",
		"RedWoodenBarn",
		Vector3(-13, 0, -8),
		6.2,
		0.0,
		Vector3(10.8, 9.0, 12.0)
	)
	if not barn_loaded:
		_static_box("ShedBody", Vector3(7, 3.5, 5), Vector3(-13, 1.75, -8), wood_mat)
		_static_box("ShedRoof", Vector3(7.8, 0.35, 5.8), Vector3(-13, 3.7, -8), roof_mat)
		_static_box("ShedDoor", Vector3(1.6, 2.4, 0.12), Vector3(-13, 1.2, -5.43), roof_mat)

	var shelter_loaded := _spawn_imported_structure(
		"res://assets/structures/open_hay_barn.glb",
		"OpenHayBarn",
		Vector3(13, 0, 8),
		4.8,
		deg_to_rad(90.0),
		Vector3.ZERO
	)
	if not shelter_loaded:
		_static_box("ShelterRoof", Vector3(7, 0.35, 5), Vector3(13, 3.1, 8), roof_mat)
		for x in [10.0, 16.0]:
			for z in [6.0, 10.0]:
				_static_box("ShelterPost", Vector3(0.25, 3.1, 0.25), Vector3(x, 1.55, z), wood_mat)

	# Low cover remains deliberately separate from the large buildings.
	_static_box("StoneWallA", Vector3(7, 1.15, 1.0), Vector3(-5, 0.575, -7), stone_mat)
	_static_box("StoneWallB", Vector3(7, 1.15, 1.0), Vector3(5, 0.575, 7), stone_mat)
	for p in [Vector3(-8, 0.65, 12), Vector3(8, 0.65, -12), Vector3(0, 0.65, 0), Vector3(18, 0.65, -2), Vector3(-18, 0.65, 3)]:
		_hay_bale(p)

func _spawn_imported_structure(path: String, node_name: String, pos: Vector3, model_scale: float, yaw: float, collision_size: Vector3) -> bool:
	var packed := load(path) as PackedScene
	if packed == null:
		return false
	var instance := packed.instantiate() as Node3D
	if instance == null:
		return false
	instance.name = node_name
	instance.scale = Vector3.ONE * model_scale
	var bottom_offset := _model_bottom_offset(instance)
	var ground_y := _terrain_height(pos.x, pos.z)
	instance.position = Vector3(pos.x, ground_y - bottom_offset * model_scale, pos.z)
	instance.rotation.y = yaw
	for visual in instance.find_children("*", "GeometryInstance3D", true, false):
		(visual as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	add_child(instance)

	if collision_size != Vector3.ZERO:
		var body := StaticBody3D.new()
		body.name = node_name + "Collision"
		body.position = Vector3(pos.x, ground_y + collision_size.y * 0.5, pos.z)
		var shape := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = collision_size
		shape.shape = box
		body.add_child(shape)
		add_child(body)
	return true

func _model_bottom_offset(root: Node) -> float:
	var lowest := INF
	for visual in root.find_children("*", "MeshInstance3D", true, false):
		var mesh_instance := visual as MeshInstance3D
		var bottom := mesh_instance.position.y + mesh_instance.get_aabb().position.y
		lowest = minf(lowest, bottom)
	return 0.0 if is_inf(lowest) else lowest

func _build_natural_cover() -> void:
	for p in [Vector3(-18, 0, -2), Vector3(18, 0, 2), Vector3(-7, 0, 18), Vector3(7, 0, -18), Vector3(0, 0, 15), Vector3(0, 0, -15)]:
		_tree(p, 0.72)
	for p in [Vector3(-20, 0.45, 7), Vector3(20, 0.45, -7), Vector3(-3, 0.45, -18), Vector3(3, 0.45, 18)]:
		_rock(p, Vector3(2.0, 0.9, 1.7))
	# Wooden fence segments along the outside of each spawn approach.
	for x in [-18, -14, 14, 18]:
		_static_box("FenceRailUpper", Vector3(3.5, 0.12, 0.12), Vector3(float(x), 0.85, 18), wood_mat)
		_static_box("FenceRailLower", Vector3(3.5, 0.12, 0.12), Vector3(float(x), 0.42, 18), wood_mat)
		_static_box("FencePost", Vector3(0.16, 1.1, 0.16), Vector3(float(x) - 1.6, 0.55, 18), wood_mat)

func _build_dirt_track() -> void:
	# Winding worn-earth lane crossing the arena, with a narrow shoulder.
	var points := [
		Vector2(-28, 7), Vector2(-20, 5), Vector2(-13, 3),
		Vector2(-6, 1), Vector2(2, -1), Vector2(10, -4),
		Vector2(18, -8), Vector2(28, -12)
	]
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(points.size() - 1):
		var a: Vector2 = points[i]
		var b: Vector2 = points[i + 1]
		var direction: Vector2 = (b - a).normalized()
		var side: Vector2 = Vector2(-direction.y, direction.x)
		for side_sign: float in [-1.0, 1.0]:
			var p0: Vector2 = a + side * 1.65 * side_sign
			var p1: Vector2 = b + side * 1.65 * side_sign
			var v0 := Vector3(p0.x, _terrain_height(p0.x, p0.y) + 0.035, p0.y)
			var v1 := Vector3(p1.x, _terrain_height(p1.x, p1.y) + 0.035, p1.y)
			var inner0 := Vector3(a.x, _terrain_height(a.x, a.y) + 0.04, a.y)
			var inner1 := Vector3(b.x, _terrain_height(b.x, b.y) + 0.04, b.y)
			if side_sign < 0.0:
				surface.add_vertex(v0)
				surface.add_vertex(inner0)
				surface.add_vertex(v1)
				surface.add_vertex(v1)
				surface.add_vertex(inner0)
				surface.add_vertex(inner1)
			else:
				surface.add_vertex(inner0)
				surface.add_vertex(v0)
				surface.add_vertex(inner1)
				surface.add_vertex(inner1)
				surface.add_vertex(v0)
				surface.add_vertex(v1)
	surface.generate_normals()
	var road_mesh := surface.commit()
	var road_material := _mat(Color(0.34, 0.27, 0.17), 1.0)
	road_mesh.surface_set_material(0, road_material)
	var road := MeshInstance3D.new()
	road.name = "WindingDirtTrack"
	road.mesh = road_mesh
	add_child(road)

func _build_bushes() -> void:
	var bush_scene := load("res://assets/nature/realistic_bushes/blueberry_bush.glb") as PackedScene
	var rng := RandomNumberGenerator.new()
	rng.seed = 19061
	for i in range(20):
		var x := rng.randf_range(-23.0, 23.0)
		var z := rng.randf_range(-22.0, 22.0)
		var near_barn := Vector2(x + 13.0, z + 8.0).length() < 7.0
		var near_hay_barn := Vector2(x - 13.0, z - 8.0).length() < 5.5
		if near_barn or near_hay_barn or absf(z - (-0.34 * x - 2.5)) < 2.4:
			continue
		var ground_y := _terrain_height(x, z)
		if bush_scene != null:
			var bush := bush_scene.instantiate() as Node3D
			if bush != null:
				var model_scale := rng.randf_range(0.75, 1.05)
				bush.scale = Vector3.ONE * model_scale
				bush.position = Vector3(x, ground_y - _model_bottom_offset(bush) * model_scale, z)
				bush.rotation.y = rng.randf_range(0.0, TAU)
				for visual in bush.find_children("*", "GeometryInstance3D", true, false):
					(visual as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				add_child(bush)
		else:
			var bush_mesh := SphereMesh.new()
			bush_mesh.radius = 0.7
			bush_mesh.height = 1.1
			var bush_visual := MeshInstance3D.new()
			bush_visual.mesh = bush_mesh
			bush_visual.position = Vector3(x, ground_y + 0.38, z)
			bush_visual.material_override = _mat(Color(0.16, 0.29, 0.12), 1.0)
			add_child(bush_visual)

func _build_lighting() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.16, 0.34, 0.55)
	sky_material.sky_horizon_color = Color(0.68, 0.79, 0.84)
	sky_material.ground_bottom_color = Color(0.10, 0.14, 0.10)
	sky_material.ground_horizon_color = Color(0.48, 0.55, 0.45)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.ambient_light_sky_contribution = 0.48
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 0.92
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.66, 0.74, 0.76)
	environment.fog_density = 0.0028
	environment.fog_sky_affect = 0.82
	# Bloom/emissive response is supported by Godot's Mobile renderer.
	environment.glow_enabled = true
	environment.glow_intensity = 0.62
	environment.glow_strength = 0.78
	environment.glow_bloom = 0.08
	environment.glow_hdr_threshold = 1.15
	# Cinematic color grade: filmic tonemapping plus restrained contrast/saturation.
	environment.adjustment_enabled = true
	environment.adjustment_brightness = 1.0
	environment.adjustment_contrast = 1.10
	environment.adjustment_saturation = 0.88
	# True volumetric fog is Forward+ only. Android uses height/fog fallback to preserve FPS.
	if not OS.has_feature("mobile"):
		environment.volumetric_fog_enabled = true
		environment.volumetric_fog_density = 0.018
		environment.volumetric_fog_albedo = Color(0.70, 0.76, 0.68)
		environment.volumetric_fog_emission = Color(0.10, 0.13, 0.09)
		environment.volumetric_fog_emission_energy = 0.12
		environment.volumetric_fog_length = 48.0
		environment.volumetric_fog_detail_spread = 2.0
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.name = "LateAfternoonSun"
	sun.rotation_degrees = Vector3(-42, -32, 0)
	sun.light_color = Color(1.0, 0.88, 0.72)
	sun.light_energy = 0.82
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 48.0
	if not OS.has_feature("mobile"):
		sun.light_volumetric_fog_energy = 0.45
	add_child(sun)

	# Small emissive navigation lamps give bloom a real HDR source.
	for lamp_position in [Vector3(-8.0, 2.6, -7.0), Vector3(8.0, 2.6, 7.0)]:
		var lamp := MeshInstance3D.new()
		var bulb := SphereMesh.new()
		bulb.radius = 0.12
		bulb.height = 0.24
		lamp.mesh = bulb
		lamp.position = lamp_position
		var glow_material := StandardMaterial3D.new()
		glow_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		glow_material.albedo_color = Color(1.0, 0.55, 0.20)
		glow_material.emission_enabled = true
		glow_material.emission = Color(1.0, 0.32, 0.08)
		glow_material.emission_energy_multiplier = 3.0
		lamp.material_override = glow_material
		add_child(lamp)

func _build_procedural_scatter() -> void:
	# Deterministic MultiMesh scatter: varied rock clusters with low draw-call overhead.
	var rock_mesh := SphereMesh.new()
	rock_mesh.radius = 1.0
	rock_mesh.height = 1.55
	rock_mesh.radial_segments = 10
	rock_mesh.rings = 6
	var rock_material := StandardMaterial3D.new()
	rock_material.albedo_color = Color(0.27, 0.29, 0.27)
	rock_material.roughness = 0.96
	rock_material.uv1_triplanar = true
	rock_material.uv1_world_triplanar = true
	var multi := MultiMesh.new()
	multi.transform_format = MultiMesh.TRANSFORM_3D
	multi.use_colors = true
	multi.mesh = rock_mesh
	multi.instance_count = 72
	var rng := RandomNumberGenerator.new()
	rng.seed = 90421
	for i in range(multi.instance_count):
		var x := rng.randf_range(-24.0, 24.0)
		var z := rng.randf_range(-24.0, 24.0)
		var near_barn := Vector2(x + 13.0, z + 8.0).length() < 8.0
		var near_shelter := Vector2(x - 13.0, z - 8.0).length() < 6.0
		if near_barn or near_shelter:
			multi.set_instance_transform(i, Transform3D(Basis(), Vector3(0.0, -100.0, 0.0)))
			continue
		var scale := Vector3(rng.randf_range(0.25, 0.85), rng.randf_range(0.18, 0.55), rng.randf_range(0.25, 0.75))
		var basis := Basis().rotated(Vector3.UP, rng.randf_range(0.0, TAU)).scaled(scale)
		var pos := Vector3(x, _terrain_height(x, z) + scale.y * 0.55, z)
		multi.set_instance_transform(i, Transform3D(basis, pos))
		var tint := rng.randf_range(0.78, 1.08)
		multi.set_instance_color(i, Color(tint, tint, tint, 1.0))
	var rocks := MultiMeshInstance3D.new()
	rocks.name = "ProceduralRockScatter"
	rocks.multimesh = multi
	rocks.material_override = rock_material
	add_child(rocks)

func _build_planar_reflection_surfaces() -> void:
	# Wet, flat puddle surfaces with a local reflection probe for mobile-friendly reflections.
	var probe := ReflectionProbe.new()
	probe.name = "ArenaPlanarSurfaceReflectionProbe"
	probe.position = Vector3(0.0, 2.2, 0.0)
	probe.size = Vector3(48.0, 12.0, 48.0)
	probe.origin_offset = Vector3(0.0, -1.0, 0.0)
	probe.max_distance = 42.0
	probe.update_mode = ReflectionProbe.UPDATE_ONCE
	probe.box_projection = true
	add_child(probe)
	for puddle_data in [
		[Vector3(-6.0, 0.055, 2.0), Vector2(2.8, 1.1)],
		[Vector3(4.5, 0.055, -3.0), Vector2(2.2, 0.85)],
		[Vector3(15.0, 0.055, -9.0), Vector2(3.2, 1.0)]
	]:
		var puddle := MeshInstance3D.new()
		var plane := PlaneMesh.new()
		plane.size = puddle_data[1]
		puddle.mesh = plane
		puddle.position = puddle_data[0]
		var wet := StandardMaterial3D.new()
		wet.albedo_color = Color(0.12, 0.16, 0.15, 0.78)
		wet.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		wet.metallic = 0.32
		wet.roughness = 0.12
		wet.uv1_triplanar = true
		puddle.material_override = wet
		add_child(puddle)

func _build_spawn_markers() -> void:
	for z in [-20.0, 20.0]:
		var marker := MeshInstance3D.new()
		var ring := CylinderMesh.new()
		ring.top_radius = 1.5
		ring.bottom_radius = 1.5
		ring.height = 0.035
		marker.mesh = ring
		marker.position = Vector3(0, _terrain_height(0.0, z) + 0.025, z)
		marker.material_override = accent_mat
		add_child(marker)

func _tree(pos: Vector3, scale_factor: float) -> void:
	if not imported_tree_scenes.is_empty():
		var rng := RandomNumberGenerator.new()
		rng.seed = int(absf(pos.x * 97.0 + pos.z * 131.0)) + 8127
		var model_index: int = rng.randi_range(0, imported_tree_scenes.size() - 1)
		var tree_instance := imported_tree_scenes[model_index].instantiate() as Node3D
		if tree_instance != null:
			var model_scale := scale_factor * 4.5
			var ground_y := _terrain_height(pos.x, pos.z)
			tree_instance.scale = Vector3.ONE * model_scale
			tree_instance.position = Vector3(pos.x, ground_y - _model_bottom_offset(tree_instance) * model_scale, pos.z)
			tree_instance.rotation.y = rng.randf_range(0.0, TAU)
			var tree_shadow := GeometryInstance3D.SHADOW_CASTING_SETTING_ON if rng.randf() < 0.35 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			for visual in tree_instance.find_children("*", "GeometryInstance3D", true, false):
				(visual as GeometryInstance3D).cast_shadow = tree_shadow
			add_child(tree_instance)
			var body := StaticBody3D.new()
			body.position = Vector3(pos.x, ground_y + 2.5 * scale_factor, pos.z)
			var shape := CollisionShape3D.new()
			var trunk := CylinderShape3D.new()
			trunk.radius = 0.35 * scale_factor
			trunk.height = 5.0 * scale_factor
			shape.shape = trunk
			body.add_child(shape)
			add_child(body)
			return

	pos.y = _terrain_height(pos.x, pos.z)
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.13 * scale_factor
	trunk.bottom_radius = 0.31 * scale_factor
	trunk.height = 3.35 * scale_factor
	trunk.radial_segments = 7
	var trunk_visual := MeshInstance3D.new()
	trunk_visual.mesh = trunk
	trunk_visual.position = pos + Vector3(0, 1.675 * scale_factor, 0)
	trunk_visual.material_override = bark_mat
	add_child(trunk_visual)
	# Low-poly angled limbs break the single-cylinder silhouette.
	for branch_data: Vector4 in [
		Vector4(-0.62, 2.05, 0.18, -0.52),
		Vector4(0.58, 2.28, -0.12, 0.48),
		Vector4(-0.35, 2.55, -0.42, -0.28)
	]:
		var branch := CylinderMesh.new()
		branch.top_radius = 0.055 * scale_factor
		branch.bottom_radius = 0.105 * scale_factor
		branch.height = 1.12 * scale_factor
		branch.radial_segments = 6
		var limb := MeshInstance3D.new()
		limb.mesh = branch
		limb.position = pos + Vector3(branch_data.x, branch_data.y, branch_data.z) * scale_factor
		limb.rotation_degrees = Vector3(branch_data.w * 48.0, 0.0, branch_data.x * -42.0)
		limb.material_override = bark_light_mat
		add_child(limb)
	# Several irregular foliage layers with slightly different greens.
	var foliage_positions: Array[Vector3] = [
		Vector3(0.0, 3.25, 0.0), Vector3(-0.78, 2.85, 0.12),
		Vector3(0.72, 2.95, 0.08), Vector3(0.12, 3.55, -0.62),
		Vector3(-0.38, 3.65, 0.55), Vector3(0.62, 3.45, 0.55),
		Vector3(-0.85, 3.35, -0.48)
	]
	for i in range(foliage_positions.size()):
		var crown := SphereMesh.new()
		crown.radius = (1.05 if i == 0 else 0.78) * scale_factor
		crown.height = (2.0 if i == 0 else 1.48) * scale_factor
		crown.radial_segments = 9
		crown.rings = 6
		var leaves := MeshInstance3D.new()
		leaves.mesh = crown
		leaves.position = pos + foliage_positions[i] * scale_factor
		leaves.scale = Vector3(1.0 + float((i % 3)) * 0.12, 0.92, 0.9 + float((i % 2)) * 0.16)
		leaves.material_override = foliage_palette[i % foliage_palette.size()]
		add_child(leaves)
	var body := StaticBody3D.new()
	body.position = pos + Vector3(0, 1.55 * scale_factor, 0)
	var shape := CollisionShape3D.new()
	var cylinder_shape := CylinderShape3D.new()
	cylinder_shape.radius = 0.29 * scale_factor
	cylinder_shape.height = 3.1 * scale_factor
	shape.shape = cylinder_shape
	body.add_child(shape)
	add_child(body)

func _rock(pos: Vector3, size: Vector3) -> void:
	pos.y = _terrain_height(pos.x, pos.z) + size.y * 0.5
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
	pos.y = _terrain_height(pos.x, pos.z)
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
	pos.y += _terrain_height(pos.x, pos.z)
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
