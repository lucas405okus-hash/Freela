extends Control

# Full-screen 3D lobby: natural outdoor setting, cinematic lighting and mobile-first UI.
var skin_index: int = 0
var operator_label: Label
var status_label: Label
var weapon_label: Label
var stage: Node3D
var operator_model: Node3D
var animation_player: AnimationPlayer
var camera: Camera3D
var world_view: SubViewport
var skin_names := ["GAMER", "DJ", "FOTÓGRAFO", "RESORT"]
var skin_paths := [
	"res://assets/characters/generated/civilian_01.glb",
	"res://assets/characters/generated/civilian_02.glb",
	"res://assets/characters/generated/civilian_03.glb",
	"res://assets/characters/generated/civilian_04.glb"
]
var tree_paths := [
	"res://assets/nature/realistic_trees/aspen_tree.glb",
	"res://assets/nature/realistic_trees/fir_tree.glb",
	"res://assets/nature/realistic_trees/pine_tree.glb"
]

func _ready() -> void:
	_build_3d_world()
	_build_interface()
	_apply_skin(0)
	get_viewport().size_changed.connect(_layout_interface)
	_layout_interface()

func _process(delta: float) -> void:
	if is_instance_valid(operator_model):
		operator_model.rotate_y(delta * 0.12)

func _build_3d_world() -> void:
	var viewport_container := SubViewportContainer.new()
	viewport_container.name = "LobbyWorld"
	viewport_container.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	viewport_container.stretch = true
	viewport_container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(viewport_container)

	world_view = SubViewport.new()
	world_view.size = Vector2i(1440, 900)
	world_view.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	world_view.own_world_3d = true
	viewport_container.add_child(world_view)

	stage = Node3D.new()
	world_view.add_child(stage)

	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.10, 0.23, 0.34)
	sky_material.sky_horizon_color = Color(0.72, 0.72, 0.62)
	sky_material.ground_bottom_color = Color(0.10, 0.12, 0.09)
	sky_material.ground_horizon_color = Color(0.40, 0.43, 0.34)
	sky_material.sun_angle_max = 18.0
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.62, 0.68, 0.72)
	environment.ambient_light_energy = 0.62
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.tonemap_exposure = 0.92
	environment.glow_enabled = true
	environment.glow_intensity = 0.58
	environment.glow_strength = 0.72
	environment.glow_hdr_threshold = 1.15
	environment.adjustment_enabled = true
	environment.adjustment_contrast = 1.08
	environment.adjustment_saturation = 0.90
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.58, 0.66, 0.65)
	environment.fog_density = 0.0018
	if not OS.has_feature("mobile"):
		environment.volumetric_fog_enabled = true
		environment.volumetric_fog_density = 0.014
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	stage.add_child(world_environment)

	camera = Camera3D.new()
	camera.position = Vector3(0.0, 2.55, 8.2)
	camera.fov = 43.0
	camera.current = true
	stage.add_child(camera)
	camera.look_at(Vector3(0.0, 1.15, -1.2), Vector3.UP)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-38.0, -28.0, 0.0)
	sun.light_energy = 0.95
	sun.shadow_enabled = true
	if not OS.has_feature("mobile"):
		sun.light_volumetric_fog_energy = 0.38
	stage.add_child(sun)
	var lobby_probe := ReflectionProbe.new()
	lobby_probe.name = "LobbyEnvironmentReflectionProbe"
	lobby_probe.position = Vector3(0.0, 1.8, -8.0)
	lobby_probe.size = Vector3(38.0, 12.0, 48.0)
	lobby_probe.max_distance = 35.0
	lobby_probe.update_mode = ReflectionProbe.UPDATE_ONCE
	lobby_probe.box_projection = true
	stage.add_child(lobby_probe)

	var fill := OmniLight3D.new()
	fill.position = Vector3(3.5, 4.0, 5.0)
	fill.light_energy = 0.85
	fill.omni_range = 13.0
	stage.add_child(fill)

	# Textured earth plane with the project's licensed Poly Haven PBR set.
	var ground := MeshInstance3D.new()
	var ground_mesh := PlaneMesh.new()
	ground_mesh.size = Vector2(100.0, 100.0)
	ground.mesh = ground_mesh
	ground.position = Vector3(0.0, -0.08, -8.0)
	var ground_material := StandardMaterial3D.new()
	var albedo := load("res://assets/pbr/forest_ground/albedo.jpg") as Texture2D
	var normal_map := load("res://assets/pbr/forest_ground/normal_gl.jpg") as Texture2D
	var roughness_map := load("res://assets/pbr/forest_ground/roughness.jpg") as Texture2D
	if albedo != null:
		ground_material.albedo_color = Color(0.66, 0.74, 0.52, 1.0)
		ground_material.albedo_texture = albedo
	ground_material.uv1_scale = Vector3(12.0, 12.0, 1.0)
	if normal_map != null:
		ground_material.normal_enabled = true
		ground_material.normal_texture = normal_map
	if roughness_map != null:
		ground_material.roughness_texture = roughness_map
	ground_material.roughness = 0.95
	ground.material_override = ground_material
	stage.add_child(ground)

	# Distant rolling terrain gives the character a real outdoor horizon.
	for hill_data in [
		[Vector3(-19.0, 1.0, -27.0), Vector3(18.0, 4.0, 9.0)],
		[Vector3(17.0, 1.3, -30.0), Vector3(20.0, 5.0, 11.0)],
		[Vector3(0.0, 0.4, -39.0), Vector3(35.0, 3.5, 12.0)]
	]:
		var hill := MeshInstance3D.new()
		var hill_mesh := SphereMesh.new()
		hill_mesh.radius = 1.0
		hill_mesh.height = 2.0
		hill.mesh = hill_mesh
		hill.position = hill_data[0]
		hill.scale = hill_data[1]
		var hill_mat := StandardMaterial3D.new()
		hill_mat.albedo_color = Color(0.20, 0.29, 0.18)
		hill_mat.roughness = 1.0
		hill.material_override = hill_mat
		stage.add_child(hill)

	# Barn is a distant landmark, not a box behind the player.
	_spawn_model("res://assets/structures/red_wooden_barn.glb", Vector3(-10.0, 0.0, -16.0), Vector3(0.0, 0.5, 0.0), Vector3.ONE * 1.4)
	_spawn_model("res://assets/structures/open_hay_barn.glb", Vector3(11.0, 0.0, -20.0), Vector3(0.0, -0.6, 0.0), Vector3.ONE * 1.2)

	var tree_positions := [
		Vector3(-8.0, 0.0, -4.0), Vector3(-12.0, 0.0, -10.0),
		Vector3(8.0, 0.0, -6.0), Vector3(14.0, 0.0, -12.0),
		Vector3(-17.0, 0.0, -21.0), Vector3(18.0, 0.0, -25.0),
		Vector3(-5.0, 0.0, -25.0), Vector3(5.0, 0.0, -29.0)
	]
	for i in range(tree_positions.size()):
		var path: String = tree_paths[i % tree_paths.size()]
		var scale_value: float = [1.0, 1.15, 0.9, 1.25][i % 4]
		_spawn_model(path, tree_positions[i], Vector3(0.0, float(i * 37 % 180), 0.0), Vector3.ONE * scale_value)

	# Soft practical lights frame the operator without a showroom pedestal.
	var rim := OmniLight3D.new()
	rim.position = Vector3(-3.0, 3.0, -1.0)
	rim.light_color = Color(0.72, 0.84, 1.0)
	rim.light_energy = 1.8
	rim.omni_range = 8.0
	stage.add_child(rim)

