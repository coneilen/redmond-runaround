class_name StoryScene
extends Node3D
## Short, skippable in-engine scene. Actors are doubles; gameplay state is
## captured and restored exactly once, whether the scene ends or is skipped.

signal finished

var active := true
var game: Node
var shots: Array = []
var actors: Dictionary[String, CartoonCharacter] = {}
var camera: Camera3D
var overlay: CanvasLayer
var speaker_label: Label
var line_label: Label
var progress: ProgressBar
var _elapsed := 0.0
var _duration := 0.0
var _shot_index := -1
var _hidden: Array[Node3D] = []
var _crowd_was := false
var _hud_was := false
var _player_controls := false
var _car_controls := false
var _camera_input := false
var _mouse_mode := Input.MOUSE_MODE_VISIBLE
var _music_gain := 0.0
var _engine_gain := 0.0
var _was_paused := false
var _done := false

func setup(game_ref: Node, actor_names: Array, shot_list: Array) -> void:
	game = game_ref
	shots = shot_list
	for shot in shots:
		_duration += float(shot.get("length", 4.0))
	for person in actor_names:
		var actor := CartoonCharacter.new()
		actor.name = person
		add_child(actor)
		actor.configure(CastData.by_name(person), false)
		actors[person] = actor

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_was_paused = get_tree().paused
	get_tree().paused = false
	_player_controls = game.player.controls_enabled
	_car_controls = game.car.controls_enabled
	_camera_input = game.chase_camera.input_enabled
	_hud_was = game.hud.root.visible
	_crowd_was = game.crowd.visible
	_mouse_mode = Input.mouse_mode
	_music_gain = game.music_player.volume_db
	_engine_gain = game.car.engine_player.volume_db
	game.player.controls_enabled = false
	game.car.controls_enabled = false
	game.chase_camera.input_enabled = false
	game.hud.root.hide()
	game.crowd.hide()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	game.music_player.volume_db = _music_gain - 9.0
	game.car.engine_player.volume_db = -80.0
	for node in [game.player, game.car] + game.world.npcs.values() + game.traffic + game.missions.objectives:
		if is_instance_valid(node) and node.visible:
			_hidden.append(node)
			node.hide()
	camera = Camera3D.new()
	camera.near = 0.12
	camera.far = 650.0
	camera.fov = 52.0
	add_child(camera)
	camera.current = true
	_build_overlay()
	_apply_shot(0)

func _build_overlay() -> void:
	overlay = CanvasLayer.new()
	overlay.layer = 70
	add_child(overlay)
	var root := Control.new()
	overlay.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for top in [true, false]:
		var bar := ColorRect.new()
		bar.color = Color("161126")
		root.add_child(bar)
		bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE if top else Control.PRESET_BOTTOM_WIDE)
		if top:
			bar.offset_bottom = 54
		else:
			bar.offset_top = -54
	var title := Label.new()
	title.text = "THE DEPARTMENT OF GOING UP"
	title.add_theme_font_size_override("font_size", 15)
	title.add_theme_color_override("font_color", Color("ffda64"))
	root.add_child(title)
	title.position = Vector2(26, 17)
	var panel := PanelContainer.new()
	root.add_child(panel)
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = -480
	panel.offset_right = 480
	panel.offset_top = -184
	panel.offset_bottom = -66
	var style := StyleBoxFlat.new()
	style.bg_color = Color("fff3d7f2")
	style.set_corner_radius_all(16)
	style.content_margin_left = 22
	style.content_margin_right = 22
	style.content_margin_top = 13
	style.content_margin_bottom = 13
	panel.add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	panel.add_child(box)
	speaker_label = Label.new()
	speaker_label.add_theme_font_size_override("font_size", 21)
	speaker_label.add_theme_color_override("font_color", Color("a33650"))
	box.add_child(speaker_label)
	line_label = Label.new()
	line_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	line_label.add_theme_font_size_override("font_size", 23)
	line_label.add_theme_color_override("font_color", Color("261f39"))
	box.add_child(line_label)
	var skip := Button.new()
	skip.text = "SKIP SCENE  »"
	skip.flat = true
	skip.add_theme_font_size_override("font_size", 16)
	skip.add_theme_color_override("font_color", Color.WHITE)
	skip.pressed.connect(finish_scene)
	root.add_child(skip)
	skip.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	skip.offset_left = -190
	skip.offset_right = -20
	skip.offset_top = 6
	skip.offset_bottom = 46
	var hint := Label.new()
	hint.text = "Enter / Space / E / Esc to skip"
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", Color("c4b9d8"))
	root.add_child(hint)
	hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	hint.offset_left = -260
	hint.offset_right = -20
	hint.offset_top = -42
	hint.offset_bottom = -12
	progress = ProgressBar.new()
	progress.show_percentage = false
	progress.max_value = _duration
	root.add_child(progress)
	progress.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	progress.offset_top = -4
	progress.offset_bottom = 0

