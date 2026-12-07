class_name Level2D
extends Node2D

@export var player: Player2D
@export var tp_point_visual: Sprite2D
@export var max_teleport_time: float = 5.0

var teleport_timer: Timer
var teleport_point: Vector2

var is_teleporting: bool = false


func _ready() -> void:
	_create_timer()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"teleport"):
		if not is_teleporting:
			start_teleporting()
		else:
			stop_teleporting()

	get_viewport().set_input_as_handled()


func start_teleporting() -> void:
	is_teleporting = true

	teleport_point = player.position
	tp_point_visual.position = teleport_point
	tp_point_visual.play_spawn_animation()
	tp_point_visual.reset_physics_interpolation()


func stop_teleporting() -> void:
	is_teleporting = false

	player.position = teleport_point
	player.reset_physics_interpolation()
	tp_point_visual.play_remove_animation()


func _create_timer() -> void:
	teleport_timer = Timer.new()
	teleport_timer.wait_time = max_teleport_time
	teleport_timer.one_shot = true
	teleport_timer.process_callback = Timer.TIMER_PROCESS_PHYSICS

	add_child(teleport_timer)
