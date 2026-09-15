extends CanvasLayer
class_name HUDLayer

@export var pause_menu_handler: PauseMenuHandler
@onready var pause_menu: Control = $PauseMenu


func _ready() -> void:
	GameManager.paused_changed.connect(_toggle_pause_menu)

func _toggle_pause_menu(value: bool):
	if value: 
		pause_menu.show()
		InputManager.push_handler(pause_menu_handler)
	else: 
		pause_menu.hide()
		InputManager.pop_handler(pause_menu_handler)
