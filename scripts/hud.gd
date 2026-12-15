class_name GameHUD
extends CanvasLayer

signal start_requested
signal intro_requested
signal pause_requested
signal resume_requested
signal restart_requested
signal exit_requested
signal guide_requested
const Guide := preload("res://scripts/town_guide.gd")
var directory := preload("res://scripts/directory.gd").new()
var pin := ""
var pin_label: Label

var root: Control
var game_layer: Control
var title_overlay: Control
var pause_overlay: Control
var pause_resume: Button
var mission_label: Label
var timer_label: Label
var cups_label: Label
var speed_label: Label
var mode_label: Label
var ruckus_label: Label
var ruckus_bar: ProgressBar
var prompt_label: Label
var dialog_panel: PanelContainer
var dialog_title: Label
var dialog_text: Label
var progress_label: Label
var minimap: TownMinimap
var dialog_time := 0.0
var started := false
var paused_now := false
var dialogue_open := false

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var layer := Control.new()
	layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(layer)
	root = layer
	_build_game_hud()
	_build_title()
	_build_pause()
	root.add_child(directory)
	directory.closed.connect(_close_guide)

func _build_game_hud() -> void:
	game_layer = Control.new()
	game_layer.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	game_layer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(game_layer)
	var brand := _panel(game_layer, Vector2(24, 22), Vector2(277, 52))
	var brand_box := VBoxContainer.new()
	brand_box.add_theme_constant_override("separation", -2)
	brand.add_child(brand_box)
	cups_label = _label(brand_box, "", 18, Color("ffe085"))

	var mission_panel := _panel(game_layer, Vector2.ZERO, Vector2(460, 108))
	mission_panel.anchor_left = 1.0
	mission_panel.anchor_right = 1.0
	mission_panel.offset_left = -484
	mission_panel.offset_right = -24
	mission_panel.offset_top = 22
	mission_panel.offset_bottom = 130
	var mission_box := VBoxContainer.new()
	mission_panel.add_child(mission_box)
	_label(mission_box, "CURRENT ERRAND", 12, Color("73d9ca"))
	mission_label = _label(mission_box, "Explore Redmond", 19, Color("fff2c8"))
	mission_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	timer_label = _label(mission_box, "", 16, Color("ffcf5a"))

	minimap = TownMinimap.new()
	minimap.anchor_top = 1.0
	minimap.anchor_bottom = 1.0
	minimap.offset_left = 24
	minimap.offset_top = -234
	minimap.offset_right = 234
	minimap.offset_bottom = -24
	game_layer.add_child(minimap)

	var speed_panel := _panel(game_layer, Vector2.ZERO, Vector2(220, 160))
	speed_panel.anchor_left = 1.0
	speed_panel.anchor_right = 1.0
	speed_panel.anchor_top = 1.0
	speed_panel.anchor_bottom = 1.0
	speed_panel.offset_left = -244
	speed_panel.offset_right = -24
	speed_panel.offset_top = -184
	speed_panel.offset_bottom = -24
	var speed_box := VBoxContainer.new()
	speed_box.add_theme_constant_override("separation", 2)
	speed_panel.add_child(speed_box)
	speed_label = _label(speed_box, "ON FOOT", 25, Color("fff0b5"))
	speed_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	mode_label = _label(speed_box, "WASD TO MOVE", 13, Color("80dfcf"))
	mode_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ruckus_label = _label(speed_box, "RUCKUS 0%", 11, Color("b8d5d7"))
	ruckus_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ruckus_bar = ProgressBar.new()
	ruckus_bar.max_value = 100.0
	ruckus_bar.show_percentage = false
	ruckus_bar.custom_minimum_size.y = 12
	ruckus_bar.add_theme_stylebox_override("background", _style(Color("0b1d2c")))
	ruckus_bar.add_theme_stylebox_override("fill", _style(Color("e65e58")))
	speed_box.add_child(ruckus_bar)

	prompt_label = _label(game_layer, "", 18, Color.WHITE)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.anchor_left = 0.5
	prompt_label.anchor_right = 0.5
	prompt_label.anchor_top = 1.0
	prompt_label.anchor_bottom = 1.0
	prompt_label.offset_left = -360
	prompt_label.offset_right = 360
	prompt_label.offset_top = -78
	prompt_label.offset_bottom = -42
	prompt_label.add_theme_color_override("font_shadow_color", Color("14263b"))
	prompt_label.add_theme_constant_override("shadow_offset_x", 2)
	prompt_label.add_theme_constant_override("shadow_offset_y", 2)
	prompt_label.add_theme_constant_override("outline_size", 6)
	prompt_label.add_theme_color_override("font_outline_color", Color("201b34"))

	dialog_panel = _panel(game_layer, Vector2.ZERO, Vector2(660, 160))
	dialog_panel.anchor_left = 0.5
	dialog_panel.anchor_right = 0.5
	dialog_panel.offset_left = -330
	dialog_panel.offset_right = 330
	dialog_panel.offset_top = 160
	dialog_panel.offset_bottom = 310
	var dialog_box := VBoxContainer.new()
	dialog_panel.add_child(dialog_box)
	dialog_title = _label(dialog_box, "", 25, Color("ffda62"))
	dialog_text = _label(dialog_box, "", 19, Color.WHITE)
	dialog_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialog_panel.hide()

	pin_label = _label(game_layer,"",18,Color("72f8ff"))
	pin_label.position = Vector2(28,94)
	pin_label.add_theme_constant_override("outline_size",6)
	pin_label.add_theme_color_override("font_outline_color",Color("211d36"))
	var controls := _label(game_layer, "WASD  Move     E  Enter / Talk     SPACE  Jump / Brake     R  Recover     TAB  Town Guide     ESC  Pause", 13, Color("ecf4e9"))
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	controls.add_theme_constant_override("outline_size", 4)
	controls.add_theme_color_override("font_outline_color", Color("201b34"))
	controls.anchor_left = 0.5
	controls.anchor_right = 0.5
	controls.anchor_top = 1.0
	controls.anchor_bottom = 1.0
	controls.offset_left = -390
	controls.offset_right = 390
	controls.offset_top = -31
	controls.offset_bottom = -10

