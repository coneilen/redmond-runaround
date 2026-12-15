class_name IntroDirector
extends Node3D

signal finished

const INTRO_DURATION := 18.0
const NAVY := Color("142b40")
const CREAM := Color("fff0b5")
const CORAL := Color("e65e58")
const TEAL := Color("73d9ca")

var active := true
var cinematic_camera: Camera3D
var overlay: CanvasLayer
var music: AudioStreamPlayer

var _elapsed := 0.0
var _root: Control
var _tour_ui: Control
var _clouds: IntroClouds
var _logo: VBoxContainer
var _logo_root: Control
var _top_bar: ColorRect
var _bottom_bar: ColorRect
var _caption_panel: PanelContainer
var _caption_kicker: Label
var _caption_title: Label
var _caption_detail: Label
var _progress: ProgressBar
var _skip_button: Button
var _shot_index := -2
var _player_car: Node3D

var _shots: Array[Dictionary] = [
	{
		"start": 3.0, "end": 5.65,
		"from": Vector3(-70, 13, 14), "to": Vector3(-34, 8.5, 9),
		"look_from": Vector3(-48, 4.7, -16), "look_to": Vector3(-47, 5.0, -15),
		"fov": 55.0, "fov_end": 47.0,
		"title": "BYTE SIZE MART",
		"detail": "Open 25 hours. Somehow still out of everything."
	},
	{
		"start": 5.65, "end": 8.25,
		"from": Vector3(60, 12, -10), "to": Vector3(22, 8.5, -7),
		"look_from": Vector3(40, 4.0, 17), "look_to": Vector3(39, 4.5, 17),
		"fov": 53.0, "fov_end": 46.0,
		"title": "THE CACHE BAR",
		"detail": "Where happy accidents come with a twist."
	},
	{
		"start": 8.25, "end": 10.85,
		"from": Vector3(-66, 15, 39), "to": Vector3(-12, 11, 44),
		"look_from": Vector3(-35, 5.5, 75), "look_to": Vector3(-34, 5.0, 74),
		"fov": 56.0, "fov_end": 49.0,
		"title": "REDMOND RIDGE SCHOOL",
		"detail": "Home of the wonderfully Resilient Raccoons."
	},
	{
		"start": 10.85, "end": 13.45,
		"from": Vector3(14, 16, -39), "to": Vector3(64, 10, -44),
		"look_from": Vector3(40, 6.5, -75), "look_to": Vector3(40, 6.0, -74),
		"fov": 55.0, "fov_end": 46.0,
		"title": "INFINITE LOOP",
		"detail": "Innovating innovation since the last reboot."
	},
	{
		"start": 13.45, "end": 18.0,
		"from": Vector3(-52, 5.5, 13), "to": Vector3(-15, 3.8, 10),
		"look_from": Vector3(-31, 1.1, 0), "look_to": Vector3(-31, 1.1, 0),
		"fov": 57.0, "fov_end": 48.0,
		"title": "MAIN STREET",
		"detail": "One red car. Absolutely no sensible shortcuts."
	}
]

func _ready() -> void:
	_build_camera()
	_build_overlay()
	_build_audio()
	var parent_node := get_parent()
	if is_instance_valid(parent_node):
		_player_car = parent_node.get_node_or_null("PlayerCar") as Node3D
	_update_camera()
	_update_overlay()

func _build_camera() -> void:
	cinematic_camera = Camera3D.new()
	cinematic_camera.name = "IntroCamera"
	cinematic_camera.near = 0.12
	cinematic_camera.far = 450.0
	cinematic_camera.fov = 53.0
	cinematic_camera.current = true
	add_child(cinematic_camera)

func _build_overlay() -> void:
	overlay = CanvasLayer.new()
	overlay.layer = 100
	add_child(overlay)
	_root = Control.new()
	_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.add_child(_root)
	_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	_tour_ui = Control.new()
	_tour_ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_tour_ui)
	_tour_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_build_letterbox()
	_build_caption()

	_clouds = IntroClouds.new()
	_root.add_child(_clouds)
	_build_logo()
	_build_skip_button()

