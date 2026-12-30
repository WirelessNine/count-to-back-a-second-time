@tool
extends Area2D

@export var change_gravity: bool:
	set(value):
		change_gravity = value

		if not sprite:
			return

		if Engine.is_editor_hint():
			if value:
				sprite.play(&"gravity")
			else:
				sprite.play(&"normal")

@export var force: float = 500.0

@onready var sprite: AnimatedSprite2D = %Sprite
@onready var ambient_particles: CPUParticles2D = %AmbientParticles
@onready var activate_particles: CPUParticles2D = %ActivateParticles
@onready var activate_sfx: AudioStreamPlayer = $ActivateSFX


func _ready() -> void:
	ambient_particles.emitting = true

	if change_gravity:
		sprite.play(&"gravity")
	else:
		sprite.play(&"normal")


func activate(player: Player2D) -> void:
	player.velocity.y = -force * player.gravity_direction

	if change_gravity:
		player.flip_gravity()

	var camera: FollowCamera2D = get_viewport().get_camera_2d()
	camera.shake_strength = 3.0

	activate_particles.restart()
	activate_particles.emitting = true
	activate_sfx.play()


func _on_body_entered(body: Node2D) -> void:
	body.jump_orb_touching = self


func _on_body_exited(body: Node2D) -> void:
	body.jump_orb_touching = null