func _build_title() -> void:
	title_overlay = ColorRect.new()
	title_overlay.color = Color("10263b65")
	title_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(title_overlay)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title_overlay.add_child(center)
	var panel := _panel(center, Vector2.ZERO, Vector2(720, 690))
	panel.custom_minimum_size = Vector2(720, 690)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 15)
	panel.add_child(box)
	var eyebrow := _label(box, "WELCOME TO", 17, Color("79dfce"))
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var title := _label(box, "REDMOND\nRUNAROUND", 64, Color("ffcf47"))
	title.add_theme_constant_override("outline_size", 10)
	title.add_theme_color_override("font_outline_color", Color("1b142e"))
	title.add_theme_color_override("font_shadow_color", Color("e35253"))
	title.add_theme_constant_override("shadow_offset_y", 6)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var subtitle := _label(box, "Coffee. Chaos. Questionable shortcuts.", 23, Color("ffffff"))
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var description := _label(box, "Explore a cartoon Redmond on foot or behind the wheel.\nMeet the team, foil Hansel's schemes and collect every coffee cup.", 18, Color("c9d8dc"))
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var start := Button.new()
	start.text = "START YOUR ENGINE   →"
	start.custom_minimum_size = Vector2(360, 60)
	start.add_theme_font_size_override("font_size", 23)
	start.add_theme_stylebox_override("normal", _style(Color("e65e58")))
	start.add_theme_stylebox_override("hover", _style(Color("f47765")))
	start.add_theme_stylebox_override("pressed", _style(Color("bd4549")))
	start.pressed.connect(func(): start_requested.emit())
	box.add_child(start)
	start.grab_focus()
	var replay := Button.new()
	replay.text = "REPLAY THE TOWN TOUR"
	replay.custom_minimum_size = Vector2(360, 48)
	replay.add_theme_font_size_override("font_size", 18)
	replay.add_theme_color_override("font_color", Color("fff0b5"))
	replay.add_theme_stylebox_override("normal", _style(Color("28546a")))
	replay.add_theme_stylebox_override("hover", _style(Color("32758a")))
	replay.add_theme_stylebox_override("pressed", _style(Color("3a9c86")))
	replay.pressed.connect(func(): intro_requested.emit())
	box.add_child(replay)
	var exit_btn := Button.new()
	exit_btn.text = "EXIT GAME"
	exit_btn.custom_minimum_size = Vector2(360, 44)
	exit_btn.add_theme_font_size_override("font_size", 17)
	exit_btn.add_theme_color_override("font_color", Color("ffd7dc"))
	exit_btn.add_theme_stylebox_override("normal", _style(Color("453458")))
	exit_btn.add_theme_stylebox_override("hover", _style(Color("7a334a")))
	exit_btn.add_theme_stylebox_override("pressed", _style(Color("bd4549")))
	exit_btn.pressed.connect(func(): exit_requested.emit())
	box.add_child(exit_btn)
	var controls := _label(box, "Keyboard + mouse  •  Controller supported\nOriginal characters, places, artwork and music", 14, Color("8faebb"))
	controls.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

