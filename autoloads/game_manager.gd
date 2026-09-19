extends Node

signal paused_changed(is_paused: bool)
var is_paused: bool = false

const LEVEL_PATH = "res://scene/level/level.tscn"

func set_paused(value: bool):
	if is_paused == value:
		return
	get_tree().paused = value
	paused_changed.emit(value)

func start_game():
	SceneManager.change_scene(LEVEL_PATH)
	
