extends Node
class_name Main

@export var scene_container: Node
@onready var panel: Panel = $CanvasLayer/Panel

func _ready() -> void:
	SceneManager.fade_panel = panel
	SceneManager.scene_container = scene_container
	SceneManager.change_scene("res://ui/main_menu/main_menu.tscn")