func _build_pause() -> void:
	pause_overlay = ColorRect.new()
	pause_overlay.color = Color("10263bd9")
	pause_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(pause_overlay)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	pause_overlay.add_child(center)
	var panel := _panel(center, Vector2.ZERO, Vector2(500, 440))
	panel.custom_minimum_size = Vector2(500, 440)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 16)
	panel.add_child(box)
	var title := _label(box, "PAUSED", 48, Color("fff0b5"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var tip := _label(box, "The raccoons will wait for you.", 18, Color("c9d8dc"))
	tip.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_resume = Button.new()
	pause_resume.text = "RESUME"
	pause_resume.custom_minimum_size = Vector2(330, 56)
	pause_resume.add_theme_font_size_override("font_size", 21)
	pause_resume.add_theme_stylebox_override("normal", _style(Color("3a9c86")))
	pause_resume.add_theme_stylebox_override("hover", _style(Color("52b69b")))
	pause_resume.add_theme_stylebox_override("pressed", _style(Color("2e7e6c")))
	pause_resume.pressed.connect(func(): resume_requested.emit())
	box.add_child(pause_resume)
	var restart := Button.new()
	restart.text = "RESTART"
	restart.custom_minimum_size = Vector2(330, 54)
	restart.add_theme_font_size_override("font_size", 20)
	restart.add_theme_color_override("font_color", Color("fff0b5"))
	restart.add_theme_stylebox_override("normal", _style(Color("28546a")))
	restart.add_theme_stylebox_override("hover", _style(Color("32758a")))
	restart.add_theme_stylebox_override("pressed", _style(Color("1f4254")))
	restart.pressed.connect(func(): restart_requested.emit())
	box.add_child(restart)
	var exit_btn := Button.new()
	exit_btn.text = "EXIT GAME"
	exit_btn.custom_minimum_size = Vector2(330, 54)
	exit_btn.add_theme_font_size_override("font_size", 20)
	exit_btn.add_theme_color_override("font_color", Color("ffffff"))
	exit_btn.add_theme_stylebox_override("normal", _style(Color("c13d4f")))
	exit_btn.add_theme_stylebox_override("hover", _style(Color("e65e58")))
	exit_btn.add_theme_stylebox_override("pressed", _style(Color("9a2c3b")))
	exit_btn.pressed.connect(func(): exit_requested.emit())
	box.add_child(exit_btn)
	pause_resume.grab_focus()
	pause_overlay.hide()

func _panel(parent: Node, pos: Vector2, panel_size: Vector2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.position = pos
	panel.size = panel_size
	var frame := _style(Color("27243ef5"))
	frame.border_color = Color("ffda70")
	frame.set_border_width_all(3)
	frame.shadow_size = 2
	frame.shadow_offset = Vector2(4,5)
	frame.shadow_color = Color("19142cb0")
	panel.add_theme_stylebox_override("panel", frame)
	parent.add_child(panel)
	return panel

func _style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(15)
	style.content_margin_left = 18
	style.content_margin_right = 18
	style.content_margin_top = 13
	style.content_margin_bottom = 13
	style.border_color = Color("ffffff18")
	style.set_border_width_all(1)
	return style

func _label(parent: Node, text: String, font_size: int, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	parent.add_child(label)
	return label

func show_dialog(title: String, text: String) -> void:
	dialog_title.text = title
	dialog_text.text = text
	dialog_panel.show()
	dialog_panel.modulate.a = 1.0
	dialog_time = 8.0

func update_values(speed_kph: int, in_car: bool, cups: int, mission_text: String, time_left: float, complete_count: int, prompt: String, ruckus_value: float = 0.0, chasing: bool = false, cards: int = 0) -> void:
	cups_label.text = "☕ %d   •   %d / %d JOBS   •   ★ %d / 7" % [cups, complete_count, MissionManager.MISSIONS.size(), cards]
	mission_label.text = mission_text
	timer_label.text = "%02d:%02d REMAINING" % [int(time_left) / 60, int(time_left) % 60] if time_left > 0 else "Talk to the team • 7 cards unlock the bonus race"
	speed_label.text = "%d KM/H" % speed_kph if in_car else "ON FOOT"
	mode_label.text = "SPACE: HANDBRAKE" if in_car else "SHIFT: SPRINT"
	ruckus_label.text = "OUTRUN ENFORCEMENT!" if chasing else "RUCKUS %d%%" % int(ruckus_value)
	ruckus_label.add_theme_color_override("font_color", Color("ff7976") if chasing else Color("b8d5d7"))
	ruckus_bar.value = ruckus_value
	prompt_label.text = prompt

func set_started() -> void:
	started = true
	title_overlay.hide()
	game_layer.show()

func _close_guide(destination: String) -> void:
	directory.hide()
	pin = destination
	minimap.waypoint = Guide.SITES[pin][1] if not pin.is_empty() else Vector2.INF
	game_layer.show()
	resume_requested.emit()

func set_pause(value: bool) -> void:
	paused_now = value
	pause_overlay.visible = value
	if value:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		if is_instance_valid(pause_resume):
			pause_resume.grab_focus()

func _process(delta: float) -> void:
	if not pin.is_empty():
		var from := Vector2(minimap.player_position.x,minimap.player_position.z)
		var gap := minimap.waypoint-from
		var compass := ["E","SE","S","SW","W","NW","N","NE"]
		var direction: String = compass[posmod(roundi(gap.angle()*4/PI),8)]
		pin_label.text = "%s   •   %s" % [Guide.SITES[pin][0], "Here" if gap.length()<8 else "%s  %d m" % [direction,roundi(gap.length())]]
	else:
		pin_label.text = ""
	if dialog_time > 0 and not paused_now:
		dialog_time -= delta
		if dialog_time < 1.0:
			dialog_panel.modulate.a = maxf(dialog_time, 0.0)
		if dialog_time <= 0:
			dialog_panel.hide()

func _input(event: InputEvent) -> void:
	if dialogue_open or directory.visible:
		return
	if started and not paused_now and event.is_action_pressed("guide"):
		get_viewport().set_input_as_handled()
		guide_requested.emit()
		return
	if started and event.is_action_pressed("pause"):
		if paused_now:
			resume_requested.emit()
		else:
			pause_requested.emit()
		get_viewport().set_input_as_handled()
