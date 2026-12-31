extends MarginContainer

var bobbing_tween: Tween

var is_starting_level: bool = false

var level_buttons: Array[Button]

@onready var title_rect: TextureRect = %Title
@onready var levels_v_box: VBoxContainer = %LevelsVBox
@onready var levels_grid: GridContainer = %LevelsGrid
@onready var prompt_label: Label = %Prompt

@onready var total_time_label: Label = %TotalTime


func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	level_buttons.assign(levels_grid.get_children())

	if not Globals.has_title_screen_started:
		play_bobbing_tween()
	else:
		prompt_label.hide()
		levels_v_box.show()

	_connect_button_signals()
	update_buttons_visuals()
	calculate_total_time()

	Globals.stop_level_time()
	Transition.fade_out()


func _input(event: InputEvent) -> void:
	if not (event is InputEventKey or event is InputEventScreenTouch):
		return

	if not Globals.has_title_screen_started:
		Globals.has_title_screen_started = true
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


func start_level(scene: PackedScene) -> void:
	Transition.fade_in()

	await Transition.transition_finished

	get_tree().change_scene_to_packed(scene)


func update_buttons_visuals() -> void:
	for x: Button in level_buttons:
		var idx: int = x.get_index()

		if not idx in Globals.level_statuses:
			continue

		x.set_id(idx + 1)
		x.set_time(Globals.level_times[idx])

		var status: Globals.CompletionStatus = Globals.level_statuses[idx]

		match status:
			Globals.CompletionStatus.UNCOMPLETED:
				x.theme_type_variation = &""
			Globals.CompletionStatus.COMPLETED:
				x.theme_type_variation = &"button_completed"
			Globals.CompletionStatus.STAR:
				x.theme_type_variation = &"button_star"


func calculate_total_time() -> void:
	var total_time: float = 0.0

	for x: int in Globals.level_times:
		var time: float = Globals.level_times[x]

		if time < 0.1:
			total_time = 0.0
			break

		total_time += time

	total_time_label.visible = total_time > 0.0
	if total_time > 0.0:
		total_time_label.text = "Total Time: %.2fs" % total_time


func _connect_button_signals() -> void:
	for x: Button in level_buttons:
		var idx: int = x.get_index()

		if idx > Globals.LEVELS.size() - 1:
			continue

		x.pressed.connect(start_level.bind(Globals.get_level(idx)))
