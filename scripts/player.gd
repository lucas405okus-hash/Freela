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
var move_touch_start: Vector2 = Vector2.ZERO
var look_touch_index: int = -1
var look_touch_start: Vector2 = Vector2.ZERO
var look_touch_moved: bool = false
var touch_jump_requested: bool = false
var ammo: int = 30
var reserve_ammo: int = 120
var fire_cooldown: float = 0.0
var muzzle_light: OmniLight3D
var muzzle_flash: MeshInstance3D
var muzzle_flash_timer: float = 0.0
var weapon_root: Node3D
var weapon_animation_player: AnimationPlayer
var footstep_audio: AudioStreamPlayer
var shot_audio: AudioStreamPlayer
var reload_audio: AudioStreamPlayer
var footstep_streams: Array[AudioStream] = []
var footstep_timer: float = 0.0
var is_reloading: bool = false
var is_eliminated: bool = false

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
	_build_first_person_weapon()
	_setup_audio()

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
	if event is InputEventKey and event.pressed and event.keycode == KEY_R:
		reload_weapon()
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _handle_screen_touch(event: InputEventScreenTouch) -> void:
	var screen_size := get_viewport().get_visible_rect().size
	if event.pressed:
		# The visible D-pad owns movement. Touches on the right half control camera aim.
		if event.position.x >= screen_size.x * 0.43 and look_touch_index == -1:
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
		touch_move = ((event.position - move_touch_start) / 85.0).limit_length(1.0)
	elif event.index == look_touch_index:
		if event.relative.length() > 2.0:
			look_touch_moved = true
		rotate_y(-event.relative.x * touch_sensitivity)
		pitch = clampf(pitch - event.relative.y * touch_sensitivity, deg_to_rad(-85), deg_to_rad(85))
		head.rotation.x = pitch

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
		if muzzle_flash_timer <= 0.0 and is_instance_valid(muzzle_flash):
			muzzle_flash.visible = false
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
	_update_footsteps(delta)

