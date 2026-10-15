extends Resource
class_name SlotObjectData

@export var id: String
@export var name: String
@export var can_attack: bool = false
@export var can_generate_resource: bool = false
@export var resource_generate: ResourceCount
@export var texture_view: Texture2D
@export var hp_max: int:
	set(value):
		hp_max = value
		hp = value
@export var damage_base: int:
	set(value):
		damage_base = value
		damage = value
@export var resource_cost: ResourceCount

@export_group("Mejora")
@export var level: int = 1

@export var is_upgrade: bool = false
@export var upgrade_target_id: String = ""
@export var upgrade_to_level: int = 2

func can_receive(up: SlotObjectData) -> bool:
	return (can_attack or can_generate_resource) \
		and up.is_upgrade \
		and up.upgrade_target_id == id \
		and up.upgrade_to_level == level + 1

func apply_upgrade(up: SlotObjectData) -> void:
	level = up.upgrade_to_level
	if up.texture_view:
		texture_view = up.texture_view
	hp_max = up.hp_max            # el setter cura al máximo
	damage_base = up.damage_base
	if can_generate_resource and up.resource_generate:
		resource_generate = up.resource_generate.duplicate()
	emit_changed()

func get_info(for_shop := false) -> Dictionary:
	var info := {"title": name.capitalize()}
	if can_attack:
		info["damage"] = damage_base if for_shop else damage
	if for_shop:
		info["hp"] = "%d" % hp_max
		if resource_cost:
			info["cost"] = "Wood %d  Stone %d Wheat %d " % [resource_cost.wood, resource_cost.stone, resource_cost.wheat]
	else:
		info["hp"] = "%d / %d" % [hp, hp_max]
		info["level"] = level
	return info

## Variables de cambios en ejecucion
var hp: int
var damage: int
@export var is_alive: bool = true

func _init() -> void:
	hp = hp_max
	damage = damage_base

func get_damage(dmg: int) -> void:
	hp = maxi(hp - dmg, 0)
	if hp <= 0:
		is_alive = false

func get_repair_cost() -> ResourceCount:
	var missing_pct := float(hp_max - hp) / hp_max
	var cost := ResourceCount.new()
	if resource_cost:
		cost.wood = maxi(1, roundi(resource_cost.wood * missing_pct))
		cost.stone = maxi(1, roundi(resource_cost.stone * missing_pct))
		cost.wheat = maxi(1, roundi(resource_cost.wheat * missing_pct))
	return cost

func heal(amount: int) -> void:
	hp = min(hp + amount, hp_max)
	if hp > 0:
		is_alive = true
	emit_changed()
