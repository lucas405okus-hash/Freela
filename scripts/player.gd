extends CharacterBody3D

# Third-person mobile shooter controller. Camera orbits from the shoulder;
# movement is relative to the operator's facing direction.
@export var move_speed: float = 5.8
@export var sprint_speed: float = 8.2
@export var acceleration: float = 22.0
@export var jump_velocity: float = 4.6
@export var max_health: int = 100
@export var touch_sensitivity: float = 0.004
@export var mouse_sensitivity: float = 0.0025
@export var min_camera_pitch: float = -35.0
@export var max_camera_pitch: float = 48.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var health: int = 100
var score: int = 0
var ammo: int = 30
var reserve_ammo: int = 120
var touch_move: Vector2 = Vector2.ZERO
var touch_jump_requested: bool = false
var is_eliminated: bool = false
var is_reloading: bool = false
var fire_cooldown: float = 0.0
var camera_pitch: float = deg_to_rad(-8.0)
var muzzle_flash_timer: float = 0.0
var muzzle_light: OmniLight3D
var shot_audio: AudioStreamPlayer
var reload_audio: AudioStreamPlayer
var operator_model: Node3D
var operator_animation_player: AnimationPlayer
var current_operator_animation: String = ""

@onready var camera_pivot: Node3D = $CameraPivot
@onready var spring_arm: SpringArm3D = $CameraPivot/SpringArm3D
@onready var camera: Camera3D = $CameraPivot/SpringArm3D/Camera3D

func _ready() -> void:
	health = max_health
	add_to_group("players")
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.75
	$CollisionShape3D.shape = capsule
	camera.current = true
	camera_pivot.position = Vector3(0.0, 1.48, 0.0)
	camera_pivot.rotation_degrees.x = camera_pitch
	spring_arm.spring_length = 4.2
	spring_arm.margin = 0.18
	_setup_audio()
	_setup_operator_visual()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenDrag:
		# The right half of the display is reserved for camera look.
		var screen_width := get_viewport().get_visible_rect().size.x
		if event.position.x >= screen_width * 0.43:
			_apply_look(event.relative, touch_sensitivity)
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_apply_look(event.relative, mouse_sensitivity)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			else:
				shoot()
	elif event is InputEventKey and event.pressed:
		if event.keycode == KEY_R:
			reload_weapon()
		elif event.keycode == KEY_SHIFT:
			pass
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _apply_look(delta: Vector2, sensitivity: float) -> void:
	rotate_y(-delta.x * sensitivity)
	camera_pitch = clampf(
		camera_pitch - delta.y * sensitivity,
		deg_to_rad(min_camera_pitch),
		deg_to_rad(max_camera_pitch)
	)
	camera_pivot.rotation.x = camera_pitch

func _physics_process(delta: float) -> void:
	if is_eliminated:
		velocity = Vector3.ZERO
		move_and_slide()
		return

	fire_cooldown = maxf(fire_cooldown - delta, 0.0)
	if is_instance_valid(muzzle_light):
		muzzle_light.light_energy = move_toward(muzzle_light.light_energy, 0.0, delta * 18.0)
	if muzzle_flash_timer > 0.0:
		muzzle_flash_timer -= delta
		if muzzle_flash_timer <= 0.0 and is_instance_valid(muzzle_light):
			muzzle_light.visible = false

	if not is_on_floor():
		velocity.y -= gravity * delta
	elif Input.is_key_pressed(KEY_SPACE) or touch_jump_requested:
		velocity.y = jump_velocity
	touch_jump_requested = false

	var input_dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		input_dir.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		input_dir.y += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		input_dir.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		input_dir.x += 1.0
	input_dir += touch_move
	input_dir = input_dir.limit_length(1.0)

	var local_direction := Vector3(input_dir.x, 0.0, input_dir.y)
	var direction := (global_transform.basis * local_direction).normalized()
	var target_speed := sprint_speed if Input.is_key_pressed(KEY_SHIFT) else move_speed
	if direction.length_squared() > 0.001:
		velocity.x = move_toward(velocity.x, direction.x * target_speed, acceleration * delta)
		velocity.z = move_toward(velocity.z, direction.z * target_speed, acceleration * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, acceleration * delta)
		velocity.z = move_toward(velocity.z, 0.0, acceleration * delta)

	move_and_slide()
	_update_operator_animation()

