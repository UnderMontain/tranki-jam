extends Node

signal paused_changed(is_paused: bool)
var is_paused: bool = false

const LEVEL_PATH = "res://scene/level/level.tscn"
var level: Level = null

func set_paused(value: bool):
	if is_paused == value:
		return
	get_tree().paused = value
	paused_changed.emit(value)

func start_game():
	SceneManager.change_scene(LEVEL_PATH)
	

func select_cell(_cell: Cell):
	level.move_camera_to(_cell)

func _input(event: InputEvent) -> void:
	if event.is_action("ui_cancel"):
		level.reset_camera()
