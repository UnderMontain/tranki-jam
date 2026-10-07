extends RefCounted
class_name Awaiter

signal done
var remaining: int

func _init(count: int) -> void:
	remaining = count
	if remaining <= 0:
		call_deferred("_emit_done")

func notify() -> void:
	remaining -= 1
	if remaining <= 0:
		_emit_done()

func _emit_done() -> void:
	done.emit()

static func wait_all(tasks: Array[Callable]) -> void:
	if tasks.is_empty():
		return
	var awaiter := Awaiter.new(tasks.size())
	for task in tasks:
		_run(task, awaiter)
	if awaiter.remaining > 0:
		await awaiter.done

static func _run(task: Callable, awaiter: Awaiter) -> void:
	await task.call()
	awaiter.notify()
