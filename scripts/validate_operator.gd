extends SceneTree

func _initialize() -> void:
	call_deferred("_validate_operator_animations")

func _validate_operator_animations() -> void:
	var packed := load("res://assets/characters/generated/frontline_operator.glb") as PackedScene
	if packed == null:
		push_error("Falha: Godot não importou frontline_operator.glb como PackedScene.")
		quit(1)
		return
	var operator := packed.instantiate() as Node3D
	if operator == null:
		push_error("Falha: o GLB do operador não instanciou como Node3D.")
		quit(1)
		return
	var player := operator.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if player == null:
		push_error("Falha: AnimationPlayer não encontrado no operador PMC.")
		quit(1)
		return
	var required := [
		"Rifle idle (low ready)",
		"Rifle walk (aiming)",
		"Rifle run",
		"Rifle fire (full auto)",
		"Rifle reload",
		"Jump"
	]
	for clip in required:
		if not player.has_animation(clip):
			push_error("Animação ausente após importação: " + clip)
			quit(1)
			return
		player.play(clip)
		player.advance(0.25)
		if player.current_animation != clip:
			push_error("Falha ao iniciar animação: " + clip)
			quit(1)
			return
		print("PMC_ANIMATION_OK: ", clip)
	print("PMC_IMPORT_AND_ANIMATIONS_OK")
	quit(0)
