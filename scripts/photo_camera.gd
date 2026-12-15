class_name PhotoCamera
extends Node3D
## In-engine camera. Framing and timing are evaluated against live subjects.

const Art := preload("res://scripts/episode_art.gd")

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
var _stamp: Label
var _lens: Label
var _finder: Control
var _locked := false
var _hidden: Array[Node3D] = []
var _print_view: SubViewport
var _print_camera: Camera3D

func setup(game_ref: Node, episode_ref: Node) -> void:
	game = game_ref
	episode = episode_ref
	camera = Camera3D.new()
	camera.near = 0.12
	camera.far = 650.0
	camera.fov = 65.0
	add_child(camera)
	if DisplayServer.get_name() != "headless":
		# A single render on shutter press keeps the HUD and any previous
		# Polaroid out of the print without cropping off a valid subject.
		_print_view = SubViewport.new()
		_print_view.render_target_update_mode = SubViewport.UPDATE_DISABLED
		_print_view.size = Vector2i(544,340)
		_print_view.msaa_3d = Viewport.MSAA_2X
		add_child(_print_view)
		_print_camera = Camera3D.new()
		_print_view.add_child(_print_camera)
		_print_camera.current = true
	_build_overlay()

func open(vantage: Dictionary) -> void:
	current_id = vantage.id
	_finder.queue_redraw()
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
	# The lower tower vantage is inside Colin's head. Keep both the avatar
	# and nearby mission beacons out of the lens without touching collisions.
	for node in [game.player.avatar] + episode.markers:
		if node.visible:
			_hidden.append(node)
			node.hide()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	overlay.show()
	photo_panel.hide()
	_update_status()

func close() -> void:
	if not active:
		return
	active = false
	for node in _hidden:
		if is_instance_valid(node):
			node.show()
	_hidden.clear()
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
	_finder = Control.new()
	Art.place(root,_finder,Control.PRESET_FULL_RECT,0,0,0,0)
	_finder.draw.connect(_draw_finder)
	var card := Art.panel(root,Art.style(Art.INK,Art.NIGHT,4,18,5),Control.PRESET_TOP_LEFT,32,28,621,142)
	var title := Art.panel(card,Art.style(Art.GOLD,Art.INK,3,14),Control.PRESET_TOP_LEFT,3,3,292,111)
	Art.emblem(title,Vector2(12,29),"camera")
	caption = Art.label(title,"EXHIBIT A",25,Art.INK)
	caption.offset_left = 65
	caption.offset_bottom = -25
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	var club := Art.label(title,"CHAU'S SKETCH CLUB",17,Art.INK)
	club.offset_left = 66
	club.offset_top = 33
	club.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	checklist = Art.label(card,"",18,Art.PAPER,14,false)
	checklist.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	checklist.offset_left = 307
	checklist.add_theme_constant_override("line_spacing",4)
	var lens := Art.panel(root,Art.style(Art.INK,Art.PAPER,3,18,4),Control.PRESET_TOP_RIGHT,-324,29,-32,79)
	_lens = Art.label(lens,"",18,Art.GOLD)
	var strip := Art.panel(root,Art.style(Art.INK,Art.NIGHT,4,18,4),Control.PRESET_CENTER_BOTTOM,-344,-127,344,-20)
	ready_label = Art.label(strip,"",23,Art.GOLD)
	ready_label.offset_bottom = -43
	_hint = Art.label(strip,"",16,Art.PAPER,0,false)
	_hint.offset_top = 41
	_hint.text = "Mouse / stick: aim     •     E / Space / click / A: snap     •     Esc / B: close"
	_flash_rect = ColorRect.new()
	root.add_child(_flash_rect)
	_flash_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_flash_rect.color = Color.TRANSPARENT
	photo_panel = PanelContainer.new()
	Art.place(root,photo_panel,Control.PRESET_BOTTOM_RIGHT,-391,-501,-23,-155)
	photo_panel.rotation = .043
	var style := Art.style(Art.PAPER,Art.INK,5,9,7)
	style.set_content_margin_all(14)
	photo_panel.add_theme_stylebox_override("panel", style)
	var box := VBoxContainer.new()
	photo_panel.add_child(box)
	photo_image = TextureRect.new()
	photo_image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	photo_image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	photo_image.custom_minimum_size = Vector2(340, 212)
	box.add_child(photo_image)
	var stamp := Art.panel(box,Art.style(Art.INK,Art.INK,0,5),Control.PRESET_TOP_LEFT,0,0,0,0)
	stamp.custom_minimum_size.y = 32
	_stamp = Art.label(stamp,"",17,Art.GOLD)
	photo_caption = Label.new()
	photo_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	photo_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	photo_caption.add_theme_font_size_override("font_size", 17)
	photo_caption.add_theme_color_override("font_color", Color("39283f"))
	box.add_child(photo_caption)
	var tape := Art.panel(photo_image,Art.style(Color("ffe297dd"),Art.INK,1,2),Control.PRESET_TOP_LEFT,98,-26,241,2)
	tape.rotation = -.053
	overlay.hide()

func _draw_finder() -> void:
	var center := _finder.size*.5
	var tint := Art.TEAL if _locked else Art.PAPER
	# Mirror the live subject's horizontal and vertical framing tolerances.
	var extent := _finder.size * (Vector2(.34,.31) if current_id == "bounce" else Vector2(.36,.32))
	for x in [-1,1]:
		for y in [-1,1]:
			var p := center + extent * Vector2(x,y)
			var elbow := PackedVector2Array([p-Vector2(x*66,0),p,p-Vector2(0,y*66)])
			_finder.draw_polyline(elbow,Art.INK,13,true)
			_finder.draw_polyline(elbow,tint,6,true)
			var angle := Vector2(x,y).angle()
			_finder.draw_arc(center,25,angle-.46,angle+.46,12,Art.INK,7,true)
			_finder.draw_arc(center,25,angle-.46,angle+.46,12,tint,3,true)
	_finder.draw_circle(center,4,Art.INK)
	_finder.draw_circle(center,2,tint)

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
	var filed := 0
	for key in ["bounce", "toast", "sign"]:
		var item: Dictionary = result[key]
		if item.done:
			filed += 1
		lines.append(("✓ " if item.done else "○ ") + item.label)
	checklist.text = "\n".join(lines)
	_lens.text = "%d°   •   AUTO   |   %d / 3  FILED" % [roundi(camera.fov), filed]
	if _locked != result.ok:
		_locked = result.ok
		_finder.queue_redraw()
		ready_label.add_theme_color_override("font_color", Art.TEAL if _locked else Art.GOLD)
	ready_label.text = result.status

func snap() -> void:
	if not active:
		return
	_flash = 1.0
	var result: Dictionary = episode.take_photo(current_id)
	photo_caption.text = result.text
	_stamp.text = "EVIDENCE FILED" if result.ok else "TRY AGAIN"
	_stamp.add_theme_color_override("font_color",Art.TEAL if result.ok else Art.GOLD)
	if _print_view:
		var aspect := get_viewport().get_visible_rect().size.aspect()
		_print_view.size = Vector2i(roundi(340*aspect),340)
		_print_camera.global_transform = camera.global_transform
		_print_camera.set_perspective(camera.fov,camera.near,camera.far)
		_print_view.render_target_update_mode = SubViewport.UPDATE_ONCE
		photo_image.texture = _print_view.get_texture()
	else:
		photo_image.texture = null
	photo_panel.show()
	_update_status()
