extends RefCounted
class_name OptionBubble

var icon: Texture2D
var data: SlotObjectData = null
var action: Callable

func _init(_action: Callable, _data: SlotObjectData = null, _icon: Texture2D = null) -> void:
	icon = _data.texture_view
	action = _action
	data = _data
	
