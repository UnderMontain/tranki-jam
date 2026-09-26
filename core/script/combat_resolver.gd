extends RefCounted
class_name CombatResolver

func resolution(cell_data: CellData) -> Array[Dictionary] :
	#EnemyAttack
	var result:Array[Dictionary] = [{}]
	
	for enemy in cell_data.enemys:
			var target_struct = _find_struct_alive(cell_data)
			if not target_struct: continue
			
			target_struct.get_damage(enemy.damage)
			
			result.append({
				"attacker": enemy,
				"target": target_struct,
				"damage": enemy.damage,
				"alive": target_struct.is_alive
			})
	
	return result

func _find_struct_alive(cell: CellData) -> SlotObjectData:
	for struct in cell.slots_data:
		if not struct.current_object and struct.current_object.is_alive:
			continue
		
		return struct.current_object
	
	return null
