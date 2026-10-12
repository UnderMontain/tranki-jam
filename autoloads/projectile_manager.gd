extends Node

const ARROW = preload("uid://pncwcfb4cuje")

var parent: Node2D = null

func set_parent(p: Node2D) -> void:
	parent = p

func shoot(from: Node2D, to: Node2D, arc_height := 15.0, duration := 0.4) -> void:
	if parent == null:
		push_error("ProjectileManager: parent no seteado (llamar set_parent desde Level._ready)")
		return

	var proyectil: Node2D = ARROW.instantiate()
	parent.add_child(proyectil)
	proyectil.global_position = from.global_position

	var control := (from.global_position + to.global_position) / 2.0 + Vector2(0, -arc_height)

	var tween := create_tween()
	tween.tween_method(
		func(t: float) -> void:
			if not is_instance_valid(to):
				tween.kill()
				return
			var pos_anterior := proyectil.global_position
			var pos := from.global_position.lerp(control, t).lerp(control.lerp(to.global_position, t), t)
			proyectil.global_position = pos
			if pos != pos_anterior:
				proyectil.rotation = (pos - pos_anterior).angle(),
		0.0, 1.0, duration
	)
	await tween.finished
	if is_instance_valid(proyectil):
		proyectil.queue_free()
