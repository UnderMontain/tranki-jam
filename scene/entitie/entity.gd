extends Node2D
class_name Entity

@onready var sprite_2d: Sprite2D = $Sprite2D
var data: EnemyData
var area_movement: Circle

var tween: Tween

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	sprite_2d.texture = data.texture
	idle_state()
	hops()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func idle_state():
	var target = area_movement.get_random_point()
	tween = create_tween()
	tween.tween_property(self, "global_position", target, randf_range(2,3.5))
	tween.tween_callback(idle_state)

func hops():
	var tween_hops = create_tween().set_loops()
	tween_hops.set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	tween_hops.tween_property(self, "rotation_degrees", 15.0, 0.3)
	tween_hops.tween_property(self, "rotation_degrees", -15.0, 0.3)


func move_to_next_cell(cell: Cell):
	area_movement = cell.enemy_circle
	tween.kill()
	tween = create_tween()
	tween.tween_property(self, "global_position", area_movement.get_random_point(), randf_range(2,3.5))
	tween.kill()
	idle_state()
