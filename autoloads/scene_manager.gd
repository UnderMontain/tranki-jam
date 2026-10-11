extends Node

var fade_panel:Panel

var scene_container: Node
var current_scene:Node = null

var _changing := false

func change_scene(path: String) -> void:
	if _changing:
		return
	if fade_panel == null or scene_container == null:
		push_error("SceneManager: fade_panel o scene_container no asignados")
		return

	_changing = true

	await fade_out()

	if current_scene:
		current_scene.queue_free()
		current_scene = null

	ResourceLoader.load_threaded_request(path)
	var status:= ResourceLoader.load_threaded_get_status(path)

	while status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
		status = ResourceLoader.load_threaded_get_status(path)

	if status == ResourceLoader.THREAD_LOAD_LOADED:
		var packed_scene := ResourceLoader.load_threaded_get(path) as PackedScene
		var new_scene := packed_scene.instantiate()
		scene_container.add_child(new_scene)
		current_scene = new_scene
	else:
		push_error("SceneManager: error cargando '%s' (status: %d)" % [path, status])
		current_scene = null

	await fade_in()

	_changing = false

func fade_out() -> void:
	var tween := get_tree().create_tween()
	tween.tween_property(fade_panel, "modulate:a", 1.0, 0.3)
	await tween.finished

func fade_in() -> void:
	var tween := get_tree().create_tween()
	tween.tween_property(fade_panel, "modulate:a", 0.0, 0.3)
	await tween.finished
