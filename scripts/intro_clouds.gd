class_name IntroClouds
extends Control
## Animated, resolution-independent artwork for the opening cloud-logo reveal.
## The two foreground banks slide apart; no textures or external resources are used.

var parting := 0.0:
	set(value):
		parting = clampf(value, 0.0, 1.0)
		queue_redraw()
var clock := 0.0

const NAVY := Color("142b40")
const CREAM := Color("fff0b5")
const CORAL := Color("e65e58")
const TEAL := Color("73d9ca")

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func _process(delta: float) -> void:
	clock += delta
	queue_redraw()

func _draw() -> void:
	if size.x <= 0.0 or size.y <= 0.0:
		return
	_draw_sky()
	_draw_sun()
	_draw_distant_clouds()
	_draw_skyline()
	var eased := parting * parting * (3.0 - 2.0 * parting)
	_draw_cloud_bank(-1.0, eased)
	_draw_cloud_bank(1.0, eased)
	_draw_sparkles()

func _draw_sky() -> void:
	var top := Color("277eee")
	var horizon := Color("92efff")
	var bands := 48
	for i in range(bands):
		var fraction := float(i) / float(bands - 1)
		var y := size.y * fraction
		draw_rect(Rect2(0.0, y, size.x, size.y / float(bands) + 1.0), top.lerp(horizon, fraction))

func _draw_sun() -> void:
	var unit := minf(size.x / 1440.0, size.y / 900.0)
	var center := Vector2(size.x * 0.5, size.y * 0.40)
	var pulse := 1.0 + sin(clock * 2.2) * 0.018
	var radius := 108.0 * unit * pulse
	for i in range(20):
		var angle := TAU * float(i) / 20.0 + clock * 0.035
		var direction := Vector2(cos(angle), sin(angle))
		var start := center + direction * radius * 1.30
		var finish := center + direction * radius * (1.55 if i % 2 == 0 else 1.43)
		draw_line(start, finish, Color("e65e5855"), 5.0 * unit, true)
	draw_circle(center, radius + 10.0 * unit, Color("e65e5840"))
	draw_circle(center, radius, CREAM)
	draw_circle(center - Vector2(18.0, 20.0) * unit, radius * 0.72, Color("fff8d9"))

func _draw_distant_clouds() -> void:
	var unit := minf(size.x / 1440.0, size.y / 900.0)
	var drift := sin(clock * 0.35) * 15.0 * unit
	_draw_cloud(Vector2(size.x * 0.20 + drift, size.y * 0.18), 0.46 * unit, Color("d9eee2"), Color("5c9298"))
	_draw_cloud(Vector2(size.x * 0.81 - drift, size.y * 0.23), 0.38 * unit, Color("d9eee2"), Color("5c9298"))
	# Two tiny original bird silhouettes give the sky a little life.
	for i in range(2):
		var bird := Vector2(size.x * (0.68 + i * 0.035), size.y * (0.14 + i * 0.018))
		var wing := 8.0 * unit
		var flap := sin(clock * 4.0 + i) * 3.0 * unit
		draw_polyline(PackedVector2Array([bird + Vector2(-wing, flap), bird, bird + Vector2(wing, flap)]), CREAM, 2.0 * unit, true)

func _draw_skyline() -> void:
	var baseline := size.y * 0.94
	draw_rect(Rect2(0.0, baseline, size.x, size.y - baseline), NAVY)
	var count := 22
	var cell := size.x / float(count)
	for i in range(count):
		var height := size.y * (0.045 + 0.025 * float((i * 7) % 4))
		var building := Rect2(i * cell - 1.0, baseline - height, cell + 2.0, height)
		draw_rect(building, Color("1b3b4e"))
		if i % 3 != 1:
			var window_size := maxf(2.0, cell * 0.09)
			for row in range(2):
				var lamp := Vector2(building.position.x + cell * (0.30 + row * 0.35), baseline - height * 0.55)
				draw_rect(Rect2(lamp, Vector2(window_size, window_size)), Color("fff0b588"))
	# A coral center line turns the silhouette into a tiny runaround road.
	draw_line(Vector2(size.x * 0.47, baseline), Vector2(size.x * 0.45, size.y), CORAL, 3.0, true)
	draw_line(Vector2(size.x * 0.53, baseline), Vector2(size.x * 0.55, size.y), CORAL, 3.0, true)

func _draw_cloud_bank(side: float, amount: float) -> void:
	var unit := minf(size.x / 1440.0, size.y / 900.0)
	var direction := -1.0 if side < 0.0 else 1.0
	var base_x := size.x * (0.19 if side < 0.0 else 0.81) + direction * size.x * 0.61 * amount
	var anchors: Array[Vector2] = [
		Vector2(-260, 0.22), Vector2(-80, 0.36), Vector2(105, 0.51),
		Vector2(-225, 0.66), Vector2(30, 0.79), Vector2(225, 0.90)
	]
	for i in range(anchors.size()):
		var anchor := anchors[i]
		var bob := sin(clock * 1.35 + float(i) * 0.9) * 7.0 * unit
		var center := Vector2(base_x + anchor.x * unit * -direction, anchor.y * size.y + bob)
		var cloud_scale := unit * (1.10 + 0.12 * float(i % 3))
		_draw_cloud(center, cloud_scale, Color("fffdf0"), Color("a4d5f3"))

func _draw_cloud(center: Vector2, cloud_scale: float, fill: Color, shadow: Color) -> void:
	if cloud_scale <= 0.0:
		return
	var drop := Vector2(0.0, 9.0 * cloud_scale)
	var puffs: Array[Vector3] = [
		Vector3(-92, 15, 48), Vector3(-48, -12, 64), Vector3(8, -29, 78),
		Vector3(70, -5, 59), Vector3(108, 22, 42)
	]
	for puff in puffs:
		draw_circle(center + Vector2(puff.x, puff.y) * cloud_scale + drop, puff.z * cloud_scale, shadow)
	draw_rect(Rect2(center + Vector2(-94, 10) * cloud_scale + drop, Vector2(204, 55) * cloud_scale), shadow)
	for puff in puffs:
		draw_circle(center + Vector2(puff.x, puff.y) * cloud_scale, puff.z * cloud_scale, fill)
	draw_rect(Rect2(center + Vector2(-94, 10) * cloud_scale, Vector2(204, 55) * cloud_scale), fill)

func _draw_sparkles() -> void:
	var unit := minf(size.x / 1440.0, size.y / 900.0)
	for i in range(7):
		var angle := float(i) * 2.39
		var center := Vector2(size.x * 0.5, size.y * 0.42) + Vector2(cos(angle) * size.x * 0.29, sin(angle) * size.y * 0.29)
		var radius := (4.0 + 2.0 * sin(clock * 3.0 + i)) * unit
		var color := TEAL if i % 2 == 0 else CORAL
		draw_line(center - Vector2(radius, 0), center + Vector2(radius, 0), color, 2.0 * unit, true)
		draw_line(center - Vector2(0, radius), center + Vector2(0, radius), color, 2.0 * unit, true)
