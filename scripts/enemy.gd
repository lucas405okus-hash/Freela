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

func _build_civilian() -> void:
	if operator_model_scene != null:
		var instance := operator_model_scene.instantiate()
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

	# Temporary civilian placeholder: casual clothes, no helmet or weapon.
	var shirt := _material(Color(0.18, 0.34, 0.48))
	var trousers := _material(Color(0.12, 0.15, 0.19))
	var skin := _material(Color(0.72, 0.53, 0.39))
	var shoes := _material(Color(0.055, 0.06, 0.065))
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
		var shoe := BoxMesh.new()
		shoe.size = Vector3(0.2, 0.12, 0.32)
		_add_mesh(shoe, Vector3(side * 0.14, -1.28, -0.045), shoes)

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
	var library := animation_player.get_animation_library(&"")
	if library == null:
		return
	var chosen := preferred
	if not library.has_animation(chosen):
		for candidate in [&"Idle", &"idle", &"Walk", &"walk", &"Run", &"run"]:
			if library.has_animation(candidate):
				chosen = candidate
				break
	if library.has_animation(chosen) and chosen != active_animation:
		animation_player.play(chosen)
		active_animation = chosen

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

func _physics_process(delta: float) -> void:
	if attack_timer > 0.0:
		attack_timer -= delta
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
			_play_animation(&"Idle")
			if attack_timer <= 0.0:
				_attack_player()
				attack_timer = attack_cooldown
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)
		_play_animation(&"Idle")
	move_and_slide()

func _attack_player() -> void:
	if not is_instance_valid(player):
		return
	var origin := global_position + Vector3.UP * 0.8
	var target := player.global_position + Vector3.UP * 0.5
	var query := PhysicsRayQueryParameters3D.create(origin, target)
	query.exclude = [self]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if hit and hit.collider == player and player.has_method("take_damage"):
		player.take_damage(damage)

func take_damage(amount: int) -> void:
	health -= amount
	if health <= 0:
		queue_free()
