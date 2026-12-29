extends AnimatedSprite2D

const BULLET: PackedScene = preload("uid://bjslywvehvt0y")

@onready var shoot_timer: Timer = %ShootTimer
@onready var shoot_particles: CPUParticles2D = %ShootParticles
@onready var shoot_sfx: AudioStreamPlayer2D = %ShootSFX

@export_range(0.0, 5.0, 0.1) var initial_delay: float = 0.0
@export_range(0.1, 5.0, 0.1) var shoot_time: float = 1.5
@export_range(100.0, 500.0, 1.0) var bullet_speed: float = 150.0


func _ready() -> void:
	if initial_delay > 0.0:
		await get_tree().create_timer(initial_delay).timeout

	shoot.call_deferred()
	shoot_timer.start(shoot_time)


func shoot() -> void:
	play(&"shoot")
	shoot_sfx.play()
	shoot_particles.emitting = true

	var bullet: Area2D = BULLET.instantiate()

	bullet.global_position = global_position

	bullet.speed = bullet_speed
	bullet.direction = -Vector2.from_angle(rotation).normalized()

	get_parent().add_child(bullet)


func _on_shoot_timer_timeout() -> void:
	shoot()
