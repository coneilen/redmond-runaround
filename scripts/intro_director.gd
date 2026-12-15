class_name IntroDirector
extends Node3D

signal finished

# Zero-based quarter-note cues for Quirky Cartoon Romp. Bar 16 loses a
# beat (3/4); bar 24 gives it back (5/4) as the donut lands on Hansel.
const BEAT := 60.0 / 174.0
const CUTS := [0, 12, 28, 44, 63, 79, 96, 108, 120, 128]
const INTRO_DURATION := 128 * BEAT
const INK := Color("221b39")
const GOLD := Color("ffda49")

var active := true
var cinematic_camera: Camera3D
var overlay: CanvasLayer
var music: AudioStreamPlayer
var stage := preload("res://scripts/intro_stage.gd").new()
var _elapsed := 0.0
var _hidden: Array[Node3D] = []
var _engine: AudioStreamPlayer3D
var _engine_gain: float
var _clouds: IntroClouds
var _logo: VBoxContainer
var _flash: ColorRect
var _stamp: Label
var _skip: Button
var _countdown: Label
var _sync_to_music := false
var _latency := 0.0

func _ready() -> void:
	var game = get_parent()
	# The actors and props are visual doubles. Never move gameplay bodies or
	# run pickup triggers to stage a gag. Only restore things we actually hid.
	for node in [game.player, game.car, game.world.rooftop_donut] + game.world.npcs.values() + game.world.interactables.values() + game.pickups + game.bonus_cards + game.traffic:
		if node.visible:
			_hidden.append(node)
			node.hide()
	_engine = game.car.engine_player
	_engine_gain = _engine.volume_db
	_engine.volume_db = -80
	add_child(stage)
	cinematic_camera = Camera3D.new()
	cinematic_camera.name = "IntroCamera"
	cinematic_camera.near = 0.12
	cinematic_camera.far = 450
	stage.add_child(cinematic_camera)
	cinematic_camera.current = true
	stage.build(cinematic_camera, game.world.rooftop_donut)
	_build_overlay()
	seek_picture(0.0)
	music = AudioStreamPlayer.new()
	music.name = "IntroTheme"
	music.volume_db = -3.0
	add_child(music)
	music.stream = load("res://assets/audio/intro_theme.wav")
	_sync_to_music = DisplayServer.get_name() != "headless" and not "--fixed-fps" in OS.get_cmdline_args() and not "--write-movie" in OS.get_cmdline_args()
	_latency = AudioServer.get_output_latency()
	music.play()

func _build_overlay() -> void:
	overlay = CanvasLayer.new()
	overlay.layer = 100
	add_child(overlay)
	var root := Control.new()
	overlay.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for top in [true, false]:
		var bar := ColorRect.new()
		bar.color = Color("100e1c")
		root.add_child(bar)
		bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE if top else Control.PRESET_BOTTOM_WIDE)
		if top:
			bar.offset_bottom = 52
		else:
			bar.offset_top = -52
	_clouds = IntroClouds.new()
	root.add_child(_clouds)
	_clouds.set_process(false)
	var center := CenterContainer.new()
	root.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_logo = VBoxContainer.new()
	_logo.add_theme_constant_override("separation", -28)
	center.add_child(_logo)
	_lettering(_logo, "REDMOND", 108, GOLD)
	_lettering(_logo, "RUNAROUND", 131, GOLD)
	_lettering(_logo, "THE GREAT DONUT GETAWAY", 35, Color.WHITE)
	_countdown = _lettering(root, "", 51, Color.WHITE)
	_countdown.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_countdown.offset_top = -169
	_countdown.offset_bottom = -69
	_stamp = _lettering(root, "EMPLOYEE OF THE MONTH", 54, GOLD)
	_stamp.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_stamp.offset_top = -169
	_stamp.offset_bottom = -69
	_flash = ColorRect.new()
	root.add_child(_flash)
	_flash.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_skip = Button.new()
	_skip.text = "SKIP INTRO  »"
	_skip.flat = true
	_skip.tooltip_text = "Enter / Space / Escape / E / gamepad A or Start"
	_skip.add_theme_font_size_override("font_size", 17)
	_skip.add_theme_color_override("font_color", Color.WHITE)
	_skip.add_theme_color_override("font_outline_color", INK)
	_skip.add_theme_constant_override("outline_size", 5)
	root.add_child(_skip)
	_skip.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_skip.offset_left = -190
	_skip.offset_right = -16
	_skip.offset_top = 3
	_skip.offset_bottom = 49
	_skip.pressed.connect(finish_intro)

