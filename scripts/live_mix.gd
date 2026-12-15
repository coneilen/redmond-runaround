class_name LiveMix
extends Node
## Zeke's three-channel broadcast desk. Open the named microphone before the
## cue expires; a wrong channel causes comic feedback and repeats the cue.

signal finished
signal aborted

const CHANNELS := ["HANSEL", "ANDREW", "JOHN"]
const Art := preload("res://scripts/episode_art.gd")
const CAPS := [Art.GOLD, Art.TEAL, Color("ff94a0")]
var _tally: Panel
var _meters: Array[Control] = []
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
	var mast := Art.panel(root,Art.style(Art.INK,Art.NIGHT,4,14,5),Control.PRESET_TOP_LEFT,30,25,508,91)
	var logo := Art.panel(mast,Art.style(Art.GOLD,Art.INK,2,11),Control.PRESET_TOP_LEFT,5,5,237,61)
	Art.emblem(logo,Vector2(5,4),"broadcast")
	Art.label(logo,"RAINCHECK TV",21,Art.INK).offset_left = 42
	Art.label(mast,"ZEKE'S MIXING DESK",19,Art.PAPER).offset_left = 230
	var air := Art.panel(root,Art.style(Art.BERRY,Art.NIGHT,4,15,4),Control.PRESET_TOP_RIGHT,-213,26,-32,88)
	_tally = Art.panel(air,Art.style(Art.PAPER,Art.NIGHT,3,16),Control.PRESET_TOP_LEFT,18,17,46,45)
	Art.label(air,"ON AIR",26,Color.WHITE).offset_left = 41
	var desk := Art.panel(root,Art.style(Art.INK,Art.NIGHT,5,24,7),Control.PRESET_CENTER_BOTTOM,-528,-332,528,-20)
	var cue_card := Art.panel(desk,Art.style(Art.PAPER,Art.INK,3,15),Control.PRESET_TOP_WIDE,12,11,-12,89)
	var mic := Art.panel(cue_card,Art.style(Art.BERRY,Art.INK,3,10),Control.PRESET_TOP_LEFT,12,13,172,65)
	speaker = Art.label(mic,"",22,Color.WHITE)
	quote = Art.label(cue_card,"",23,Art.INK,0,false)
	quote.offset_left = 190
	quote.offset_right = -142
	quote.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	quote.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	counter = Art.label(cue_card,"",18,Art.INK)
	counter.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	counter.offset_left = -136
	counter.offset_right = -12
	counter.offset_top = -24
	counter.offset_bottom = 24
	bar = Art.meter(desk,Art.TEAL,Control.PRESET_TOP_WIDE,23,94,-23,106)
	var row := HBoxContainer.new()
	Art.place(desk,row,Control.PRESET_TOP_WIDE,16,116,-16,236)
	row.add_theme_constant_override("separation", 10)
	for i in range(3):
		var button := Button.new()
		button.accessibility_name = "Open %s's microphone (%d)" % [CHANNELS[i], i+1]
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.add_theme_stylebox_override("hover", Art.style(Color("495e82"),Art.PAPER,3,14))
		button.add_theme_stylebox_override("pressed", Art.style(Art.BERRY,Art.GOLD,4,14))
		button.add_theme_stylebox_override("focus", Art.style(Color.TRANSPARENT,Art.PAPER,3,14))
		button.pressed.connect(choose.bind(i))
		row.add_child(button)
		buttons.append(button)
		var face := Control.new()
		_meters.append(face)
		Art.place(button,face,Control.PRESET_FULL_RECT,0,0,0,0)
		face.draw.connect(_draw_channel.bind(face,i))
		var key := Art.panel(button,Art.style(CAPS[i],Art.NIGHT,3,9,2),Control.PRESET_TOP_LEFT,18,19,65,64)
		Art.label(key,str(i+1),24,Art.NIGHT)
		var nameplate := Art.label(button,CHANNELS[i],22,Art.PAPER)
		nameplate.offset_left = 78
		nameplate.offset_bottom = -39
		nameplate.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	status = Art.label(desk,"",19,Art.GOLD)
	status.offset_top = 238
	status.offset_bottom = -38
	var hint := Art.label(desk,"1 / 2 / 3  or  click a channel     •     Gamepad X: open highlighted mic     •     Esc / B: step away",15,Art.PAPER,0,false)
	hint.offset_top = 264
	hint.offset_bottom = -5
	overlay.hide()

func _draw_channel(face: Control, channel: int) -> void:
	var live: bool = active and index < cues.size() and cues[index].channel == channel
	var x := face.size.x - 52
	var h := 34.0 if live else 84.0
	face.draw_rect(Rect2(x-5,15,10,90),Art.NIGHT)
	for tick in range(9):
		var length := 14 if tick%2==0 else 9
		face.draw_rect(Rect2(x+25,19+tick*10,length,2),Art.PAPER)
	face.draw_rect(Rect2(x-23,h-13,46,28),Art.NIGHT)
	face.draw_rect(Rect2(x-20,h-10,40,20),CAPS[channel] if live else Art.PAPER)
	face.draw_rect(Rect2(x-20,h-2,40,4),Art.NIGHT)
	# Stylized VU response follows the cue clock, not the system microphone.
	var level := 0
	if live:
		level = clampi(roundi(11+3*sin(cue_time*18)+2*cos(cue_time*31)),4,16)
	var step := (x-61)/16
	face.draw_rect(Rect2(19,76,step*16+6,26),Art.NIGHT)
	for segment in range(16):
		var tint := Art.TEAL if segment<10 else Art.GOLD if segment<14 else Art.CORAL
		face.draw_rect(Rect2(24+segment*step,81,step-3,16),tint if segment<level else Art.SLATE)

func _show_cue() -> void:
	if index >= cues.size():
		_finish()
		return
	cue_time = 0.0
	var cue: Dictionary = cues[index]
	speaker.text = CHANNELS[cue.channel]
	quote.text = "“" + cue.text + "”"
	bar.max_value = cue.length
	bar.value = 0
	counter.text = "CUE %d / %d" % [index + 1, cues.size()]
	status.text = "Open %s's microphone!" % CHANNELS[cue.channel]
	for i in range(buttons.size()):
		var live := i == int(cue.channel)
		buttons[i].add_theme_stylebox_override("normal", Art.style(Color("365578") if live else Color("303452"),CAPS[i] if live else Art.NIGHT,4,14))
		_meters[i].queue_redraw()
	for name in actors:
		actors[name].speech_time = 0.0

func _process(delta: float) -> void:
	if not active or index >= cues.size():
		return
	cue_time += delta
	bar.value = cue_time
	var cue: Dictionary = cues[index]
	_tally.modulate.a = .86+.14*cos(cue_time*6)
	_meters[cue.channel].queue_redraw()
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
