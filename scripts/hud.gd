extends CanvasLayer

var health_bar: ProgressBar
var health_text: Label
var ammo_text: Label
var score_text: Label
var player: Node3D

func _ready() -> void:
	add_to_group("hud")
	_build_hud()
	call_deferred("_find_player")

func _process(_delta: float) -> void:
	if is_instance_valid(player):
		if player.get("health") != null:
			var hp: int = int(player.get("health"))
			health_bar.value = hp
			health_text.text = "VITALIDADE  %03d" % hp
		ammo_text.text = "%02d  /  %03d" % [int(player.get("ammo")), int(player.get("reserve_ammo"))]
		score_text.text = "ALVOS  %03d" % int(player.get("score"))

func _find_player() -> void:
	var players := get_tree().get_nodes_in_group("players")
	if not players.is_empty():
		player = players[0]

func _build_hud() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(root)

	var top := PanelContainer.new()
	top.anchor_left = 0.025
	top.anchor_top = 0.025
	top.anchor_right = 0.34
	top.anchor_bottom = 0.16
	root.add_child(top)
	var top_style := StyleBoxFlat.new()
	top_style.bg_color = Color(0.015, 0.025, 0.03, 0.78)
	top_style.border_color = Color(0.15, 0.45, 0.37, 0.8)
	top_style.set_border_width_all(1)
	top_style.set_corner_radius_all(6)
	top.add_theme_stylebox_override("panel", top_style)
	var info := VBoxContainer.new()
	info.add_theme_constant_override("separation", 3)
	top.add_child(info)
	var title := Label.new()
	title.text = "FRONTLINE  //  COMBAT ZONE"
	title.add_theme_font_size_override("font_size", 13)
	title.add_theme_color_override("font_color", Color(0.4, 0.85, 0.68))
	info.add_child(title)
	health_text = Label.new()
	health_text.text = "VITALIDADE  100"
	health_text.add_theme_font_size_override("font_size", 12)
	info.add_child(health_text)
	health_bar = ProgressBar.new()
	health_bar.max_value = 100
	health_bar.value = 100
	health_bar.custom_minimum_size = Vector2(0, 9)
	health_bar.show_percentage = false
	info.add_child(health_bar)

	var score_panel := PanelContainer.new()
	score_panel.anchor_left = 0.78
	score_panel.anchor_top = 0.025
	score_panel.anchor_right = 0.975
	score_panel.anchor_bottom = 0.11
	root.add_child(score_panel)
	score_text = Label.new()
	score_text.text = "ALVOS  000"
	score_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	score_text.add_theme_color_override("font_color", Color(0.55, 0.88, 0.75))
	score_text.add_theme_font_size_override("font_size", 15)
	score_panel.add_child(score_text)

	var reticle := Label.new()
	reticle.text = "+"
	reticle.anchor_left = 0.5
	reticle.anchor_top = 0.5
	reticle.anchor_right = 0.5
	reticle.anchor_bottom = 0.5
	reticle.offset_left = -10
	reticle.offset_top = -20
	reticle.offset_right = 10
	reticle.offset_bottom = 20
	reticle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	reticle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	reticle.add_theme_font_size_override("font_size", 28)
	reticle.add_theme_color_override("font_color", Color(0.75, 0.95, 0.86, 0.9))
	root.add_child(reticle)

	var ammo_panel := PanelContainer.new()
	ammo_panel.anchor_left = 0.72
	ammo_panel.anchor_top = 0.84
	ammo_panel.anchor_right = 0.975
	ammo_panel.anchor_bottom = 0.94
	root.add_child(ammo_panel)
	ammo_text = Label.new()
	ammo_text.text = "30  /  120"
	ammo_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ammo_text.add_theme_font_size_override("font_size", 22)
	ammo_text.add_theme_color_override("font_color", Color(0.92, 0.94, 0.88))
	ammo_panel.add_child(ammo_text)

	var fire := _make_action_button(root, "DISPARAR", 0.82, 0.68, 0.975, 0.81)
	fire.pressed.connect(_fire)
	var reload := _make_action_button(root, "RECARREGAR", 0.72, 0.95, 0.975, 1.0)
	reload.pressed.connect(_reload)
	var jump := _make_action_button(root, "PULAR", 0.58, 0.84, 0.70, 0.95)
	jump.pressed.connect(_jump)

func _make_action_button(root: Control, caption: String, left: float, top: float, right: float, bottom: float) -> Button:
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
	button.add_theme_font_size_override("font_size", 12)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.06, 0.16, 0.15, 0.86)
	style.border_color = Color(0.22, 0.62, 0.49)
	style.set_border_width_all(1)
	style.set_corner_radius_all(8)
	button.add_theme_stylebox_override("normal", style)
	root.add_child(button)
	return button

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
		score_text.text = "ALVOS  %03d" % value
