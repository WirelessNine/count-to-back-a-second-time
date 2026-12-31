class_name Player2D
extends CharacterBody2D

##Emitted when the player touches a hazard (e.g. spikes).
signal hazard_entered

const ICE_SOLIDS_LAYER: int = 1 << 3
const ICE_REDUCTION: float = 0.05

const SPEED: float = 120.0
const JUMP_FORCE: float = -300.0
const JUMP_REDUCTION: float = 0.5

const PUSH_FORCE: float = 10.0

const SLOPE_UP_BOOST: float = 0.5
const SLOPE_DOWN_BOOST: float = 0.8

const SPIN_SPEED: float = 5.0
const SPIN_LAND_SPEED: float = 20.0

const GROUND_ACCELERATION: float = 18.0
const GROUND_FRICTION: float = 18.0

const AIR_ACCELERATION: float = 3.0
const AIR_FRICTION: float = 0.5

const GRAVITY: float = 900.0

var gravity_direction: float = 1.0

var look_direction: float = 1.0
var axis_direction: float = 0.0

var jump_orb_touching: Area2D

var is_jump_buffered: bool = false
var can_jump: bool = true

var is_in_phase_mode: bool = false

@onready var sprite: AnimatedSprite2D = %Sprite

@onready var jump_pad_area: Area2D = %JumpPadArea

@onready var death_particles: CPUParticles2D = %DeathParticles
@onready var death_phase_particles: CPUParticles2D = %DeathPhaseParticles
@onready var phase_particles: CPUParticles2D = %PhaseParticles
@onready var dust_particles: CPUParticles2D = %DustParticles
@onready var ground_particles: CPUParticles2D = %GroundParticles

@onready var coyote_timer: Timer = %CoyoteTimer
@onready var reaction_timer: Timer = %ReactionTimer

@onready var jump_sfx: AudioStreamPlayer = %JumpSFX
@onready var land_sfx: AudioStreamPlayer = %LandSFX
@onready var land_heavy_sfx: AudioStreamPlayer = %LandHeavySFX


func _physics_process(delta: float) -> void:
	_handle_movement(delta)
	_handle_jumping(delta)
	_handle_visuals(delta)

	var was_on_floor: bool = is_on_floor()
	var fall_speed: float = velocity.y * gravity_direction

	move_and_slide()

	if not was_on_floor and is_on_floor() and fall_speed > 200.0:
		if not jump_pad_area.has_overlapping_areas():
			_handle_landing(fall_speed)


##The player is peacefully put to sleep.
func kill() -> void:
	set_physics_process(false)
	sprite.set_instance_shader_parameter(&"flash", true)

	await get_tree().create_timer(0.1).timeout

	sprite.hide()

	if not is_in_phase_mode:
		death_particles.emitting = true
	else:
		death_phase_particles.emitting = true


func get_acceleration() -> float:
	return GROUND_ACCELERATION if is_on_floor() else AIR_ACCELERATION


func get_friction() -> float:
	return GROUND_FRICTION if is_on_floor() else AIR_FRICTION


func set_phase_visuals(enabled: bool) -> void:
	phase_particles.emitting = enabled
	sprite.set_instance_shader_parameter(&"flash", true)
	await get_tree().create_timer(0.1).timeout
	sprite.set_instance_shader_parameter(&"flash", false)

	is_in_phase_mode = enabled
	sprite.set_instance_shader_parameter(&"invert", enabled)

	modulate = Color(1.095, 1.095, 1.095, 1.0) if enabled else Color.WHITE


func flip_gravity() -> void:
	gravity_direction *= -1.0
	up_direction = Vector2(0.0, -gravity_direction)
	can_jump = false


func _handle_movement(delta: float) -> void:
	axis_direction = Input.get_axis(&"left", &"right")

	var applied_force: float = get_acceleration() if axis_direction else get_friction()

	applied_force *= _check_for_ice()

	var movement_weight: float = 1.0 - exp(-applied_force * delta)

	if not is_on_floor():
		var max_speed: float = maxf(SPEED, abs(velocity.x)) * axis_direction
		velocity.x = lerpf(velocity.x, max_speed, movement_weight)
		return

	var floor_normal: Vector2 = get_floor_normal()

	if floor_normal == Vector2.ZERO:
		floor_normal = up_direction

	if absf(floor_normal.x) < 0.1:
		floor_normal.x = 0.0
	floor_normal = floor_normal.normalized()

	var axis_vector := Vector2(axis_direction, 0.0)

	var slope_slide: Vector2 = axis_vector.slide(floor_normal).normalized()
	var slope_steepness: float = absf(floor_normal.x)
	var speed: float = SPEED

	var moving_down: bool = (
		(axis_direction > 0.0 and floor_normal.x > 0.0)
		or (axis_direction < 0.0 and floor_normal.x < 0.0)
	)

	if moving_down:
		speed *= 1.0 + SLOPE_DOWN_BOOST * slope_steepness
	else:
		speed *= 1.0 + SLOPE_UP_BOOST * slope_steepness

	var target_velocity: Vector2 = slope_slide * speed
	velocity.x = lerpf(velocity.x, target_velocity.x, movement_weight)


