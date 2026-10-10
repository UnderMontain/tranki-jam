extends RefCounted
class_name Inventory

signal inventory_changed()

var structures: Array[SlotObjectData]
var upgrades: Array[SlotObjectData]

func get_structures() -> Array[SlotObjectData]:
	var result: Array[SlotObjectData] = []
	for s in structures:
		if !s.is_upgrade:
			result.append(s)
	return result

func get_upgrades_for(obj: SlotObjectData) -> Array[SlotObjectData]:
	var result: Array[SlotObjectData] = []
	for item in upgrades:
		if obj.can_receive(item) and not result.any(func(r): return r.id == item.id):
			result.append(item)
	return result

func add_new_item(item: SlotObjectData) -> void:
	if item.is_upgrade:
		upgrades.append(item)
	else:
		structures.append(item)
	inventory_changed.emit()

func erase_item(item: SlotObjectData) -> SlotObjectData:
	if item.is_upgrade:
		upgrades.erase(item)
	else:
		structures.erase(item)
	inventory_changed.emit()
	return item

func clear() -> void:
	structures.clear()
	upgrades.clear()
	inventory_changed.emit()

# útil para la UI: cuántos hay de cada id
func get_counts() -> Dictionary:
	var counts := {}
	for item in structures + upgrades:
		counts[item.id] = counts.get(item.id, 0) + 1
	return counts
