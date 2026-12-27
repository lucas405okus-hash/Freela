extends CanvasLayer

var health_bar: ProgressBar
var health_text: Label
var ammo_text: Label
var score_text: Label
var player: Node3D
var move_x: float = 0.0
var move_y: float = 0.0

func _ready() -> void:
	add_to_group("hud")
	_build_hud()
	call_deferred("_find_player")

func _process(_delta: float) -> void:
	if is_instance_valid(player):
		var hp: int = int(player.get("health"))
		health_bar.value = hp
		health_text.text = "VIDA  %03d" % hp
		ammo_text.text = "%02d  /  %03d" % [int(player.get("ammo")), int(player.get("reserve_ammo"))]
		score_text.text = "%03d" % int(player.get("score"))

func _find_player() -> void:
	var players := get_tree().get_nodes_in_group("players")
	if not players.is_empty():
		player = players[0]

func _build_hud() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)

	var top := _panel(root, 0.025, 0.025, 0.34, 0.15)
	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", 3)
	top.add_child(info)
	var title := _label("TREINO  /  FAZENDA", 13, Color(0.54, 0.88, 0.72))
	info.add_child(title)
	health_text = _label("VIDA  100", 14, Color(0.94, 0.96, 0.91))
	info.add_child(health_text)
	health_bar = ProgressBar.new()
	health_bar.max_value = 100
	health_bar.value = 100
	health_bar.custom_minimum_size = Vector2(0, 10)
	health_bar.show_percentage = false
	info.add_child(health_bar)

	var score_panel := _panel(root, 0.82, 0.025, 0.975, 0.105)
	var score_row := HBoxContainer.new()
	score_row.alignment = BoxContainer.ALIGNMENT_CENTER
	score_panel.add_child(score_row)
	score_row.add_child(_label("PONTOS  ", 13, Color(0.58, 0.68, 0.67)))
	score_text = _label("000", 18, Color(0.95, 0.91, 0.72))
	score_row.add_child(score_text)

	var reticle := Label.new()
	reticle.text = "＋"
	reticle.set_anchors_preset(Control.PRESET_CENTER)
	reticle.position = Vector2(-14, -22)
	reticle.size = Vector2(28, 44)
	reticle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reticle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	reticle.add_theme_font_size_override("font_size", 25)
	reticle.add_theme_color_override("font_color", Color(0.92, 0.96, 0.88, 0.9))
	root.add_child(reticle)

	var ammo_panel := _panel(root, 0.78, 0.86, 0.975, 0.96)
	ammo_text = _label("30  /  120", 21, Color(0.97, 0.94, 0.82))
	ammo_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ammo_panel.add_child(ammo_text)

	# Large, visible four-way movement pad for touch screens.
	_make_move_button(root, "▲", 0.105, 0.70, Vector2(58, 58), Vector2(0, -1))
	_make_move_button(root, "◀", 0.035, 0.79, Vector2(58, 58), Vector2(-1, 0))
	_make_move_button(root, "▼", 0.105, 0.88, Vector2(58, 58), Vector2(0, 1))
	_make_move_button(root, "▶", 0.175, 0.79, Vector2(58, 58), Vector2(1, 0))

	var fire := _make_action_button(root, "ATIRAR", 0.83, 0.68, 0.975, 0.82, true)
	fire.pressed.connect(_fire)
	var reload := _make_action_button(root, "RECARREGAR", 0.78, 0.965, 0.975, 1.0, false)
	reload.pressed.connect(_reload)
	var jump := _make_action_button(root, "PULAR", 0.65, 0.84, 0.77, 0.96, false)
	jump.pressed.connect(_jump)

func _panel(root: Control, left: float, top: float, right: float, bottom: float) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.anchor_left = left
	panel.anchor_top = top
	panel.anchor_right = right
	panel.anchor_bottom = bottom
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.018, 0.035, 0.037, 0.82)
	style.border_color = Color(0.28, 0.52, 0.40, 0.85)
	style.set_border_width_all(1)
	style.set_corner_radius_all(9)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	panel.add_theme_stylebox_override("panel", style)
	root.add_child(panel)
	return panel

func _label(value: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = value
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	return label

func _make_move_button(root: Control, caption: String, left: float, top: float, button_size: Vector2, direction: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.anchor_left = left
	button.anchor_top = top
	button.anchor_right = left
	button.anchor_bottom = top
	button.offset_right = button_size.x
	button.offset_bottom = button_size.y
	button.add_theme_font_size_override("font_size", 25)
	_style_button(button, true)
	button.button_down.connect(_move_pressed.bind(direction))
	button.button_up.connect(_move_released.bind(direction))
	root.add_child(button)

func _make_action_button(root: Control, caption: String, left: float, top: float, right: float, bottom: float, primary: bool) -> Button:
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
	button.add_theme_font_size_override("font_size", 13)
	_style_button(button, primary)
	root.add_child(button)
	return button

func _style_button(button: Button, primary: bool) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.12, 0.30, 0.24, 0.92) if primary else Color(0.045, 0.12, 0.12, 0.88)
	style.border_color = Color(0.45, 0.78, 0.57, 0.95) if primary else Color(0.28, 0.48, 0.42, 0.9)
	style.set_border_width_all(2)
	style.set_corner_radius_all(12)
	button.add_theme_stylebox_override("normal", style)
	var pressed: StyleBoxFlat = style.duplicate()
	pressed.bg_color = Color(0.22, 0.48, 0.34, 0.98)
	button.add_theme_stylebox_override("pressed", pressed)
	button.add_theme_color_override("font_color", Color(0.96, 0.98, 0.91))

func _move_pressed(direction: Vector2) -> void:
	move_x = direction.x if direction.x != 0.0 else move_x
	move_y = direction.y if direction.y != 0.0 else move_y
	_update_move()

func _move_released(direction: Vector2) -> void:
	if direction.x != 0.0:
		move_x = 0.0
	if direction.y != 0.0:
		move_y = 0.0
	_update_move()

func _update_move() -> void:
	if is_instance_valid(player):
		player.touch_move = Vector2(move_x, move_y).limit_length(1.0)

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
