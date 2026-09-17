extends Area2D

@onready var polygon: Polygon2D = $Polygon2D
@onready var collision: CollisionPolygon2D = $CollisionPolygon2D
@onready var slots_container: Node2D = $Slots

func setup(radius: float,inner_radius:float, start_angle: float, end_angle: float, num_slots: int, textura: Texture2D = null):
	var pts = _get_slice_points(radius,inner_radius, start_angle, end_angle)
	polygon.polygon = pts
	collision.polygon = pts
	if textura:
		polygon.texture = textura
	polygon.color = Color(randf(),randf(),randf())
	

func _get_slice_points(radius, inner_radius, start_angle, end_angle, segments := 16, offset := 16) -> PackedVector2Array:
	var pts = PackedVector2Array()

	var half_gap_inner = (offset / 2.0) / inner_radius
	var half_gap_outer = (offset / 2.0) / (radius)
	
	var outer_start = start_angle + half_gap_outer
	var outer_end = end_angle - half_gap_outer
	var inner_start = start_angle + half_gap_inner
	var inner_end = end_angle - half_gap_inner
	
	for i in range(segments + 1):
		var t = lerp(inner_start, inner_end, float(i) / segments)
		pts.append(Vector2(cos(t), sin(t)) * inner_radius)

	for i in range(segments, -1, - 1):
		var t = lerp(outer_start, outer_end, float(i) / segments)
		pts.append(Vector2(cos(t), sin(t)) * radius)
	
	return pts
