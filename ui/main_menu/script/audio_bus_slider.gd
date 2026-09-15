extends HSlider

@export var name_bus: StringName = &"Master"

var bus_index: int

func _ready() -> void:
	drag_ended.connect(_on_change_slider)
	bus_index = AudioServer.get_bus_index(name_bus)
	value = AudioServer.get_bus_volume_linear(bus_index)

func _on_change_slider(_value_changed:bool):
	if _value_changed:
		AudioServer.set_bus_volume_linear(bus_index,value)
