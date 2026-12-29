extends Area2D

var speed: float = 0.0
var direction := Vector2.ZERO

@onready var sprite: AnimatedSprite2D = %Sprite
@onready var collision_shape: CollisionShape2D = %CollisionShape
@onready var ambient_particles: CPUParticles2D = %AmbientParticles
@onready var explosion_particles: CPUParticles2D = %ExplosionParticles
@onready var impact_sfx: AudioStreamPlayer2D = %ImpactSFX


func _ready() -> void:
	ambient_particles.emitting = true


func _physics_process(delta: float) -> void:
	position += speed * direction * delta


func _on_body_entered(_body: Node2D) -> void:
	collision_shape.set_deferred(&"disabled", true)
	set_physics_process(false)

	ambient_particles.emitting = false
	explosion_particles.emitting = true
	impact_sfx.play()

	var tween: Tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.set_parallel()

	tween.tween_property(sprite, ^"scale", Vector2.ZERO, 0.2)
	tween.tween_property(sprite, ^"modulate:a", 0.0, 0.2)

	await explosion_particles.finished

	queue_free()