func _build_letterbox() -> void:
	_top_bar = ColorRect.new()
	_top_bar.color = NAVY
	_top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tour_ui.add_child(_top_bar)
	_top_bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_top_bar.offset_bottom = 76.0

	_bottom_bar = ColorRect.new()
	_bottom_bar.color = NAVY
	_bottom_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_tour_ui.add_child(_bottom_bar)
	_bottom_bar.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_bottom_bar.offset_top = -76.0

	var brand := _label(_top_bar, "REDMOND RUNAROUND", 18, CREAM)
	brand.position = Vector2(42, 18)
	brand.add_theme_constant_override("outline_size", 0)
	var edition := _label(_top_bar, "A SMALL TOWN  /  A BIG TO-DO LIST", 12, TEAL)
	edition.position = Vector2(43, 46)

	var tour := _label(_top_bar, "THE EXTREMELY UNOFFICIAL TOWN TOUR", 13, Color("b8d5d7"))
	tour.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tour.anchor_left = 0.5
	tour.anchor_right = 0.5
	tour.offset_left = -270.0
	tour.offset_right = 70.0
	tour.offset_top = 28.0
	tour.offset_bottom = 51.0

	var hint := _label(_bottom_bar, "ENTER / SPACE / ESC / E    •    GAMEPAD A / START", 12, Color("b8d5d7"))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	hint.anchor_left = 1.0
	hint.anchor_right = 1.0
	hint.offset_left = -550.0
	hint.offset_right = -40.0
	hint.offset_top = 28.0
	hint.offset_bottom = 52.0

	_progress = ProgressBar.new()
	_progress.min_value = 0.0
	_progress.max_value = INTRO_DURATION
	_progress.show_percentage = false
	_progress.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bottom_bar.add_child(_progress)
	_progress.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_progress.offset_top = -4.0
	_progress.offset_bottom = 0.0
	_progress.add_theme_stylebox_override("background", _style(Color("0b1d2c"), 0, 0))
	_progress.add_theme_stylebox_override("fill", _style(CORAL, 0, 0))

func _build_caption() -> void:
	_caption_panel = PanelContainer.new()
	_caption_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_caption_panel.add_theme_stylebox_override("panel", _style(Color("142b40ee"), 14, 18))
	_tour_ui.add_child(_caption_panel)
	_caption_panel.anchor_top = 1.0
	_caption_panel.anchor_bottom = 1.0
	_caption_panel.offset_left = 42.0
	_caption_panel.offset_right = 672.0
	_caption_panel.offset_top = -218.0
	_caption_panel.offset_bottom = -98.0
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 2)
	_caption_panel.add_child(box)
	_caption_kicker = _label(box, "STOP 01  /  ERRAND COUNTRY", 12, TEAL)
	_caption_title = _label(box, "BYTE SIZE MART", 29, CREAM)
	_caption_title.add_theme_constant_override("outline_size", 0)
	_caption_detail = _label(box, "Open 25 hours. Somehow still out of everything.", 16, Color("f5f5e9"))

func _build_logo() -> void:
	_logo_root = Control.new()
	_logo_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(_logo_root)
	_logo_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_logo_root.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_logo = VBoxContainer.new()
	_logo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_logo.add_theme_constant_override("separation", -5)
	center.add_child(_logo)

	var eyebrow := _label(_logo, "AN ORIGINAL TOON TOWN COMEDY", 16, TEAL)
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var title := _label(_logo, "REDMOND", 78, CREAM)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_outline_color", NAVY)
	title.add_theme_constant_override("outline_size", 10)
	title.add_theme_color_override("font_shadow_color", Color("e65e58aa"))
	title.add_theme_constant_override("shadow_offset_x", 5)
	title.add_theme_constant_override("shadow_offset_y", 6)
	var runaround := _label(_logo, "RUNAROUND", 94, CREAM)
	runaround.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	runaround.add_theme_color_override("font_outline_color", NAVY)
	runaround.add_theme_constant_override("outline_size", 11)
	runaround.add_theme_color_override("font_shadow_color", Color("e65e58aa"))
	runaround.add_theme_constant_override("shadow_offset_x", 6)
	runaround.add_theme_constant_override("shadow_offset_y", 7)
	var subtitle := _label(_logo, "COFFEE. CHAOS. QUESTIONABLE SHORTCUTS.", 18, CREAM)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_color_override("font_outline_color", NAVY)
	subtitle.add_theme_constant_override("outline_size", 6)

