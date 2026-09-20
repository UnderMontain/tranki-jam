extends Resource
class_name SlotData

signal change(current_object)

var texture_empty: Texture2D
var current_object: SlotObjectData = null

func setup(_object: SlotObjectData=null):
	current_object = _object
	change.emit()
