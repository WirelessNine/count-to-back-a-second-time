class_name PressureButton2D
extends Area2D

##The target nodes that the button activates.
@export var targets: Array[Node2D]
##If [code]true[/code], the button can only be pressed once.
@export var press_once: bool = false

var pressed: bool = false

@onready var sprite: AnimatedSprite2D = %Sprite


func _init() -> void:
	body_entered.connect(_on_body_entered.unbind(1))
	body_exited.connect(_on_body_exited.unbind(1))


func activate_targets() -> void:
	for x: Node2D in targets:
		if not x.has_method(&"activate"):
			continue

		x.activate()


func _on_body_entered() -> void:
	if get_overlapping_bodies().size() > 0 and not pressed:
		pressed = true

		activate_targets()
		sprite.play(&"pressed")


func _on_body_exited() -> void:
	if press_once:
		return

	if get_overlapping_bodies().size() == 0 and pressed:
		pressed = false

		sprite.play(&"unpressed")
