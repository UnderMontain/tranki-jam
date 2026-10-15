extends Node2D
class_name Level

const RESOURCE_COLORS := {
	"wood": Color("ffc384ff"),
	"stone": Color("b0b7c3"),
	"wheat": Color("87a889ff"),
}

@export var terrains: Array[TerrainData]

@onready var cells_parent: Node2D = $Cells
@onready var internal_path: Path2D = $Cells/Path2D
@export var cells: Array[Cell]
var current_cell: Cell
const ZOOM_CELL := Vector2(2.5, 2.5)
const ZOOM_MAP := Vector2(1.1, 1.1)
var camera_tween: Tween

@export var camera: Camera2D

@export var icon_destroy: Texture2D
@export var icon_upgrade: Texture2D
@export var icon_repair: Texture2D

@onready var next_wave_circle: Circle = $NextWave

var next_wave_enemies: Array[EnemyData]
var next_wave_targets: Dictionary[EnemyData, int]
var data_entitys: Dictionary[EnemyData,Entity]

@onready var path_2d: Path2D = $Cells/Path2D
@onready var line_2d: Line2D = $Cells/Path2D/Line2D
@onready var projectile_layer: Node2D = $ProjectileLayer


const ENTITY = preload("res://scene/entitie/entity.tscn")
const DEVIL = preload("res://data/enemy/devil.tres")
const FLOATING_TEXT = preload("uid://fjdq6l6n7v5s")

@onready var camera_2d: Camera2D = $Camera2D


func _ready() -> void:
	GameManager.level = self
	GameManager.total_cells = cells.size() 
	ProjectileManager.set_parent(projectile_layer)
	
	line_2d.points = path_2d.curve.tessellate(10,3)
	
	for i in cells.size():
		cells[i].cell_data.change_terrain(terrains[i])
		
		init_slots(cells[i].cell_data)
	
	setup_current_cell(cells[0])
	

	for cell in cells:
		var angle := cell.rotation - PI/2
		cell.position = Vector2(cos(angle), sin(angle)) * 300.0
	
	GameManager.start_game()

func play_intro() -> void:
	await _cells_radial_enter()
	await rotated_cell(8)
	await get_tree().create_timer(.3).timeout
	internal_path.visible = true
	await _camera_punch()

func _cells_radial_enter() -> void:
	var tweens: Array[Tween] = []
	for i in cells.size():
		var cell := cells[i]
		
		var tween := create_tween()
		tween.tween_interval(i * 0.15)
		tween.tween_property(cell, "position", Vector2.ZERO, 0.8) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT_IN)
		tweens.append(tween)
	
	for t in tweens:
		await t.finished

func _camera_punch() -> void:
	var punch := create_tween()
	punch.tween_property(camera, "zoom", Vector2(1.15, 1.15), 0.15) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	punch.tween_property(camera, "zoom", Vector2(1.0, 1.0), 0.2) \
		.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	await punch.finished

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

func init_slots(cell_data: CellData) -> void:
	var candidates: Array[SlotData] = cell_data.slots_data.slice(0, 3)
	candidates.shuffle()
	if candidates.is_empty() or not cell_data.terrain:
		return
	var object: SlotObjectData = cell_data.terrain.base_slot_object.duplicate(true)
	if object:
		candidates[0].setup(object)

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
					current_cell.close_slot_options()
					var item: SlotObjectData = inv.erase_item(s)
					slot.data.setup(item.duplicate(true))
					, s, s.texture_view, s.get_info(true)))
	else:
		options.append(OptionBubble.new(func():
			_destroy_structure(slot)
			, null, icon_destroy, {"title": "Destroy", "desc": "Remove the structure permanently"}))

		var upgrades := inv.get_upgrades_for(obj)
		if upgrades:
			options.append(OptionBubble.new(func():
				current_cell.close_slot_options()
				_show_upgrade_options(slot)
				, null, icon_upgrade, {"title": "Upgrade", "desc": "View available upgrades"}))

		if obj.hp < obj.hp_max:
			var cost := obj.get_repair_cost()
			options.append(OptionBubble.new(func():
				_repair_structure(slot, cost)
				, null, icon_repair, {
					"title": "Repair",
					"cost": "Wood %d  Stone %d  Wheat %d" % [cost.wood, cost.stone, cost.wheat]
				}))
	
	if !options.is_empty():
		slot.show_options(options)

func _destroy_structure(slot: Slot) -> void:
	current_cell.close_slot_options()
	# F04: animación de destrucción
	slot.data.setup(null)

func _show_upgrade_options(slot: Slot) -> void:
	var inv := GameManager.current_inventory
	var obj := slot.data.current_object
	var options: Array[OptionBubble] = []
	for up in inv.get_upgrades_for(obj):
		options.append(OptionBubble.new(func():
			current_cell.close_slot_options()
			inv.erase_item(up)
			obj.apply_upgrade(up)
			, up, up.texture_view, up.get_info(true)))
	if !options.is_empty():
		slot.show_options(options)

func _repair_structure(slot: Slot, cost: ResourceCount) -> void:
	var res := GameManager.resource_player
	if res.wood >= cost.wood and res.stone >= cost.stone and res.wheat >= cost.wheat:
		res.wood -= cost.wood
		res.stone -= cost.stone
		res.wheat -= cost.wheat
		GameManager.update_resource.emit()
		var obj := slot.data.current_object
		obj.heal(obj.hp_max - obj.hp)
	current_cell.close_slot_options()



