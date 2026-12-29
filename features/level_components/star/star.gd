extends Area2D

signal collected

var is_collected: bool = false

@onready var sprite: AnimatedSprite2D = %Sprite
@onready var ambient_particles: CPUParticles2D = %AmbientParticles
@onready var collect_particles: CPUParticles2D = %CollectParticles
@onready var collect_sfx: AudioStreamPlayer = %CollectSFX


func _ready() -> void:
	ambient_particles.emitting = true

	body_entered.connect(_on_body_entered.unbind(1))


func _on_body_entered() -> void:
	if is_collected:
		return

	is_collected = true
	ambient_particles.emitting = false
	collect_particles.emitting = true
	collect_sfx.play()
	sprite.play(&"collect")

	collected.emit()
