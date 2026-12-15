extends ColorRect

signal closed(destination: String)

const Guide := preload("res://scripts/town_guide.gd")
const GOLD := Color("ffda64")
const CREAM := Color("fff0cb")
const INK := Color("252039")
var map := TownMinimap.new()
var section := 0
var selection := 0
var _category: Button
var _description: Label
var _buttons: Array[Button] = []
var _pin := ""

func _ready() -> void:
	color = Color("151729dd")
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var frame := PanelContainer.new()
	center.add_child(frame)
	var box := StyleBoxFlat.new()
	box.bg_color = INK
	box.border_color = GOLD
	box.set_border_width_all(4)
	box.set_corner_radius_all(25)
	box.set_content_margin_all(28)
	frame.add_theme_stylebox_override("panel",box)
	var layout := HBoxContainer.new()
	layout.add_theme_constant_override("separation",28)
	frame.add_child(layout)
	var left := VBoxContainer.new()
	left.add_theme_constant_override("separation",12)
	layout.add_child(left)
	_label(left,"REDMOND  /  POCKET GUIDE",33,GOLD)
	map.directory = true
	left.add_child(map)
	map.custom_minimum_size = Vector2(670,557)
	_label(left,"Red arrow: you    •    Gold: selected    •    Choose a place to pin it",17,CREAM)
	var right := VBoxContainer.new()
	right.custom_minimum_size.x = 457
	right.add_theme_constant_override("separation",9)
	layout.add_child(right)
	var header := HBoxContainer.new()
	right.add_child(header)
	_button(header," ◀ ").pressed.connect(_page.bind(-1))
	_category = _button(header,"")
	_category.pressed.connect(_page.bind(1))
	_button(header," ▶ ").pressed.connect(_page.bind(1))
	for i in range(6):
		var choice := _button(right,"")
		choice.alignment = HORIZONTAL_ALIGNMENT_LEFT
		choice.mouse_entered.connect(_select.bind(i))
		choice.focus_entered.connect(_select.bind(i))
		choice.pressed.connect(_choose.bind(i))
		_buttons.append(choice)
	_description = _label(right,"",19,CREAM)
	_description.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_description.custom_minimum_size.y = 98
	var footer := HBoxContainer.new()
	right.add_child(footer)
	_button(footer,"Clear pin").pressed.connect(func(): closed.emit(""))
	_button(footer,"Close").pressed.connect(func(): closed.emit(_pin))
	_label(right,"← → Pages    ↑ ↓ Places    Enter / A Pin    X Clear",16,GOLD)
	hide()

func _button(parent: Node, title: String) -> Button:
	var button := Button.new()
	parent.add_child(button)
	button.text = title
	button.custom_minimum_size.y = 55
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.add_theme_font_size_override("font_size",20)
	button.add_theme_color_override("font_color",CREAM)
	button.add_theme_color_override("font_focus_color",Color.WHITE)
	for state in ["normal","focus","hover","pressed"]:
		var style := StyleBoxFlat.new()
		style.bg_color = Color("344464") if state == "normal" else Color("a73058")
		style.set_corner_radius_all(10)
		style.content_margin_left = 14
		style.content_margin_right = 14
		button.add_theme_stylebox_override(state,style)
	return button

func _label(parent: Node, text: String, points: int, tint: Color) -> Label:
	var label := Label.new()
	label.text = text
	parent.add_child(label)
	label.add_theme_color_override("font_color",tint)
	label.add_theme_font_size_override("font_size",points)
	return label

func open(current: TownMinimap, pin: String) -> void:
	map.roads = current.roads
	map.player_position = current.player_position
	map.player_yaw = current.player_yaw
	_pin = pin
	show()
	_page(0)

func _page(change: int) -> void:
	section = posmod(section+change,Guide.PAGES.size())
	_category.text = "%d / %d   %s" % [section+1,Guide.PAGES.size(),Guide.SECTIONS[section]]
	map.page_sites = Guide.PAGES[section]
	for i in range(_buttons.size()):
		var id: String = map.page_sites[i]
		_buttons[i].text = "%d    %s%s" % [i+1, Guide.SITES[id][0], "   • PINNED" if id == _pin else ""]
	_select(0 if change else selection)

func _select(index: int) -> void:
	selection = posmod(index,6)
	map.highlight = selection
	_description.text = Guide.SITES[map.page_sites[selection]][2]
	if not _buttons[selection].has_focus():
		_buttons[selection].grab_focus()
	map.queue_redraw()

func _choose(index: int) -> void:
	closed.emit(map.page_sites[index])

func _input(event: InputEvent) -> void:
	if not visible or not event.is_pressed():
		return
	if event.is_action_pressed("ui_right") or event.is_action_pressed("ui_left"):
		_page(1 if event.is_action_pressed("ui_right") else -1)
	elif event.is_action_pressed("ui_down") or event.is_action_pressed("ui_up"):
		_select(selection + (1 if event.is_action_pressed("ui_down") else -1))
	elif event.is_action_pressed("ui_accept"):
		_choose(selection)
	elif event.is_action_pressed("interact") or (event is InputEventKey and event.keycode == KEY_X):
		closed.emit("")
	elif event.is_action_pressed("guide") or event.is_action_pressed("pause") or event.is_action_pressed("ui_cancel"):
		closed.emit(_pin)
	else:
		return
	get_viewport().set_input_as_handled()
