extends RefCounted
## Shared stationery, lettering and vector symbols for Going Up.
const INK := Color("241c36")
const NIGHT := Color("151126")
const SLATE := Color("354263")
const PAPER := Color("fff3d7")
const GOLD := Color("ffcb48")
const TEAL := Color("73dfca")
const BERRY := Color("af3152")
const CORAL := Color("f55e64")

static func style(fill: Color, edge := INK, width := 4, radius := 15, shadow := 0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = fill
	s.border_color = edge
	s.set_border_width_all(width)
	s.set_corner_radius_all(radius)
	s.set_content_margin_all(0)
	if shadow:
		s.shadow_color = Color("171127ad")
		s.shadow_size = 1
		s.shadow_offset = Vector2(shadow, shadow + 1)
	return s

# Bounds are offsets from the chosen anchor(s), in logical canvas units.
static func place(parent: Control, node: Control, anchor: Control.LayoutPreset, left: float, top: float, right: float, bottom: float) -> void:
	parent.add_child(node)
	node.set_anchors_preset(anchor)
	node.offset_left = left
	node.offset_right = right
	node.offset_top = top
	node.offset_bottom = bottom
	if not node is BaseButton:
		node.mouse_filter = Control.MOUSE_FILTER_IGNORE

static func panel(parent: Control, s: StyleBoxFlat, anchor: Control.LayoutPreset, left: float, top: float, right: float, bottom: float) -> Panel:
	var p := Panel.new()
	place(parent,p,anchor,left,top,right,bottom)
	p.add_theme_stylebox_override("panel",s)
	return p

static func label(parent: Control, text: String, points: int, color: Color, inset := 0, bold := true) -> Label:
	var node := Label.new()
	place(parent,node,Control.PRESET_FULL_RECT,inset,0,-inset,0)
	node.text = text
	node.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	node.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	node.add_theme_font_size_override("font_size",points)
	node.add_theme_color_override("font_color",color)
	if bold:
		var font := FontVariation.new()
		font.base_font = ThemeDB.fallback_font
		font.variation_embolden = 0.65
		node.add_theme_font_override("font",font)
	return node

static func meter(parent: Control, tint: Color, anchor: Control.LayoutPreset, left: float, top: float, right: float, bottom: float) -> ProgressBar:
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.step = .01
	bar.add_theme_stylebox_override("background",style(NIGHT,INK,0,6))
	bar.add_theme_stylebox_override("fill",style(tint,INK,0,6))
	place(parent,bar,anchor,left,top,right,bottom)
	return bar

static func emblem(parent: Control, pos: Vector2, symbol: String) -> void:
	var icon := Control.new()
	place(parent,icon,Control.PRESET_TOP_LEFT,pos.x,pos.y,pos.x+48,pos.y+48)
	icon.draw.connect(_draw_emblem.bind(icon,symbol))

static func _draw_emblem(c: Control, symbol: String) -> void:
	var center := Vector2(24,24)
	if symbol == "up":
		c.draw_circle(center,23,INK,true,-1,true)
		c.draw_circle(center,19,GOLD,true,-1,true)
		for y in [22,31]:
			c.draw_polyline(PackedVector2Array([Vector2(13,y),Vector2(24,y-7),Vector2(35,y)]),INK,5,true)
	elif symbol == "camera":
		c.draw_rect(Rect2(2,11,44,31),INK)
		c.draw_rect(Rect2(12,6,18,7),INK)
		c.draw_circle(Vector2(23,26),13,PAPER,true,-1,true)
		c.draw_circle(Vector2(23,26),9,INK,true,-1,true)
		c.draw_circle(Vector2(26,23),3,TEAL)
		c.draw_rect(Rect2(36,15,6,4),CORAL)
	elif symbol == "broadcast":
		c.draw_circle(center,5,INK)
		for angle in [0.0, PI]:
			for r in [12,20]:
				c.draw_arc(center,r,angle-.87,angle+.87,18,INK,4,true)
		c.draw_line(center,Vector2(24,44),INK,4)
		c.draw_line(Vector2(17,43),Vector2(31,43),INK,4)
