@tool
extends AnimatableBody2D

##Represents the position where the paltform starts.
enum DefaultPosition {
	START,
	MIDDLE,
	END,
}

const DELAY: float = 0.4

##If [code]true[/code], the platform requires activation by an external source to start moving.
@export var require_activation: bool = false
##If [code]true[/code], the platform needs to be activated once, else it need to be activated again to move.[br]
##[note]: [member require_activation] needs to be [code]true[/code].
@export var activate_once: bool = true

@export_range(0.1, 50.0, 0.1) var speed: float = 1.2
##The default position when the platform loads.
@export var default_position: DefaultPosition = DefaultPosition.START
##The start position of the platform.
@export var start_position := Vector2i.ZERO:
	set(value):
		start_position = value
		queue_redraw()
##The end position of the platform.
@export var end_position := Vector2i.ZERO:
	set(value):
		end_position = value
		queue_redraw()

@export_tool_button("Set Start") var set_start: Callable = _capture_start_pos
@export_tool_button("Set End") var set_end: Callable = _capture_end_pos

var move_tween: Tween

var is_activated: bool = false
var is_at_start: bool = true

@onready var sprite: AnimatedSprite2D = %Sprite


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	sprite.play(&"on" if not require_activation else &"off")

	sync_to_physics = false

	match default_position:
		DefaultPosition.START:
			global_position = start_position
			is_at_start = true

		DefaultPosition.MIDDLE:
			global_position = Vector2(start_position + end_position) / 2.0
			is_at_start = true

		DefaultPosition.END:
			global_position = end_position
			is_at_start = false

	set_deferred(&"sync_to_physics", true)

	if not require_activation:
		activate()


func _draw() -> void:
	if not Engine.is_editor_hint():
		return

	draw_set_transform_matrix(global_transform.affine_inverse())

	var sprite_texture: Texture2D = sprite.sprite_frames.get_frame_texture(&"on", 0)
	var half_size: Vector2 = sprite_texture.get_size() / 2.0

	half_size.y += 4.0

	draw_texture(sprite_texture, Vector2(start_position) - half_size, Color(0.0, 1.0, 0.1, 0.502))
	draw_texture(sprite_texture, Vector2(end_position) - half_size, Color(1.0, 0.0, 0.0, 0.502))


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED and Engine.is_editor_hint():
		queue_redraw()


##Activates the platform.
func activate() -> void:
	if is_activated:
		return

	is_activated = true
	sprite.play(&"on")

	_play_move_tween()


##Deactivated the platform.
func deactivate() -> void:
	is_activated = false
	sprite.play(&"off")


##Returns the next position the platform should move towards.
func get_target_position() -> Vector2:
	return Vector2(end_position if is_at_start else start_position)


##Flips the next position.
func flip_next_position() -> void:
	is_at_start = not is_at_start


func _play_move_tween() -> void:
	if move_tween and move_tween.is_running():
		move_tween.kill()

	move_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	move_tween.set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)

	move_tween.tween_property(self, ^"position", get_target_position(), speed)
	move_tween.tween_callback(flip_next_position)

	if not require_activation or activate_once:
		move_tween.tween_interval(DELAY)
		move_tween.tween_callback(_play_move_tween)
	else:
		move_tween.tween_callback(deactivate)


func _capture_start_pos() -> void:
	start_position = Vector2i(position)


func _capture_end_pos() -> void:
	end_position = Vector2i(position)
