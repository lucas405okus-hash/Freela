extends Node3D
# Playable visual vertical slice: rocky hills, imported PBR ground and real vegetation.
var rng := RandomNumberGenerator.new()

func _ready() -> void:
 rng.seed = 270126
 _build_environment()
 _build_terrain()
 _build_rock_fields()
 _build_imported_vegetation()
 _build_cover()

func _height(x: float, z: float) -> float:
 return sin(x * 0.075 + z * 0.035) * 1.65 + cos(z * 0.11 - x * 0.045) * 1.05 + sin(x * 0.31) * cos(z * 0.27) * 0.22 - 0.8 * exp(-((x*x + z*z) / 210.0))

func _build_environment() -> void:
 var env := Environment.new()
 env.background_mode = Environment.BG_SKY
 var sky := Sky.new()
 var sm := ProceduralSkyMaterial.new()
 sm.sky_top_color = Color(0.105,0.20,0.31)
 sm.sky_horizon_color = Color(0.64,0.67,0.61)
 sm.ground_bottom_color = Color(0.12,0.15,0.13)
 sm.ground_horizon_color = Color(0.36,0.39,0.33)
 sky.sky_material = sm
 env.sky = sky
 env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
 env.ambient_light_sky_contribution = 0.62
 env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
 env.tonemap_exposure = 0.94
 env.fog_enabled = true
 env.fog_light_color = Color(0.52,0.59,0.58)
 env.fog_density = 0.0022
 env.fog_sky_affect = 0.72
 env.glow_enabled = true
 env.glow_intensity = 0.52
 env.glow_strength = 0.72
 env.glow_bloom = 0.06
 env.glow_hdr_threshold = 1.35
 env.adjustment_enabled = true
 env.adjustment_contrast = 1.08
 env.adjustment_saturation = 0.91
 var world := WorldEnvironment.new()
 world.environment = env
 add_child(world)
 var sun := DirectionalLight3D.new()
 sun.name = "RockyRidgeSun"
 sun.rotation_degrees = Vector3(-34,-28,0)
 sun.light_color = Color(1.0,0.86,0.70)
 sun.light_energy = 1.05
 sun.shadow_enabled = true
 sun.directional_shadow_max_distance = 65.0
 add_child(sun)

func _build_terrain() -> void:
 var resolution := 112
 var extent := 42.0
 var st := SurfaceTool.new()
 st.begin(Mesh.PRIMITIVE_TRIANGLES)
 for z in range(resolution):
  for x in range(resolution):
   var x0 := -extent + float(x)/resolution*extent*2.0
   var x1 := -extent + float(x+1)/resolution*extent*2.0
   var z0 := -extent + float(z)/resolution*extent*2.0
   var z1 := -extent + float(z+1)/resolution*extent*2.0
   var a := Vector3(x0,_height(x0,z0),z0)
   var b := Vector3(x1,_height(x1,z0),z0)
   var c := Vector3(x0,_height(x0,z1),z1)
   var d := Vector3(x1,_height(x1,z1),z1)
   _terrain_vertex(st,a); _terrain_vertex(st,c); _terrain_vertex(st,b)
   _terrain_vertex(st,b); _terrain_vertex(st,c); _terrain_vertex(st,d)
 st.generate_normals()
 var mesh := st.commit()
 var visual := MeshInstance3D.new()
 visual.name = "RockyHillsPBRLandscape"
 visual.mesh = mesh
 visual.material_override = _ground_material()
 visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
 add_child(visual)
 var body := StaticBody3D.new()
 body.name = "LandscapeCollision"
 var shape := CollisionShape3D.new()
 shape.shape = mesh.create_trimesh_shape()
 body.add_child(shape)
 add_child(body)

func _terrain_vertex(st: SurfaceTool, p: Vector3) -> void:
 st.set_uv(Vector2(p.x/7.0,p.z/7.0))
 st.add_vertex(p)

