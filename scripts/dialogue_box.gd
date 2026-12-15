class_name DialogueBox
extends CanvasLayer

signal option_chosen(option: Dictionary)
signal closed

var active := false
var root: Control
var panel: PanelContainer
var speaker_label: Label
var body_label: Label
var options_box: VBoxContainer
var current_options: Array = []
var shade: ColorRect
var speaker_node: CartoonCharacter

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(root)
	shade = ColorRect.new()
	shade.color = Color(0.035, 0.08, 0.13, 0.38)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(shade)
	panel = PanelContainer.new()
	panel.anchor_left = 0.5
	panel.anchor_right = 0.5
	panel.anchor_top = 1.0
	panel.anchor_bottom = 1.0
	panel.offset_left = -405
	panel.offset_right = 405
	panel.offset_top = -570
	panel.offset_bottom = -24
	var bubble := _style(Color("fff3d7"))
	bubble.set_border_width_all(5)
	bubble.border_color = Color("241c36")
	bubble.set_corner_radius_all(26)
	bubble.shadow_color = Color("241c3699")
	bubble.shadow_offset = Vector2(6,8)
	bubble.shadow_size = 1
	panel.add_theme_stylebox_override("panel", bubble)
	root.add_child(panel)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 13)
	panel.add_child(content)
	speaker_label = Label.new()
	speaker_label.add_theme_font_size_override("font_size", 32)
	speaker_label.add_theme_color_override("font_color", Color("ffbd31"))
	speaker_label.add_theme_color_override("font_outline_color", Color("241c36"))
	speaker_label.add_theme_constant_override("outline_size", 8)
	content.add_child(speaker_label)
	body_label = Label.new()
	body_label.custom_minimum_size.y = 94
	body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_label.add_theme_font_size_override("font_size", 20)
	body_label.add_theme_color_override("font_color", Color("261f39"))
	content.add_child(body_label)
	var divider := HSeparator.new()
	content.add_child(divider)
	options_box = VBoxContainer.new()
	options_box.add_theme_constant_override("separation", 7)
	content.add_child(options_box)
	var hint := Label.new()
	hint.text = "Choose a response  •  ↑ ↓ + Enter / controller  •  Esc to leave"
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size", 13)
	hint.add_theme_color_override("font_color", Color("4a4160"))
	content.add_child(hint)
	root.hide()

func _process(delta: float) -> void:
	if active and speaker_node:
		speaker_node.animate(delta, 0.0)

func open(speaker: String, text: String, options: Array, character: CartoonCharacter = null) -> void:
	speaker_node = character
	var portrait := speaker_node != null
	shade.visible = not portrait
	panel.anchor_left = 1.0 if portrait else 0.5
	panel.anchor_right = panel.anchor_left
	panel.offset_left = -846 if portrait else -405
	panel.offset_right = -36 if portrait else 405
	panel.offset_top = -762 if portrait else -728 if options.size() > 6 else -570
	panel.offset_bottom = -153 if portrait else -24
	active = true
	speaker_label.text = speaker
	set_response(text)
	set_options(options)
	root.show()
	root.move_to_front()

func set_response(text: String) -> void:
	body_label.text = text
	if speaker_node:
		speaker_node.speech_time = clampf(text.length() * 0.034, 0.6, 4.0)

func set_options(options: Array) -> void:
	current_options = options
	for child in options_box.get_children():
		options_box.remove_child(child)
		child.queue_free()
	for option in options:
		var button := Button.new()
		button.text = option.get("text", "…")
		button.custom_minimum_size.y = 42
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.add_theme_font_size_override("font_size", 18)
		button.add_theme_color_override("font_color", Color("fff4d8"))
		button.add_theme_stylebox_override("normal", _style(Color("203d53")))
		button.add_theme_stylebox_override("hover", _style(Color("32667a")))
		button.add_theme_stylebox_override("pressed", _style(Color("3a9c86")))
		button.add_theme_stylebox_override("focus", _style(Color("a33650")))
		button.pressed.connect(_on_option.bind(option))
		options_box.add_child(button)
	if options_box.get_child_count() > 0:
		options_box.get_child(0).grab_focus()

func _on_option(option: Dictionary) -> void:
	if active:
		option_chosen.emit(option)

func close() -> void:
	if not active:
		return
	active = false
	if speaker_node:
		speaker_node.speech_time = 0
		speaker_node = null
	root.hide()
	closed.emit()

func _unhandled_input(event: InputEvent) -> void:
	if active and event.is_action_pressed("pause"):
		get_viewport().set_input_as_handled()
		close()

func _style(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(12)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 9
	style.content_margin_bottom = 9
	style.border_color = Color("ffffff18")
	style.set_border_width_all(1)
	return style