func _build_skip_button() -> void:
	_skip_button = Button.new()
	_skip_button.text = "SKIP INTRO  >>"
	_skip_button.tooltip_text = "Skip: Enter / Space / Escape / E / gamepad A or Start"
	_skip_button.custom_minimum_size = Vector2(210, 46)
	_skip_button.add_theme_font_size_override("font_size", 16)
	_skip_button.add_theme_color_override("font_color", CREAM)
	_skip_button.add_theme_color_override("font_hover_color", Color.WHITE)
	_skip_button.add_theme_color_override("font_pressed_color", CREAM)
	_skip_button.add_theme_stylebox_override("normal", _style(CORAL, 12, 14))
	_skip_button.add_theme_stylebox_override("hover", _style(Color("f47765"), 12, 14))
	_skip_button.add_theme_stylebox_override("pressed", _style(Color("bd4549"), 12, 14))
	_skip_button.add_theme_stylebox_override("focus", _style(Color("fff0b533"), 12, 14))
	_root.add_child(_skip_button)
	_skip_button.anchor_left = 1.0
	_skip_button.anchor_right = 1.0
	_skip_button.offset_left = -252.0
	_skip_button.offset_right = -40.0
	_skip_button.offset_top = 15.0
	_skip_button.offset_bottom = 61.0
	_skip_button.pressed.connect(finish_intro)

func _build_audio() -> void:
	music = AudioStreamPlayer.new()
	music.name = "IntroTheme"
	music.volume_db = -4.0
	add_child(music)
	var audio_path := "res://assets/audio/intro_theme.wav"
	if ResourceLoader.exists(audio_path):
		music.stream = load(audio_path) as AudioStream
		music.play()

func _process(delta: float) -> void:
	if not active:
		return
	_elapsed = minf(_elapsed + delta, INTRO_DURATION)
	_update_camera()
	_update_overlay()
	if _elapsed >= INTRO_DURATION:
		finish_intro()

func _update_camera() -> void:
	if not is_instance_valid(cinematic_camera):
		return
	var index := _find_shot(_elapsed)
	if index < 0:
		index = 0
	var shot := _shots[index]
	var shot_start := float(shot["start"])
	var shot_end := float(shot["end"])
	var local := clampf((_elapsed - shot_start) / (shot_end - shot_start), 0.0, 1.0)
	var eased := local * local * (3.0 - 2.0 * local)
	var camera_from: Vector3 = shot["from"]
	var camera_to: Vector3 = shot["to"]
	var target_from: Vector3 = shot["look_from"]
	var target_to: Vector3 = shot["look_to"]
	if index == 4 and is_instance_valid(_player_car):
		target_from = _player_car.global_position + Vector3.UP * 0.75
		target_to = target_from
		var car_offset := target_from - Vector3(-31, 1.1, 0)
		camera_from += car_offset
		camera_to += car_offset
	var camera_position := camera_from.lerp(camera_to, eased)
	# A very small drift keeps the polished keyframes feeling hand-operated.
	if _elapsed >= 3.0:
		camera_position.y += sin(_elapsed * 1.7) * 0.10
	var target := target_from.lerp(target_to, eased)
	cinematic_camera.global_position = camera_position
	cinematic_camera.fov = lerpf(float(shot["fov"]), float(shot["fov_end"]), eased)
	cinematic_camera.look_at(target, Vector3.UP)