func add_new_enemy_to_spawner(enemy_data:EnemyData,index:int):
	var enemy: Entity = ENTITY.instantiate()
	enemy.data = enemy_data
	next_wave_enemies.append(enemy_data)
	next_wave_targets[enemy_data] = index 
	data_entitys[enemy_data] = enemy
	data_entitys[enemy_data].area_movement = next_wave_circle
	next_wave_circle.add_child(data_entitys[enemy_data])
	cells[index].set_target_next_wave(true)

func move_spawners_enemies_to_cell():
	for c in cells:
		c.set_target_next_wave(false)
	
	var moving: Array[EnemyData] = next_wave_enemies.duplicate()
	var targets := next_wave_targets.duplicate()
	next_wave_enemies.clear()
	next_wave_targets.clear()

	
	var tasks: Array[Callable] = []
	for enemy_data in moving:
		var cell: Cell = cells[targets[enemy_data]]
		cell.cell_data.enemies.append(enemy_data)
		var enemy_view := data_entitys[enemy_data] as Entity
		tasks.append(func(): await cell.add_enemy(enemy_view))

	await Awaiter.wait_all(tasks)

func add_enemy_to_cell(target_cell: Cell, enemies_data: Array[EnemyData]):
	var tasks: Array[Callable] = []
	
	for enemy_data in enemies_data:
		target_cell.cell_data.enemies.append(enemy_data)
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
		if cells[i].cell_data.enemies.is_empty():
			continue
		has_enemies = true
		rearrangement[(i + 1) % cells.size()] = cells[i].cell_data.enemies

	if not has_enemies:
		return

	# 2) reasignar y animar el movimiento
	var tasks: Array[Callable] = []
	for i in cells.size():
		if rearrangement[i].is_empty():
			cells[i].cell_data.enemies = []
			continue

		cells[i].cell_data.enemies = rearrangement[i]
		for entity_data in rearrangement[i]:
			var enemy_view := data_entitys.get(entity_data) as Entity
			if enemy_view == null:
				continue   # la entidad ya se liberó: no intentar moverla
			tasks.append(func(): await cells[i].add_enemy(enemy_view))

	await Awaiter.wait_all(tasks)

## Anima una ronda de combate en dos fases:
##   1) FASE PARALELA  -> solo anima los ataques (Awaiter).
##   2) FASE SECUENCIAL -> aplica las muertes RECIÉN cuando terminaron todas las animaciones
func animated_combat(result: Array[Dictionary]):
	if result.is_empty():
		return

	var tasks: Array[Callable] = []
	var death_cells: Array[Cell] = []
	var death_entries: Array[Dictionary] = []

	for r in result:
		var cell := _find_cell(r.get("cell") as CellData)
		if cell == null:
			continue

		if r.get("attacker") is EnemyData:
			# ataca el enemigo -> la víctima es la estructura (target)
			var entity_view := data_entitys.get(r.get("attacker")) as Entity
			var slot_view := cell.get_slot_view(r.get("target") as SlotObjectData)
			if entity_view == null or slot_view == null:
				continue
			tasks.append(func(): await entity_view.attack(slot_view))

		elif r.get("attacker") is SlotObjectData:
			# ataca la estructura -> la víctima es el enemigo (target)
			var entity_view := data_entitys.get(r.get("target")) as Entity
			var slot_view := cell.get_slot_view(r.get("attacker") as SlotObjectData)
			if entity_view == null or slot_view == null:
				continue
			tasks.append(func(): await slot_view.attack(entity_view))

		# la key "alive" de la entrada nos dice si alguien murió en este golpe
		if r.get("alive") == false:
			death_cells.append(cell)
			death_entries.append(r)

	await Awaiter.wait_all(tasks)

	# --- fase 2: muertes en secuencial, sin animaciones en curso ---
	for i in death_entries.size():
		_apply_combat_death(death_cells[i], death_entries[i])

	await get_tree().create_timer(0.5).timeout

func _find_cell(cell_data: CellData) -> Cell:
	for c in cells:
		if c.cell_data == cell_data:
			return c
	return null

func _apply_combat_death(cell: Cell, r: Dictionary) -> void:
	if r.get("attacker") is EnemyData:
		# murió la estructura: limpiarla de su slot (vista)
		var slot_view := cell.get_slot_view(r.get("target") as SlotObjectData)
		if slot_view:
			slot_view.receive_hit()
	else:
		# murió el enemigo: sacarlo de los datos y liberar su entidad
		var enemy_data := r.get("target") as EnemyData
		var entity_view := data_entitys.get(enemy_data) as Entity
		data_entitys.erase(enemy_data)
		cell.cell_data.erase_enemy(enemy_data)
		if entity_view:
			entity_view.receive_hit()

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

func rotated_cell(step: int = 1) -> void:
	current_cell.close_slot_options()
	for enemy in data_entitys.values():
		enemy.stop_idle_state()

	var total_angle := (TAU / cells.size()) * step
	var target := cells_parent.rotation - total_angle
	var overshoot := deg_to_rad(4.0 * step)

	var tween := create_tween()

	# Arrastre pesado hacia target - overshoot, luego rebote elástico
	tween.tween_property(cells_parent, "rotation", target - overshoot, 0.75)\
		.set_trans(Tween.TRANS_QUINT).set_ease(Tween.EASE_IN)

	tween.tween_property(cells_parent, "rotation", target, 0.15)\
		.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)

	await tween.finished
	for enemy in data_entitys.values():
		enemy.idle_state()
