extends Area2D

signal player_exited

@onready var animation: AnimationPlayer = %Animation

var has_player_entered: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered.unbind(1))


func _on_body_entered() -> void:
	if has_player_entered:
		return

	has_player_entered = true
	animation.play(&"close", 0.2)

	player_exited.emit()
