extends Node2D
class_name Level

const RESOURCE_COLORS := {
	"wood": Color("ffc384ff"),
	"stone": Color("b0b7c3"),
	"wheat": Color("87a889ff"),
}

@export var terrains: Array[TerrainData]

@onready var cells_parent: Node2D = $Cells
@export var cells: Array[Cell]
var current_cell: Cell
const ZOOM_CELL := Vector2(2.5, 2.5)
const ZOOM_MAP := Vector2(1.1, 1.1)
var camera_tween: Tween

@export var camera: Camera2D

@onready var next_wave_circle: Circle = $NextWave

var next_wave_enemys: Array[EnemyData]
var next_wave_targets: Dictionary[EnemyData, int]
var data_entitys: Dictionary[EnemyData,Entity]

@onready var path_2d: Path2D = $Cells/Path2D
@onready var line_2d: Line2D = $Cells/Path2D/Line2D


const ENTITY = preload("res://scene/entitie/entity.tscn")
const DEVIL = preload("res://data/enemy/devil.tres")
const FLOATING_TEXT = preload("uid://fjdq6l6n7v5s")

@onready var camera_2d: Camera2D = $Camera2D


func _ready() -> void:
	GameManager.level = self
	
	line_2d.points = path_2d.curve.tessellate(10,3)
	
	for i in cells.size():
		cells[i].cell_data.change_terrain(terrains[i])
		
		init_slots(cells[i].cell_data)
	
	setup_current_cell(cells[0])
	
	GameManager.start_game()

func focus_current_cell() -> void:
	await _tween_camera(current_cell.center_cell.global_position, ZOOM_CELL)

func show_whole_map() -> void:
	await _tween_camera(Vector2.ZERO, ZOOM_MAP)

func _tween_camera(pos: Vector2, zoom: Vector2, duration := 0.4) -> void:
	if camera_tween: camera_tween.kill()
	camera_tween = create_tween().set_parallel(true)\
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	camera_tween.tween_property(camera, "global_position", pos, duration)
	camera_tween.tween_property(camera, "zoom", zoom, duration)
	await camera_tween.finished

func init_slots(celldata: CellData):
	var rand = 1
	var slots: Array = celldata.slots_data.duplicate()
	slots = slots.slice(0,3)
	slots.shuffle()
	for count in rand:
		var object = celldata.terrain.base_slot_object.duplicate(true)
		slots.pop_front().setup(object)

func setup_current_cell(cell: Cell):
	if current_cell:
		current_cell.set_click_detection_slots(false)
		if current_cell.on_clicked_slot.is_connected(clicked_slot):
			current_cell.on_clicked_slot.disconnect(clicked_slot)
			
	current_cell = cell
	current_cell.cell_data.gathered = false  
	current_cell.set_click_detection_slots(true)
	current_cell.on_clicked_slot.connect(clicked_slot)

func clicked_slot(slot: Slot):
	var inv := GameManager.current_inventory
	var obj: SlotObjectData = slot.data.current_object
	var options: Array[OptionBubble]
	
	if !obj:
		var structures = inv.get_structures()
		if structures:
			for s in structures:
				if !slot.data.accepts(s):
					continue
				
				options.append(OptionBubble.new(func():
					print("contruyendo algo")
					current_cell.close_slot_options()
					var item: SlotObjectData = inv.erase_item(s)
					slot.data.setup(item.duplicate(true))
					, s))
			
			
	else:
		for up in inv.get_upgrades_for(obj):
			options.append(OptionBubble.new(func():
				current_cell.close_slot_options()
				inv.erase_item(up)
				obj.apply_upgrade(up)
				, up))
	
	if !options.is_empty():
		slot.show_options(options)



func add_new_enemy_to_spawner(enemy_data:EnemyData,index:int):
	var enemy: Entity = ENTITY.instantiate()
	enemy.data = enemy_data
	next_wave_enemys.append(enemy_data)
	next_wave_targets[enemy_data] = index 
	data_entitys[enemy_data] = enemy
	data_entitys[enemy_data].area_movement = next_wave_circle
	next_wave_circle.add_child(data_entitys[enemy_data])
	cells[index].set_target_next_wave(true)

func move_spawners_enemys_to_cell():
	for c in cells:
		c.set_target_next_wave(false)
	
	var moving: Array[EnemyData] = next_wave_enemys.duplicate()
	var targets := next_wave_targets.duplicate()
	next_wave_enemys.clear()
	next_wave_targets.clear()

	
	var tasks: Array[Callable] = []
	for enemy_data in moving:
		var cell: Cell = cells[targets[enemy_data]]
		cell.cell_data.enemys.append(enemy_data)
		var enemy_view := data_entitys[enemy_data] as Entity
		tasks.append(func(): await cell.add_enemy(enemy_view))

	await Awaiter.wait_all(tasks)

func add_enemy_to_cell(target_cell: Cell, enemys_data: Array[EnemyData]):
	var tasks: Array[Callable] = []
	
	for enemy_data in enemys_data:
		target_cell.cell_data.enemys.append(enemy_data)
		var enemy_view = data_entitys[enemy_data] as Entity
		tasks.append(func(): await target_cell.add_enemy(enemy_view))
		
	await Awaiter.wait_all(tasks)

