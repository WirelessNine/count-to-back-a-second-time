class_name Level2D
extends Node2D

@export var player: Player2D
@export var tp_point_visual: Sprite2D
@export var star: Area2D
@export var teleport_time: float = 5.0
@export var teleport_uses: int = 3

var teleport_point: Vector2

var is_teleporting: bool = false
var is_restarting: bool = false


func _ready() -> void:
	Transition.fade_out()

	Globals.set_teleport_uses(teleport_uses)
	Globals.teleport_timer.timeout.connect(restart)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"teleport", false, true):
		if not is_teleporting:
			start_teleporting()
		else:
			stop_teleporting()

	if event.is_action_pressed(&"reset"):
		restart()

	get_viewport().set_input_as_handled()


func restart() -> void:
	if is_restarting:
		return

	is_restarting = true

	player.kill()

	await get_tree().create_timer(0.5).timeout

	Transition.fade_in()

	await Transition.transition_finished

	get_tree().reload_current_scene()


func start_teleporting() -> void:
	if not Globals.can_use_teleport():
		return

	Globals.use_teleport()

	is_teleporting = true

	teleport_point = player.position
	tp_point_visual.position = teleport_point
	tp_point_visual.play_spawn_animation()
	tp_point_visual.reset_physics_interpolation()

	Globals.start_timer(teleport_time)


func stop_teleporting() -> void:
	is_teleporting = false

	player.position = teleport_point
	player.reset_physics_interpolation()
	tp_point_visual.play_remove_animation()

	Globals.stop_timer()


func _on_death_bounds_body_entered(_body: Node2D) -> void:
	restart()
