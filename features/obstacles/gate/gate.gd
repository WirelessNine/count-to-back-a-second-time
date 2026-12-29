@tool
extends StaticBody2D

##If [code]true[/code], the gate will start closed.
@export var start_closed: bool = true:
	set(value):
		start_closed = value

		if Engine.is_editor_hint():
			_set_sprite_state()

##If [code]true[/code], the gate will remain opened once opened.
@export var remain_open: bool = true
##The time the gate will remain open before closing. If its 0.0, then the gate will remain open.
@export_range(0.0, 10.0, 0.1, "suffix:s") var time: float = 0.0

var is_opened: bool = false

@onready var sprite: AnimatedSprite2D = %Sprite
@onready var collision_shape: CollisionShape2D = %CollisionShape
@onready var toggle_sfx: AudioStreamPlayer2D = %ToggleSFX
@onready var open_timer: Timer = %OpenTimer


func _ready() -> void:
	if Engine.is_editor_hint():
		_set_sprite_state()
		return

	if time == 0.0 and not remain_open:
		set_meta(&"deactivate", true)

	is_opened = start_closed
	snap_state()

	if time > 0.0:
		open_timer.wait_time = time
		open_timer.timeout.connect(_on_timeout)


func activate() -> void:
	if is_opened and remain_open:
		return

	is_opened = not is_opened

	sprite.play(&"close" if not is_opened else &"open")
	collision_shape.set_deferred(&"disabled", is_opened)
	toggle_sfx.play()

	toggle_timer()


func snap_state() -> void:
	is_opened = not is_opened

	sprite.play(&"closed" if not is_opened else &"opened")
	collision_shape.set_deferred(&"disabled", is_opened)

	toggle_timer()


func toggle_timer() -> void:
	if time > 0.0:
		if is_opened and open_timer.is_stopped():
			open_timer.start()
		elif not is_opened and not open_timer.is_stopped():
			open_timer.stop()


func _set_sprite_state() -> void:
	sprite.play(&"closed" if start_closed else &"opened")


func _on_timeout() -> void:
	if is_opened:
		activate()
