extends Control

var uniform_material: StandardMaterial3D
var skin_index: int = 0
var operator_label: Label
var weapon_label: Label
var status_label: Label
var stage: Node3D
var operator_model: Node3D

var skin_colors: Array[Color] = [
	Color(0.16, 0.25, 0.19),
	Color(0.12, 0.20, 0.32),
	Color(0.38, 0.19, 0.12),
	Color(0.20, 0.20, 0.22)
]
var skin_names: Array[String] = ["FORÇA TÁTICA", "UNIDADE AZUL", "DESERTO", "OPERAÇÃO NOTURNA"]

func _ready() -> void:
	_build_interface()
	_build_character_preview()
	_apply_skin(0)

func _process(delta: float) -> void:
	if is_instance_valid(operator_model):
		operator_model.rotate_y(delta * 0.28)

func _build_interface() -> void:
	var background := ColorRect.new()
	background.color = Color(0.025, 0.035, 0.045)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var glow := ColorRect.new()
	glow.color = Color(0.045, 0.075, 0.085, 0.65)
	glow.anchor_left = 0.28
	glow.anchor_right = 0.78
	glow.anchor_top = 0.08
	glow.anchor_bottom = 0.98
	glow.offset_left = 0
	glow.offset_right = 0
	glow.offset_top = 0
	glow.offset_bottom = 0
	add_child(glow)

	var header := HBoxContainer.new()
	header.anchor_left = 0.025
	header.anchor_right = 0.975
	header.anchor_top = 0.025
	header.anchor_bottom = 0.12
	add_child(header)

	var brand := Label.new()
	brand.text = "FRONTLINE  //  ARENA"
	brand.add_theme_font_size_override("font_size", 28)
	brand.add_theme_color_override("font_color", Color(0.91, 0.94, 0.92))
	header.add_child(brand)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)

	var online := Label.new()
	online.text = "●  MODO TREINO  |  BUILD 0.2"
	online.add_theme_font_size_override("font_size", 14)
	online.add_theme_color_override("font_color", Color(0.42, 0.82, 0.65))
	header.add_child(online)

	var layout := HBoxContainer.new()
	layout.anchor_left = 0.025
	layout.anchor_right = 0.975
	layout.anchor_top = 0.14
	layout.anchor_bottom = 0.965
	layout.add_theme_constant_override("separation", 14)
	add_child(layout)

	var left := _make_panel()
	left.custom_minimum_size = Vector2(250, 0)
	layout.add_child(left)
	var left_col := VBoxContainer.new()
	left_col.add_theme_constant_override("separation", 12)
	left.add_child(left_col)

	_add_heading(left_col, "MENU PRINCIPAL", 15)
	_add_button(left_col, "▶   JOGAR", _start_game, true)
	_add_button(left_col, "▣   TREINAMENTO", _start_game)
	_add_button(left_col, "⚙   CONFIGURAÇÕES", _show_settings)
	_add_heading(left_col, "OPERADOR", 15)
	operator_label = Label.new()
	operator_label.text = skin_names[0]
	operator_label.add_theme_font_size_override("font_size", 17)
	operator_label.add_theme_color_override("font_color", Color(0.83, 0.88, 0.83))
	left_col.add_child(operator_label)
	_add_button(left_col, "SKIN 01  •  TÁTICA", func(): _apply_skin(0))
	_add_button(left_col, "SKIN 02  •  AZUL", func(): _apply_skin(1))
	_add_button(left_col, "SKIN 03  •  DESERTO", func(): _apply_skin(2))
	_add_button(left_col, "SKIN 04  •  NOTURNA", func(): _apply_skin(3))
	var left_space := Control.new()
	left_space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	left_col.add_child(left_space)
	var profile := Label.new()
	profile.text = "JOGADOR\nRECRUTA  |  NÍVEL 01"
	profile.add_theme_color_override("font_color", Color(0.48, 0.57, 0.59))
	profile.add_theme_font_size_override("font_size", 13)
	left_col.add_child(profile)

	var preview_panel := _make_panel()
	preview_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	layout.add_child(preview_panel)
	var preview_col := VBoxContainer.new()
	preview_col.add_theme_constant_override("separation", 5)
	preview_panel.add_child(preview_col)
	_add_heading(preview_col, "OPERADOR EM DESTAQUE", 15)
	var viewport_box := SubViewportContainer.new()
	viewport_box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	viewport_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	viewport_box.stretch = true
	preview_col.add_child(viewport_box)
	var sub_viewport := SubViewport.new()
	sub_viewport.size = Vector2i(720, 850)
	sub_viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sub_viewport.own_world_3d = true
	viewport_box.add_child(sub_viewport)
	stage = Node3D.new()
	sub_viewport.add_child(stage)
	var footer := Label.new()
	footer.text = "PERSONAGEM 3D  •  VISUALIZAÇÃO DE SKIN"
	footer.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	footer.add_theme_color_override("font_color", Color(0.48, 0.62, 0.62))
	footer.add_theme_font_size_override("font_size", 12)
	preview_col.add_child(footer)

	var right := _make_panel()
	right.custom_minimum_size = Vector2(250, 0)
	layout.add_child(right)
	var right_col := VBoxContainer.new()
	right_col.add_theme_constant_override("separation", 12)
	right.add_child(right_col)
	_add_heading(right_col, "ARSENAL", 15)
	weapon_label = Label.new()
	weapon_label.text = "RIFLE DE ASSALTO"
	weapon_label.add_theme_font_size_override("font_size", 17)
	weapon_label.add_theme_color_override("font_color", Color(0.88, 0.91, 0.88))
	right_col.add_child(weapon_label)
	_add_button(right_col, "M4A1  •  PADRÃO", func(): _select_weapon("M4A1  •  PADRÃO"))
	_add_button(right_col, "AK-47  •  PADRÃO", func(): _select_weapon("AK-47  •  PADRÃO"))
	_add_button(right_col, "PISTOLA  •  SECUNDÁRIA", func(): _select_weapon("PISTOLA  •  SECUNDÁRIA"))
	_add_heading(right_col, "LOJA", 15)
	_add_button(right_col, "◇   VISUALIZAR SKINS", func(): _set_status("Loja demonstrativa: selecione uma skin à esquerda."))
	_add_button(right_col, "◇   EQUIPAMENTOS", func(): _set_status("Equipamentos: conteúdo em desenvolvimento."))
	var right_space := Control.new()
	right_space.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right_col.add_child(right_space)
	status_label = Label.new()
	status_label.text = "SELECIONE SEU OPERADOR"
	status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	status_label.add_theme_color_override("font_color", Color(0.48, 0.82, 0.68))
	status_label.add_theme_font_size_override("font_size", 13)
	right_col.add_child(status_label)
	_add_button(right_col, "SAIR", func(): _set_status("Você pode fechar o jogo pelo dispositivo."))

