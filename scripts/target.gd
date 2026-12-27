extends StaticBody3D

@export var health: int = 1

func _ready() -> void:
	add_to_group("targets")

func take_damage(amount: int) -> bool:
	if amount <= 0 or health <= 0:
		return false
	health = maxi(health - amount, 0)
	if health == 0:
		queue_free()
		return true
	return false