func shoot() -> void:
	if is_eliminated or is_reloading or fire_cooldown > 0.0 or ammo <= 0:
		return
	fire_cooldown = 0.105
	ammo -= 1
	if is_instance_valid(shot_audio) and shot_audio.stream != null:
		shot_audio.play()
	_play_operator_animation(["Rifle fire (full auto)", "Rifle fire (single)", "fire", "shoot"])

	# Third-person aiming: the center reticle projects a ray from the camera.
	var ray_origin := camera.global_position
	var ray_end := ray_origin - camera.global_transform.basis.z * 120.0
	var query := PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	query.exclude = [self]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		var collider: Object = hit.get("collider")
		if is_instance_valid(collider) and collider.has_method("take_damage"):
			var eliminated_target: bool = collider.take_damage(25)
			if eliminated_target:
				score += 1
				get_tree().call_group("hud", "set_score", score)
			else:
				get_tree().call_group("hud", "show_hit_marker")

	if is_instance_valid(muzzle_light):
		muzzle_light.visible = true
		muzzle_light.light_energy = 2.4
		muzzle_flash_timer = 0.045

func reload_weapon() -> void:
	if is_eliminated or is_reloading or ammo >= 30 or reserve_ammo <= 0:
		return
	is_reloading = true
	_play_operator_animation(["Rifle reload", "reload"])
	await get_tree().create_timer(1.45).timeout
	if not is_inside_tree():
		return
	var loaded := mini(30 - ammo, reserve_ammo)
	ammo += loaded
	reserve_ammo -= loaded
	if is_instance_valid(reload_audio) and reload_audio.stream != null:
		reload_audio.play()
	is_reloading = false

func take_damage(amount: int) -> void:
	if is_eliminated or amount <= 0:
		return
	health = maxi(health - amount, 0)
	if health == 0:
		is_eliminated = true
		velocity = Vector3.ZERO
		get_tree().call_group("hud", "show_eliminated")

func _setup_audio() -> void:
	shot_audio = AudioStreamPlayer.new()
	shot_audio.name = "RifleShotAudio"
	shot_audio.volume_db = -3.0
	add_child(shot_audio)
	shot_audio.stream = load("res://assets/audio/weapons/rifle_fire.ogg") as AudioStream

	reload_audio = AudioStreamPlayer.new()
	reload_audio.name = "RifleReloadAudio"
	reload_audio.volume_db = -7.0
	add_child(reload_audio)
	reload_audio.stream = load("res://assets/audio/weapons/rifle_reload.ogg") as AudioStream

func _setup_operator_visual() -> void:
	var packed := load("res://assets/characters/generated/frontline_operator.glb") as PackedScene
	if packed == null:
		push_warning("PMC GLB ainda não foi gerado/importado. O controlador TPS continua ativo.")
		return
	operator_model = packed.instantiate() as Node3D
	if operator_model == null:
		push_error("O GLB do operador PMC não criou um Node3D.")
		return
	operator_model.name = "PMC_Operator_Visual"
	operator_model.position = Vector3(0.0, -0.9, 0.0)
	operator_model.scale = Vector3.ONE
	add_child(operator_model)
	operator_animation_player = operator_model.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if operator_animation_player == null:
		var players := operator_model.find_children("*", "AnimationPlayer", true, false)
		if not players.is_empty():
			operator_animation_player = players[0] as AnimationPlayer
	_play_operator_animation(["Rifle idle (low ready)", "Rifle aim idle", "idle", "standing"])

func _find_operator_animation(candidates: Array[String]) -> String:
	if operator_animation_player == null:
		return ""
	var available := operator_animation_player.get_animation_list()
	for candidate in candidates:
		for clip in available:
			if clip.to_lower() == candidate.to_lower():
				return clip
	for candidate in candidates:
		for clip in available:
			if clip.to_lower().contains(candidate.to_lower()):
				return clip
	return ""

func _play_operator_animation(candidates: Array[String]) -> void:
	if operator_animation_player == null:
		return
	var clip := _find_operator_animation(candidates)
	if clip.is_empty() or clip == current_operator_animation:
		return
	current_operator_animation = clip
	operator_animation_player.play(clip, 0.12)

func _update_operator_animation() -> void:
	if operator_animation_player == null or is_reloading:
		return
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	if horizontal_speed > sprint_speed * 0.72:
		_play_operator_animation(["Rifle sprint", "Rifle run", "Run", "sprint"])
	elif horizontal_speed > 0.35:
		_play_operator_animation(["Rifle walk (aiming)", "Walk", "walk", "jog"])
	else:
		_play_operator_animation(["Rifle idle (low ready)", "Rifle aim idle", "idle", "standing"])
