extends RefCounted
class_name Awaiter

signal done
var remaining: int
var _finished := false

func _init(count: int) -> void:
	remaining = count
	if remaining <= 0:
		call_deferred("_emit_done")

func notify() -> void:
	remaining -= 1
	if remaining <= 0:
		_emit_done()

func _emit_done() -> void:
	if _finished:
		return       
	_finished = true
	done.emit()

static func wait_all(tasks: Array[Callable], timeout := 8.0) -> void:
	if tasks.is_empty():
		return
	var awaiter := Awaiter.new(tasks.size())
	for task in tasks:
		_run(task, awaiter)
	if awaiter.remaining <= 0:
		return

	if timeout > 0.0:
		var tree := Engine.get_main_loop() as SceneTree
		if tree:
			var guard := tree.create_timer(timeout)
			guard.timeout.connect(func():
				if awaiter._finished:
					return
				push_warning("Awaiter.wait_all: timeout de %.1fs con %d task(s) sin terminar. Algo falló en una animación: revisá el Debugger." % [timeout, awaiter.remaining])
				awaiter._emit_done())

	await awaiter.done

static func _run(task: Callable, awaiter: Awaiter) -> void:
	await task.call()
	awaiter.notify()
