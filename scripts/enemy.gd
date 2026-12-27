extends CharacterBody3D

@export var move_speed: float = 2.8
@export var detection_range: float = 22.0
@export var attack_range: float = 13.0
@export var damage: int = 10
@export var attack_cooldown: float = 1.4
@export var max_health: int = 100
@export var operator_model_scene: PackedScene
@export var operator_model_scale: float = 1.0

var health: int
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var attack_timer: float = 0.0
var attack_animation_timer: float = 0.0
var shot_audio: AudioStreamPlayer3D
var player: CharacterBody3D
var operator_visual: Node3D
var animation_player: AnimationPlayer
var active_animation: StringName = &""

func _ready() -> void:
	health = max_health
	add_to_group("enemies")
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	var collider := CollisionShape3D.new()
	collider.shape = capsule
	add_child(collider)
	_build_civilian()
	_setup_shot_audio()

func _build_civilian() -> void:
	var model_paths := [
		"res://assets/characters/generated/civilian_01.glb",
		"res://assets/characters/generated/civilian_02.glb",
		"res://assets/characters/generated/civilian_03.glb",
		"res://assets/characters/generated/civilian_04.glb"
	]
	var chosen_index := int(absf(global_position.x * 97.0 + global_position.z * 131.0)) % model_paths.size()
	var packed := operator_model_scene
	if packed == null:
		packed = load(model_paths[chosen_index]) as PackedScene
	if packed != null:
		var instance := packed.instantiate()
		if instance is Node3D:
			operator_visual = instance as Node3D
			operator_visual.name = "CivilianCharacter"
			operator_visual.scale = Vector3.ONE * operator_model_scale
			operator_visual.position.y = -0.9
			add_child(operator_visual)
			animation_player = _find_animation_player(operator_visual)
			_play_animation(&"Idle")
			return
		instance.queue_free()

	# Fallback only: used if the generated, licensed GLB files are not present.
	var shirt := _material(Color(0.18, 0.34, 0.48))
	var trousers := _material(Color(0.12, 0.15, 0.19))
	var skin := _material(Color(0.72, 0.53, 0.39))
	var torso := CapsuleMesh.new()
	torso.radius = 0.34
	torso.height = 0.82
	_add_mesh(torso, Vector3(0, -0.22, 0), shirt)
	var head := SphereMesh.new()
	head.radius = 0.21
	head.height = 0.42
	_add_mesh(head, Vector3(0, 0.55, 0), skin)
	for side in [-1.0, 1.0]:
		var leg := CapsuleMesh.new()
		leg.radius = 0.13
		leg.height = 0.72
		_add_mesh(leg, Vector3(side * 0.14, -0.91, 0), trousers)

func _find_animation_player(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for child in root.get_children():
		var found := _find_animation_player(child)
		if found != null:
			return found
	return null

func _play_animation(preferred: StringName) -> void:
	if animation_player == null:
		return
	var wanted: Array[String] = []
	if preferred == &"Idle":
		wanted = ["rifle idle", "rifle_idle", "idle"]
	elif preferred == &"Fire":
		wanted = ["rifle fire", "rifle_fire"]
	else:
		wanted = ["rifle run", "rifle_run", "run", "walk"]
	for candidate in wanted:
		for clip in animation_player.get_animation_list():
			var clip_name := String(clip).to_lower().replace("_", " ").replace("-", " ")
			if clip_name.contains(candidate.replace("_", " ").replace("-", " ")):
				if clip != active_animation:
					animation_player.play(clip)
					active_animation = clip
				return

func _add_mesh(mesh: Mesh, local_pos: Vector3, material: Material) -> void:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = local_pos
	instance.material_override = material
	add_child(instance)

func _material(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = 0.9
	return mat

func _setup_shot_audio() -> void:
	shot_audio = AudioStreamPlayer3D.new()
	shot_audio.name = "EnemyRifleShot"
	shot_audio.volume_db = -2.0
	shot_audio.max_distance = 48.0
	shot_audio.unit_size = 5.0
	shot_audio.stream = load("res://assets/audio/weapons/rifle_far.ogg") as AudioStream
	if shot_audio.stream == null:
		shot_audio.stream = load("res://assets/audio/weapons/rifle_fire.ogg") as AudioStream
	add_child(shot_audio)

func _physics_process(delta: float) -> void:
	if is_instance_valid(player) and (bool(player.get("is_eliminated")) or int(player.get("health")) <= 0):
		velocity = Vector3.ZERO
		return
	if attack_timer > 0.0:
		attack_timer -= delta
	if attack_animation_timer > 0.0:
		attack_animation_timer -= delta
	if not is_instance_valid(player):
		var players := get_tree().get_nodes_in_group("players")
		if players.is_empty():
			return
		player = players[0] as CharacterBody3D

	if not is_on_floor():
		velocity.y -= gravity * delta

	var to_player := player.global_position - global_position
	to_player.y = 0.0
	var distance := to_player.length()
	if distance <= detection_range and distance > 0.05:
		look_at(Vector3(player.global_position.x, global_position.y, player.global_position.z), Vector3.UP)
		if distance > attack_range:
			var direction := to_player.normalized()
			velocity.x = direction.x * move_speed
			velocity.z = direction.z * move_speed
			_play_animation(&"Run")
		else:
			velocity.x = move_toward(velocity.x, 0.0, move_speed)
			velocity.z = move_toward(velocity.z, 0.0, move_speed)
			if attack_animation_timer <= 0.0:
				_play_animation(&"Idle")
			if attack_timer <= 0.0:
				_attack_player()
				attack_timer = attack_cooldown
				attack_animation_timer = 0.42
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)
		_play_animation(&"Idle")
	move_and_slide()

func _attack_player() -> void:
	if not is_instance_valid(player):
		return
	_play_animation(&"Fire")
	if is_instance_valid(shot_audio) and shot_audio.stream != null:
		shot_audio.play()
	var origin := global_position + Vector3.UP * 0.8
	var target := player.global_position + Vector3.UP * 0.5
	var query := PhysicsRayQueryParameters3D.create(origin, target)
	query.exclude = [self]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit and hit.collider == player and player.has_method("take_damage"):
		player.take_damage(damage)

func take_damage(amount: int) -> bool:
	if amount <= 0 or health <= 0:
		return false
	health = maxi(health - amount, 0)
	if health == 0:
		queue_free()
		return true
	return false
