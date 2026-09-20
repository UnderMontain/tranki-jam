extends Area2D
class_name Cell

@export var cell_data: CellData
@export var slots: Array[Slot]

@onready var polygon_2d: Polygon2D = $Polygon2D

func _ready() -> void:
	cell_data = CellData.new()
	
	var count_slot: int = 0
	for slot in cell_data.slots_data:
		slots[count_slot].setup(slot)
		count_slot += 1
	
	cell_data.update_terrain.connect(update_terrain)

func update_terrain():
	polygon_2d.texture = cell_data.terrain.texture_base
