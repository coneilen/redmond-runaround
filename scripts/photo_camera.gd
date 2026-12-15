class_name PhotoCamera
extends Node3D
## In-engine camera. Framing and timing are evaluated against live subjects.

var active := false
var game: Node
var episode: Node
var camera: Camera3D
var overlay: CanvasLayer
var ready_label: Label
var checklist: Label
var caption: Label
var photo_panel: PanelContainer
var photo_image: TextureRect
var photo_caption: Label
var current_id := ""
var _eye := Vector3.ZERO
var _aim := Vector3.ZERO
var _yaw := 0.0
var _pitch := 0.0
var _flash := 0.0
var _flash_rect: ColorRect
var _hint: Label

func setup(game_ref: Node, episode_ref: Node) -> void:
	game = game_ref
	episode = episode_ref
	camera = Camera3D.new()
	camera.near = 0.12
	camera.far = 650.0
	camera.fov = 65.0
	add_child(camera)
	_build_overlay()

func open(vantage: Dictionary) -> void:
	current_id = vantage.id
	_eye = vantage.eye
	_aim = vantage.aim
	camera.global_position = _eye
	var direction := (_aim - _eye).normalized()
	_yaw = atan2(-direction.x, -direction.z)
	_pitch = asin(clampf(direction.y, -1, 1))
	_update_camera()
	camera.current = true
	active = true
	game.missions.timer_hold = true
	game.player.controls_enabled = false
	game.car.controls_enabled = false
	game.chase_camera.input_enabled = false
	game.hud.root.hide()
	game.crowd.hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	overlay.show()
	photo_panel.hide()
	_update_status()

func close() -> void:
	if not active:
		return
	active = false
	overlay.hide()
	game.missions.timer_hold = false
	game.chase_camera.camera.current = true
	game.hud.root.show()
	game.crowd.show()
	game.player.controls_enabled = not game.in_car
	game.car.controls_enabled = game.in_car
	game.chase_camera.input_enabled = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if is_instance_valid(episode) and episode.has_method("camera_closed"):
		episode.camera_closed()

func _build_overlay() -> void:
	overlay = CanvasLayer.new()
	overlay.layer = 55
	add_child(overlay)
	var root := Control.new()
	overlay.add_child(root)
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for rect in [Rect2(0.12,0.12,0.06,0.012), Rect2(0.12,0.12,0.012,0.10), Rect2(0.82,0.12,0.06,0.012), Rect2(0.868,0.12,0.012,0.10),
		Rect2(0.12,0.868,0.06,0.012), Rect2(0.12,0.768,0.012,0.10), Rect2(0.82,0.868,0.06,0.012), Rect2(0.868,0.768,0.012,0.10)]:
		var bar := ColorRect.new()
		bar.color = Color("fff3d7")
		root.add_child(bar)
		bar.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
		bar.anchor_left = rect.position.x
		bar.anchor_top = rect.position.y
		bar.offset_left = 0
		bar.offset_top = 0
		bar.offset_right = rect.size.x * 1280
		bar.offset_bottom = rect.size.y * 800
	var title := Label.new()
	title.text = "EXHIBIT A  /  CHAU'S SKETCH CLUB"
	title.add_theme_font_size_override("font_size", 22)
	title.add_theme_color_override("font_color", Color("ffda64"))
	title.add_theme_color_override("font_outline_color", Color("241c36"))
	title.add_theme_constant_override("outline_size", 7)
	root.add_child(title)
	title.position = Vector2(30, 24)
	checklist = Label.new()
	checklist.add_theme_font_size_override("font_size", 19)
	checklist.add_theme_color_override("font_color", Color("fff3d7"))
	checklist.add_theme_color_override("font_outline_color", Color("241c36"))
	checklist.add_theme_constant_override("outline_size", 6)
	root.add_child(checklist)
	checklist.position = Vector2(30, 70)
	ready_label = Label.new()
	ready_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ready_label.add_theme_font_size_override("font_size", 27)
	ready_label.add_theme_color_override("font_color", Color("73d9ca"))
	ready_label.add_theme_color_override("font_outline_color", Color("241c36"))
	ready_label.add_theme_constant_override("outline_size", 8)
	root.add_child(ready_label)
	ready_label.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	ready_label.offset_top = -154
	ready_label.offset_bottom = -110
	_hint = Label.new()
	_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_hint.add_theme_font_size_override("font_size", 17)
	_hint.add_theme_color_override("font_color", Color("fff3d7"))
	_hint.add_theme_color_override("font_outline_color", Color("241c36"))
	_hint.add_theme_constant_override("outline_size", 6)
	root.add_child(_hint)
	_hint.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	_hint.offset_top = -66
	_hint.offset_bottom = -30
	_flash_rect = ColorRect.new()
	root.add_child(_flash_rect)
	_flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash_rect.color = Color.TRANSPARENT
	photo_panel = PanelContainer.new()
	root.add_child(photo_panel)
	photo_panel.anchor_left = 1.0
	photo_panel.anchor_right = 1.0
	photo_panel.anchor_top = 1.0
	photo_panel.anchor_bottom = 1.0
	photo_panel.offset_left = -390
	photo_panel.offset_right = -24
	photo_panel.offset_top = -338
	photo_panel.offset_bottom = -24
	var style := StyleBoxFlat.new()
	style.bg_color = Color("fff8e7")
	style.set_corner_radius_all(8)
	style.content_margin_left = 12
	style.content_margin_right = 12
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	photo_panel.add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	photo_panel.add_child(box)
	photo_image = TextureRect.new()
	photo_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	photo_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	photo_image.custom_minimum_size = Vector2(340, 212)
	box.add_child(photo_image)
	photo_caption = Label.new()
	photo_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	photo_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	photo_caption.add_theme_font_size_override("font_size", 17)
	photo_caption.add_theme_color_override("font_color", Color("39283f"))
	box.add_child(photo_caption)
	overlay.hide()

