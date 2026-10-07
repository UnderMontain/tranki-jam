extends Button

@export var item: SlotObjectData

@onready var texture_rect: TextureRect = $TextureRect
@onready var label: Label = $TextureRect/MarginContainer/Label


func _ready() -> void:
	texture_rect.texture = item.texture_view
	mouse_entered.connect(_on_hover_enter)
	mouse_exited.connect(GameManager.hide_info)

	GameManager.current_inventory.inventory_changed.connect(_refresh)
	_refresh()

func _refresh() -> void:
	var amount: int = GameManager.current_inventory.get_counts().get(item.id, 0)
	label.text = "x%d" % amount
	label.visible = amount > 0

func _on_hover_enter() -> void:
	GameManager.show_info(item.get_info(true))

func _pressed() -> void:
	GameManager.try_buy(item)
