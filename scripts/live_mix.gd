class_name LiveMix
extends Node
## Zeke's three-channel broadcast desk. Open the named microphone before the
## cue expires; a wrong channel causes comic feedback and repeats the cue.

signal finished
signal aborted

const CHANNELS := ["HANSEL", "ANDREW", "JOHN"]
var active := false
var game: Node
var cues: Array = []
var actors: Dictionary = {}
var index := 0
var cue_time := 0.0
var mistakes := 0
var overlay: CanvasLayer
var quote: Label
var speaker: Label
var status: Label
var bar: ProgressBar
var buttons: Array[Button] = []
var counter: Label
var camera: Camera3D
var _hud_was := false
var _crowd_was := false
var _mouse := Input.MOUSE_MODE_VISIBLE

func setup(game_ref: Node, cast: Dictionary) -> void:
	game = game_ref
	actors = cast
	cues = [
		{"channel": 0, "length": 5.0, "text": "Everything you are about to hear is a floor."},
		{"channel": 1, "length": 5.0, "text": "I have the clause. Read the clause. Not the floor."},
		{"channel": 2, "length": 4.2, "text": "Hic. Hic. Hic-hic."},
		{"channel": 0, "length": 5.5, "text": "Technically... there is no floor."},
		{"channel": 1, "length": 5.0, "text": "Refunds for everyone. Even the raccoon."}
	]
	camera = Camera3D.new()
	camera.near = 0.08
	camera.far = 100.0
	add_child(camera)
	_build_overlay()

func begin() -> void:
	active = true
	game.missions.timer_hold = true
	index = 0
	cue_time = 0
	mistakes = 0
	_hud_was = game.hud.root.visible
	_crowd_was = game.crowd.visible
	_mouse = Input.mouse_mode
	game.player.controls_enabled = false
	game.car.controls_enabled = false
	game.chase_camera.input_enabled = false
	game.hud.root.hide()
	game.crowd.hide()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	camera.global_position = Vector3(129.6, 2.75, -171.6)
	camera.look_at(Vector3(129.6, 2.0, -175.4))
	camera.fov = 76.0
	camera.current = true
	overlay.show()
	_show_cue()

func _build_overlay() -> void:
	overlay = CanvasLayer.new()
	overlay.layer = 58
	add_child(overlay)
	var root := Control.new()
	overlay.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var title := Label.new()
	title.text = "RAINCHECK TV  /  ZEKE'S MIXING DESK"
	title.add_theme_font_size_override("font_size", 24)
	title.add_theme_color_override("font_color", Color("ffda64"))
	title.add_theme_color_override("font_outline_color", Color("241c36"))
	title.add_theme_constant_override("outline_size", 7)
	root.add_child(title)
	title.position = Vector2(28, 24)
	counter = Label.new()
	counter.add_theme_font_size_override("font_size", 17)
	counter.add_theme_color_override("font_color", Color("fff3d7"))
	counter.add_theme_color_override("font_outline_color", Color("241c36"))
	counter.add_theme_constant_override("outline_size", 5)
	root.add_child(counter)
	counter.position = Vector2(30, 66)
	var panel := PanelContainer.new()
	root.add_child(panel)
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = -500
	panel.offset_right = 500
	panel.offset_top = -350
	panel.offset_bottom = -24
	var style := StyleBoxFlat.new()
	style.bg_color = Color("fff3d7f5")
	style.set_corner_radius_all(18)
	style.content_margin_left = 24
	style.content_margin_right = 24
	style.content_margin_top = 18
	style.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 13)
	panel.add_child(box)
	speaker = Label.new()
	speaker.add_theme_font_size_override("font_size", 22)
	speaker.add_theme_color_override("font_color", Color("a33650"))
	box.add_child(speaker)
	quote = Label.new()
	quote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quote.custom_minimum_size.y = 74
	quote.add_theme_font_size_override("font_size", 28)
	quote.add_theme_color_override("font_color", Color("261f39"))
	box.add_child(quote)
	bar = ProgressBar.new()
	bar.show_percentage = false
	bar.max_value = 5.0
	box.add_child(bar)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 12)
	box.add_child(row)
	for i in range(3):
		var button := Button.new()
		button.text = "%d  %s" % [i + 1, CHANNELS[i]]
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.custom_minimum_size.y = 58
		button.add_theme_font_size_override("font_size", 19)
		button.add_theme_stylebox_override("normal", _style(Color("203d53")))
		button.add_theme_stylebox_override("hover", _style(Color("32667a")))
		button.add_theme_stylebox_override("pressed", _style(Color("3a9c86")))
		button.add_theme_stylebox_override("focus", _style(Color("a33650")))
		button.pressed.connect(choose.bind(i))
		row.add_child(button)
		buttons.append(button)
	status = Label.new()
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status.add_theme_font_size_override("font_size", 17)
	status.add_theme_color_override("font_color", Color("a33650"))
	box.add_child(status)
	var hint := Label.new()
	hint.text = "Press 1, 2 or 3 — or click a microphone. Esc steps away."
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 14)
	hint.add_theme_color_override("font_color", Color("4a4160"))
	box.add_child(hint)
	overlay.hide()

