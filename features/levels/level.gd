class_name Level2D
extends Node2D

@export_group("Components")
@export var player: Player2D
@export var tp_point_visual: Node2D
@export var tiles_layer: TileMapLayer
@export var star: Area2D
@export var level_exit: Area2D
@export var death_bounds: Area2D
@export var interface_layer: CanvasLayer

@export_group("Level")
@export var id: int = 0
@export var teleport_time: float = 5.0
@export var teleport_uses: int = 3

var teleport_point: Vector2

var is_teleporting: bool = false
var is_winning: bool = false
var is_restarting: bool = false


func _ready() -> void:
	if Input.mouse_mode == Input.MOUSE_MODE_VISIBLE and not OS.is_debug_build():
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN

	Transition.fade_out()
	Globals.set_teleport_uses(teleport_uses)
	Globals.restart_level_time()

	player.hazard_entered.connect(restart)
	level_exit.player_exited.connect(_on_player_level_completed)
	if death_bounds:
		death_bounds.body_entered.connect(_on_death_bounds_body_entered.unbind(1))

	Globals.shake_camera.connect(shake_camera)
	Globals.teleport_timer.timeout.connect(stop_teleporting)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"teleport", false, true):
		if not is_teleporting:
			start_teleporting()
		else:
			stop_teleporting()

	if event.is_action_pressed(&"reset"):
		restart()

	if event.is_action_pressed(&"back"):
		go_to_title()

	get_viewport().set_input_as_handled()


func restart() -> void:
	if is_restarting or is_winning:
		return

	is_restarting = true

	player.kill()
	shake_camera(10.0)
	Globals.death_sfx.play()
	Globals.stop_timer()
	Globals.stop_level_time()

	await get_tree().create_timer(0.5).timeout

	Transition.fade_in()

	await Transition.transition_finished

	get_tree().reload_current_scene()


func complete() -> void:
	if is_restarting or is_winning:
		return

	is_winning = true

	player.set_physics_process(false)
	Globals.level_complete_sfx.play()
	Globals.stop_timer()
	Globals.stop_level_time()

	var tween: Tween = create_tween().set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tween.set_parallel()

	tween.tween_property(player.sprite, ^"global_position", level_exit.global_position, 1.2)
	tween.tween_property(player.sprite, ^"rotation_degrees", 360.0, 1.2)
	tween.tween_property(player.sprite, ^"modulate:a", 0.0, 0.8)
	tween.tween_property(player.sprite, ^"scale", Vector2.ZERO, 1.2)

	if star.is_collected:
		Globals.set_level_status(id, Globals.CompletionStatus.STAR)
	else:
		Globals.set_level_status(id, Globals.CompletionStatus.COMPLETED)

	Globals.set_level_time(id)

	await get_tree().create_timer(0.4).timeout

	Transition.fade_in()

	await Transition.transition_finished

	get_tree().change_scene_to_packed(Globals.get_next_level(id))


func go_to_title() -> void:
	if is_restarting or is_winning:
		return

	is_restarting = true

	player.set_physics_process(false)
	Globals.stop_timer()
	Globals.stop_level_time()

	Transition.fade_in()

	await Transition.transition_finished

	get_tree().change_scene_to_packed(load("uid://ca3xuoj3xnkkb"))


func start_teleporting() -> void:
	if not Globals.can_use_teleport() or is_winning or is_restarting:
		return

	Globals.use_teleport()

	is_teleporting = true

	teleport_point = player.position
	tp_point_visual.position = teleport_point
	tp_point_visual.play_spawn_animation()
	tp_point_visual.reset_physics_interpolation()

	player.set_phase_visuals(true)
	interface_layer.set_distortion(true)

	shake_camera(2.0)

	Globals.start_timer(teleport_time)
	Globals.player_teleport_started.emit()

	Globals.phase_start_sfx.play()


func stop_teleporting() -> void:
	if is_winning or is_restarting:
		return

	is_teleporting = false

	player.position = teleport_point
	player.reset_physics_interpolation()
	tp_point_visual.play_remove_animation()

	player.set_phase_visuals(false)
	interface_layer.set_distortion(false)

	shake_camera(5.0)

	Globals.stop_timer()
	Globals.player_teleport_ended.emit()

	Globals.phase_end_sfx.play()


func shake_camera(amount: float) -> void:
	var camera: FollowCamera2D = get_viewport().get_camera_2d()

	camera.shake_strength = amount


func _on_death_bounds_body_entered() -> void:
	restart()


func _on_player_level_completed() -> void:
	complete()
