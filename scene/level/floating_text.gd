extends Node2D


func show_text(txt: String, color := Color.WHITE) -> void:
	$Label.text = txt
	$Label.modulate = color
	var t := create_tween().set_parallel(true)
	t.tween_property(self, "position:y", position.y - 10, 1.0).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "modulate:a", 0.0, 0.5).set_delay(0.5)
	await t.finished
	queue_free()
