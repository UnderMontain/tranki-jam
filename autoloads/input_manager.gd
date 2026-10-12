extends Node

var _input_handlers: Array[InputHandler]

func _unhandled_input(event: InputEvent) -> void:
	if _input_handlers.is_empty():
		return
	
	var controller = _input_handlers.back()
	controller.handle_input(event)

func push_handler(inputhandler: InputHandler):
	_input_handlers.push_back(inputhandler)

func pop_handler(inputhandler: InputHandler):
	if _input_handlers.back() == inputhandler:
		_input_handlers.pop_back()
