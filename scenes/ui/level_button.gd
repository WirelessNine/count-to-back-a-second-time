extends Button

@onready var id_label: Label = %IDLabel
@onready var time_label: Label = %TimeLabel


func set_id(id: int) -> void:
	id_label.text = str(id)


func set_time(time: float) -> void:
	time_label.text = "%.2fs" % time
	time_label.modulate.a = 0.5 if time < 0.1 else 1.0
