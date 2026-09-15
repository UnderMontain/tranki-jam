extends CanvasLayer
class_name MainMenu

@export var opcion_menu: Control
@export var music_volumen_slider: HSlider
@export var sfx_volumen_slider: HSlider
const DEFAULT_BUS_LAYOUT = preload("uid://bac5x2d05dil7")

func _on_start_pressed():
	GameManager.start_game()

func _on_option_pressed():
	opcion_menu.visible = !opcion_menu.visible

func _exit_game():
	get_tree().quit()
