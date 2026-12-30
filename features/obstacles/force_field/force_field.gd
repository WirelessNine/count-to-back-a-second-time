extends Area2D

@export var force: float = 20.0
@export_range(1.0, 10.0, 1.0) var height: int = 3

var direction := Vector2.ZERO

@onready var light: Sprite2D = %Light
@onready var ambient_particles: CPUParticles2D = %AmbientParticles
@onready var collision_shape: CollisionShape2D = %CollisionShape


func _ready() -> void:
	light.scale.y = 0.062 * height
	ambient_particles.lifetime = 0.35 + (0.17 * height)

	var collision_height: float = 16.0 * height
	collision_shape.shape.size.y = collision_height
	collision_shape.position.y = -collision_height / 2.0

	var half_pi: float = PI / 2.0
	var rounded_rotation: float = roundf(rotation / half_pi) * half_pi
	direction = Vector2.UP.rotated(rounded_rotation)


func _physics_process(_delta: float) -> void:
	if get_overlapping_bodies().is_empty():
		return

	var player: Player2D = get_overlapping_bodies()[0]

	var directional_force: Vector2 = direction * force

	player.velocity += directional_force
