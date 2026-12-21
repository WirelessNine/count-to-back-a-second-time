extends Node

signal teleport_started
signal teleport_ended
signal teleport_uses_changed

enum CompletionStatus {
	UNCOMPLETED,
	COMPLETED,
	STAR,
}

const LEVELS: Array[PackedScene] = [
	preload("uid://caa3dvbmg7v1a"),
	preload("uid://bd0okxbjn7f4r"),
	preload("uid://cctlrqbfeo65u"),
]

var level_statuses: Dictionary[int, CompletionStatus]

var teleport_timer: Timer
var teleport_uses: int = 0

##Stores wether the player clicked any key to start in the title screen.
var has_title_screen_started: bool = false


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("141b27"))

	_create_timer()
	_populate_level_statuses()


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


func get_next_level(id: int) -> PackedScene:
	var next_id: int = id + 1

	if next_id >= LEVELS.size():
		return load("uid://ca3xuoj3xnkkb")

	return LEVELS[next_id]


func get_level(id: int) -> PackedScene:
	return LEVELS[id]


func set_level_status(id: int, status: CompletionStatus) -> void:
	level_statuses[id] = status


func _create_timer() -> void:
	teleport_timer = Timer.new()
	teleport_timer.one_shot = true
	teleport_timer.process_callback = Timer.TIMER_PROCESS_PHYSICS

	add_child(teleport_timer)


func _populate_level_statuses() -> void:
	for x: int in LEVELS.size():
		level_statuses[x] = CompletionStatus.UNCOMPLETED
