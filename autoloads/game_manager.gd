extends Node

signal update_resource()
signal paused_changed(is_paused: bool)
signal shop_opened()
signal shop_closed()
signal busy_changed(is_busy: bool)
signal update_count_loop(current_cell,vuelta)


signal enemy_count_changed(count: int, max_count: int)
signal info_requested(info: Dictionary)
signal info_cleared()

signal game_over()

signal defeat_feedback_requested   # GameManager → HUD: "reproducí animación de derrota"
signal defeat_feedback_finished    # HUD → GameManager: "terminé, mostrá panel"

var is_paused: bool = false

const LEVEL_PATH = "res://scene/level/level.tscn"
const MAIN_MENU = "res://ui/main_menu/main_menu.tscn"

var level: Level = null
var current_cell = 0
var total_celdas := 8
var vuelta := -1
var celda_objetivo := 1
const MAX_ENEMIES := 20
const START_WOOD := 10
const START_STONE := 5
const START_WHEAT := 5
var is_game_over := false

var combat_resolver: CombatResolver
var current_inventory: Inventory
var resource_player: ResourceCount
var busy: bool = false
const  TOWER = preload("uid://ckiglnogit70m")
const DEVIL = preload("uid://c4iewjc1pp66d")

func _ready() -> void:
	combat_resolver = CombatResolver.new()
	current_inventory = Inventory.new()
	resource_player = ResourceCount.new()
	defeat_feedback_finished.connect(on_defeat_feedback_finished)
	clear() 

func set_paused(value: bool):
	if is_paused == value:
		return
	is_paused = value
	get_tree().paused = value
	paused_changed.emit(value)

func show_info(info: Dictionary) -> void:
	info_requested.emit(info)

func hide_info() -> void:
	info_cleared.emit()

func _set_busy(value: bool) -> void:
	busy = value
	if value: hide_info()
	get_viewport().physics_object_picking = !value
	busy_changed.emit(value)

func load_level():
	clear()
	SceneManager.change_scene(LEVEL_PATH)

func clear() -> void:
	resource_player.wood = START_WOOD
	resource_player.stone = START_STONE
	resource_player.wheat = START_WHEAT
	current_inventory.clear()
	current_cell = 0
	vuelta = 0
	is_game_over = false
	level = null
	update_resource.emit() 

func is_level_valid() -> bool:
	return is_instance_valid(level)

func start_game():
	if not is_level_valid(): return
	_set_busy(true)
	await get_tree().process_frame   # deja que el HUD y las celdas terminen su _ready
	if not is_level_valid():         # la escena se fue mientras esperaba
		_set_busy(false)
		return

	_next_wave_init()        # wave inicial: 1 enemigo en el spawn, con su celda target
	await _advance_wave()    # lo mueve a la target y genera la siguente wave
	await level.focus_current_cell()
	
	_emit_enemy_count()
	_set_busy(false)
	update_count_loop.emit(current_cell+1,vuelta)
	print("Inicar")

func on_defeat_feedback_finished() -> void:
	game_over.emit()

func return_to_menu() -> void:
	SceneManager.change_scene(MAIN_MENU)
	level = null       # (T03) limpio la referencia: la escena se está liberando
	_set_busy(false)   # (T07) estado limpio: los inputs quedan libres recién al salir

func next_cell():
	if busy or not is_level_valid(): return
	_set_busy(true)
	level.show_whole_map() 
	await level.rotated_cell()
	await resolve_combat()
	if is_game_over:
		return
	
	current_cell = (current_cell + 1) % level.cells.size()
	level.setup_current_cell(level.cells[current_cell])
	if current_cell == 0:
		await next_loop()   # incrementa vuelta, NO emita acá
	
	# una sola emisión al final, con valores ya actualizados
	update_count_loop.emit(current_cell + 1, vuelta)
	_emit_enemy_count()   # refresca el contador: bajas + refuerzos, antes del await
	await level.focus_current_cell()
	_set_busy(false)


func resolve_combat():
	if not is_level_valid(): return
	var tasks: Array[Callable] = []
	for c in level.cells:
		var result: Array[Dictionary] = combat_resolver.resolution(c.cell_data)
		tasks.append(func(): await level.animated_combat(result))
	await Awaiter.wait_all(tasks)
	_check_defeat()

func count_enemies() -> int:
	if not is_level_valid(): return 0
	var total := 0
	for c in level.cells:
		for e in c.cell_data.enemys:
			if e.is_alive:
				total += 1
	return total

func _emit_enemy_count() -> int:
	var count := count_enemies()
	enemy_count_changed.emit(count, MAX_ENEMIES)
	return count

func _check_defeat() -> void:
	if count_enemies() >= MAX_ENEMIES:
		is_game_over = true
		defeat_feedback_requested.emit()

func next_loop():
	vuelta += 1
	await _advance_wave()

func _advance_wave() -> void:
	await level.move_spawners_enemys_to_cell()
	_next_wave_init()


func _next_wave_init() -> void:
	var enemies := _spawn_enemys(vuelta)
	var indices: Array = range(level.cells.size())
	indices.shuffle()

	for i in enemies.size():
		# reparte en celdas distintas; si hay más enemigos que celdas, vuelve a empezar
		if i > 0 and i % indices.size() == 0:
			indices.shuffle()
		level.add_new_enemy_to_spawner(enemies[i], indices[i % indices.size()])


func _spawn_enemys(n_vuelta: int) -> Array[EnemyData]:
	var lista: Array[EnemyData] = []
	var cantidad := (n_vuelta % 8) + 1  # escala como quieras
	for i in cantidad:
		lista.append(DEVIL.duplicate())
	return lista

func can_gather() -> bool:
	return is_level_valid() and !level.current_cell.cell_data.gathered

func gather_resource():
	if busy or !can_gather(): return
	_set_busy(true)
	level.current_cell.cell_data.gathered = true

	var resource := ResourceCount.new()
	var slots_gathering: Array[Slot] = []

	for s in level.current_cell.slots:
		var obj: SlotObjectData = s.data.current_object
		if !obj or !obj.can_generate_resource:
			continue
		resource.wood += obj.resource_generate.wood
		resource.stone += obj.resource_generate.stone
		resource.wheat += obj.resource_generate.wheat
		slots_gathering.append(s)

	await level.animated_gather(slots_gathering)

	resource_player.wood += resource.wood
	resource_player.stone += resource.stone
	resource_player.wheat += resource.wheat
	update_resource.emit()

	await resolve_combat()
	if is_game_over: return
	_set_busy(false)

func go_to_shop():
	if busy: return
	_set_busy(true)
	
	shop_opened.emit()

func exit_to_shop():
	_set_busy(false)
	shop_closed.emit()

func select_cell(_cell: Cell):
	if not is_level_valid(): return
	level.move_camera_to(_cell)

func _input(event: InputEvent) -> void:
	if not is_level_valid(): return
	if event is InputEventKey and event.keycode == KEY_Q and !event.echo:
		get_viewport().set_input_as_handled()   # evita que TAB cambie el foco de los botones
		if event.pressed:
			if !busy:
				level.show_whole_map()
		else:
			level.focus_current_cell()

func try_buy(object: SlotObjectData):
	if object.resource_cost.stone <= resource_player.stone and object.resource_cost.wood <= resource_player.wood and object.resource_cost.wheat <= resource_player.wheat:
		resource_player.stone -= object.resource_cost.stone
		resource_player.wood -= object.resource_cost.wood
		resource_player.wheat -= object.resource_cost.wheat
		current_inventory.add_new_item(object)
		update_resource.emit()
