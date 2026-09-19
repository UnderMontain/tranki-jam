extends Area2D
class_name Cell

@export var cell_data: CellData
@export var slots: Array[Slot]
@onready var polygon_2d: Polygon2D = $Polygon2D

func _ready() -> void:
	var count_slot: int = 0
	for slot in cell_data.slots_data:
		slots[count_slot].setup(slot)
		count_slot += 1
