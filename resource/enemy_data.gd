extends Resource
class_name EnemyData

@export var hp_max: int:
	set(value):
		hp_max = value
		hp = value
@export var damage_base: int:
	set(value):
		damage_base = value
		damage = value
@export var texture : Texture2D

var hp: int
var damage: int
var is_alive = true

func _init() -> void:
	hp = hp_max
	damage = damage_base

func get_damage(dmg: int):
	hp -= dmg
	if hp <= 0: is_alive = false
	print("hitme")

func get_info() -> Dictionary:
	return {"title": "Enemigo", "hp": "%d / %d" % [hp, hp_max], "damage": damage}
