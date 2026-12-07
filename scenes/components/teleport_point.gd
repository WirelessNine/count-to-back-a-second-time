extends Sprite2D

const TIME: float = 0.3

var tween: Tween


func _ready() -> void:
	hide()


func play_spawn_animation() -> void:
	if tween and tween.is_valid():
		tween.kill()

	modulate.a = 0.0
	scale = Vector2.ONE * 1.8

	show()

	tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	tween.set_parallel(true)
	tween.tween_property(self, ^"scale", Vector2.ONE, TIME)
	tween.tween_property(self, ^"modulate:a", 1.0, TIME)


func play_remove_animation() -> void:
	if tween and tween.is_valid():
		tween.kill()

	tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	tween.set_parallel(true)
	tween.tween_property(self, ^"scale", Vector2.ONE * 1.8, TIME)
	tween.tween_property(self, ^"modulate:a", 0.0, TIME)

	tween.set_parallel(false)
	tween.tween_callback(hide)
