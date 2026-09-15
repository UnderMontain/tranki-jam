extends Node

var fade_panel:Panel

var scene_container: Node
var current_scene:Node = null

func change_scene(path: String):
	if current_scene:
		fade_out()
		current_scene.queue_free()
	
	ResourceLoader.load_threaded_request(path)
	
	var status:= ResourceLoader.load_threaded_get_status(path)
	
	while status == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		await get_tree().process_frame
		status = ResourceLoader.load_threaded_get_status(path)
	
	if status == ResourceLoader.THREAD_LOAD_LOADED:
		var new_scene = load(path).instantiate()
		scene_container.add_child(new_scene)
		current_scene = new_scene
	else:
		push_error("Error de carga")
	
	fade_in()

func fade_out():
	fade_panel.modulate.a = 1.0

func fade_in():
	var tween = get_tree().create_tween()
	tween.tween_property(fade_panel,"modulate:a", 0.0, 1.0)
