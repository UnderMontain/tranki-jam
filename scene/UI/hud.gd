extends Control
class_name HUD

#
#@export var svc: SubViewportContainer
#@export var sv: SubViewport

@onready var wood: Label = $Panel/MarginContainer/VBoxContainer/Wood
@onready var stone: Label = $Panel/MarginContainer/VBoxContainer/Stone
@onready var wheat: Label = $Panel/MarginContainer/VBoxContainer/Wheat

@onready var next: Button = $ActionButton/Next
@onready var gather: Button = $ActionButton/Gather
@onready var shop: Button = $ActionButton/Shop
@onready var current_cell: Label = $Panel/MarginContainer/VBoxContainer/CurrentCell
@onready var loop: Label = $Panel/MarginContainer/VBoxContainer/Loop

@onready var shop_ui: Control = $ShopUI
@onready var button_shop_min: Button = $ShopUI/PanelContainer/MarginContainer/VBoxContainer/Hader/Minimize
@onready var content: VBoxContainer = $ShopUI/PanelContainer/MarginContainer/VBoxContainer/Content
@onready var close: Button = $ShopUI/PanelContainer/MarginContainer/VBoxContainer/Hader/Close

@onready var info_panel: PanelContainer = $InfoPanel
@onready var info_label: Label = $InfoPanel/MarginContainer/Label
@onready var enemy_count_label: Label = $Panel/MarginContainer/VBoxContainer/EnemyCount
@onready var help: Button = $Help
@onready var game_over: PanelContainer = $GameOver

@onready var back_main_menu: Button = $GameOver/MarginContainer/VBoxContainer/BackMainMenu


func _ready():
	#get_window().size_changed.connect(_update_hud)
	#_update_hud()
	GameManager.update_resource.connect(update_resource)
	GameManager.shop_opened.connect(show_shop)
	GameManager.shop_closed.connect(close_shop)
	# en _ready: borrá la conexión a action_started y poné
	GameManager.busy_changed.connect(set_action_buttons_visible)
	GameManager.busy_changed.connect(func(_b): gather.disabled = !GameManager.can_gather())
	GameManager.update_count_loop.connect(update_loop)
	GameManager.info_requested.connect(_show_info)
	GameManager.info_cleared.connect(info_panel.hide)
	GameManager.enemy_count_changed.connect(func(c, m): enemy_count_label.text = "enemies: %d / %d" % [c, m])
	GameManager.game_over.connect(_on_game_over)
	GameManager.defeat_feedback_requested.connect(_play_defeat_feedback)

	help.pressed.connect(show_tutorial)
	info_panel.hide()
	button_shop_min.pressed.connect(_toggle)
	close.pressed.connect(_on_shop_close_click)
	shop.pressed.connect(_on_shop_open_click)
	gather.pressed.connect(_on_click_gather_resource)
	next.pressed.connect(_on_click_next_cell)
	back_main_menu.pressed.connect(GameManager.return_to_menu)
	update_resource()

func _show_info(info: Dictionary) -> void:
	var lines: Array[String] = [info.get("title", "")]
	if info.has("level"):  lines.append("Level: %d" % info["level"])
	if info.has("desc"):   lines.append("%s" % info["desc"])
	if info.has("hp"):     lines.append("Life: %s" % info["hp"])
	if info.has("damage"): lines.append("Damage: %d" % info["damage"])
	if info.has("cost"):   lines.append("Cost: %s" % info["cost"])
	info_label.text = "\n".join(lines)
	info_panel.reset_size()
	info_panel.show()
	_follow_mouse()

func show_tutorial():
	if $PanelContainer.visible:
		$PanelContainer.hide()
	else:
		$PanelContainer.show()

func _process(_delta: float) -> void:
	if info_panel.visible:
		_follow_mouse()

func _on_game_over() -> void:
	game_over.show()

func _play_defeat_feedback() -> void:
	GameManager.defeat_feedback_finished.emit()

func _follow_mouse() -> void:
	var vp := get_viewport_rect().size
	var pos := get_global_mouse_position() + Vector2(16, 16)
	pos.x = minf(pos.x, vp.x - info_panel.size.x)
	pos.y = minf(pos.y, vp.y - info_panel.size.y)
	info_panel.global_position = pos

func update_resource():
	wood.text = "Wood: %d" % GameManager.resource_player.wood
	stone.text = "Stone: %d" % GameManager.resource_player.stone
	wheat.text = "Wheat: %d" % GameManager.resource_player.wheat

func update_loop(cell_index: int, loop_count: int) -> void:
	current_cell.text = "Cell: %d / %d" % [cell_index, GameManager.total_cells]
	loop.text = "Loops: %d" % loop_count

func _on_click_next_cell():
	GameManager.next_cell()

func _on_click_gather_resource():
	GameManager.gather_resource()

func _on_shop_open_click():
	GameManager.go_to_shop()

func _on_shop_close_click():
	GameManager.exit_to_shop()

func show_shop():
	shop_ui.show()

func close_shop():
	shop_ui.hide()

func set_action_buttons_visible(is_busy: bool) -> void:
	%ActionButton.visible = !is_busy

func _toggle():
	content.visible = !content.visible
	button_shop_min.text = "▲" if !content.visible else "▼"
	await get_tree().process_frame
	$ShopUI/PanelContainer.reset_size()
	$ShopUI/PanelContainer.position.y = $ShopUI/PanelContainer.get_parent().size.y - $ShopUI/PanelContainer.size.y
