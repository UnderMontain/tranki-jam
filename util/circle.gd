@tool
extends Node2D
class_name Circle

@export var radius:= 100 :
	set(value):
		radius = value
		queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color(0.851, 0.784, 0.749, 1.0))
	draw_arc(Vector2.ZERO, radius, 0, TAU, 64, Color(0.976, 0.51, 0.518, 1.0), 2.0)

func get_random_point() -> Vector2:
	var angle:= randf() * TAU
	var distance: = sqrt((randf())) * radius
	
	return to_global(Vector2.from_angle(angle) * distance)
