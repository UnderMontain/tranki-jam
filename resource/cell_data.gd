extends Resource
class_name CellData

signal update_terrain()

var terrain: TerrainData

var slots_data: Array[SlotData]
var enemys: Array[EnemyData]

func _init() -> void:
	for i in range(6):
		var slot_data: SlotData = SlotData.new()
		slots_data.append(slot_data)

func change_terrain(new_terrain: TerrainData):
	terrain = new_terrain
	update_terrain.emit()

func add_enemy(enemy:EnemyData):
	enemys.append(enemy)
	enemy.changed