func shoot() -> void:
	if is_eliminated or fire_cooldown > 0.0 or ammo <= 0 or is_reloading:
		return
	fire_cooldown = 0.105
	ammo -= 1
	_play_weapon_clip("fire")
	if is_instance_valid(shot_audio) and shot_audio.stream != null:
		shot_audio.play()
	if is_instance_valid(weapon_root):
		weapon_root.position.z = -0.30
		weapon_root.rotation.x = deg_to_rad(-3.5)
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(weapon_root, "position:z", -0.48, 0.09).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		tween.tween_property(weapon_root, "rotation:x", 0.0, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	if is_instance_valid(muzzle_light):
		muzzle_light.light_energy = 3.5
	if is_instance_valid(muzzle_flash):
		muzzle_flash.visible = true
		muzzle_flash.scale = Vector3.ONE * randf_range(0.75, 1.25)
		muzzle_flash_timer = 0.055
	var query := PhysicsRayQueryParameters3D.create(
		camera.global_position,
		camera.global_position - camera.global_transform.basis.z * 100.0
	)
	query.exclude = [self]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit and hit.collider.has_method("take_damage"):
		var eliminated_target: bool = hit.collider.take_damage(25)
		if eliminated_target:
			score += 1
			get_tree().call_group("hud", "set_score", score)
		else:
			get_tree().call_group("hud", "show_hit_marker")


func reload_weapon() -> void:
	if is_eliminated or is_reloading or ammo >= 30 or reserve_ammo <= 0:
		return
	is_reloading = true
	var needed := 30 - ammo
	var loaded := mini(needed, reserve_ammo)
	var open_duration := _play_weapon_clip("magazine open")
	await get_tree().create_timer(maxf(open_duration * 0.8, 0.18)).timeout
	if is_instance_valid(reload_audio) and reload_audio.stream != null:
		reload_audio.play()
	ammo += loaded
	reserve_ammo -= loaded
	var close_duration := _play_weapon_clip("magazine close")
	await get_tree().create_timer(maxf(close_duration, 0.18)).timeout
	is_reloading = false
	print("Munição: ", ammo, " / ", reserve_ammo)

func _build_first_person_weapon() -> void:
	weapon_root = Node3D.new()
	weapon_root.name = "FirstPersonRifle"
	weapon_root.position = Vector3(0.28, -0.15, -0.48)
	weapon_root.rotation.y = PI
	camera.add_child(weapon_root)

	var rifle_scene := load("res://assets/weapons/first_person_rifle.glb") as PackedScene
	if rifle_scene != null:
		var rifle := rifle_scene.instantiate() as Node3D
		if rifle != null:
			rifle.name = "ImportedPBRRifle"
			weapon_root.add_child(rifle)
			weapon_animation_player = _find_weapon_animation_player(rifle)
	else:
		# Temporary fallback only until the CC0 GLB import workflow finishes.
		var body_mat := _weapon_material(Color(0.055, 0.07, 0.075), 0.42, 0.65)
		var grip_mat := _weapon_material(Color(0.10, 0.12, 0.11), 0.88)
		var metal_mat := _weapon_material(Color(0.23, 0.27, 0.27), 0.3, 0.8)
		_weapon_box("Receiver", Vector3(0.16, 0.16, 0.52), Vector3(0, 0, 0), body_mat)
		_weapon_box("Handguard", Vector3(0.13, 0.13, 0.38), Vector3(0, 0.015, -0.39), grip_mat)
		_weapon_box("Barrel", Vector3(0.055, 0.055, 0.48), Vector3(0, 0.025, -0.79), metal_mat)
		_weapon_box("Stock", Vector3(0.12, 0.13, 0.3), Vector3(0, 0.015, 0.38), grip_mat)
		_weapon_box("Magazine", Vector3(0.105, 0.25, 0.15), Vector3(0, -0.18, -0.08), body_mat)
		_weapon_box("Sight", Vector3(0.07, 0.065, 0.1), Vector3(0, 0.105, -0.2), metal_mat)
		_weapon_box("FrontSight", Vector3(0.035, 0.08, 0.04), Vector3(0, 0.1, -0.72), metal_mat)

	muzzle_light = OmniLight3D.new()
	muzzle_light.position = Vector3(0, 0.15, -0.54)
	muzzle_light.light_color = Color(1.0, 0.58, 0.19)
	muzzle_light.omni_range = 3.5
	muzzle_light.light_energy = 0.0
	weapon_root.add_child(muzzle_light)

	muzzle_flash = MeshInstance3D.new()
	muzzle_flash.name = "MuzzleFlash"
	var flash_mesh := SphereMesh.new()
	flash_mesh.radius = 0.075
	flash_mesh.height = 0.19
	muzzle_flash.mesh = flash_mesh
	muzzle_flash.position = Vector3(0, 0.15, -0.54)
	var flash_material := StandardMaterial3D.new()
	flash_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flash_material.albedo_color = Color(1.0, 0.55, 0.12)
	flash_material.emission_enabled = true
	flash_material.emission = Color(1.0, 0.32, 0.06)
	flash_material.emission_energy_multiplier = 3.0
	muzzle_flash.material_override = flash_material
	muzzle_flash.visible = false
	weapon_root.add_child(muzzle_flash)

func _find_weapon_animation_player(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for child in root.get_children():
		var found := _find_weapon_animation_player(child)
		if found != null:
			return found
	return null

func _play_weapon_clip(fragment: String) -> float:
	if weapon_animation_player == null:
		return 0.0
	var normalized_fragment := fragment.to_lower().replace("_", " ").replace("-", " ")
	for clip in weapon_animation_player.get_animation_list():
		var clip_name := String(clip).to_lower().replace("_", " ").replace("-", " ")
		if clip_name.contains(normalized_fragment):
			var animation := weapon_animation_player.get_animation(clip)
			weapon_animation_player.play(clip)
			return animation.length if animation != null else 0.0
	return 0.0

func _weapon_material(color: Color, roughness: float, metallic: float = 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	mat.metallic = metallic
	return mat

func _weapon_box(node_name: String, size: Vector3, pos: Vector3, material: Material) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var visual := MeshInstance3D.new()
	visual.name = node_name
	visual.mesh = mesh
	visual.position = pos
	visual.material_override = material
	weapon_root.add_child(visual)

func take_damage(amount: int) -> void:
	if is_eliminated or amount <= 0:
		return
	health = maxi(health - amount, 0)
	print("Vida do jogador: ", health)
	if health == 0:
		is_eliminated = true
		is_reloading = false
		velocity = Vector3.ZERO
		get_tree().call_group("hud", "show_eliminated")
		print("Você foi eliminado! Reinicie a partida para jogar novamente.")


func _setup_audio() -> void:
	footstep_audio = AudioStreamPlayer.new()
	footstep_audio.name = "FootstepAudio"
	footstep_audio.volume_db = -10.0
	camera.add_child(footstep_audio)
	shot_audio = AudioStreamPlayer.new()
	shot_audio.name = "RifleShotAudio"
	shot_audio.volume_db = -3.0
	camera.add_child(shot_audio)
	reload_audio = AudioStreamPlayer.new()
	reload_audio.name = "RifleReloadAudio"
	reload_audio.volume_db = -7.0
	camera.add_child(reload_audio)

	for path in [
		"res://assets/audio/footsteps/step_00.ogg",
		"res://assets/audio/footsteps/step_02.ogg",
		"res://assets/audio/footsteps/step_04.ogg",
		"res://assets/audio/footsteps/step_06.ogg"
	]:
		var stream := load(path) as AudioStream
		if stream != null:
			footstep_streams.append(stream)
	shot_audio.stream = load("res://assets/audio/weapons/rifle_fire.ogg") as AudioStream
	reload_audio.stream = load("res://assets/audio/weapons/rifle_reload.ogg") as AudioStream


func _update_footsteps(delta: float) -> void:
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	if not is_on_floor() or horizontal_speed < 0.65 or footstep_streams.is_empty():
		footstep_timer = 0.0
		return
	footstep_timer -= delta
	if footstep_timer <= 0.0:
		footstep_audio.stream = footstep_streams[randi_range(0, footstep_streams.size() - 1)]
		footstep_audio.pitch_scale = randf_range(0.94, 1.06)
		footstep_audio.play()
		footstep_timer = 0.34 if horizontal_speed > 4.5 else 0.49

