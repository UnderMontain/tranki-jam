extends Node

var _input_hanlders: Array[InputHandler]

func _unhandled_input(event: InputEvent) -> void:
	if _input_hanlders.is_empty():
		return
	
	var controller = _input_hanlders.back()
	controller.handler_input(event)

func push_handler(inputhandler: InputHandler):
	_input_hanlders.push_back(inputhandler)

func pop_handler(inputhandler: InputHandler):
	if _input_hanlders.back() == inputhandler:
		_input_hanlders.pop_back()
