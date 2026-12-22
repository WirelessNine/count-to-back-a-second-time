extends Area2D

var speed: float = 0.0
var direction := Vector2.ZERO


func _physics_process(delta: float) -> void:
	position += speed * direction * delta


func _on_body_entered(_body: Node2D) -> void:
	queue_free()