func _style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(12)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 9
	style.content_margin_bottom = 9
	return style

func _show_cue() -> void:
	if index >= cues.size():
		_finish()
		return
	cue_time = 0.0
	var cue: Dictionary = cues[index]
	speaker.text = "ON AIR: " + CHANNELS[cue.channel]
	quote.text = "“" + cue.text + "”"
	bar.max_value = cue.length
	bar.value = 0
	counter.text = "CUE %d / %d" % [index + 1, cues.size()]
	status.text = "Open %s's microphone!" % CHANNELS[cue.channel]
	for i in range(buttons.size()):
		buttons[i].modulate = Color.WHITE if i == cue.channel else Color(0.8, 0.85, 0.9)
	for name in actors:
		actors[name].speech_time = 0.0

func _process(delta: float) -> void:
	if not active or index >= cues.size():
		return
	cue_time += delta
	bar.value = cue_time
	var cue: Dictionary = cues[index]
	var speaker_actor: CartoonCharacter = actors.get(CHANNELS[cue.channel].capitalize())
	if speaker_actor:
		speaker_actor.speech_time = 0.4
		speaker_actor.animate(delta, 0.0)
	if cue_time >= float(cue.length):
		mistakes += 1
		status.text = "DEAD AIR! Zeke rewinds the cue. Try the highlighted channel."
		cue_time = 0.0

func choose(channel: int) -> void:
	if not active or index >= cues.size():
		return
	var cue: Dictionary = cues[index]
	if channel == int(cue.channel):
		status.text = "Clean audio. Zeke nods."
		index += 1
		if index >= cues.size():
			_finish()
		else:
			_show_cue()
	else:
		mistakes += 1
		cue_time = 0.0
		status.text = "FEEDBACK! That was the %s mic. Zeke starts the cue again." % CHANNELS[channel]

func _unhandled_input(event: InputEvent) -> void:
	if not active or not event.is_pressed() or event.is_echo():
		return
	if event is InputEventKey:
		match event.physical_keycode:
			KEY_1, KEY_KP_1: choose(0)
			KEY_2, KEY_KP_2: choose(1)
			KEY_3, KEY_KP_3: choose(2)
			KEY_ESCAPE: abort()
	elif event is InputEventJoypadButton:
		if event.button_index == JOY_BUTTON_X:
			choose(cues[index].channel)
		elif event.button_index == JOY_BUTTON_B or event.button_index == JOY_BUTTON_START:
			abort()

func _restore() -> void:
	active = false
	overlay.hide()
	game.missions.timer_hold = false
	game.hud.root.visible = _hud_was
	game.crowd.visible = _crowd_was
	game.chase_camera.camera.current = true
	game.chase_camera.input_enabled = true
	game.player.controls_enabled = not game.in_car
	game.car.controls_enabled = game.in_car
	Input.mouse_mode = _mouse

func _finish() -> void:
	_restore()
	finished.emit()

func abort() -> void:
	_restore()
	aborted.emit()