func _lettering(parent: Control, text: String, points: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", points)
	label.add_theme_color_override("font_color", color)
	label.add_theme_color_override("font_outline_color", INK)
	label.add_theme_constant_override("outline_size", maxi(7, points / 7))
	label.add_theme_color_override("font_shadow_color", Color("ed4856"))
	label.add_theme_constant_override("shadow_offset_y", points / 10)
	label.add_theme_constant_override("shadow_offset_x", points / 20)
	parent.add_child(label)
	return label

func _process(delta: float) -> void:
	if not active:
		return
	var next := _elapsed + delta
	# Compensate for shader warmup and slow frames. Offline captures and
	# headless tests have their own clock, independent of the audio device.
	if music.playing and _sync_to_music:
		var heard := music.get_playback_position() + AudioServer.get_time_since_last_mix() - _latency
		if heard > 0 and absf(heard - next) > 0.045:
			next = maxf(_elapsed, heard)
	seek_picture(next)
	if _elapsed >= INTRO_DURATION:
		finish_intro()

func seek_picture(seconds: float) -> void:
	_elapsed = clampf(seconds, 0.0, INTRO_DURATION)
	var beat := snappedf(_elapsed / BEAT, 0.00001)
	var shot := 0
	while shot < CUTS.size() - 2 and beat >= CUTS[shot+1]:
		shot += 1
	var fraction := inverse_lerp(CUTS[shot], CUTS[shot+1], beat)
	stage.perform(shot, fraction)
	_clouds.clock = _elapsed
	_clouds.parting = smoothstep(0.7, 10.5, beat)
	_clouds.modulate.a = 1.0 - smoothstep(9.5, 12.0, beat)
	_clouds.visible = shot == 0
	_logo.visible = _clouds.visible
	_logo.pivot_offset = _logo.size * 0.5
	var fly := smoothstep(9.0, 11.75, beat)
	var pop := smoothstep(0.05, 0.67, _elapsed)
	_logo.modulate.a = pop * (1.0 - fly)
	_logo.scale = Vector2.ONE * (0.52 + 0.48 * pop + 0.09 * sin(9 * _elapsed) * exp(-_elapsed) + 2.8 * fly)
	_logo.rotation = -0.068 + 0.08 * sin(_elapsed * 6) * exp(-_elapsed)
	_countdown.visible = beat >= 114 and beat < 123
	if _countdown.visible:
		var count := (beat-114)/3
		_countdown.text = "SAY CHEESE!   %d" % (3-int(count))
		_countdown.modulate.a = 1.0-smoothstep(0.55,1.0,fmod(count,1.0))
	_stamp.visible = beat >= 124
	_stamp.pivot_offset = _stamp.size * 0.5
	_stamp.rotation = -0.045
	_stamp.scale = Vector2.ONE * (1.0 + 0.65 * (1.0 - smoothstep(124, 124.65, beat)))
	_flash.color = Color(1, 1, 1, 1.0 - smoothstep(123, 123.95, beat)) if beat >= 123 else Color.TRANSPARENT
	if beat > 127:
		_flash.color = Color(0, 0, 0, smoothstep(127, 128, beat))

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
		finish_intro()

func finish_intro() -> void:
	if not active:
		return
	active = false
	set_process(false)
	music.stop()
	overlay.hide()
	stage.hide()
	for node in _hidden:
		if is_instance_valid(node):
			node.show()
	_engine.volume_db = _engine_gain
	call_deferred("_retire")
	finished.emit()

func _retire() -> void:
	# Let the mixer retire the WAV voice before freeing the director.
	await get_tree().create_timer(0.1).timeout
	queue_free()

func _exit_tree() -> void:
	if is_instance_valid(music):
		music.stop()
		music.stream = null
