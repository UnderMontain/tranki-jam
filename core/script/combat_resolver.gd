extends RefCounted
class_name CombatResolver

func resolution(cell_data: CellData) -> Array[Dictionary] :
	#EnemyAttack
	var result:Array[Dictionary] = []
	if cell_data.enemies.is_empty():
		return result
	
	for enemy in cell_data.enemies:
			var target_struct = _find_struct_alive(cell_data)
			if not target_struct: continue
			
			target_struct.get_damage(enemy.damage)
			
			result.append({
				"attacker": enemy,
				"target": target_struct,
				"cell": cell_data,
				"damage": enemy.damage,
				"alive": target_struct.is_alive
			})
	
	for struct in cell_data.slots_data:
		if struct.current_object:
			if struct.current_object.can_attack:
				var enemy = _find_enemy_alive(cell_data)
				if not enemy: continue
				
				enemy.get_damage(struct.current_object.damage)
				
				result.append({
				"attacker": struct.current_object,
				"target": enemy,
				"cell": cell_data,
				"damage": struct.current_object.damage,
				"alive": enemy.is_alive
				})
	
	return result

func _find_struct_alive(cell: CellData) -> SlotObjectData:
	var fallback: SlotObjectData = null
	for slot in cell.slots_data:
		var obj := slot.current_object
		if !obj or !obj.is_alive:
			continue
		if slot.type == SlotData.Type.DEFENSE:
			return obj              # primera defensa viva, en orden del array
		if !fallback:
			fallback = obj          # primera de recursos viva, solo si no hay defensas
	return fallback

func _find_enemy_alive(cell: CellData)-> EnemyData:
	for enemy in cell.enemies:
		if enemy.is_alive:
			return enemy
	return null
