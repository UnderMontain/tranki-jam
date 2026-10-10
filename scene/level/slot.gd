extends Area2D
class_name Slot

signal on_clicked(slot: Slot)
signal on_closed_options()

var click_enabled := false
@onready var collision_shape_2d: CollisionShape2D = $CollisionShape2D

@export var data :SlotData
@onready var sprite_2d: Sprite2D = $Sprite2D
const ARROW = preload("uid://pncwcfb4cuje")

const BUBBLE = preload("uid://b6ojahgfgf756")
var active_bubbles: Array[Bubble]
var radius: float = 70

func _ready() -> void:
	global_rotation = 0.0
	
	mouse_entered.connect(_on_hover_enter)
	mouse_exited.connect(_on_hover_exit)

func setup(_slot_data: SlotData):
	data = _slot_data
	if !data.change.is_connected(update):
		data.change.connect(update)
	update()

func update():
	var obj = data.current_object
	if obj:
		# escucha las mejoras de este objeto (apply_upgrade hace emit_changed)
		if !obj.changed.is_connected(update):
			obj.changed.connect(update)
		if obj.texture_view:
			sprite_2d.texture = obj.texture_view
			return
	sprite_2d.texture = data.texture_empty

func attack(entity: Entity):
	var proyectil: Node2D = ARROW.instantiate()
	var altura_arco := 15.0
	var duracion := .4
	
	get_tree().current_scene.add_child(proyectil)
	proyectil.global_position = global_position

	# Punto de control: a mitad de camino y más arriba
	var control := (global_position + entity.global_position) / 2.0 + Vector2(0, -altura_arco)

	var tween := create_tween()
	tween.tween_method(
		func(t: float) -> void:
			var pos_anterior := proyectil.global_position
			var pos := global_position.lerp(control, t).lerp(control.lerp(entity.global_position, t), t)
			proyectil.global_position = pos
			# Rotar la flecha hacia donde se mueve
			if pos != pos_anterior:
				proyectil.rotation = (pos - pos_anterior).angle(),
				0.0, 1.0, duracion
	)
	await tween.finished
	#entity.recive_hit()
	proyectil.queue_free()
	
	pass

func recive_hit():
	if data == null or data.current_object == null or data.current_object.is_alive:
		return
	data.setup()

func _input_event(viewport: Viewport, event: InputEvent, shape_idx: int) -> void:
	if !click_enabled: return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		if active_bubbles.is_empty():
			on_clicked.emit(self)
		else:
			close_options()
		
func _on_hover_enter():
	if data and data.current_object:
		GameManager.show_info(data.current_object.get_info())

func _on_hover_exit():
	GameManager.hide_info()

func show_options(options: Array[OptionBubble]):
	var paso = TAU / options.size()
	for i in options.size():
		var bubble: = BUBBLE.instantiate() as Bubble
		active_bubbles.append(bubble)
		
		var angle = paso * i - PI/4
		add_child(bubble)
		bubble.position = Vector2(cos(angle),sin(angle)) * radius
		bubble.setup(options[i])
	print("mostrar opciones")

func close_options():
	if active_bubbles.is_empty():
		return
	
	for i in active_bubbles.size():
		var bubbe = active_bubbles.pop_front()
		bubbe.queue_free()
	print("cerrar opciones")
