extends Area2D

@export var change_gravity: bool:
	set(value):
		change_gravity = value

		if Engine.is_editor_hint():
			if value:
				sprite.play(&"gravity")
			else:
				sprite.play(&"normal")

@export var force: float = 500.0

@onready var sprite: AnimatedSprite2D = %Sprite


func _ready() -> void:
	if change_gravity:
		sprite.play(&"gravity")
	else:
		sprite.play(&"normal")


func activate(player: Player2D) -> void:
	player.velocity.y = -force * player.gravity_direction

	if change_gravity:
		player.flip_gravity()


func _on_body_entered(body: Node2D) -> void:
	body.jump_orb_touching = self


func _on_body_exited(body: Node2D) -> void:
	body.jump_orb_touching = null
