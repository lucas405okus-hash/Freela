extends CanvasLayer

# HUD compacto para FPS mobile: leitura rápida, áreas de toque grandes e sem sobreposição.
var health_bar: ProgressBar
var health_text: Label
var ammo_text: Label
var reserve_text: Label
var score_text: Label
var elimination_label: Label
var hit_marker_label: Label
var hit_marker_timer: float = 0.0
var player: Node3D
var move_x: float = 0.0
var move_y: float = 0.0
var firing: bool = false
var fire_repeat: float = 0.0

const TEXT_MAIN := Color(0.94, 0.97, 0.94)
const TEXT_MUTED := Color(0.60, 0.69, 0.66)
const ACCENT := Color(0.70, 0.91, 0.47)
const PANEL := Color(0.025, 0.045, 0.047, 0.88)

func _ready() -> void:
	add_to_group("hud")
	_build_hud()
	call_deferred("_find_player")

func _process(delta: float) -> void:
	if hit_marker_timer > 0.0:
		hit_marker_timer -= delta
		if hit_marker_timer <= 0.0 and is_instance_valid(hit_marker_label):
			hit_marker_label.visible = false
	if is_instance_valid(player):
		var hp: int = int(player.get("health"))
		health_bar.value = hp
		health_text.text = "%03d" % hp
		ammo_text.text = "%02d" % int(player.get("ammo"))
		reserve_text.text = "/ %03d" % int(player.get("reserve_ammo"))
		score_text.text = "%03d" % int(player.get("score"))
	if firing:
		fire_repeat -= delta
		if fire_repeat <= 0.0:
			_fire()
			fire_repeat = 0.11

func _find_player() -> void:
	var players := get_tree().get_nodes_in_group("players")
	if not players.is_empty():
		player = players[0]

func _build_hud() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)

	# Vida: bloco superior esquerdo, compacto e legível.
	var vitals := _panel(root, 0.025, 0.025, 0.31, 0.145)
	var vitals_box := VBoxContainer.new()
	vitals_box.add_theme_constant_override("separation", 4)
	vitals.add_child(vitals_box)
	var vitals_header := HBoxContainer.new()
	vitals_box.add_child(vitals_header)
	vitals_header.add_child(_label("●  SAÚDE", 11, ACCENT))
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vitals_header.add_child(spacer)
	health_text = _label("100", 19, TEXT_MAIN)
	vitals_header.add_child(health_text)
	health_bar = ProgressBar.new()
	health_bar.max_value = 100
	health_bar.value = 100
	health_bar.custom_minimum_size = Vector2(0, 9)
	health_bar.show_percentage = false
	var bar_bg := StyleBoxFlat.new()
	bar_bg.bg_color = Color(0.12, 0.17, 0.16, 1)
	bar_bg.set_corner_radius_all(5)
	health_bar.add_theme_stylebox_override("background", bar_bg)
	var bar_fill := StyleBoxFlat.new()
	bar_fill.bg_color = ACCENT
	bar_fill.set_corner_radius_all(5)
	health_bar.add_theme_stylebox_override("fill", bar_fill)
	vitals_box.add_child(health_bar)

	# Pontuação no canto superior direito.
	var score_panel := _panel(root, 0.84, 0.025, 0.975, 0.115)
	var score_box := VBoxContainer.new()
	score_box.add_theme_constant_override("separation", 0)
	score_box.add_child(_label("PONTUAÇÃO", 9, TEXT_MUTED))
	score_text = _label("000", 22, TEXT_MAIN)
	score_box.add_child(score_text)
	score_panel.add_child(score_box)

	# Mira fina, com quatro segmentos e centro livre.
	var crosshair := Control.new()
	crosshair.set_anchors_preset(Control.PRESET_CENTER)
	crosshair.position = Vector2(-13, -13)
	crosshair.size = Vector2(26, 26)
	crosshair.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(crosshair)
	_add_crosshair_line(crosshair, Vector2(11, 0), Vector2(4, 2))
	_add_crosshair_line(crosshair, Vector2(11, 24), Vector2(4, 2))
	_add_crosshair_line(crosshair, Vector2(0, 11), Vector2(2, 4))
	_add_crosshair_line(crosshair, Vector2(24, 11), Vector2(2, 4))

	elimination_label = _label("ELIMINADO", 30, Color(1.0, 0.78, 0.62))
	elimination_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	elimination_label.set_anchors_preset(Control.PRESET_CENTER)
	elimination_label.position = Vector2(-150, 58)
	elimination_label.size = Vector2(300, 48)
	elimination_label.visible = false
	root.add_child(elimination_label)
	hit_marker_label = _label("×", 30, Color(0.95, 0.96, 0.85))
	hit_marker_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hit_marker_label.set_anchors_preset(Control.PRESET_CENTER)
	hit_marker_label.position = Vector2(-12, -34)
	hit_marker_label.size = Vector2(24, 28)
	hit_marker_label.visible = false
	root.add_child(hit_marker_label)

	# Munição no rodapé direito.
	var ammo_panel := _panel(root, 0.79, 0.895, 0.975, 0.975)
	var ammo_box := HBoxContainer.new()
	ammo_box.alignment = BoxContainer.ALIGNMENT_CENTER
	ammo_box.add_theme_constant_override("separation", 5)
	ammo_panel.add_child(ammo_box)
	ammo_text = _label("30", 27, TEXT_MAIN)
	ammo_box.add_child(ammo_text)
	reserve_text = _label("/ 120", 13, TEXT_MUTED)
	reserve_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ammo_box.add_child(reserve_text)

	# Direcional com botões grandes para o polegar esquerdo.
	_make_move_button(root, "▲", 0.105, 0.705, Vector2(54, 54), Vector2(0, -1))
	_make_move_button(root, "◀", 0.035, 0.795, Vector2(54, 54), Vector2(-1, 0))
	_make_move_button(root, "▼", 0.105, 0.885, Vector2(54, 54), Vector2(0, 1))
	_make_move_button(root, "▶", 0.175, 0.795, Vector2(54, 54), Vector2(1, 0))

	# Ação principal em destaque; recarga e salto ficam acima dela.
	var fire := _make_action_button(root, "ATIRAR", 0.835, 0.70, 0.975, 0.835, true, 16)
	fire.button_down.connect(_start_firing)
	fire.button_up.connect(_stop_firing)
	var reload := _make_action_button(root, "RECARREGAR", 0.79, 0.845, 0.975, 0.89, false, 11)
	reload.pressed.connect(_reload)
	var jump := _make_action_button(root, "PULAR", 0.655, 0.835, 0.765, 0.90, false, 11)
	jump.pressed.connect(_jump)