func _spawn_model(path: String, pos: Vector3, rotation: Vector3, model_scale: Vector3) -> void:
	var packed := load(path) as PackedScene
	if packed == null:
		return
	var instance := packed.instantiate() as Node3D
	if instance == null:
		return
	instance.position = pos
	instance.rotation = rotation
	instance.scale = model_scale
	stage.add_child(instance)

func _build_interface() -> void:
	var shade := ColorRect.new()
	shade.name = "CinematicShade"
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	shade.color = Color(0.015, 0.025, 0.03, 0.24)
	add_child(shade)

	var header := PanelContainer.new()
	header.name = "Header"
	header.anchor_left = 0.025
	header.anchor_top = 0.025
	header.anchor_right = 0.975
	header.anchor_bottom = 0.13
	_style_panel(header, Color(0.025, 0.045, 0.05, 0.78), Color(0.35, 0.60, 0.48, 0.65))
	add_child(header)
	var header_row := HBoxContainer.new()
	header_row.add_theme_constant_override("separation", 12)
	header.add_child(header_row)

	var brand := Label.new()
	brand.text = "OUTLAND"
	brand.add_theme_font_size_override("font_size", 30)
	brand.add_theme_color_override("font_color", Color(0.95, 0.96, 0.89))
	header_row.add_child(brand)
	var subtitle := Label.new()
	subtitle.text = "  /  ARENA"
	subtitle.add_theme_font_size_override("font_size", 15)
	subtitle.add_theme_color_override("font_color", Color(0.57, 0.78, 0.66))
	header_row.add_child(subtitle)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_row.add_child(spacer)
	var mode := Label.new()
	mode.text = "●  TREINAMENTO  •  BUILD 0.3"
	mode.add_theme_font_size_override("font_size", 13)
	mode.add_theme_color_override("font_color", Color(0.62, 0.88, 0.72))
	header_row.add_child(mode)

	var left_panel := PanelContainer.new()
	left_panel.name = "Navigation"
	left_panel.anchor_left = 0.025
	left_panel.anchor_top = 0.17
	left_panel.anchor_right = 0.265
	left_panel.anchor_bottom = 0.78
	_style_panel(left_panel, Color(0.018, 0.035, 0.04, 0.82), Color(0.28, 0.48, 0.39, 0.7))
	add_child(left_panel)
	var left_scroll := ScrollContainer.new()
	left_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_panel.add_child(left_scroll)
	var left_col := VBoxContainer.new()
	left_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_col.add_theme_constant_override("separation", 9)
	left_scroll.add_child(left_col)
	_add_heading(left_col, "CENTRAL DE JOGO")
	_add_button(left_col, "▶   JOGAR AGORA", _start_game, true)
	_add_button(left_col, "TREINAMENTO", _start_game)
	_add_heading(left_col, "PERSONAGEM")
	operator_label = _label("GAMER", 18, Color(0.93, 0.95, 0.88))
	left_col.add_child(operator_label)
	_add_button(left_col, "01  GAMER", func(): _apply_skin(0))
	_add_button(left_col, "02  DJ", func(): _apply_skin(1))
	_add_button(left_col, "03  FOTÓGRAFO", func(): _apply_skin(2))
	_add_button(left_col, "04  RESORT", func(): _apply_skin(3))
	var push := Control.new()
	push.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.add_child(push)
	var profile := _label("PERFIL LOCAL   •   NÍVEL 01", 11, Color(0.58, 0.70, 0.66))
	left_col.add_child(profile)

	var right_panel := PanelContainer.new()
	right_panel.name = "Loadout"
	right_panel.anchor_left = 0.77
	right_panel.anchor_top = 0.62
	right_panel.anchor_right = 0.975
	right_panel.anchor_bottom = 0.91
	_style_panel(right_panel, Color(0.018, 0.035, 0.04, 0.82), Color(0.28, 0.48, 0.39, 0.7))
	add_child(right_panel)
	var right_scroll := ScrollContainer.new()
	right_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_panel.add_child(right_scroll)
	var right_col := VBoxContainer.new()
	right_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_col.add_theme_constant_override("separation", 8)
	right_scroll.add_child(right_col)
	_add_heading(right_col, "EQUIPAMENTO")
	weapon_label = _label("RIFLE  /  PADRÃO", 15, Color(0.93, 0.95, 0.88))
	right_col.add_child(weapon_label)
	_add_button(right_col, "ARSENAL", func(): _set_status("Arsenal: seleção visual em desenvolvimento."))
	_add_button(right_col, "LOJA DE VISUAIS", func(): _set_status("Loja demonstrativa. As skins podem ser selecionadas no painel."))
	status_label = _label("OPERADOR PRONTO", 11, Color(0.60, 0.87, 0.72))
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	right_col.add_child(status_label)

	var footer := PanelContainer.new()
	footer.name = "Footer"
	footer.anchor_left = 0.29
	footer.anchor_top = 0.86
	footer.anchor_right = 0.74
	footer.anchor_bottom = 0.965
	_style_panel(footer, Color(0.018, 0.035, 0.04, 0.76), Color(0.28, 0.48, 0.39, 0.55))
	add_child(footer)
	var footer_row := HBoxContainer.new()
	footer_row.alignment = BoxContainer.ALIGNMENT_CENTER
	footer_row.add_theme_constant_override("separation", 18)
	footer.add_child(footer_row)
	footer_row.add_child(_label("MAPA  •  VALE VERDE", 13, Color(0.92, 0.94, 0.87)))
	footer_row.add_child(_label("MODO  •  LIVRE", 13, Color(0.60, 0.79, 0.69)))
	footer_row.add_child(_label("JOGADORES  •  1 / 8", 13, Color(0.60, 0.79, 0.69)))

