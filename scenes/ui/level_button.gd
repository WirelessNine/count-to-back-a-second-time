extends Button

const TIME: float = 0.15

@onready var id_label: Label = %IDLabel
@onready var time_label: Label = %TimeLabel

var tween: Tween


func _ready() -> void:
	offset_transform_enabled = true

	mouse_entered.connect(play_enter_tween)
	mouse_exited.connect(play_exit_tween)

	button_down.connect(play_press_tween)
	button_up.connect(play_exit_tween)


func set_id(id: int) -> void:
	id_label.text = str(id)


func set_time(time: float) -> void:
	time_label.text = "%.2fs" % time
	time_label.modulate.a = 0.5 if time < 0.1 else 1.0


func play_enter_tween() -> void:
	if tween:
		tween.kill()

	tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, ^"offset_transform_scale", Vector2.ONE * 1.1, TIME)


func play_press_tween() -> void:
	if tween:
		tween.kill()

	tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, ^"offset_transform_scale", Vector2.ONE * 0.95, TIME)


func play_exit_tween() -> void:
	if tween:
		tween.kill()

	tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, ^"offset_transform_scale", Vector2.ONE, TIME)
