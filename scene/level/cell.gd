extends Area2D
class_name Cell

@export var cell_data: CellData
@export var slots: Array[Slot]

@onready var enemy_circle: Circle = $Circle
@onready var polygon_2d: Polygon2D = $Polygon2D
@onready var center_cell: Marker2D = $Marker2D
@onready var enemy_container: Node2D = $EnemyContainer

func _ready() -> void:
	cell_data = CellData.new()
	
	var count_slot: int = 0
	for slot in cell_data.slots_data:
		slots[count_slot].setup(slot)
		count_slot += 1
	
	cell_data.update_terrain.connect(update_terrain)
	input_event.connect(_on_click_cell)

func update_terrain():
	polygon_2d.texture = cell_data.terrain.texture_base
	polygon_2d.texture_scale = Vector2(7,7)

func add_enemy(enemy_view:Entity):
	enemy_view.reparent(enemy_container,true)
	enemy_view.global_rotation = 0.0
	await enemy_view.move_to_next_cell(self)
	

func _on_click_cell(viewport, event: InputEvent,shape_ind:int):
	if event is InputEventMouseButton and event.is_pressed():
		GameManager.select_cell(self)
	
