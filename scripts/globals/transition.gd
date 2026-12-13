extends CanvasLayer

signal transition_finished

const TIME: float = 0.35

var tween: Tween

@onready var rect: ColorRect = %Rect


func _ready() -> void:
	set_state(false)


func set_state(on: bool) -> void:
	var shader_material := rect.material as ShaderMaterial

	if on:
		shader_material.set_shader_parameter(&"animation_progress", 1.0)
	else:
		shader_material.set_shader_parameter(&"animation_progress", 0.0)


func fade_in() -> void:
	if is_instance_valid(tween) and tween.is_running():
		tween.kill()

	var shader_material := rect.material as ShaderMaterial

	tween = create_tween()

	tween.tween_property(shader_material, ^"shader_parameter/animation_progress", 1.0, TIME)

	await tween.finished

	transition_finished.emit()


func fade_out() -> void:
	if is_instance_valid(tween) and tween.is_running():
		tween.kill()

	var shader_material := rect.material as ShaderMaterial

	tween = create_tween()

	tween.tween_property(shader_material, ^"shader_parameter/animation_progress", 0.0, TIME)

	await tween.finished

	transition_finished.emit()
