extends Node

##Emitteed when the teleport timer starts.
signal teleport_started
##Emitteed when the teleport timer ends.
signal teleport_ended
signal teleport_uses_changed

##Emitteed when the player starts teleporting.
signal player_teleport_started
##Emitteed when the player stops teleporting.
signal player_teleport_ended

##Requests camera shake.
signal shake_camera(strength: float)

enum CompletionStatus {
	UNCOMPLETED,
	COMPLETED,
	STAR,
}

const PITCH_MIN: float = 0.6
const PITCH_MAX: float = 2.0

const LEVELS: Array[PackedScene] = [
	preload("uid://caa3dvbmg7v1a"),
	preload("uid://bd0okxbjn7f4r"),
	preload("uid://cctlrqbfeo65u"),
	preload("uid://gi18r6mnkeif"),
	preload("uid://b5vfni4fqtmyo"),
	preload("uid://c5jsw67ryd3jw"),
]

var level_statuses: Dictionary[int, CompletionStatus]
var level_times: Dictionary[int, float]

var teleport_uses: int = 0
var current_level_time: float = 0.0

##Stores whether the player clicked any key to start in the title screen.
var has_title_screen_started: bool = false

@onready var teleport_timer: Timer = %TeleportTimer

@onready var death_sfx: AudioStreamPlayer = %DeathSFX
@onready var pitch_sfx: AudioStreamPlayer = %PitchSFX

@onready var phase_start_sfx: AudioStreamPlayer = %PhaseStartSFX
@onready var phase_end_sfx: AudioStreamPlayer = %PhaseEndSFX
@onready var level_complete_sfx: AudioStreamPlayer = %LevelCompleteSFX

@onready var thunder_player: AnimationPlayer = %ThunderPlayer
@onready var thunder_timer: Timer = %ThunderTimer


func _ready() -> void:
	RenderingServer.set_default_clear_color(Color("141b27"))

	set_physics_process(false)

	_populate_level_dictionaries()


func _physics_process(delta: float) -> void:
	current_level_time += delta

	if teleport_timer.is_stopped():
		return

	var progress: float = 1.0 - (teleport_timer.time_left / teleport_timer.wait_time)
	progress = clampf(progress, 0.0, 1.0)

	pitch_sfx.pitch_scale = lerpf(PITCH_MIN, PITCH_MAX, progress * progress)


func start_timer(wait_time: float) -> void:
	teleport_timer.start(wait_time)

	teleport_started.emit()

	pitch_sfx.pitch_scale = PITCH_MIN
	pitch_sfx.play()


func stop_timer() -> void:
	teleport_timer.stop()

	teleport_ended.emit()

	pitch_sfx.stop()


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


func restart_level_time() -> void:
	current_level_time = 0.0
	set_physics_process(true)


func stop_level_time() -> void:
	set_physics_process(false)


func set_level_time(id: int) -> void:
	if level_times[id] < 0.1:
		level_times[id] = current_level_time
	else:
		level_times[id] = minf(level_times[id], current_level_time)


func _populate_level_dictionaries() -> void:
	for x: int in LEVELS.size():
		level_statuses[x] = CompletionStatus.UNCOMPLETED
		level_times[x] = 0.0


func _on_thunder_timer_timeout() -> void:
	thunder_player.play(&"thunder")

	thunder_timer.start(randf_range(30.0, 80.0))
