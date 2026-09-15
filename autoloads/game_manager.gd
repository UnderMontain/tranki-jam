extends Node

signal paused_changed(is_paused: bool)
var is_paused: bool = false


func set_paused(value: bool):
	if is_paused == value:
		return
	get_tree().paused = value
	paused_changed.emit(value)