func _process(delta: float) -> void:
	if not active:
		return
	_elapsed += delta
	progress.value = _elapsed
	if _elapsed >= _duration:
		finish_scene()
		return
	var at := 0.0
	for i in range(shots.size()):
		var shot: Dictionary = shots[i]
		if _elapsed < at + float(shot.get("length", 4.0)):
			if i != _shot_index:
				_apply_shot(i)
			if shot.has("action"):
				shot.action.call(_elapsed - at, self)
			return
		at += float(shot.get("length", 4.0))

func _apply_shot(index: int) -> void:
	_shot_index = index
	var shot: Dictionary = shots[index]
	speaker_label.text = shot.get("speaker", "")
	line_label.text = shot.get("line", "")
	var eye: Vector3 = shot.get("eye", Vector3.ZERO)
	var aim: Vector3 = shot.get("aim", Vector3.UP)
	camera.global_position = eye
	camera.fov = shot.get("fov", 52.0)
	if eye != aim:
		camera.look_at(aim)
	if shot.has("story_time"):
		game.world.sights.story_time = shot.story_time
	for entry in shot.get("cast", {}):
		var pose: Array = shot.cast[entry]
		pose_actor(entry, pose[0], pose[1] if pose.size() > 1 else PI, pose[2] if pose.size() > 2 else 0.0, pose[3] if pose.size() > 3 else 0.0)

func pose_actor(person: String, pos: Vector3, yaw := PI, arms := 0.0, stride := 0.0, time := 0.0) -> void:
	if not actors.has(person):
		return
	var actor := actors[person]
	actor.show()
	actor.global_position = pos
	actor.rotation = Vector3(0, yaw, 0)
	var swing := sin(time * 14.0) * stride
	actor.left_leg.rotation.x = swing
	actor.right_leg.rotation.x = -swing
	actor.left_arm.rotation = Vector3(-swing, 0, -0.13 - arms)
	actor.right_arm.rotation = Vector3(swing, 0, 0.13 + arms)
	actor.head_root.rotation.z = 0.05 * sin(time * 4.0)
	actor.speech_time = 0.8
	actor.animate(get_process_delta_time(), stride * 6.0)

func _unhandled_input(event: InputEvent) -> void:
	if not active or not event.is_pressed() or event.is_echo():
		return
	var skip := false
	if event is InputEventKey:
		var key: Key = event.physical_keycode if event.physical_keycode != 0 else event.keycode
		skip = key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_ESCAPE, KEY_E]
	elif event is InputEventJoypadButton:
		skip = event.button_index in [JOY_BUTTON_A, JOY_BUTTON_START]
	if skip:
		get_viewport().set_input_as_handled()
		finish_scene()

func finish_scene() -> void:
	if _done:
		return
	_done = true
	active = false
	set_process(false)
	for node in _hidden:
		if is_instance_valid(node):
			node.show()
	game.player.controls_enabled = _player_controls
	game.car.controls_enabled = _car_controls
	game.chase_camera.input_enabled = _camera_input
	game.chase_camera.camera.current = true
	game.hud.root.visible = _hud_was
	game.crowd.visible = _crowd_was
	game.music_player.volume_db = _music_gain
	game.car.engine_player.volume_db = _engine_gain
	game.world.sights.story_time = -1.0
	get_tree().paused = _was_paused
	Input.mouse_mode = _mouse_mode
	if is_instance_valid(overlay):
		overlay.hide()
	finished.emit()
	call_deferred("_retire")

func _retire() -> void:
	await get_tree().create_timer(0.05).timeout
	queue_free()

func _exit_tree() -> void:
	if is_instance_valid(game) and is_instance_valid(game.world):
		game.world.sights.story_time = -1.0
