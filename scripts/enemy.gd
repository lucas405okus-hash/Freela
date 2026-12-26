extends CharacterBody3D

@export var move_speed: float = 2.8
@export var detection_range: float = 22.0
@export var attack_range: float = 13.0
@export var damage: int = 10
@export var attack_cooldown: float = 1.4
@export var max_health: int = 100

var health: int
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var attack_timer: float = 0.0
var player: CharacterBody3D

func _ready() -> void:
	health = max_health
	add_to_group("enemies")
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	var collider := CollisionShape3D.new()
	collider.shape = capsule
	add_child(collider)
	_build_soldier()

func _build_soldier() -> void:
	var uniform := _material(Color(0.16, 0.25, 0.19))
	var skin := _material(Color(0.72, 0.53, 0.39))
	var dark := _material(Color(0.07, 0.08, 0.07))
	var body := CapsuleMesh.new()
	body.radius = 0.38
	body.height = 1.15
	_add_mesh(body, Vector3(0, -0.3, 0), uniform)
	var head := SphereMesh.new()
	head.radius = 0.22
	head.height = 0.44
	_add_mesh(head, Vector3(0, 0.82, 0), skin)
	var helmet := SphereMesh.new()
	helmet.radius = 0.25
	helmet.height = 0.2
	_add_mesh(helmet, Vector3(0, 1.0, 0), dark)
	var rifle := BoxMesh.new()
	rifle.size = Vector3(0.12, 0.12, 0.85)
	_add_mesh(rifle, Vector3(0.34, 0.12, -0.35), dark)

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
		else:
			velocity.x = move_toward(velocity.x, 0.0, move_speed)
			velocity.z = move_toward(velocity.z, 0.0, move_speed)
			if attack_timer <= 0.0:
				_attack_player()
				attack_timer = attack_cooldown
	else:
		velocity.x = move_toward(velocity.x, 0.0, move_speed)
		velocity.z = move_toward(velocity.z, 0.0, move_speed)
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
