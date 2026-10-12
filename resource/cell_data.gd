extends Resource
class_name CellData

signal update_terrain()

var terrain: TerrainData
var gathered := false
var slots_data: Array[SlotData]
var enemies: Array[EnemyData]

func _init() -> void:
	for i in range(6):
		var slot_data: SlotData = SlotData.new()
		if i <= 2: slot_data.type = SlotData.Type.RESOURCE #TODO por default es defence
		slots_data.append(slot_data)

func change_terrain(new_terrain: TerrainData):
	terrain = new_terrain
	update_terrain.emit()

func add_enemy(enemy:EnemyData):
	enemies.append(enemy)

func erase_enemy(enemy:EnemyData):
	enemies.erase(enemy)
