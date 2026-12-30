extends Area2D

##The force the jump pad launches the player.
@export_range(250.0, 1000.0) var force: float = 250.0

var direction := Vector2.ZERO

@onready var sprite: AnimatedSprite2D = %Sprite
@onready var touch_sfx: AudioStreamPlayer2D = %TouchSFX


func _ready() -> void:
	var half_pi: float = PI / 2.0
	var rounded_rotation: float = roundf(rotation / half_pi) * half_pi
	direction = Vector2.UP.rotated(rounded_rotation)

	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node2D) -> void:
	var player: Player2D = body
	var directional_force: Vector2 = direction * force

	player.velocity.x += directional_force.x
	if abs(directional_force.y) > 0.1:
		player.velocity.y = directional_force.y * player.gravity_direction

	sprite.play(&"launch")
	touch_sfx.play()