func _make_panel() -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.055, 0.075, 0.085, 0.94)
	style.border_color = Color(0.16, 0.23, 0.24)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	style.content_margin_left = 14
	style.content_margin_right = 14
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	panel.add_theme_stylebox_override("panel", style)
	return panel

func _add_heading(parent: VBoxContainer, value: String, font_size: int) -> void:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color(0.48, 0.77, 0.69))
	parent.add_child(label)

func _add_button(parent: VBoxContainer, value: String, action: Callable, highlighted: bool = false) -> void:
	var button := Button.new()
	button.text = value
	button.custom_minimum_size = Vector2(0, 43)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size", 14)
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.12, 0.19, 0.20) if highlighted else Color(0.08, 0.12, 0.14)
	normal.border_color = Color(0.25, 0.62, 0.49) if highlighted else Color(0.17, 0.25, 0.26)
	normal.set_border_width_all(1)
	normal.set_corner_radius_all(5)
	normal.content_margin_left = 10
	normal.content_margin_right = 10
	button.add_theme_stylebox_override("normal", normal)
	var hover: StyleBoxFlat = normal.duplicate()
	hover.bg_color = Color(0.16, 0.29, 0.27)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_color_override("font_color", Color(0.91, 0.95, 0.92))
	button.pressed.connect(action)
	parent.add_child(button)

