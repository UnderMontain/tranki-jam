extends Node2D

@export var casilla_scene: PackedScene
@export var num_casillas := 8
@export var radius := 300.0
@export var slots_por_casilla := 2
@export var offset_slide = 0.10

func _ready():
	create_world()

func create_world():
	var paso = TAU / num_casillas
	for i in range(num_casillas):
		var casilla = casilla_scene.instantiate()
		add_child(casilla)
		var start_offset = paso / 2
		var start = (paso * i - PI / 2) - start_offset
		casilla.setup(radius, radius/3, start, start + paso, slots_por_casilla)
