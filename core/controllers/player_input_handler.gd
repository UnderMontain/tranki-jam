extends InputHandler
class_name PlayerInputHandler

func handle_input(_event: InputEvent):
	if _event.is_action_pressed("back"):
		GameManager.set_paused(true)
