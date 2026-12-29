extends Node2D

const TIME: float = 0.3

var tween: Tween

@onready var sprite: Sprite2D = %TeleportPoint
@onready var spawn_particles: CPUParticles2D = %SpawnParticles
@onready var spawn_shoot_particles: CPUParticles2D = %SpawnShootParticles
@onready var ambient_particles: CPUParticles2D = %AmbientParticles
@onready var remove_particles: CPUParticles2D = %RemoveParticles


func _ready() -> void:
	sprite.hide()


func play_spawn_animation() -> void:
	if tween and tween.is_valid():
		tween.kill()

	sprite.modulate.a = 0.0
	sprite.scale = Vector2.ONE * 1.8

	sprite.show()

	tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	tween.set_parallel(true)
	tween.tween_property(sprite, ^"scale", Vector2.ONE, TIME)
	tween.tween_property(sprite, ^"modulate:a", 1.0, TIME)

	spawn_particles.restart()
	spawn_particles.emitting = true

	spawn_shoot_particles.restart()
	spawn_shoot_particles.emitting = true

	ambient_particles.emitting = true


func play_remove_animation() -> void:
	if tween and tween.is_valid():
		tween.kill()

	tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	tween.set_parallel(true)
	tween.tween_property(sprite, ^"scale", Vector2.ONE * 1.8, TIME)
	tween.tween_property(sprite, ^"modulate:a", 0.0, TIME)

	tween.set_parallel(false)
	tween.tween_callback(sprite.hide)

	ambient_particles.emitting = false

	remove_particles.restart()
	remove_particles.emitting = true
