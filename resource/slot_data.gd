extends Resource
class_name SlotData

signal change(current_object)

enum Type {
	RESOURCE,
	DEFENSE
	}

var type: Type = Type.DEFENSE
const texture_empty = preload("uid://b0nktt1m456k0")
var current_object: SlotObjectData = null

func setup(_object: SlotObjectData=null):
	current_object = _object
	change.emit()

func accepts(obj: SlotObjectData) -> bool:
	match type:
		Type.RESOURCE:
			return obj.can_generate_resource
		Type.DEFENSE:
			return obj.can_attack
	return false