func _process(delta: float) -> void:
	if not active:
		return
	_flash = maxf(0, _flash - delta * 3.4)
	_flash_rect.color = Color(1, 1, 1, _flash)
	_update_status()

func _update_camera() -> void:
	camera.global_position = _eye
	camera.basis = Basis(Vector3.UP, _yaw) * Basis(Vector3.RIGHT, _pitch)

func handle_input(event: InputEvent) -> bool:
	if not active:
		return false
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_yaw -= event.relative.x * 0.0026
		_pitch = clampf(_pitch - event.relative.y * 0.0022, -0.85, 0.85)
		_update_camera()
		return true
	if event is InputEventKey and event.pressed and not event.echo:
		var key: Key = event.physical_keycode if event.physical_keycode != 0 else event.keycode
		if key in [KEY_E, KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
			snap()
			return true
		if key in [KEY_ESCAPE, KEY_TAB, KEY_R]:
			close()
			return true
	if event is InputEventJoypadButton and event.pressed:
		if event.button_index in [JOY_BUTTON_A, JOY_BUTTON_X, JOY_BUTTON_RIGHT_SHOULDER]:
			snap()
			return true
		if event.button_index in [JOY_BUTTON_B, JOY_BUTTON_START]:
			close()
			return true
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		snap()
		return true
	if event is InputEventJoypadMotion:
		if event.axis == JOY_AXIS_RIGHT_X:
			_yaw -= event.axis_value * 0.035
		elif event.axis == JOY_AXIS_RIGHT_Y:
			_pitch = clampf(_pitch - event.axis_value * 0.03, -0.85, 0.85)
		_update_camera()
		return true
	return false

func _update_status() -> void:
	var result: Dictionary = episode.evaluate_photo(current_id)
	var lines: Array[String] = []
	for key in ["bounce", "toast", "sign"]:
		var item: Dictionary = result[key]
		lines.append(("✓ " if item.done else "○ ") + item.label)
	checklist.text = "\n".join(lines)
	ready_label.text = result.status
	ready_label.add_theme_color_override("font_color", Color("73d9ca") if result.ok else Color("ffcf64"))
	_hint.text = "E / SPACE / CLICK: take photo    •    Mouse: frame    •    ESC: put camera away"

func snap() -> void:
	if not active:
		return
	_flash = 1.0
	var result: Dictionary = episode.take_photo(current_id)
	photo_caption.text = result.text
	if DisplayServer.get_name() != "headless":
		var image := get_viewport().get_texture().get_image()
		image.resize(340, 212)
		photo_image.texture = ImageTexture.create_from_image(image)
	else:
		photo_image.texture = null
	photo_panel.show()
	_update_status()
