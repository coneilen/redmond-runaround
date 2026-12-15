class_name StoryScene
extends Node3D
## Short, skippable in-engine scene. Actors are doubles; gameplay state is
## captured and restored exactly once, whether the scene ends or is skipped.

signal finished

const Art := preload("res://scripts/episode_art.gd")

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
	var edge := Art.style(Art.NIGHT,Art.INK,0,0)
	var top := Art.panel(root,edge,Control.PRESET_TOP_WIDE,0,0,0,62)
	Art.panel(root,edge,Control.PRESET_BOTTOM_WIDE,0,-57,0,0)
	var banner := Art.panel(top,Art.style(Art.GOLD,Art.INK,4,13,4),Control.PRESET_TOP_LEFT,27,10,479,77)
	banner.rotation = -.018
	Art.emblem(banner,Vector2(9,9),"up")
	var title := Art.label(banner,"THE DEPARTMENT OF GOING UP",22,Art.INK)
	title.offset_left = 53
	var panel := Art.panel(root,Art.style(Art.PAPER,Art.INK,5,23,6),Control.PRESET_CENTER_BOTTOM,-534,-164,534,-30)
	var badge := Art.panel(panel,Art.style(Art.BERRY,Art.INK,4,13,2),Control.PRESET_TOP_LEFT,21,-24,220,24)
	badge.rotation = -.035
	speaker_label = Art.label(badge,"",21,Art.PAPER,14)
	line_label = Art.label(panel,"",24,Art.INK,30,false)
	line_label.offset_top = 20
	line_label.offset_bottom = -6
	line_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	line_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var skip := Button.new()
	skip.text = "SKIP SCENE  »"
	skip.add_theme_font_size_override("font_size",17)
	skip.add_theme_color_override("font_color",Art.PAPER)
	skip.add_theme_stylebox_override("normal", Art.style(Art.SLATE,Art.PAPER,2,12))
	skip.add_theme_stylebox_override("hover", Art.style(Art.BERRY,Art.GOLD,2,12))
	skip.add_theme_stylebox_override("pressed", Art.style(Art.INK,Art.TEAL,2,12))
	skip.pressed.connect(finish_scene)
	Art.place(top,skip,Control.PRESET_TOP_RIGHT,-191,10,-24,52)
	var hint := Art.label(top,"Enter  /  Space  /  E  /  Esc     •     A  /  Start",15,Art.PAPER,0,false)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint.offset_right = -211
	progress = Art.meter(root,Art.GOLD,Control.PRESET_BOTTOM_WIDE,0,-6,0,0)
	progress.max_value = _duration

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
	var badge := speaker_label.get_parent() as Panel
	badge.size.x = maxf(148, speaker_label.get_minimum_size().x+46)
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
