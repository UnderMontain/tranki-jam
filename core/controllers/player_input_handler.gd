extends InputHandler
class_name PlayerInputHandler

func handler_input(_event: InputEvent):
	if _event.is_action_pressed("back"):
		GameManager.set_paused(true)
