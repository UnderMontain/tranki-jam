extends Resource
class_name SlotData

signal change(current_object)

var texture_empty: Texture2D
@export var current_object: SlotObjectData = null

func _setup(_object: SlotObjectData=null):
	current_object = _object
	change.emit()
