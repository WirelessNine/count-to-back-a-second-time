extends Area2D

signal collected

var is_collected: bool = false

@onready var sprite: AnimatedSprite2D = %Sprite
@onready var particles: GPUParticles2D = %Particles


func _ready() -> void:
	body_entered.connect(_on_body_entered.unbind(1))


func _on_body_entered() -> void:
	if is_collected:
		return

	is_collected = true
	particles.emitting = false
	sprite.play(&"collect")

	collected.emit()
