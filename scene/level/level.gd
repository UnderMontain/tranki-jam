extends Node2D
class_name Level

@export var terrains: Array[TerrainData]

@export var cells: Array[Cell]
@export var camera: Camera2D

@onready var next_wave_circle: Circle = $NextWave
@onready var next_wave_enemys: Array[Entity]
@onready var entitis_container: Node2D = $Entitis
var data_entitys: Dictionary[EnemyData,Entity]

const ENTITY = preload("res://scene/entitie/entity.tscn")
const DEVIL = preload("res://data/enemy/devil.tres")

@onready var camera_2d: Camera2D = $Camera2D


func _ready() -> void:
	GameManager.level = self
	for c in 2:
		for i in cells.size():
			cells[i].cell_data.change_terrain(terrains[i])
			
			var rand = 6#randf_range(0,2)
			var slots: Array = cells[i].cell_data.slots_data.duplicate()
			slots.shuffle()
			for count in rand:
				var object = terrains[i].base_slot_object.duplicate(true)
				slots.pop_front().setup(object)
			
			var enemy: Entity = ENTITY.instantiate()
			var enemy_data = DEVIL.duplicate(true)
			cells[i].cell_data.enemys.append(enemy_data)
			enemy.data = enemy_data
			enemy.area_movement = cells[i].enemy_circle
			data_entitys[enemy_data] = enemy
			entitis_container.add_child(enemy)
		
	var timer := Timer.new()
	add_child(timer)
	timer.start(4.0)
	timer.timeout.connect(move_enemy_next_cell)

func move_enemy_next_cell():
	var rearrangement_enemys: Array[Array] = []
	rearrangement_enemys.resize(cells.size())
	
	for i in cells.size():
		if not cells[i].cell_data.enemys.is_empty():
				rearrangement_enemys[(i+1) % cells.size()] = cells[i].cell_data.enemys
	if next_wave_circle:
		rearrangement_enemys[1].append_array(next_wave_enemys)
	
	for i in cells.size():
		if rearrangement_enemys[i].is_empty():
			cells[i].cell_data.enemys = []
			continue
		
		cells[i].cell_data.enemys = rearrangement_enemys[i]
		for entity_data in rearrangement_enemys[i]:
			var enemy = data_entitys[entity_data]
			enemy.move_to_next_cell(cells[i])

func move_camera_to(cell_to_move: Cell):
	var left_position = get_viewport_rect().size.x / 6.0
	camera.zoom = Vector2(2.7,2.7)
	camera.global_position = cell_to_move.center_cell.global_position

func reset_camera():
	camera.global_position = Vector2(0,0)
	camera.zoom = Vector2(1,1)
