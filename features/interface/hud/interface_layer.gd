extends CanvasLayer

const TIME: float = 0.15
const TIME_STRING: String = "%.2fs"

var tp_label_tween: Tween
var uses_label_tween: Tween

@onready var teleport_time_label: Label = $HUDMargin/TeleportTime
@onready var teleport_uses_label: Label = %TeleportUses
@onready var distortion_overlay: ColorRect = %Distortion

var distorting_tween: Tween


func _ready() -> void:
	teleport_time_label.modulate.a = 0.0
	teleport_time_label.offset_transform_scale.x = 0.0

	var material: ShaderMaterial = distortion_overlay.material
	material.set_shader_parameter(&"refraction_strength", 0.0)
	material.set_shader_parameter(&"water_tint", Color.TRANSPARENT)

	set_physics_process(false)

	Globals.teleport_started.connect(set_teleport_label.bind(true))
	Globals.teleport_ended.connect(set_teleport_label.bind(false))

	Globals.player_teleport_started.connect(set_distortion.bind(true))
	Globals.player_teleport_ended.connect(set_distortion.bind(false))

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


func set_distortion(enabled: bool) -> void:
	distortion_overlay.show()

	if distorting_tween:
		distorting_tween.kill()

	distorting_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	distorting_tween.set_parallel()

	var target_strength: float = 0.01 if enabled else 0.0
	var target_tint := Color("ff87a91c") if enabled else Color.TRANSPARENT

	distorting_tween.tween_property(
		distortion_overlay.material,
		^"shader_parameter/refraction_strength",
		target_strength,
		0.2,
	)

	distorting_tween.tween_property(
		distortion_overlay.material,
		^"shader_parameter/water_tint",
		target_tint,
		0.2,
	)
