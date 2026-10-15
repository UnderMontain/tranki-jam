extends RefCounted
class_name OptionBubble

var icon: Texture2D
var data: SlotObjectData = null
var action: Callable
var tooltip_info: Dictionary = {}

func _init(_action: Callable, _data: SlotObjectData = null, _icon: Texture2D = null, _tooltip: Dictionary = {}) -> void:
	icon = _icon if _icon else (_data.texture_view if _data else null)
	action = _action
	data = _data
	tooltip_info = _tooltip