func _handle_pushing() -> void:
	for x: int in get_slide_collision_count():
		var collision: KinematicCollision2D = get_slide_collision(x)
		var body: Object = collision.get_collider()

		if body is RigidBody2D:
			var push_direction := Vector2(-collision.get_normal().x, 0.0)
			if push_direction == Vector2.ZERO:
				push_direction = Vector2(signf(velocity.x), 0.0)

			body.apply_central_impulse(push_direction * PUSH_FORCE)


func _handle_jumping(delta: float) -> void:
	if not is_on_floor():
		if coyote_timer.is_stopped():
			coyote_timer.start()
	else:
		can_jump = true

		if not coyote_timer.is_stopped():
			coyote_timer.stop()

	velocity.y += GRAVITY * gravity_direction * delta

	is_jump_buffered = Input.is_action_pressed(&"jump")

	if is_jump_buffered and can_jump:
		can_jump = false
		velocity.y = JUMP_FORCE * gravity_direction

		jump_sfx.play()

	elif Input.is_action_just_pressed(&"jump") and jump_orb_touching:
		jump_orb_touching.activate(self)

	if Input.is_action_just_released(&"jump") and (velocity.y * gravity_direction) < 0.0:
		velocity.y *= JUMP_REDUCTION


func _handle_visuals(delta: float) -> void:
	if axis_direction > 0.0:
		look_direction = 1.0
	elif axis_direction < 0.0:
		look_direction = -1.0

	sprite.flip_h = look_direction < 0.0

	if not is_on_floor():
		var rotation_weight: float = 1.0 - exp(-SPIN_SPEED * delta)
		sprite.rotation += rotation_weight * look_direction * gravity_direction
	else:
		var floor_normal: Vector2 = get_floor_normal()
		var half_pi: float = PI / 2.0

		var floor_angle: float = floor_normal.angle() + half_pi
		var relative_rotation: float = sprite.rotation - floor_angle
		var rounded_rotation: float = roundf(relative_rotation / half_pi) * half_pi

		var target_rotation: float = floor_angle + rounded_rotation
		var rotation_weight: float = 1.0 - exp(-SPIN_LAND_SPEED * delta)

		sprite.rotation = lerp_angle(sprite.rotation, target_rotation, rotation_weight)


func _handle_landing(fall_speed: float) -> void:
	if fall_speed < 250:
		land_sfx.volume_db = -15.0
	elif fall_speed < 350.0:
		land_sfx.volume_db = -10.0
	else:
		land_sfx.volume_db = 0.0

	if fall_speed > 450.0:
		Globals.shake_camera.emit(5.0)
		dust_particles.emitting = true
		ground_particles.emitting = true
		land_heavy_sfx.play()

	land_sfx.play()


func _check_for_ice() -> float:
	if not is_on_floor():
		return 1.0

	for x: int in get_slide_collision_count():
		var collision: KinematicCollision2D = get_slide_collision(x)
		if collision.get_normal().angle_to(up_direction) <= floor_max_angle:
			var rid: RID = collision.get_collider_rid()

			if not PhysicsServer2D.body_get_direct_state(rid):
				return 1.0

			var layer_mask: int = PhysicsServer2D.body_get_collision_layer(rid)

			if (layer_mask & ICE_SOLIDS_LAYER) == 0:
				return 1.0

	return ICE_REDUCTION


func _on_coyote_timer_timeout() -> void:
	can_jump = false


func _on_hurt_box_body_entered(_body: Node2D) -> void:
	hazard_entered.emit()


func _on_hurt_box_area_entered(_area: Area2D) -> void:
	hazard_entered.emit()


func _on_reaction_timer_timeout() -> void:
	var random_value: float = randf()

	if random_value >= 0.30:
		sprite.play(&"blink")
	elif random_value >= 0.20:
		sprite.play(&"scared")
	elif random_value >= 0.10:
		sprite.play(&"angry")
	else:
		sprite.play(&"shocked")

	reaction_timer.start(randf_range(6.0, 12.0))
