extends CharacterBody3D

@export var move_speed: float = 6.0
@export var mouse_sensitivity: float = 0.002
@export var touch_sensitivity: float = 0.004
@export var jump_velocity: float = 4.5
@export var max_health: int = 100

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var pitch: float = 0.0
var score: int = 0
var health: int
var touch_move: Vector2 = Vector2.ZERO
var move_touch_index: int = -1
var look_touch_index: int = -1
var look_touch_start: Vector2 = Vector2.ZERO
var look_touch_moved: bool = false
var touch_jump_requested: bool = false

@onready var head: Node3D = $Head
@onready var camera: Camera3D = $Head/Camera3D

func _ready() -> void:
	health = max_health
	add_to_group("players")
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.7
	$CollisionShape3D.shape = capsule

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_handle_screen_touch(event)
		return
	if event is InputEventScreenDrag:
		_handle_screen_drag(event)
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		pitch = clampf(pitch - event.relative.y * mouse_sensitivity, deg_to_rad(-85), deg_to_rad(85))
		head.rotation.x = pitch
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
				Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			else:
				shoot()
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _handle_screen_touch(event: InputEventScreenTouch) -> void:
	var screen_size := get_viewport().get_visible_rect().size
	if event.pressed:
		if event.position.x < screen_size.x * 0.45 and move_touch_index == -1:
			move_touch_index = event.index
			touch_move = Vector2.ZERO
		elif event.position.y > screen_size.y * 0.78:
			touch_jump_requested = true
		elif look_touch_index == -1:
			look_touch_index = event.index
			look_touch_start = event.position
			look_touch_moved = false
	else:
		if event.index == move_touch_index:
			move_touch_index = -1
			touch_move = Vector2.ZERO
		elif event.index == look_touch_index:
			if not look_touch_moved:
				shoot()
			look_touch_index = -1

func _handle_screen_drag(event: InputEventScreenDrag) -> void:
	if event.index == move_touch_index:
		var screen_size := get_viewport().get_visible_rect().size
		var origin := Vector2(screen_size.x * 0.22, screen_size.y * 0.72)
		touch_move = ((event.position - origin) / 85.0).limit_length(1.0)
	elif event.index == look_touch_index:
		if event.relative.length() > 2.0:
			look_touch_moved = true
		rotate_y(-event.relative.x * touch_sensitivity)
		pitch = clampf(pitch - event.relative.y * touch_sensitivity, deg_to_rad(-85), deg_to_rad(85))
		head.rotation.x = pitch

func _physics_process(delta: float) -> void:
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

	var direction := (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
	if direction:
		velocity.x = direction.x * move_speed
		velocity.z = direction.z * move_speed
	else:
		velocity.x = move_toward(velocity.x, 0, move_speed)
		velocity.z = move_toward(velocity.z, 0, move_speed)
	move_and_slide()

func shoot() -> void:
	var query := PhysicsRayQueryParameters3D.create(
		camera.global_position,
		camera.global_position - camera.global_transform.basis.z * 100.0
	)
	query.exclude = [self]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit and hit.collider.has_method("take_damage"):
		hit.collider.take_damage(25)
		score += 1
		get_tree().call_group("hud", "set_score", score)

func take_damage(amount: int) -> void:
	health = maxi(health - amount, 0)
	print("Vida do jogador: ", health)
	if health == 0:
		print("Você foi eliminado! Reinicie a partida para jogar novamente.")
