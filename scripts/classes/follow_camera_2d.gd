class_name FollowCamera2D
extends Camera2D

const SMOOTHING: float = 5.0
const MARGIN_H: float = 0.03
const MARGIN_V: float = 0.05

const SHAKE_FADE: float = 5.0

##The [Player2D] reference.
@export var player: Player2D
##If [code]true[/code], the camera will follow the player on the x axis.
@export var follow_x: bool = false
##If [code]true[/code], the camera will follow the player on the y axis.
@export var follow_y: bool = false

var shake_strength: float


func _init() -> void:
	process_callback = Camera2D.CAMERA2D_PROCESS_PHYSICS

	position_smoothing_enabled = true
	position_smoothing_speed = SMOOTHING

	drag_horizontal_enabled = true
	drag_vertical_enabled = true

	drag_left_margin = MARGIN_H
	drag_right_margin = MARGIN_H
	drag_top_margin = MARGIN_V
	drag_bottom_margin = MARGIN_V


func _ready() -> void:
	if follow_x:
		position.x = player.position.x

	if follow_y:
		position.y = player.position.y

	reset_smoothing.call_deferred()

	if not (follow_x or follow_y):
		set_physics_process(false)


func _physics_process(delta: float) -> void:
	if follow_x:
		position.x = player.position.x

	if follow_y:
		position.y = player.position.y

	if shake_strength > 0.0:
		shake_strength = lerpf(shake_strength, 0.0, SHAKE_FADE * delta)

		if shake_strength < 0.1:
			shake_strength = 0.0

		offset = Vector2(
			randf_range(-shake_strength, shake_strength),
			randf_range(-shake_strength, shake_strength),
		)
	else:
		offset = Vector2.ZERO
