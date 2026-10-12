extends Area2D
class_name Cell

signal on_clicked_slot(slot: Slot)

@export var cell_data: CellData
@export var slots: Array[Slot]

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
	
	cell_data.update_terrain.connect(update_terrain)
	input_event.connect(_on_click_cell)
	
	
	set_notify_transform(true)

func get_slot_view(slot_object:SlotObjectData) -> Slot:
	for s in slots:
		if s.data.current_object == slot_object:
			return s
	
	return null

func update_terrain():
	#polygon_2d.color = Color(0.69, 0.922, 0.576, 1.0)
	if cell_data.terrain.id == "forest":
		polygon_2d.color = Color(0.69, 0.922, 0.576, 1.0)
	elif cell_data.terrain.id == "rock_field":
		polygon_2d.color = Color(0.69, 0.922, 0.576, 1.0)
	elif cell_data.terrain.id == "meadow":
		polygon_2d.color = Color(0.69, 0.922, 0.576, 1.0)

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
		#print("Click on cell")

func set_click_detection_slots(value: bool) -> void:
	for s in slots:
		s.click_enabled = value

func clicked_slot(slot: Slot):
	close_slot_options()
	on_clicked_slot.emit(slot)
	pass

func close_slot_options():
	for slot in slots:
		slot.close_options()

func clicked_option_bubble():
	pass

func set_target_next_wave(value: bool):
	if value:
		label.show()
	else:
		label.hide()
