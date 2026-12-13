extends CanvasLayer

const TIME: float = 0.15
const TIME_STRING: String = "%.2fs"

var tp_label_tween: Tween
var uses_label_tween: Tween

@onready var teleport_time_label: Label = $HUDMargin/TeleportTime
@onready var teleport_uses_label: Label = %TeleportUses


func _ready() -> void:
	teleport_time_label.modulate.a = 0.0
	teleport_time_label.offset_transform_scale.x = 0.0
	set_physics_process(false)

	Globals.teleport_started.connect(set_teleport_label.bind(true))
	Globals.teleport_ended.connect(set_teleport_label.bind(false))
	Globals.teleport_uses_changed.connect(update_uses_label)


func _physics_process(_delta: float) -> void:
	teleport_time_label.text = TIME_STRING % Globals.teleport_timer.time_left


func update_uses_label() -> void:
	if uses_label_tween and uses_label_tween.is_running():
		uses_label_tween.kill()

	teleport_uses_label.text = str(Globals.teleport_uses)
	if Globals.teleport_uses == 0:
		teleport_uses_label.modulate = Color(1.0, 0.21, 0.21, 1.0)

	uses_label_tween = create_tween().set_parallel(true)
	uses_label_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	uses_label_tween.tween_property(teleport_uses_label, ^"modulate:a", 1.0, TIME).from(0.0)
	uses_label_tween \
			.tween_property(teleport_uses_label, ^"offset_transform_position:y", 0.0, TIME) \
			.from(3.0)


func set_teleport_label(enabled: bool) -> void:
	if tp_label_tween and tp_label_tween.is_running():
		tp_label_tween.kill()

	var target_value: float = 1.0 if enabled else 0.0
	set_physics_process(enabled)

	tp_label_tween = create_tween().set_parallel(true)
	tp_label_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	tp_label_tween.tween_property(teleport_time_label, ^"modulate:a", target_value, TIME)
	tp_label_tween.tween_property(
		teleport_time_label,
		^"offset_transform_scale:x",
		target_value,
		TIME,
	)
