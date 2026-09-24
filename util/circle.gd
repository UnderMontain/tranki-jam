@tool
extends Node2D
class_name Circle

@export var radius:= 100 :
	set(value):
		radius = value
		queue_redraw()

func _draw() -> void:
	draw_circle(Vector2.ZERO, radius, Color(1,1,1,0.3))
	draw_arc(Vector2.ZERO, radius, 0, TAU, 64, Color.INDIAN_RED, 2.0)

func get_random_point() -> Vector2:
	var angle:= randf() * TAU
	var distance: = sqrt((randf())) * radius
	
	return to_global(Vector2.from_angle(angle) * distance)