func _panel(root: Control, left: float, top: float, right: float, bottom: float) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.anchor_left = left
	panel.anchor_top = top
	panel.anchor_right = right
	panel.anchor_bottom = bottom
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL
	style.border_color = Color(0.31, 0.43, 0.36, 0.78)
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	style.content_margin_left = 11
	style.content_margin_right = 11
	style.content_margin_top = 7
	style.content_margin_bottom = 7
	panel.add_theme_stylebox_override("panel", style)
	root.add_child(panel)
	return panel

func _label(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label

func _add_crosshair_line(parent: Control, pos: Vector2, line_size: Vector2) -> void:
	var line := ColorRect.new()
	line.position = pos
	line.size = line_size
	line.color = Color(0.92, 0.98, 0.89, 0.92)
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(line)

func _make_move_button(root: Control, caption: String, left: float, top: float, button_size: Vector2, direction: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.anchor_left = left
	button.anchor_top = top
	button.anchor_right = left
	button.anchor_bottom = top
	button.offset_right = button_size.x
	button.offset_bottom = button_size.y
	button.add_theme_font_size_override("font_size", 21)
	_style_button(button, false)
	button.button_down.connect(_move_pressed.bind(direction))
	button.button_up.connect(_move_released.bind(direction))
	root.add_child(button)

func _make_action_button(root: Control, caption: String, left: float, top: float, right: float, bottom: float, primary: bool, font_size: int) -> Button:
	var button := Button.new()
	button.text = caption
	button.anchor_left = left
	button.anchor_top = top
	button.anchor_right = right
	button.anchor_bottom = bottom
	button.offset_left = 2
	button.offset_top = 2
	button.offset_right = -2
	button.offset_bottom = -2
	button.add_theme_font_size_override("font_size", font_size)
	_style_button(button, primary)
	root.add_child(button)
	return button

func _style_button(button: Button, primary: bool) -> void:
	button.focus_mode = Control.FOCUS_NONE
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(0.25, 0.39, 0.22, 0.94) if primary else Color(0.025, 0.055, 0.055, 0.88)
	normal.border_color = Color(0.72, 0.91, 0.49, 0.98) if primary else Color(0.36, 0.49, 0.41, 0.88)
	normal.set_border_width_all(2 if primary else 1)
	normal.set_corner_radius_all(14)
	button.add_theme_stylebox_override("normal", normal)
	var pressed: StyleBoxFlat = normal.duplicate()
	pressed.bg_color = Color(0.38, 0.56, 0.29, 1.0)
	button.add_theme_stylebox_override("pressed", pressed)
	var hover: StyleBoxFlat = normal.duplicate()
	hover.bg_color = normal.bg_color.lightened(0.12)
	button.add_theme_stylebox_override("hover", hover)
	button.add_theme_color_override("font_color", TEXT_MAIN)
	button.add_theme_color_override("font_pressed_color", Color.WHITE)

func _move_pressed(direction: Vector2) -> void:
	if direction.x != 0.0:
		move_x = direction.x
	if direction.y != 0.0:
		move_y = direction.y
	_update_move()

func _move_released(direction: Vector2) -> void:
	if direction.x != 0.0 and move_x == direction.x:
		move_x = 0.0
	if direction.y != 0.0 and move_y == direction.y:
		move_y = 0.0
	_update_move()

func _update_move() -> void:
	if is_instance_valid(player):
		player.touch_move = Vector2(move_x, move_y).limit_length(1.0)

func _start_firing() -> void:
	firing = true
	fire_repeat = 0.0
	_fire()

func _stop_firing() -> void:
	firing = false

func _fire() -> void:
	if is_instance_valid(player):
		player.shoot()

func _reload() -> void:
	if is_instance_valid(player):
		player.reload_weapon()

func _jump() -> void:
	if is_instance_valid(player):
		player.touch_jump_requested = true

func set_score(value: int) -> void:
	if is_instance_valid(score_text):
		score_text.text = "%03d" % value

func show_eliminated() -> void:
	if is_instance_valid(elimination_label):
		elimination_label.visible = true
	firing = false

func show_hit_marker() -> void:
	if is_instance_valid(hit_marker_label):
		hit_marker_label.visible = true
		hit_marker_timer = 0.12