func _build_character_preview() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.025, 0.045, 0.052)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.45, 0.52, 0.5)
	environment.ambient_light_energy = 0.7
	var world_environment := WorldEnvironment.new()
	world_environment.environment = environment
	stage.add_child(world_environment)
	var camera := Camera3D.new()
	camera.position = Vector3(0, 1.45, 4.4)
	camera.current = true
	stage.add_child(camera)
	camera.look_at(Vector3(0, 1.0, 0), Vector3.UP)
	operator_model = Node3D.new()
	stage.add_child(operator_model)
	var platform_mesh := CylinderMesh.new()
	platform_mesh.top_radius = 1.15
	platform_mesh.bottom_radius = 1.15
	platform_mesh.height = 0.12
	var platform := MeshInstance3D.new()
	platform.mesh = platform_mesh
	platform.position = Vector3(0, -0.12, 0)
	platform.material_override = _new_material(Color(0.08, 0.12, 0.13))
	stage.add_child(platform)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-28, -25, 0)
	light.light_energy = 1.5
	stage.add_child(light)
	var fill := OmniLight3D.new()
	fill.position = Vector3(2.0, 2.4, 2.0)
	fill.light_energy = 0.7
	stage.add_child(fill)

	uniform_material = _new_material(skin_colors[0])
	var dark := _new_material(Color(0.055, 0.065, 0.06))
	var skin := _new_material(Color(0.66, 0.48, 0.36))
	var boots := _new_material(Color(0.045, 0.05, 0.045))
	_add_capsule("Torso", 0.38, 0.92, Vector3(0, 1.08, 0), uniform_material)
	_add_sphere("Head", 0.22, Vector3(0, 1.78, 0), skin)
	_add_sphere("Helmet", 0.27, Vector3(0, 1.96, 0), dark)
	_add_box("Vest", Vector3(0.68, 0.52, 0.22), Vector3(0, 1.13, -0.19), dark)
	_add_capsule("LeftLeg", 0.15, 0.82, Vector3(-0.2, 0.42, 0), uniform_material)
	_add_capsule("RightLeg", 0.15, 0.82, Vector3(0.2, 0.42, 0), uniform_material)
	_add_box("LeftBoot", Vector3(0.28, 0.15, 0.42), Vector3(-0.2, 0.08, -0.08), boots)
	_add_box("RightBoot", Vector3(0.28, 0.15, 0.42), Vector3(0.2, 0.08, -0.08), boots)
	_add_capsule("LeftArm", 0.12, 0.68, Vector3(-0.48, 1.12, -0.02), uniform_material)
	_add_capsule("RightArm", 0.12, 0.68, Vector3(0.48, 1.12, -0.02), uniform_material)
	_add_box("Rifle", Vector3(0.12, 0.13, 0.95), Vector3(0.32, 1.12, -0.52), dark)
	_add_box("RifleStock", Vector3(0.14, 0.16, 0.25), Vector3(0.32, 1.12, -0.05), dark)
	_add_box("Backpack", Vector3(0.48, 0.62, 0.28), Vector3(0, 1.2, 0.22), dark)
	_add_box("ChestPocketLeft", Vector3(0.2, 0.18, 0.08), Vector3(-0.19, 1.28, -0.32), uniform_material)
	_add_box("ChestPocketRight", Vector3(0.2, 0.18, 0.08), Vector3(0.19, 1.28, -0.32), uniform_material)
	_add_box("Belt", Vector3(0.72, 0.12, 0.28), Vector3(0, 0.82, -0.02), dark)
	_add_box("LeftKneePad", Vector3(0.25, 0.2, 0.12), Vector3(-0.2, 0.43, -0.13), dark)
	_add_box("RightKneePad", Vector3(0.25, 0.2, 0.12), Vector3(0.2, 0.43, -0.13), dark)
	_add_sphere("LeftShoulderArmor", 0.17, Vector3(-0.49, 1.38, 0), dark)
	_add_sphere("RightShoulderArmor", 0.17, Vector3(0.49, 1.38, 0), dark)
	_add_sphere("LeftGlove", 0.12, Vector3(-0.48, 0.78, -0.08), boots)
	_add_sphere("RightGlove", 0.12, Vector3(0.48, 0.78, -0.08), boots)
	_add_box("RifleMagazine", Vector3(0.12, 0.3, 0.16), Vector3(0.32, 0.91, -0.42), dark)
	_add_box("RifleSight", Vector3(0.08, 0.1, 0.1), Vector3(0.32, 1.22, -0.48), boots)

func _new_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.82
	return material

func _add_capsule(node_name: String, radius: float, height: float, pos: Vector3, material: Material) -> void:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	_add_mesh(node_name, mesh, pos, material)

func _add_sphere(node_name: String, radius: float, pos: Vector3, material: Material) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	_add_mesh(node_name, mesh, pos, material)

func _add_box(node_name: String, size: Vector3, pos: Vector3, material: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	_add_mesh(node_name, mesh, pos, material)

func _add_mesh(node_name: String, mesh: Mesh, pos: Vector3, material: Material) -> void:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.position = pos
	instance.material_override = material
	operator_model.add_child(instance)

func _apply_skin(index: int) -> void:
	skin_index = index
	uniform_material.albedo_color = skin_colors[index]
	GameData.selected_skin_index = index
	operator_label.text = skin_names[index]
	_set_status("SKIN EQUIPADA: " + skin_names[index])

func _select_weapon(name: String) -> void:
	weapon_label.text = name
	GameData.selected_weapon = name
	_set_status("ARMA SELECIONADA: " + name)

func _set_status(message: String) -> void:
	status_label.text = message

func _start_game() -> void:
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _show_settings() -> void:
	_set_status("Configurações: ajustes de áudio e gráficos serão adicionados na próxima etapa.")