func _layout_interface() -> void:
	var size := get_viewport_rect().size
	var portrait := size.x < size.y
	var nav := get_node_or_null("Navigation") as PanelContainer
	var loadout := get_node_or_null("Loadout") as PanelContainer
	var footer := get_node_or_null("Footer") as PanelContainer
	var header := get_node_or_null("Header") as PanelContainer
	if nav == null or loadout == null or footer == null or header == null:
		return
	if portrait:
		header.anchor_left = 0.025
		header.anchor_top = 0.015
		header.anchor_right = 0.975
		header.anchor_bottom = 0.09
		nav.anchor_left = 0.025
		nav.anchor_top = 0.70
		nav.anchor_right = 0.49
		nav.anchor_bottom = 0.975
		loadout.anchor_left = 0.51
		loadout.anchor_top = 0.70
		loadout.anchor_right = 0.975
		loadout.anchor_bottom = 0.975
		footer.anchor_left = 0.12
		footer.anchor_top = 0.59
		footer.anchor_right = 0.88
		footer.anchor_bottom = 0.68
	else:
		header.anchor_left = 0.025
		header.anchor_top = 0.025
		header.anchor_right = 0.975
		header.anchor_bottom = 0.13
		nav.anchor_left = 0.025
		nav.anchor_top = 0.17
		nav.anchor_right = 0.265
		nav.anchor_bottom = 0.78
		loadout.anchor_left = 0.77
		loadout.anchor_top = 0.62
		loadout.anchor_right = 0.975
		loadout.anchor_bottom = 0.91
		footer.anchor_left = 0.29
		footer.anchor_top = 0.86
		footer.anchor_right = 0.74
		footer.anchor_bottom = 0.965

