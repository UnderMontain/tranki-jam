extends RefCounted
class_name Controller


var move_axis: float = 0.0
var wants_jump: bool = false
var wants_attack: bool = false
var wants_block: bool = false

func consume_jump() -> void:
	wants_jump = false
func consume_attack() -> void:
	wants_attack = false
