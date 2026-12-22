@tool
extends StaticBody2D

const TEXTURE_SIZE := Vector2i(16, 16)

const PHASE_TILE_OFF: AtlasTexture = preload("uid://c0tfbpdse07p8")
const PHASE_TILE_ON: AtlasTexture = preload("uid://ckkts4g5wrjd0")

@onready var area_helper: Sprite2D = %AreaHelper
@onready var collision_shape: CollisionShape2D = %CollisionShape

@export var size := Vector2i.ONE:
	set(value):
		size.x = maxi(1, value.x)
		size.y = maxi(1, value.y)

		queue_redraw()

var enabled: bool = true

var _flash_tween: Tween


func _ready() -> void:
	if Engine.is_editor_hint():
		return

	_update_collision_shape()

	area_helper.queue_free()

	Globals.teleport_started.connect(_on_teleport_started)
	Globals.teleport_ended.connect(_on_teleport_ended)


func _draw() -> void:
	var texture: AtlasTexture = PHASE_TILE_ON if enabled else PHASE_TILE_OFF

	var total_size: Vector2 = TEXTURE_SIZE * size

	var rect := Rect2(-total_size * 0.5, total_size)
	var source: Rect2 = texture.region

	RenderingServer.canvas_item_add_nine_patch(
		get_canvas_item(),
		rect,
		source,
		texture.get_rid(),
		Vector2(5, 5),
		Vector2(5, 5),
		RenderingServer.NINE_PATCH_TILE,
		RenderingServer.NINE_PATCH_TILE,
	)


func play_flash_tween() -> void:
	if _flash_tween and _flash_tween.is_running():
		_flash_tween.kill()

	_flash_tween = create_tween()

	_flash_tween.tween_callback(set_instance_shader_parameter.bind(&"flash", true))
	_flash_tween.tween_interval(0.1)
	_flash_tween.tween_callback(set_instance_shader_parameter.bind(&"flash", false))


func _update_collision_shape() -> void:
	if not collision_shape:
		return

	if not collision_shape.shape:
		collision_shape.shape = RectangleShape2D.new()

	collision_shape.shape.size = TEXTURE_SIZE * size


func _on_teleport_started() -> void:
	enabled = false
	collision_shape.set_deferred(&"disabled", true)

	queue_redraw()


func _on_teleport_ended() -> void:
	enabled = true
	collision_shape.set_deferred(&"disabled", false)

	queue_redraw()
