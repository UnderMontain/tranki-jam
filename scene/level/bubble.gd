extends Area2D
class_name Bubble

@onready var icon: Sprite2D = $Image

signal on_clicked_option()

var option: OptionBubble

func setup(_option: OptionBubble):
	option = _option
	if option.icon: icon.texture = option.icon
	mouse_entered.connect(_on_mouse_entered) 
	mouse_exited.connect(_on_mouse_exited)

func _input_event(viewport: Viewport, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		option.action.call()
		on_clicked_option.emit()

func _on_mouse_entered() -> void:
	if option and option.tooltip_info:
		GameManager.show_info(option.tooltip_info)

func _on_mouse_exited() -> void:
	if option and option.tooltip_info:
		GameManager.hide_info()
