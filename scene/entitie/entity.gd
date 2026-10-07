extends Node2D
class_name Entity

const ARROW = preload("uid://pncwcfb4cuje")
const SPAWN_VFX = preload("uid://dgxs380lidou2")

@onready var sprite_2d: Sprite2D = $Sprite2D
var data: EnemyData
var area_movement: Circle
@onready var hover_area: Area2D = $Area2D

var tween_idle_state: Tween
var tween_movement_state: Tween
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sprite_2d.texture = data.texture
	hover_area.mouse_entered.connect(_on_hover_enter)
	hover_area.mouse_exited.connect(GameManager.hide_info)
	idle_state()
	hops()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_hover_enter() -> void:
	GameManager.show_info(data.get_info())

func _exit_tree() -> void:
	GameManager.hide_info()

func _spawn_dust(pos: Vector2) -> void:
	var p := SPAWN_VFX.instantiate() as GPUParticles2D
	GameManager.level.add_child(p)
	p.global_position = pos
	p.z_index = 10                    # para que quede sobre las celdas
	p.one_shot = true
	p.emitting = true
	p.finished.connect(p.queue_free)  # se borra solo al terminar

func idle_state():
	
	var target = area_movement.get_random_point()
	tween_idle_state = create_tween()
	tween_idle_state.tween_property(self, "global_position", target, randf_range(2,3.5))
	tween_idle_state.tween_callback(idle_state)

func hops():
	var tween_hops = create_tween().set_loops()
	tween_hops.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween_hops.tween_property(self, "global_rotation_degrees", 15.0, 0.3)
	tween_hops.tween_property(self, "global_rotation_degrees", -15.0, 0.3)

func stop_idle_state():
	if tween_idle_state: tween_idle_state.kill()

#Coroutine
func move_to_next_cell(cell: Cell):
	area_movement = cell.enemy_circle
	if tween_idle_state: tween_idle_state.kill()

	# 1) polvo donde estaba y se oculta
	_spawn_dust(global_position)
	visible = false
	await get_tree().create_timer(0.15).timeout

	# 2) teletransporte
	global_position = area_movement.get_random_point()

	# 3) polvo donde aparece y pop-in
	_spawn_dust(global_position)
	visible = true
	await get_tree().create_timer(1.3).timeout
	idle_state()

func recive_hit():
	if !data.is_alive:
		queue_free() 

func attack(struct: Slot):
	var proyectil: Node2D = ARROW.instantiate()
	var altura_arco := 15.0
	var duracion := .4
	
	get_tree().current_scene.add_child(proyectil)
	proyectil.global_position = global_position

	# Punto de control: a mitad de camino y más arriba
	var control := (global_position + struct.global_position) / 2.0 + Vector2(0, -altura_arco)

	var tween := create_tween()
	tween.tween_method(
		func(t: float) -> void:
			var pos_anterior := proyectil.global_position
			var pos := global_position.lerp(control, t).lerp(control.lerp(struct.global_position, t), t)
			proyectil.global_position = pos
			# Rotar la flecha hacia donde se mueve
			if pos != pos_anterior:
				proyectil.rotation = (pos - pos_anterior).angle(),
				0.0, 1.0, duracion
	)
	await tween.finished
	#struct.recive_hit()
	proyectil.queue_free()
	
	pass
