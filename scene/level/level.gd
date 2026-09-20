extends Node2D
class_name Level

@export var terrains: Array[TerrainData]

@export var cells: Array[Cell]
@export var camera: Camera2D

@onready var next_wave: Circle = $NextWave
@onready var entitis: Node2D = $Entitis

const ENTITY = preload("res://scene/entitie/entity.tscn")
const DEVIL = preload("res://data/enemy/devil.tres")


func _ready() -> void:
	for i in cells.size():
		cells[i].cell_data.change_terrain(terrains[i])
		
		var rand = randf_range(0,2)
		var slots: Array = cells[i].cell_data.slots_data.duplicate()
		slots.shuffle()
		for count in rand:
			var object = terrains[i].base_slot_object.duplicate(true)
			slots.pop_front().setup(object)
		
		var enemy: Entity = ENTITY.instantiate()
		var enemy_data = DEVIL.duplicate(true)
		enemy.data = enemy_data
		enemy.area_movement = next_wave
		entitis.add_child(enemy)
