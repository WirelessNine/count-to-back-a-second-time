extends MarginContainer

var has_started: bool = false

var bobbing_tween: Tween

@onready var title_rect: TextureRect = %Title
@onready var levels_v_box: VBoxContainer = %LevelsVBox
@onready var prompt_label: Label = %Prompt


func _ready() -> void:
	play_bobbing_tween()


func _input(event: InputEvent) -> void:
	if event is InputEventKey and not has_started:
		has_started = true
		play_start_tween()


func play_start_tween() -> void:
	if bobbing_tween:
		bobbing_tween.kill()

	var tween: Tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.set_parallel()

	levels_v_box.show()

	tween.tween_property(prompt_label, ^"offset_transform_position:y", -40.0, 0.2)
	tween.tween_property(prompt_label, ^"modulate:a", 0.0, 0.2).from(1.0)

	tween.tween_property(levels_v_box, ^"offset_transform_position:x", 0.0, 0.2).from(60.0)
	tween.tween_property(levels_v_box, ^"modulate:a", 1.0, 0.2).from(0.0)


func play_bobbing_tween() -> void:
	levels_v_box.hide()

	bobbing_tween = create_tween().set_trans(Tween.TRANS_CUBIC)

	var property_path: NodePath = ^"offset_transform_position:y"

	bobbing_tween.tween_property(prompt_label, property_path, -60.0, 1.2).from(-70.0)
	bobbing_tween.tween_property(prompt_label, property_path, -70.0, 1.2).from(-60.0)

	bobbing_tween.set_loops()
