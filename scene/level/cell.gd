extends Area2D
class_name Cell

signal on_clicked_slot(slot: Slot)

var cell_data: CellData
@export var slots: Array[Slot]

@export_group("Grass")
@export var grass_size: Vector2 = Vector2(8, 12)
@export var grass_scale_range: Vector2 = Vector2(0.8, 1.25)
@export var grass_random_seed: bool = false
@export var noise_tex: NoiseTexture2D
@export var noise_offset: Vector2 = Vector2.ZERO
@export var color_1: Color
@export var color_2: Color
@export var color_3: Color
@export var grass_step: float = 12.0
var _points: Array[Vector2] = []
var _scales: Array[float] = []

@onready var multi_mesh_instance_2d: MultiMeshInstance2D = $MultiMeshInstance2D
@onready var enemy_circle: Circle = $Circle
@onready var polygon_2d: Polygon2D = $Polygon2D
@onready var center_cell: Marker2D = $Marker2D
@onready var enemy_container: Node2D = $EnemyContainer
@onready var label: Label = $Label

func _ready() -> void:
	cell_data = CellData.new()
	
	#Conecta view con data
	var count_slot: int = 0
	for slot in cell_data.slots_data:
		slots[count_slot].setup(slot)
		slots[count_slot].on_clicked.connect(clicked_slot)
		count_slot += 1
	
	input_event.connect(_on_click_cell)
	
	
	set_notify_transform(true)
	_setup_noise()
	_build_grass()

func get_slot_view(slot_object:SlotObjectData) -> Slot:
	for s in slots:
		if s.data.current_object == slot_object:
			return s
	
	return null

func add_enemy(enemy_view:Entity):
	enemy_view.reparent(enemy_container,true)
	enemy_view.global_rotation = 0.0
	await enemy_view.move_to_next_cell(self)

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED:
		synchronize_slot_positions()

func synchronize_slot_positions(): ##TODO Corregir demasiadas llamadas sin sentido para rotar un objeto
	for slot in slots:
		if slot: slot.global_rotation = 0.0

func _on_click_cell(viewport, event: InputEvent,shape_ind:int): ## TODO Esto no deberia estar mas, deberia controlar el move de la camara level con un tab u otro boton
	if event is InputEventMouseButton and event.is_pressed():
		GameManager.select_cell(self)

func set_click_detection_slots(value: bool) -> void:
	for s in slots:
		s.click_enabled = value

func clicked_slot(slot: Slot):
	close_slot_options()
	on_clicked_slot.emit(slot)

func close_slot_options():
	for slot in slots:
		slot.close_options()

func set_target_next_wave(value: bool):
	if value:
		label.show()
	else:
		label.hide()

func _setup_noise() -> void:
	if noise_tex == null:
		return

	var origin := -_ground_bounds().position
	var inv_size := Vector2.ONE / float(noise_tex.get_width())
	
	polygon_2d.color = Color(noise_offset.x, noise_offset.y, 0.0, 1.0)
	
	for mat in [polygon_2d.material, multi_mesh_instance_2d.material]:
		var shader_mat := mat as ShaderMaterial
		if shader_mat == null:
			continue
		shader_mat.set_shader_parameter("noise_origin", origin)
		shader_mat.set_shader_parameter("noise_inv_size", inv_size)
		shader_mat.set_shader_parameter("color_1", color_1)
		shader_mat.set_shader_parameter("color_2", color_2)
		shader_mat.set_shader_parameter("color_3", color_3)

func _ground_bounds() -> Rect2:
	var bounds := Rect2(polygon_2d.polygon[0], Vector2.ZERO)
	for p in polygon_2d.polygon:
		bounds = bounds.expand(p)
	return bounds

func _build_grass() -> void:
	var mm := MultiMesh.new()
	mm.use_custom_data = true
	multi_mesh_instance_2d.multimesh = mm

	mm.instance_count = 0
	mm.transform_format = MultiMesh.TRANSFORM_2D

	var quad := QuadMesh.new()
	quad.size = grass_size
	mm.mesh = quad

	_scatter_grass()

func _update_grass_instances(grass_seed: int) -> void:
	var mm := multi_mesh_instance_2d.multimesh
	if mm == null or _points.is_empty():
		return

	var rng := RandomNumberGenerator.new()
	rng.seed = grass_seed + 1
	for i in _points.size():
		var rot := -PI / 2 if rng.randi() % 2 == 0 else PI / 2
		var s := _scales[i]
		mm.set_instance_transform_2d(i, Transform2D(rot, Vector2(s, -s), 0.0, _points[i]))
		mm.set_instance_custom_data(i, Color(_points[i].x, _points[i].y, noise_offset.x, noise_offset.y))

func _scatter_grass() -> void:
	var ground_polygon := polygon_2d.polygon
	if ground_polygon.size() < 3:
		return

	var mm := multi_mesh_instance_2d.multimesh
	var grass_seed := _grass_seed()
	var rng := RandomNumberGenerator.new()
	rng.seed = grass_seed
	var bounds := _ground_bounds()

	_points.clear()
	_scales.clear()

	# Recorrer una rejilla con desplazamiento aleatorio
	var y := bounds.position.y
	while y < bounds.end.y:
		var x := bounds.position.x
		while x < bounds.end.x:
			var jitter := Vector2(
				rng.randf_range(-grass_step, grass_step),
				rng.randf_range(-grass_step, grass_step)) * 0.5
			var p := Vector2(x, y) + jitter
			if Geometry2D.is_point_in_polygon(p, ground_polygon):
				_points.append(p)
				_scales.append(rng.randf_range(grass_scale_range.x, grass_scale_range.y))
			x += grass_step
		y += grass_step
	
	# De +x a -x (coordenadas locales de la celda): las matas de la izquierda
	# quedan al final y se dibujan sobre las de la derecha.
	var order: Array[int] = []
	order.resize(_points.size())
	for i in _points.size():
		order[i] = i
	order.sort_custom(func(a, b):
		return _points[a].x > _points[b].x
	)

	# Reordenar los arrays paralelos
	var sorted_points: Array[Vector2] = []
	var sorted_scales: Array[float] = []
	for i in order:
		sorted_points.append(_points[i])
		sorted_scales.append(_scales[i])

	_points = sorted_points
	_scales = sorted_scales

	mm.instance_count = _points.size()
	_update_grass_instances(grass_seed)

func _grass_seed() -> int:
	if grass_random_seed:
		return randi()
	# Las celdas de level.tscn tienen rotaciones de 45°: mismo patrón en cada partida, distinto por celda
	return int(round(rad_to_deg(rotation)) * 100.0)
