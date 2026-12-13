extends Node

signal teleport_started
signal teleport_ended
signal teleport_uses_changed

var teleport_timer: Timer
var teleport_uses: int = 0


func _ready() -> void:
	_create_timer()


func start_timer(wait_time: float) -> void:
	teleport_timer.start(wait_time)

	teleport_started.emit()


func stop_timer() -> void:
	teleport_timer.stop()

	teleport_ended.emit()


func set_teleport_uses(amount: int) -> void:
	teleport_uses = amount
	teleport_uses_changed.emit()


func can_use_teleport() -> bool:
	return teleport_uses > 0


func use_teleport() -> void:
	teleport_uses -= 1
	teleport_uses_changed.emit()


func _create_timer() -> void:
	teleport_timer = Timer.new()
	teleport_timer.one_shot = true
	teleport_timer.process_callback = Timer.TIMER_PROCESS_PHYSICS

	add_child(teleport_timer)