func move_enemy_next_cell():
	## IMPORTANTE: todos los índices deben arrancar con un array vacío.
	var rearrangement: Array[Array] = []
	rearrangement.resize(cells.size())
	for i in cells.size():
		rearrangement[i] = []

	# 1) cada celda "empuja" sus enemigos a la siguiente (sentido horario)
	var has_enemies := false
	for i in cells.size():
		if cells[i].cell_data.enemys.is_empty():
			continue
		has_enemies = true
		rearrangement[(i + 1) % cells.size()] = cells[i].cell_data.enemys

	if not has_enemies:
		return

	# 2) reasignar y animar el movimiento
	var tasks: Array[Callable] = []
	for i in cells.size():
		if rearrangement[i].is_empty():
			cells[i].cell_data.enemys = []
			continue

		cells[i].cell_data.enemys = rearrangement[i]
		for entity_data in rearrangement[i]:
			var enemy_view := data_entitys.get(entity_data) as Entity
			if enemy_view == null:
				continue   # la entidad ya se liberó: no intentar moverla
			tasks.append(func(): await cells[i].add_enemy(enemy_view))

	await Awaiter.wait_all(tasks)

func animated_combat(result: Array[Dictionary]):
	if result.is_empty():
		print("resultado de combate nulo")
		return  
	
	print("Animando ataque")
	var tasks: Array[Callable] = []
	for r in result:
		if r.get("attacker") is EnemyData:
			var entity_view: = data_entitys.get(r.get("attacker")) as Entity
			var slot_data: = r.get("target") as SlotObjectData
			for c in cells:
				if c.cell_data == r.get("cell"):
					tasks.append(func(): 
						await entity_view.attack(c.get_slot_view(slot_data))
						if r.get("alive") == false:
							c.get_slot_view(slot_data).recive_hit()
						)
		
		if r.get("attacker") is SlotObjectData:
			var entity_view: = data_entitys.get(r.get("target")) as Entity
			var slot_data: = r.get("attacker") as SlotObjectData
			for c in cells:
				if c.cell_data == r.get("cell"):
					tasks.append(func():
						await c.get_slot_view(slot_data).attack(entity_view)
						if r.get("alive") == false:
							data_entitys.erase(r.get("target"))
							c.cell_data.erase_enemy(r.get("target"))
							entity_view.recive_hit()
						)
	await Awaiter.wait_all(tasks)
	await get_tree().create_timer(0.5).timeout

func animated_gather(slots_gathering: Array[Slot]) -> void:
	if slots_gathering.is_empty():
		return

	var tasks: Array[Callable] = []
	for i in slots_gathering.size():
		var slot := slots_gathering[i]
		tasks.append(func():
			await get_tree().create_timer(i * 0.15).timeout   # escalonado
			await _float_text(slot))
	await Awaiter.wait_all(tasks)

func _float_text(slot: Slot) -> void:
	var gen: ResourceCount = slot.data.current_object.resource_generate

	var kind := ""
	var value := 0
	if gen.wood > 0:
		kind = "wood"
		value = gen.wood
	elif gen.stone > 0:
		kind = "stone"
		value = gen.stone
	elif gen.wheat > 0:
		kind = "wheat"
		value = gen.wheat
	else:
		return

	var ft := FLOATING_TEXT.instantiate()
	add_child(ft)
	ft.global_position = slot.global_position + Vector2(0, -5)
	ft.show_text("+%d" % value, RESOURCE_COLORS[kind])

func move_camera_to(cell_to_move: Cell) -> void:
	_tween_camera(cell_to_move.center_cell.global_position, ZOOM_CELL)

func reset_camera():
	camera.global_position = Vector2(0,0)
	camera.zoom = Vector2(1.1,1.1)

func rotated_cell(step: int = 1) -> void:
	var origin_pos := cells_parent.position
	var origin_scale := cells_parent.scale
	current_cell.close_slot_options()
	for enemy in data_entitys.values():
		enemy.stop_idle_state()
		
	for s in step:
		var angle := TAU / cells.size()
		var target := cells_parent.rotation - angle
		## Golpe: punch de escala + sacudida corta
		#var impact := func() -> void:
			#var punch := create_tween()
			#punch.tween_property(cells_parent, "scale", origin_scale * 1.06, 0.04)
			#punch.tween_property(cells_parent, "scale", origin_scale, 0.25)\
				#.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		#
			#var shake := create_tween()
			#for i in 4:
				#shake.tween_property(cells_parent, "position",
					#origin_pos + Vector2(randf_range(-5, 5), randf_range(-5, 5)), 0.025)
			#shake.tween_property(cells_parent, "position", origin_pos, 0.03)

		var tween := create_tween()

		# 1. Arrastre pesado: arranca lento, acelera y se pasa un poco del destino
		tween.tween_property(cells_parent, "rotation", target - deg_to_rad(4), 0.75)\
			.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_IN)

		# 2. Golpe justo a máxima velocidad
		#tween.tween_callback(impact)

		tween.tween_property(cells_parent, "rotation", target, 0.20)\
			.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
		
		await tween.finished
	for enemy in data_entitys.values():
		enemy.idle_state()
