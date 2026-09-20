extends Node2D
class_name Slot

@export var data :SlotData
@onready var sprite_2d: Sprite2D = $Sprite2D

func _ready() -> void:
	global_rotation = 0.0


func setup(_slot_data:SlotData):
	data = _slot_data
	if data.current_object:
		sprite_2d.texture = data.current_object.texture_view
	
	data.change.connect(update)

func update():
	sprite_2d.texture = data.current_object.texture_view
