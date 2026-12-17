class_name Level2D
extends Node2D

const PHASE_TILES_ATLAS_COORDS: Array[Vector2i] = [
	Vector2i(14, 0),
	Vector2i(15, 0),
	Vector2i(14, 1),
	Vector2i(15, 1),
	Vector2i(14, 2),
	Vector2i(15, 2),
]

@export_group("Components")
@export var tiles_layer: TileMapLayer
@export var player: Player2D
@export var tp_point_visual: Sprite2D
@export var star: Area2D
@export var level_exit: Area2D

@export_group("Level")
@export var teleport_time: float = 5.0
@export var teleport_uses: int = 3

var teleport_point: Vector2

var is_teleporting: bool = false
var is_winning: bool = false
var is_restarting: bool = false

var _phase_tiles_coords: Array[Vector2i]


func _ready() -> void:
	_load_phase_tiles()

	Transition.fade_out()
	Globals.set_teleport_uses(teleport_uses)

	player.hazard_entered.connect(restart)
	level_exit.player_exited.connect(_on_player_level_completed)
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
	if is_restarting or is_winning:
		return

	is_restarting = true

	player.kill()

	await get_tree().create_timer(0.5).timeout

	Transition.fade_in()

	await Transition.transition_finished

	get_tree().reload_current_scene()


func complete() -> void:
	if is_restarting or is_winning:
		return

	is_winning = true

	player.set_physics_process(false)

	var tween: Tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.set_parallel()

	tween.tween_property(player.sprite, ^"global_position", level_exit.global_position, 1.2)
	tween.tween_property(player.sprite, ^"rotation_degrees", 360.0, 1.2)
	tween.tween_property(player.sprite, ^"modulate:a", 0.0, 0.8)
	tween.tween_property(player.sprite, ^"scale", Vector2.ZERO, 1.2)

	await get_tree().create_timer(0.2).timeout

	Transition.fade_in()


func start_teleporting() -> void:
	if not Globals.can_use_teleport() or is_winning:
		return

	Globals.use_teleport()

	is_teleporting = true

	teleport_point = player.position
	tp_point_visual.position = teleport_point
	tp_point_visual.play_spawn_animation()
	tp_point_visual.reset_physics_interpolation()

	toggle_phase_tiles()

	Globals.start_timer(teleport_time)


func stop_teleporting() -> void:
	is_teleporting = false

	player.position = teleport_point
	player.reset_physics_interpolation()
	tp_point_visual.play_remove_animation()

	toggle_phase_tiles()

	Globals.stop_timer()


func toggle_phase_tiles() -> void:
	for x: Vector2 in _phase_tiles_coords:
		var atlas_coords: Vector2i = tiles_layer.get_cell_atlas_coords(x)

		if is_teleporting and atlas_coords.y < 3:
			tiles_layer.set_cell(x, 0, Vector2i(atlas_coords.x, atlas_coords.y + 3))
		elif not is_teleporting and atlas_coords.y >= 3:
			tiles_layer.set_cell(x, 0, Vector2i(atlas_coords.x, atlas_coords.y - 3))


func _load_phase_tiles() -> void:
	for x: Vector2i in PHASE_TILES_ATLAS_COORDS:
		_phase_tiles_coords.append_array(tiles_layer.get_used_cells_by_id(0, x))


func _on_death_bounds_body_entered(_body: Node2D) -> void:
	restart()


func _on_player_level_completed() -> void:
	complete()
