class_name TownMinimap
extends Control

var player_position := Vector3.ZERO
var player_yaw := 0.0
var roads: Array = []
var targets: Array[Vector3] = []
var waypoint := Vector2.INF
var directory := false
var page_sites: Array = []
var highlight := 0
const Guide := preload("res://scripts/town_guide.gd")

func _ready() -> void:
	custom_minimum_size = Vector2(210, 210)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func map_point(pos: Vector3) -> Vector2:
	return Vector2((pos.x + 247.0) / 635.0 * size.x, (pos.z + 302.0) / 530.0 * size.y)

func _draw() -> void:
	draw_style_box(_background(), Rect2(Vector2.ZERO, size))
	var inner := Rect2(Vector2(8, 8), size - Vector2(16, 16))
	draw_rect(inner, Color("92cb63"))
	# Water on the eastern edge.
	var water_a := map_point(Vector3(95, 0, -55))
	var water_b := map_point(Vector3(128, 0, 95))
	draw_rect(Rect2(water_a, water_b - water_a), Color("48a9bf"))
	for road in roads:
		var a := map_point(Vector3(road.position.x, 0, road.position.y))
		var b := map_point(Vector3(road.end.x, 0, road.end.y))
		draw_rect(Rect2(a, b - a), Color("56526a"))
	var landmarks := {
		"M": Vector3(-48, 0, -24), "C": Vector3(40, 0, 26),
		"S": Vector3(-35, 0, 84), "T": Vector3(40, 0, -88),
		"N": Vector3(168, 0, 14), "O": Vector3(168, 0, 112)
	}
	var font := get_theme_default_font()
	if directory:
		landmarks.clear()
		for id in Guide.SITES:
			var pos: Vector2 = Guide.SITES[id][1]
			draw_circle(map_point(Vector3(pos.x,0,pos.y)),4,Color("558840"))
		for i in range(page_sites.size()):
			var pos: Vector2 = Guide.SITES[page_sites[i]][1]
			var point := map_point(Vector3(pos.x,0,pos.y))
			draw_circle(point,15,Color("211d36"))
			draw_circle(point,12,Color("ffc644") if i==highlight else Color("fff0c5"))
			draw_string(font,point+Vector2(-5,6),str(i+1),HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("211d36"))
	for letter in landmarks:
		var point := map_point(landmarks[letter])
		draw_circle(point, 9, Color("182c40"))
		draw_string(font, point + Vector2(-5, 5), letter, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color("fff2c9"))
	for target in targets:
		var point := map_point(target)
		draw_circle(point, 6, Color("ffe057"))
		draw_arc(point, 9, 0, TAU, 20, Color("182c40"), 2)
	var player := map_point(player_position).clamp(Vector2(12,12),size-Vector2(12,12))
	if waypoint.is_finite():
		var goal := map_point(Vector3(waypoint.x,0,waypoint.y))
		draw_dashed_line(player,goal,Color("21416b"),2.5,5)
		draw_circle(goal,9,Color("292039"))
		draw_circle(goal,6,Color("41f5ff"))
	var forward := Vector2(-sin(player_yaw), -cos(player_yaw))
	var right := Vector2(cos(player_yaw), -sin(player_yaw))
	var points := PackedVector2Array([player + forward * 10, player - forward * 7 + right * 6, player - forward * 7 - right * 6])
	draw_colored_polygon(points, Color("f05d5e"))
	draw_arc(player, 11, 0, TAU, 24, Color.WHITE, 2)
	draw_string(font, Vector2(13, 20), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 14, Color.WHITE)

func _background() -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("27243ef5")
	style.border_color = Color("ffda70")
	style.set_border_width_all(3)
	style.set_corner_radius_all(14)
	style.shadow_color = Color(0, 0, 0, 0.25)
	style.shadow_size = 5
	return style

func _process(_delta: float) -> void:
	queue_redraw()
