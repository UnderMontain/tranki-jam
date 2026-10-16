extends Node2D
class_name Entity

const SPAWN_VFX = preload("uid://dgxs380lidou2")

@onready var sprite_2d: Sprite2D = $Sprite2D
var data: EnemyData
var area_movement: Circle
@onready var hover_area: Area2D = $Area2D

var tween_idle_state: Tween
var tween_movement_state: Tween

@export var scale_px := 4.0     # tamaño de tus unidades en píxeles
@export var max_angle := 15.0    # inclinación en grados
@export var hop_time := 0.36   
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sprite_2d.texture = data.texture
	hover_area.mouse_entered.connect(_on_hover_enter)
	hover_area.mouse_exited.connect(GameManager.hide_info)
	idle_state()
	hops()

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
	if tween_idle_state: tween_idle_state.kill()
	var target = area_movement.get_random_point()
	tween_idle_state = create_tween()
	tween_idle_state.tween_property(self, "global_position", target, randf_range(2,3.5))
	tween_idle_state.tween_callback(idle_state)

func hops():
	var tween_hops = create_tween().set_loops()
	tween_hops.tween_method(_hop, 0.0, TAU, hop_time * 2.0)

func _hop(phase: float):
	var x := 0.1 * cos(phase)
	var y := absf(sin(phase))
	sprite_2d.position = Vector2(x, -y) * scale_px
	self.global_rotation = deg_to_rad(max_angle) * cos(phase)
	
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

func receive_hit():
	if !data.is_alive:
		queue_free() 

func attack(struct: Slot) -> void:
	await ProjectileManager.shoot(self, struct)