func _update_overlay() -> void:
	if not is_instance_valid(_root):
		return
	var reveal := _smooth01((_elapsed - 2.25) / 0.75)
	_tour_ui.modulate.a = reveal
	var bar_height := 76.0 * reveal
	_top_bar.offset_bottom = bar_height
	_bottom_bar.offset_top = -bar_height
	_clouds.parting = _smooth01((_elapsed - 0.20) / 2.45)
	_clouds.modulate.a = 1.0 - _smooth01((_elapsed - 2.55) / 0.65)
	_clouds.visible = _elapsed < 3.21
	var logo_alpha := 1.0 - _smooth01((_elapsed - 2.30) / 0.58)
	_logo_root.modulate.a = logo_alpha
	_logo_root.visible = _elapsed < 2.89
	_logo.pivot_offset = _logo.size * 0.5
	var entrance := _smooth01(_elapsed / 0.72)
	var logo_scale := lerpf(0.78, 1.0, 1.0 - pow(1.0 - entrance, 3.0))
	logo_scale += sin(_elapsed * 2.4) * 0.008 * entrance
	_logo.scale = Vector2.ONE * logo_scale
	_logo.rotation = sin(_elapsed * 1.8) * 0.006
	_progress.value = _elapsed

	var index := _find_shot(_elapsed)
	if index >= 0:
		if index != _shot_index:
			_set_caption(index)
		var shot := _shots[index]
		var local_time := _elapsed - float(shot["start"])
		var remaining := float(shot["end"]) - _elapsed
		_caption_panel.modulate.a = minf(_smooth01(local_time / 0.20), _smooth01(remaining / 0.16))
	else:
		_caption_panel.modulate.a = 0.0

func _find_shot(time_seconds: float) -> int:
	for i in range(_shots.size()):
		if time_seconds >= float(_shots[i]["start"]) and time_seconds < float(_shots[i]["end"]):
			return i
	return -1

func _set_caption(index: int) -> void:
	_shot_index = index
	var shot := _shots[index]
	_caption_kicker.text = "STOP %02d  /  REDMOND IN A HURRY" % (index + 1)
	_caption_title.text = str(shot["title"])
	_caption_detail.text = str(shot["detail"])

func _unhandled_input(event: InputEvent) -> void:
	if not active:
		return
	var should_skip := false
	if event is InputEventKey:
		var key_event := event as InputEventKey
		if key_event.pressed and not key_event.echo:
			var key := key_event.physical_keycode if key_event.physical_keycode != 0 else key_event.keycode
			should_skip = key in [KEY_ENTER, KEY_KP_ENTER, KEY_SPACE, KEY_ESCAPE, KEY_E]
	elif event is InputEventJoypadButton:
		var button_event := event as InputEventJoypadButton
		should_skip = button_event.pressed and button_event.button_index in [JOY_BUTTON_A, JOY_BUTTON_START]
	if should_skip:
		get_viewport().set_input_as_handled()
		finish_intro()

func finish_intro() -> void:
	if not active:
		return
	active = false
	set_process(false)
	if is_instance_valid(music):
		music.stop()
	if is_instance_valid(overlay):
		overlay.hide()
	# Give the mixer a short interval to retire the stopped WAV voice before
	# this node and its AudioStreamPlayer are freed. The callback is synchronous.
	call_deferred("_retire")
	finished.emit()

func _retire() -> void:
	if is_instance_valid(music):
		music.stop()
		music.stream = null
	if not is_inside_tree():
		return
	await get_tree().create_timer(0.08).timeout
	queue_free()

func _exit_tree() -> void:
	if is_instance_valid(music):
		music.stop()
		music.stream = null

func _label(parent: Node, text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label

func _style(color: Color, radius: int, margin: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	style.content_margin_left = margin
	style.content_margin_right = margin
	style.content_margin_top = margin * 0.65
	style.content_margin_bottom = margin * 0.65
	return style

func _smooth01(value: float) -> float:
	var clamped := clampf(value, 0.0, 1.0)
	return clamped * clamped * (3.0 - 2.0 * clamped)