func _style_panel(panel: PanelContainer, color: Color, border: Color) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 10
	style.content_margin_bottom = 10
	panel.add_theme_stylebox_override("panel", style)

func _add_heading(parent: VBoxContainer, value: String) -> void:
	parent.add_child(_label(value, 12, Color(0.52, 0.82, 0.68)))

func _label(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label

func _add_button(parent: VBoxContainer, value: String, action: Callable, highlighted: bool = false) -> void:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size = Vector2(0, 42)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 13)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.12, 0.29, 0.23, 0.94) if highlighted else Color(0.055, 0.105, 0.105, 0.94)
	normal.border_color = Color(0.38, 0.72, 0.53, 0.9) if highlighted else Color(0.18, 0.31, 0.28, 0.9)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(6)
	normal.content_margin_left = 8
	normal.content_margin_right = 8
	button.add_theme_stylebox_override("normal", normal)
	var hover: StyleBoxFlat = normal.duplicate()
	hover.bg_color = Color(0.16, 0.36, 0.28, 0.98)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_color_override("font_color", Color(0.94, 0.96, 0.90))
	button.pressed.connect(action)
	parent.add_child(button)

func _apply_skin(index: int) -> void:
	skin_index = clampi(index, 0, skin_paths.size() - 1)
	GameData.selected_skin_index = skin_index
	operator_label.text = skin_names[skin_index]
	_load_character_model(skin_index)
	_set_status("VISUAL EQUIPADO: " + skin_names[skin_index])

func _load_character_model(index: int) -> void:
	if is_instance_valid(operator_model):
		operator_model.queue_free()
	operator_model = null
	animation_player = null
	var packed := load(skin_paths[index]) as PackedScene
	if packed == null:
		_set_status("MODELO 3D NÃO ENCONTRADO")
		return
	operator_model = packed.instantiate() as Node3D
	if operator_model == null:
		return
	operator_model.name = "LobbyCivilianCharacter"
	operator_model.position = Vector3(0.0, 0.0, 0.2)
	operator_model.rotation.y = deg_to_rad(0.0)
	operator_model.scale = Vector3.ONE * 1.0
	stage.add_child(operator_model)
	animation_player = _find_animation_player(operator_model)
	_play_preview_idle()

func _find_animation_player(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for child in root.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null

func _play_preview_idle() -> void:
	if animation_player == null:
		return
	for clip in animation_player.get_animation_list():
		var clip_name := String(clip).to_lower().replace("_", " ").replace("-", " ")
		if clip_name.contains("rifle idle") or clip_name.contains("idle"):
			animation_player.play(clip)
			return

func _set_status(message: String) -> void:
	if is_instance_valid(status_label):
		status_label.text = message

func _start_game() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")