func _ground_material() -> Material:
 var mat := StandardMaterial3D.new()
 mat.albedo_color = Color(0.82,0.80,0.72)
 mat.roughness = 1.0
 var a := "res://assets/pbr/forest_ground/albedo.jpg"
 var n := "res://assets/pbr/forest_ground/normal_gl.jpg"
 var r := "res://assets/pbr/forest_ground/roughness.jpg"
 if ResourceLoader.exists(a): mat.albedo_texture = load(a) as Texture2D
 if ResourceLoader.exists(n):
  mat.normal_enabled = true
  mat.normal_texture = load(n) as Texture2D
  mat.normal_scale = 0.62
 if ResourceLoader.exists(r): mat.roughness_texture = load(r) as Texture2D
 mat.uv1_triplanar = true
 mat.uv1_world_triplanar = true
 mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
 return mat

func _build_rock_fields() -> void:
 var mesh := SphereMesh.new()
 mesh.radius = 1.0
 mesh.height = 1.8
 mesh.radial_segments = 9
 mesh.rings = 5
 var mat := StandardMaterial3D.new()
 mat.albedo_color = Color(0.37,0.38,0.35)
 mat.roughness = 0.98
 mat.uv1_triplanar = true
 mat.uv1_world_triplanar = true
 for cluster in range(11):
  var center := Vector2(rng.randf_range(-35,35),rng.randf_range(-35,35))
  if center.length() < 13.0: center = center.normalized()*15.0
  for j in range(6):
   var x := center.x+rng.randf_range(-3.0,3.0)
   var z := center.y+rng.randf_range(-3.0,3.0)
   var rock := MeshInstance3D.new()
   rock.mesh = mesh
   rock.position = Vector3(x,_height(x,z)+0.25,z)
   rock.rotation = Vector3(rng.randf_range(-0.25,0.25),rng.randf_range(0,TAU),rng.randf_range(-0.25,0.25))
   rock.scale = Vector3(rng.randf_range(0.8,2.2),rng.randf_range(0.55,1.25),rng.randf_range(0.8,1.9))
   rock.material_override = mat
   add_child(rock)

func _build_imported_vegetation() -> void:
 var paths := ["res://assets/nature/realistic_trees/fir_tree.glb","res://assets/nature/realistic_trees/pine_tree.glb","res://assets/nature/realistic_trees/aspen_tree.glb"]
 var trees: Array[PackedScene] = []
 for path in paths:
  var packed := load(path) as PackedScene
  if packed != null: trees.append(packed)
 var bush_scene := load("res://assets/nature/realistic_bushes/blueberry_bush.glb") as PackedScene
 for i in range(30):
  if trees.is_empty(): break
  var angle := rng.randf_range(0.0,TAU)
  var radius := rng.randf_range(20.0,39.0)
  var x := cos(angle)*radius
  var z := sin(angle)*radius
  var tree := trees[rng.randi_range(0,trees.size()-1)].instantiate() as Node3D
  if tree == null: continue
  tree.scale = Vector3.ONE*rng.randf_range(3.1,4.7)
  tree.position = Vector3(x,_height(x,z),z)
  tree.rotation.y = rng.randf_range(0,TAU)
  add_child(tree)
 for i in range(42):
  if bush_scene == null: break
  var angle := rng.randf_range(0.0,TAU)
  var radius := rng.randf_range(9.0,37.0)
  var x := cos(angle)*radius
  var z := sin(angle)*radius
  var bush := bush_scene.instantiate() as Node3D
  if bush == null: continue
  bush.scale = Vector3.ONE*rng.randf_range(0.65,1.15)
  bush.position = Vector3(x,_height(x,z),z)
  bush.rotation.y = rng.randf_range(0,TAU)
  add_child(bush)

func _build_cover() -> void:
 var mat := StandardMaterial3D.new()
 mat.albedo_color = Color(0.30,0.32,0.30)
 mat.roughness = 0.96
 for i in range(8):
  var x := rng.randf_range(-25,25)
  var z := rng.randf_range(-25,25)
  if Vector2(x,z).length() < 8.0: continue
  var cover := MeshInstance3D.new()
  var mesh := SphereMesh.new()
  mesh.radial_segments = 10
  mesh.rings = 5
  cover.mesh = mesh
  cover.position = Vector3(x,_height(x,z)+0.45,z)
  cover.scale = Vector3(rng.randf_range(2.0,3.8),rng.randf_range(0.65,1.2),rng.randf_range(1.0,2.2))
  cover.material_override = mat
  add_child(cover)
