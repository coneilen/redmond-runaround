class_name RedmondWorld
extends Node3D

const ROAD_RECTS := [
	Rect2(-90, -62, 180, 14),
	Rect2(-90, -7, 180, 14),
	Rect2(-90, 43, 180, 14),
	Rect2(-87, -62, 14, 119),
	Rect2(-7, -62, 14, 119),
	Rect2(73, -62, 14, 119),
	Rect2(80, 43, 56, 14),
	Rect2(125, 43, 87, 14),
	Rect2(125, 80, 87, 14),
	Rect2(125, 130, 87, 14),
	Rect2(125, 43, 14, 101),
	Rect2(197, 43, 14, 101),
	# Northern civic loop, west bypass, South Market and east ridge.
	Rect2(-167,-232,434,14), Rect2(-167,-152,434,14),
	Rect2(-167,-232,14,376), Rect2(-7,-232,14,177),
	Rect2(153,-232,14,94), Rect2(253,-232,14,376),
	Rect2(-167,-62,80,14), Rect2(-167,130,292,14),
	Rect2(-7,57,14,80), Rect2(-87,57,14,80), Rect2(212,130,55,14),
	Rect2(212,43,55,14), Rect2(253,-62,70,14),
	Rect2(253,-152,70,14), Rect2(309,-152,14,104)
]

var npcs: Dictionary = {}
var interactables: Dictionary = {}
var road_rects := ROAD_RECTS
var rng := RandomNumberGenerator.new()
var loop_sculpture: MeshInstance3D
var loop_spin_time := 0.0
var raccoon: Node3D
var rooftop_donut: MeshInstance3D
var raccoon_excited := 0.0
var skipping_stone: MeshInstance3D
var stone_origin := Vector3.ZERO
var stone_time := 0.0
var sights := preload("res://scripts/redmond_sights.gd").new()
var wildlife := preload("res://scripts/wildlife.gd").new()

func build() -> void:
	rng.seed = 45105
	_build_ground()
	_build_roads()
	_build_byte_size_mart()
	_build_cache_bar()
	_build_school()
	_build_tech_campus()
	_build_neighborhood()
	_build_overlake()
	_build_park_and_lake()
	_build_street_props()
	_build_cast()
	_build_interactions()
	add_child(sights)
	sights.build(self)
	add_child(wildlife)
	wildlife.build()

func _build_ground() -> void:
	Toon.solid_box(self, Vector3(700, 1, 600), Vector3(67, -0.55, -57), Color("74c75b"))
	Toon.box(self, Vector3(290, 0.15, 65), Vector3(0, -0.1, -113), Color("699d63"))

func _build_roads() -> void:
	var asphalt := Color("545267")
	var sidewalk := Color("d3c4b9")
	for rect in ROAD_RECTS:
		var horizontal: bool = rect.size.x > rect.size.y
		Toon.box(self, Vector3(rect.size.x+5, 0.15, rect.size.y+5), Vector3(rect.get_center().x, 0.021, rect.get_center().y), sidewalk)
		Toon.box(self, Vector3(rect.size.x, 0.13, rect.size.y), Vector3(rect.get_center().x, 0.07, rect.get_center().y), asphalt)
		var stretch: float = rect.size.x if horizontal else rect.size.y
		var strip := Node3D.new()
		add_child(strip)
		strip.position = Vector3(rect.get_center().x,0,rect.get_center().y)
		strip.rotation.y = 0.0 if horizontal else -PI/2
		if rect.position.x < -100 or rect.position.y < -100 or rect.position.x > 211 or rect.position.y == 57:
			for i in range(7,int(stretch)-3,10):
				Toon.box(strip, Vector3(4.6,.022,.18), Vector3(i-stretch/2,.15,0), Color("ffdc55"))
		for side in [-1,1]:
			Toon.box(strip,Vector3(stretch,0.045,0.34),Vector3(0,0.106,side*7.17),Color("fff1ce"))
			for i in range(0,int(stretch),4):
				Toon.box(strip,Vector3(0.048,0.012,2.12),Vector3(i-stretch/2,0.10,side*8.44),Color("998c91"))
			for i in range(11,int(stretch)-10,4):
				var offset: float = i-stretch/2
				var p := strip.to_global(Vector3(offset,0,side*6.4))
				var crossing := false
				for other in ROAD_RECTS:
					if horizontal != (other.size.x > other.size.y) and other.grow(2).has_point(Vector2(p.x,p.z)):
						crossing = true
				if not crossing:
					Toon.box(strip,Vector3(4,0.012,0.14),Vector3(offset,0.142,side*6.42),Color("fff7dc"))
	for z in [-55.0, 0.0, 50.0]:
		for x in range(-85, 90, 10):
			if abs(x) < 9 or abs(x - 80) < 9 or abs(x + 80) < 9:
				continue
			Toon.box(self, Vector3(5, 0.025, 0.18), Vector3(x, 0.15, z), Color("f6d968"))
	for x in [-80.0, 0.0, 80.0]:
		for z in range(-57, 57, 10):
			if abs(z) < 9 or abs(z - 50) < 9 or abs(z + 55) < 9:
				continue
			Toon.box(self, Vector3(0.18, 0.025, 5), Vector3(x, 0.15, z), Color("f6d968"))
	# Crosswalks and cheerful red curb markers.
	for x in [-80.0, 0.0, 80.0]:
		for z in [-55.0, 0.0]:
			for offset in [-4.0, -2.0, 0.0, 2.0, 4.0]:
				Toon.box(self, Vector3(1.0, 0.025, 4.5), Vector3(x + offset, 0.16, z + 9), Color("f5f0df"))
	for center in [Vector2(0,0),Vector2(80,0),Vector2(0,-55),Vector2(-80,50),Vector2(132,87),Vector2(204,87)]:
		for side in [-1,1]:
			var signal_post := Node3D.new()
			add_child(signal_post)
			signal_post.position = Vector3(center.x+side*8.5,0,center.y-side*8.4)
			signal_post.rotation.y = -side*PI/2
			var steel := Color("35354a")
			Toon.cylinder(signal_post,0.15,6.6,Vector3(0,3.3,0),steel)
			Toon.cylinder(signal_post,0.3,0.9,Vector3(0,0.45,0),steel,0.22)
			Toon.box(signal_post,Vector3(6.4,0.2,0.2),Vector3(3,6.27,0),steel)
			Toon.box(signal_post,Vector3(1.08,2.44,0.56),Vector3(5.55,5.35,0),Color("f6a336"))
			Toon.box(signal_post,Vector3(0.86,2.25,0.68),Vector3(5.55,5.35,0),steel)
			for i in range(3):
				Toon.cylinder(signal_post,0.29,0.84,Vector3(5.55,6.04-i*0.69,0),[Color("903444"),Color("98622c"),Color("57fc89")][i]).rotation.x = PI/2

func _build_byte_size_mart() -> void:
	var shop := _open_store("ByteSizeMart", Vector3(-48, 0, -24), Vector2(26, 18), 0.0, Color("f4b94f"), Color("e75750"), "BYTE SIZE MART", "OPEN 25 HOURS  •  LOW PRICES-ish")
	# Donut rooftop mascot and striped awning.
	var donut := Toon.torus(shop, 1.06, 2.48, Vector3(-10, 9.35, 9.75), Color("dc7335"))
	rooftop_donut = donut
	donut.rotation.x = PI * 0.5
	Toon.torus(donut,1.09,2.45,Vector3(0,0.21,0),Color("fa649d"))
	for i in range(24):
		var angle := TAU*i/24
		var r := 1.76 + 0.23*sin(i*4.0)
		var sprinkle := Toon.box(donut,Vector3(0.13,0.12,0.36),Vector3(cos(angle)*r,0.86,sin(angle)*r),[Color("ffd946"),Color("42ccd6"),Color("ffffff")][i%3])
		sprinkle.rotation.y = i*2.34
	for i in range(9):
		var stripe := Color("fff2d4") if i % 2 == 0 else Color("e94749")
		Toon.box(shop, Vector3(2.85, 0.2, 2.3), Vector3(-11.4 + i * 2.85, 5.45, 10), stripe).rotation.x = 0.32
		Toon.sphere(shop,1.43,Vector3(-11.4+i*2.85,5.05,11.07),stripe,Vector3(1,0.31,0.094))
	# Enterable shop: checkout, aisles and an unhelpful self-checkout.
	Toon.solid_box(shop, Vector3(6, 1.2, 1.6), Vector3(7, 0.65, 4), Color("4f9a91"))
	Toon.box(shop, Vector3(1.1, 1.1, 0.8), Vector3(7, 1.75, 4), Color("273b4b"))
	Toon.label(shop, "HAVE A BYTE!", Vector3(7, 2.6, 3.5), 28, Color("fff4ce"))
	for x in [-7.0, 0.0]:
		Toon.solid_box(shop, Vector3(3.5, 2.3, 1.4), Vector3(x, 1.15, 0), Color("76a9bd"))
		for y in [0.6, 1.3, 2.0]:
			Toon.box(shop, Vector3(3.6, 0.09, 1.55), Vector3(x, y, 0), Color("f2e3bc"))
	for i in range(12):
		Toon.cylinder(shop, 0.16, 0.55, Vector3(-8.2 + (i % 4) * 0.8, 0.9 + (i / 4) * 0.7, -0.2), [Color("ef675d"), Color("71c99a"), Color("f5d254")][i % 3])
	Toon.box(self,Vector3(36,0.12,8),Vector3(-48,0.055,-11),Color("807891"))
	for x in range(-64, -31, 5):
		Toon.box(self, Vector3(0.13, 0.016, 5.5), Vector3(x, 0.127, -10), Color("eee9d8"))
	for x in [-60,-54,-42,-36]:
		Toon.box(self,Vector3(2.7,0.22,0.45),Vector3(x,0.2,-13.55),Color("ffbc3d"))

func _build_cache_bar() -> void:
	var bar := _open_store("CacheBar", Vector3(40, 0, 26), Vector2(25, 18), PI, Color("394c64"), Color("1c2938"), "THE CACHE BAR", "404: BEER NOT FOUND")
	Toon.label(bar, "CASH  •  CACHE  •  HAPPY ACCIDENTS", Vector3(0, 6.5, 9.55), 29, Color("64e6d3"))
	# Server-rack decor, taps and tiny tables.
	Toon.solid_box(bar, Vector3(10, 1.25, 2), Vector3(0, 0.7, -5), Color("986445"))
	for x in [-3.5, -1.2, 1.2, 3.5]:
		Toon.cylinder(bar, 0.08, 0.7, Vector3(x, 1.65, -5), Color("e8d8a9"))
		Toon.box(bar, Vector3(0.35, 0.18, 0.15), Vector3(x + 0.15, 1.9, -5), Color("e75d63"))
	for x in [-7.0, 7.0]:
		Toon.box(bar, Vector3(3, 4, 1.1), Vector3(x, 2, -7.5), Color("222e3d"))
		for y in [0.8, 1.5, 2.2, 2.9, 3.6]:
			Toon.box(bar, Vector3(2.5, 0.15, 0.08), Vector3(x, y, -6.9), Color("56c9bd"))
	for x in [-6.0, 6.0]:
		Toon.cylinder(bar, 1.1, 0.18, Vector3(x, 1.1, 2), Color("b78353"))
		Toon.cylinder(bar, 0.15, 1.1, Vector3(x, 0.55, 2), Color("283a4d"))
	# Outdoor patio with a drive-through shortcut behind the building.
	for x in [29.0, 39.0, 49.0]:
		Toon.cylinder(self,0.07,3.4,Vector3(x,1.7,10),Color("63354c"))
		Toon.cylinder(self,2.05,0.83,Vector3(x,3.55,10),Color("e24e6c") if x!=39 else Color("27c4b5"),0.15)
		Toon.cylinder(self,2.06,0.14,Vector3(x,3.12,10),Color("ffca6a"))
		Toon.cylinder(self, 1.1, 0.15, Vector3(x, 0.9, 10), Color("e6b86b"))
		Toon.cylinder(self, 0.12, 0.9, Vector3(x, 0.45, 10), Color("324657"))

func _window(parent: Node3D, pos: Vector3, width: float, height: float, yaw := 0.0) -> void:
	var frame := Node3D.new()
	parent.add_child(frame)
	frame.position = pos
	frame.rotation.y = yaw
	var cream := Color("fff0c9")
	Toon.box(frame,Vector3(width+0.27,height+0.32,0.16),Vector3.ZERO,Color("33324e"))
	Toon.box(frame,Vector3(width,height,0.1),Vector3(0,0,0.095),Color("4eb1d3"))
	Toon.box(frame,Vector3(width,0.46,0.05),Vector3(0,height/2-0.23,0.15),Color("347297"))
	Toon.box(frame,Vector3(width+0.58,0.22,0.58),Vector3(0,-height/2-0.1,0.09),cream)
	var panes := maxi(1,roundi(width/3.0))
	var span := width/panes
	for i in range(panes):
		var left := i*span-width/2
		if i>0:
			Toon.box(frame,Vector3(0.12,height,0.17),Vector3(left,0,0.15),cream)
		for k in range(2):
			Toon.box(frame,Vector3(0.24 if k==0 else 0.09,height*0.65,0.025),Vector3(left+span*0.43+k*0.36,-0.1,0.16),Color("a8ecf3")).rotation.z = -0.45

func _marquee(root: Node3D, title: String, subtitle: String, pos: Vector3, tone: Color) -> void:
	var width := title.length()*0.79 + 2.0
	var board := Toon.box(root,Vector3(width,3.14,0.64),pos,Color("29223e"))
	Toon.box(board,Vector3(width-0.28,2.86,0.07),Vector3(0,0,0.35),tone)
	var letters := Toon.label(board,title,Vector3(0,0.41,0.42),88,Color("ffe380"))
	letters.pixel_size = 0.0127
	letters.outline_size = 18
	Toon.label(board,subtitle,Vector3(0,-0.73,0.43),32,Color.WHITE)
	for side in [-1,1]:
		for i in range(4):
			Toon.sphere(board,0.126,Vector3(side*(width/2-0.44),0.89-i*0.59,0.395),Color("ffdf72"))

func _open_store(node_name: String, pos: Vector3, footprint: Vector2, yaw: float, wall_color: Color, trim: Color, title: String, subtitle: String) -> Node3D:
	var root := Node3D.new()
	root.name = node_name
	root.position = pos
	root.rotation.y = yaw
	add_child(root)
	var width := footprint.x
	var depth := footprint.y
	var height := 7.0
	Toon.solid_box(root, Vector3(width, height, 0.5), Vector3(0, height / 2, -depth / 2), wall_color)
	Toon.solid_box(root, Vector3(0.5, height, depth), Vector3(-width / 2, height / 2, 0), wall_color)
	Toon.solid_box(root, Vector3(0.5, height, depth), Vector3(width / 2, height / 2, 0), wall_color)
	var side_width := (width - 4.0) / 2.0
	for side in [-1.0, 1.0]:
		Toon.solid_box(root, Vector3(side_width, height, 0.45), Vector3(side * (2.0 + side_width / 2.0), height / 2, depth / 2), wall_color)
		var x: float = side * (2.0 + side_width / 2.0)
		_window(root,Vector3(x,2.88,depth/2+0.29),side_width-2.0,2.68)
		Toon.box(root,Vector3(side_width,0.67,0.17),Vector3(x,0.4,depth/2+0.25),trim)
		Toon.box(root,Vector3(0.29,5.4,0.4),Vector3(side*2.14,2.7,depth/2+0.26),Color("fff0cb"))
		for z in [-0.24,0.24]:
			_window(root,Vector3(side*(width/2+0.29),3.2,depth*z),depth*0.37,2.8,side*PI/2)
		Toon.box(root,Vector3(0.25,0.77,depth),Vector3(side*(width/2+0.26),0.47,0),trim)
		Toon.box(root,Vector3(0.32,0.24,depth),Vector3(side*(width/2+0.25),5.47,0),trim)
	Toon.solid_box(root, Vector3(4.0, 1.6, 0.45), Vector3(0, 6.2, depth / 2), wall_color)
	Toon.solid_box(root, Vector3(width + 1.0, 0.65, depth + 1.0), Vector3(0, 7.25, 0), trim)
	Toon.box(root, Vector3(width, 0.6, 0.65), Vector3(0, 5.3, depth / 2 + 0.15), trim)
	Toon.box(root, Vector3(width, 0.12, depth), Vector3(0, 0.13, 0), Color("e3d7b8"))
	var sign_colors := {"ByteSizeMart":"c12e51","CacheBar":"156d79","CloudNineMall":"723e97","RedmondRidgeSchool":"385775"}
	var tone := Color(sign_colors[node_name]) if sign_colors.has(node_name) else trim.darkened(.28)
	_marquee(root,title,subtitle,Vector3(0,8.35,depth/2+0.58),tone)
	if width > 40:
		for x in [-0.39,0.39]:
			Toon.box(root,Vector3(0.78,7,0.69),Vector3(x*width,3.5,depth/2+0.28),trim)
	return root

func _build_school() -> void:
	var school := _open_store("RedmondRidgeSchool", Vector3(-35, 0, 84), Vector2(48, 22), PI, Color("c96f59"), Color("f0d9a7"), "REDMOND RIDGE SCHOOL", "HOME OF THE RESILIENT RACCOONS")
	# Roof, clock and school bell.
	Toon.box(school, Vector3(11, 4, 7), Vector3(0, 9.2, -2), Color("b85f4f"))
	var roof := Toon.cylinder(school, 6.0, 3.0, Vector3(0, 12, -2), Color("385369"), 0.0)
	roof.rotation.y = PI * 0.25
	var clock := Toon.cylinder(school, 1.1, 0.18, Vector3(0, 9.5, 1.65), Color("fff5d9"))
	clock.rotation.x = PI * 0.5
	Toon.label(school, "R", Vector3(0, 9.5, 1.8), 60, Color("385369"))
	Toon.solid_box(school, Vector3(8, 1.1, 2), Vector3(0, 0.6, 4), Color("668b8b"))
	Toon.label(school, "WELCOME! PLEASE REBOOT QUIETLY", Vector3(0, 3.8, -10.6), 30, Color("fff3c4"))
	# Flagpole and a raccoon-purple flag.
	Toon.cylinder(self, 0.09, 9, Vector3(-5, 4.5, 67), Color("d6dedc"))
	Toon.box(self, Vector3(3, 1.8, 0.08), Vector3(-3.5, 7.8, 67), Color("725ba7"))
	Toon.label(self, "R", Vector3(-3.5, 7.8, 66.94), 60, Color.WHITE).rotation.y = PI
	# Playground behind the school.
	for x in [-66.0, -54.0]:
		Toon.cylinder(self, 0.12, 4.0, Vector3(x, 2, 104), Color("e2b640"))
	Toon.box(self, Vector3(13, 0.16, 0.18), Vector3(-60, 3.8, 104), Color("e2b640"))
	for x in [-63.0, -57.0]:
		Toon.box(self, Vector3(0.08, 2.6, 0.08), Vector3(x, 2.4, 104), Color("e5e1ce"))
		Toon.box(self, Vector3(1.4, 0.15, 0.6), Vector3(x, 1.1, 104), Color("e95f59"))
	Toon.box(self, Vector3(6, 0.25, 2), Vector3(-42, 2.6, 104), Color("61a2b4")).rotation.z = -0.32
	Toon.label(self, "RACCOON COUNTRY", Vector3(-35, 4.5, 67), 48, Color("fff0b6")).rotation.y = PI

func _build_tech_campus() -> void:
	_building(Vector3(40, 0, -88), Vector3(50, 12, 24), Color("d9e2dd"), Color("32677c"), "INFINITE LOOP", "A CAMPUS OF INNOVATIVE INNOVATION", 0.0)
	# An original loop sculpture in the campus courtyard.
	loop_sculpture = Toon.torus(self, 2.5, 3.1, Vector3(40, 4, -66), Color("51baa9"))
	loop_sculpture.rotation.x = PI * 0.5
	Toon.cylinder(self, 1.6, 0.5, Vector3(40, 0.25, -66), Color("e3d9bc"))

func _building(pos: Vector3, size: Vector3, color: Color, trim: Color, title: String, subtitle: String = "", yaw: float = 0.0) -> Node3D:
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = yaw
	add_child(root)
	Toon.solid_box(root, size, Vector3(0, size.y / 2, 0), color)
	Toon.box(root, Vector3(size.x + 0.8, 0.6, size.z + 0.8), Vector3(0, size.y + 0.25, 0), trim)
	Toon.box(root, Vector3(3.0, 3.8, 0.15), Vector3(0, 1.9, size.z / 2 + 0.1), trim)
	Toon.box(root,Vector3(2.52,3.62,0.14),Vector3(0,1.81,size.z/2+0.21),Color("874250"))
	Toon.sphere(root,0.14,Vector3(0.85,1.62,size.z/2+0.32),Color("ffc445"))
	for side in [-1,1]:
		_window(root,Vector3(side*(size.x/4+0.8),size.y*0.51,size.z/2+0.08),size.x/2-4.35,size.y*0.39)
		_window(root,Vector3(side*(size.x/2+0.06),size.y*0.52,0),size.z*0.55,size.y*0.4,side*PI/2)
		Toon.box(root,Vector3(0.38,size.y,0.42),Vector3(side*(size.x/2-0.15),size.y/2,size.z/2),trim)
	if not title.is_empty():
		_marquee(root,title,subtitle,Vector3(0,size.y+1.34,size.z/2+0.53),color.darkened(0.5))
		Toon.box(root,Vector3(size.x+0.6,0.55,size.z+0.6),Vector3(0,0.4,0),trim)
		Toon.box(root,Vector3(5.75,0.35,2.9),Vector3(0,4.42,size.z/2+1.3),trim).rotation.x = 0.16
	else:
		_house_details(root,size,color)
	return root

func _house_details(root: Node3D, size: Vector3, color: Color) -> void:
	var roof := Color("a94b50") if color.g > 0.65 else Color("445386")
	var gable := Node3D.new()
	root.add_child(gable)
	gable.position.y = size.y+0.48
	gable.scale.y = 0.46
	Toon.box(gable,Vector3(size.x*0.7,size.x*0.7,size.z-0.1),Vector3.ZERO,color).rotation.z = PI/4
	for side in [-1,1]:
		Toon.box(root,Vector3(size.x*0.61,0.41,size.z+1.76),Vector3(side*size.x*0.26,size.y+size.x*0.12+0.51,0),roof).rotation.z = -side*0.43
		Toon.sphere(root,1.4,Vector3(side*5,0.55,size.z/2+1.3),Color("389e55"),Vector3(1.8,0.82,0.91))
	Toon.box(root,Vector3(1.55,4.6,1.65),Vector3(4.62,7.8,-2.5),Color("aa5545"))
	Toon.box(root,Vector3(1.93,0.43,2.01),Vector3(4.62,10,-2.5),Color("793e46"))
	Toon.cylinder(root,0.91,0.23,Vector3(0,7.71,size.z/2),Color("fff3cb")).rotation.x = PI/2
	Toon.cylinder(root,0.68,0.26,Vector3(0,7.71,size.z/2),Color("3687ad")).rotation.x = PI/2
	Toon.box(root,Vector3(3,0.12,8),Vector3(0,0.023,size.z/2+4),Color("dfcdb2"))
	Toon.box(root,Vector3(4.1,0.36,2.36),Vector3(0,4.24,size.z/2+1.0),roof).rotation.x = 0.22

func _build_neighborhood() -> void:
	var house_colors := [Color("e9ad73"), Color("88b7b0"), Color("d88983"), Color("d6c176")]
	var spots := [Vector3(48, 0, 81), Vector3(75, 0, 88), Vector3(49, 0, 108), Vector3(-105, 0, -34), Vector3(-107, 0, -78), Vector3(105, 0, -84)]
	for i in range(spots.size()):
		var pos: Vector3 = spots[i]
		_building(pos, Vector3(16, 6, 13), house_colors[i % house_colors.size()], Color("f3e7cc"), "", "", PI if pos.z > 50 else 0.0)
	_building(Vector3(-42, 0, 27), Vector3(24, 8, 17), Color("9a80b3"), Color("e4cfab"), "CAFFEINE CASCADE", "COFFEE  •  CLOUD  •  MORE COFFEE", PI)
	_building(Vector3(-43, 0, -88), Vector3(25, 7, 18), Color("e0a564"), Color("5f8d7c"), "SAMMAMISH CYCLES", "TWO WHEELS. ZERO MEETINGS.", 0.0)

func _build_overlake() -> void:
	# A second connected district across the lake, with a bridge and full race loop.
	Toon.box(self, Vector3(36, 0.37, 15), Vector3(111, 0.015, 50), Color("545267"))
	for z in [43.2,56.8]:
		Toon.box(self,Vector3(34,0.2,0.3),Vector3(111,1.36,z),Color("f2584b"))
	for x in range(94, 129, 4):
		Toon.cylinder(self, 0.12, 1.4, Vector3(x, 0.7, 43.2), Color("e4e2ce"))
		Toon.cylinder(self, 0.12, 1.4, Vector3(x, 0.7, 56.8), Color("e4e2ce"))
		if x%8 == 6:
			Toon.box(self,Vector3(4,0.023,0.18),Vector3(x,0.216,50),Color("ffdc55"))
	for z in [50.0, 87.0, 137.0]:
		for x in range(136, 207, 10):
			Toon.box(self, Vector3(5, 0.025, 0.18), Vector3(x, 0.15, z), Color("f6d968"))
	for x in [132.0, 204.0]:
		for z in range(55, 137, 10):
			if abs(z - 87) < 8:
				continue
			Toon.box(self, Vector3(0.18, 0.025, 5), Vector3(x, 0.15, z), Color("f6d968"))
	var mall := _open_store("CloudNineMall", Vector3(168, 0, 14), Vector2(46, 22), 0.0, Color("8d80bd"), Color("e4cfab"), "CLOUD NINE MALL", "SHOP  •  SYNC  •  REPEAT")
	Toon.label(mall, "OVERLAKE: NOW WITH 20% MORE PARKING", Vector3(0, 6.5, 11.55), 27, Color("73d9ca"))
	for x in [-12.0, 0.0, 12.0]:
		Toon.solid_box(mall, Vector3(7, 2.5, 2), Vector3(x, 1.25, -5), Color("d79c71"))
		Toon.label(mall, ["SECOND HANDS", "PRETZELS", "PHONES"][int((x + 12) / 12)], Vector3(x, 3.5, -3.9), 34, Color("fff0b5"))
	_building(Vector3(168, 0, 112), Vector3(44, 10, 26), Color("d47767"), Color("f0d38c"), "OVERLAKE OVERDRIVE", "HOME OF THE ALMOST CHAMPIONS", PI)
	for x in [145.0, 191.0]:
		Toon.box(self, Vector3(5, 5, 0.25), Vector3(x, 7, 98.7), Color("edf3e8"))
		Toon.label(self, "GO!\nRACCOONS", Vector3(x, 7, 98.5), 36, Color("725ba7")).rotation.y = PI
	Toon.label(self, "BONUS RACE  •  7 CARDS", Vector3(136, 4, 43), 40, Color("fff0b5"))
	Toon.box(self, Vector3(9, 1.0, 0.4), Vector3(136, 3.4, 43.3), Color("725ba7"))
	for pos in [Vector3(150, 0, 170), Vector3(179, 0, 174), Vector3(222, 0, 104), Vector3(225, 0, 28)]:
		_building(pos, Vector3(15, 6, 12), Color("89b8ad"), Color("efe0b9"), "", "", PI)
	for pos in [Vector3(117, 0, 113), Vector3(217, 0, 146), Vector3(116, 0, 18), Vector3(218, 0, -4), Vector3(153, 0, 157)]:
		_tree(pos, 0.85)
	_add_interaction("bonus_race", "Enter Overlake Overdrive", Vector3(136, 0.2, 43), Color("c6b3e5"))

func _tree(pos: Vector3, scale_factor: float = 1.0) -> void:
	Toon.cylinder(self, 0.35 * scale_factor, 3.5 * scale_factor, pos + Vector3(0, 1.75 * scale_factor, 0), Color("79573d"))
	Toon.cylinder(self, 2.4 * scale_factor, 5.0 * scale_factor, pos + Vector3(0, 5.0 * scale_factor, 0), Color("397957"), 0.0)
	Toon.cylinder(self, 1.8 * scale_factor, 4.0 * scale_factor, pos + Vector3(0, 7.0 * scale_factor, 0), Color("489368"), 0.0)

func _build_park_and_lake() -> void:
	Toon.box(self, Vector3(35, 0.08, 83), Vector3(-109, 0.08, 23), Color("72aa65"))
	Toon.label(self, "MARYMOOR MEADOWS", Vector3(-94, 3.5, 17), 49, Color("fff1b5")).rotation.y = PI * 0.5
	for i in range(25):
		var pos := Vector3(rng.randf_range(-124, -95), 0, rng.randf_range(-15, 105))
		_tree(pos, rng.randf_range(0.65, 1.25))
	# Lake and a chunky pedestrian pier.
	Toon.box(self, Vector3(34, 0.12, 150), Vector3(111, 0.11, 20), Color("4aabc2"))
	for z in range(-50, 91, 12):
		Toon.box(self, Vector3(32, 0.025, 0.25), Vector3(111, 0.19, z), Color("80d3d6"))
	Toon.box(self, Vector3(25, 0.3, 3), Vector3(98, 0.35, 30), Color("b88b5c"))
	Toon.label(self, "LAKE SAMMAMISH", Vector3(95, 3, 31), 46, Color("e9fbff")).rotation.y = -PI * 0.5
	for i in range(8):
		_tree(Vector3(94 + rng.randf_range(-2, 2), 0, -62 + i * 20), 0.8)

func _maple(pos: Vector3, height: float, leaf: Color) -> void:
	var tree := Node3D.new()
	add_child(tree)
	tree.position = pos
	tree.scale = Vector3.ONE*height
	Toon.cylinder(tree,0.52,5,Vector3(0,2.5,0),Color("874539"),0.27)
	for side in [-1,1]:
		Toon.cylinder(tree,0.23,2.8,Vector3(side*0.7,3.67,0),Color("874539"),0.15).rotation.z = -side*0.69
		Toon.sphere(tree,2.25,Vector3(side*1.44,5.24,0.28*side),leaf.darkened(0.18 if side<0 else 0.09))
	Toon.sphere(tree,2.83,Vector3(-0.19,6.97,0),leaf,Vector3(1,1.12,0.92))
	Toon.sphere(tree,1.69,Vector3(0.3,5.88,1.63),leaf)
	Toon.sphere(tree,1.54,Vector3(-0.4,5.61,-1.63),leaf)

func _streetlight(pos: Vector3) -> void:
	Toon.cylinder(self, 0.1, 5.5, pos + Vector3(0, 2.75, 0), Color("344a58"))
	Toon.box(self, Vector3(1.2, 0.18, 0.45), pos + Vector3(0.45, 5.4, 0), Color("344a58"))
	Toon.box(self, Vector3(0.75, 0.12, 0.38), pos + Vector3(0.75, 5.28, 0), Color("ffe7a0"))

func _build_street_props() -> void:
	for z in [-42, -13, 14, 37, 65]:
		for x in [-68,-18,17,67]:
			if (z == -13 and x == -68) or (z == 65 and x == -18):
				continue
			_maple(Vector3(x,0,z),rng.randf_range(0.72,1.22),[Color("54b738"),Color("89c938"),Color("36a558"),Color("f59733")][rng.randi_range(0,3)])
	for p in [Vector3(143,0,32),Vector3(192,0,34),Vector3(188,0,65),Vector3(147,0,67),Vector3(217,0,62),Vector3(218,0,126),Vector3(-26,0,-14),Vector3(-59,0,-73),Vector3(-19,0,-71)]:
		_maple(p,0.89,Color("57bd45"))
	for i in range(32):
		var x := -140+i*11
		if abs(x)>11 and abs(x+128)>7 and abs(x-40)>7 and abs(x-104)>19 and (x<178 or x>242):
			_tree(Vector3(x,0,rng.randf_range(-125,-113)),rng.randf_range(1.05,1.82))
		_tree(Vector3(-132+i*11,0,rng.randf_range(198,214)),rng.randf_range(1.1,2.1))
	for i in range(24):
		if -105+i*12 > -64 and abs(-105+i*12-50)>12 and abs(-105+i*12-137)>12:
			_tree(Vector3(rng.randf_range(235,244),0,-105+i*12),rng.randf_range(1.1,2.2))
	for p in [Vector3(-30,0,8),Vector3(-65,0,-8),Vector3(24,0,-8),Vector3(63,0,8),Vector3(181,0,42),Vector3(149,0,79)]:
		var red := Color("e83539")
		Toon.cylinder(self,0.28,1.23,p+Vector3.UP*0.7,red)
		Toon.sphere(self,0.32,p+Vector3.UP*1.29,red)
		Toon.cylinder(self,0.37,0.13,p+Vector3.UP*1.24,Color("ffc047"))
		Toon.cylinder(self,0.16,0.98,p+Vector3.UP*0.89,red).rotation.z = PI/2
		Toon.cylinder(self,0.19,1.02,p+Vector3.UP*0.89,Color("ffbc3e")).rotation.z = PI/2
	for p in [Vector3(-19,0,-24),Vector3(37,0,-14),Vector3(-42,0,13),Vector3(181,0,31),Vector3(168,0,67)]:
		var bed := Toon.box(self,Vector3(14,0.54,2.1),p+Vector3.UP*0.27,Color("b86950"))
		Toon.box(bed,Vector3(14.3,0.21,2.34),Vector3.UP*0.32,Color("ffe1b3"))
		for i in range(9):
			Toon.sphere(bed,1.14,Vector3(i*1.49-6,0.5,0),Color("389950") if i%2 else Color("67bc40"))
			Toon.sphere(bed,0.24,Vector3(i*1.49-6,1.47,0.54),Color("ff6380") if i%2 else Color("ffcc46"))
	for x in [-70.0, -25.0, 25.0, 70.0]:
		for z in [-65.0, 10.0, 60.0]:
			_streetlight(Vector3(x, 0, z))
	# Parking, road signs, benches and cartoon traffic cones.
	for pos in [Vector3(-88, 0, 28), Vector3(-88, 0, 43), Vector3(89, 0, 12)]:
		Toon.box(self, Vector3(3, 0.45, 0.8), pos + Vector3(0, 0.65, 0), Color("b47e52"))
		Toon.box(self, Vector3(3, 0.8, 0.2), pos + Vector3(0, 1.15, 0.3), Color("b47e52"))
		Toon.box(self, Vector3(0.2, 0.7, 0.6), pos + Vector3(-1, 0.3, 0), Color("344a58"))
		Toon.box(self, Vector3(0.2, 0.7, 0.6), pos + Vector3(1, 0.3, 0), Color("344a58"))
	for pos in [Vector3(-13, 0, 8), Vector3(14, 0, 8), Vector3(66, 0, -48), Vector3(-67, 0, 39)]:
		Toon.cylinder(self, 0.35, 1.0, pos + Vector3(0, 0.5, 0), Color("ed764c"), 0.08)
		Toon.cylinder(self, 0.23, 0.2, pos + Vector3(0, 0.45, 0), Color("fff2d6"))
	var sign := Toon.label(self, "REDMOND\nCity of Very Good Drivers", Vector3(-75, 4.5, 38), 39, Color("fff2c0"))
	sign.rotation.y = PI
	Toon.box(self, Vector3(7.5, 3.6, 0.3), Vector3(-75, 3.8, 38.2), Color("477f6d"))
	Toon.cylinder(self, 0.12, 3.5, Vector3(-75, 1.75, 38.2), Color("40505a"))

func _build_cast() -> void:
	var placements := {
		"Eirini": [Vector3(-42, 0.2, -11), PI],
		"Zeke": [Vector3(34, 0.2, 12), 0.0],
		"Omotola": [Vector3(-30, 0.2, 67), 0.0],
		"Adhiraj": [Vector3(29, 0.2, -70), PI],
		"Adrien": [Vector3(-92, 0.2, 20), PI * 0.5],
		"Andrew": [Vector3(160, 0.2, 36), PI],
		"Hansel": [Vector3(164, 0.2, 35), PI + 0.16],
		"Axel": [Vector3(-58, 0.2, -11), PI],
		"Camilo": [Vector3(52, 0.2, -70), PI],
		"Elsy": [Vector3(-47, 0.2, 67), 0.0],
		"Eric": [Vector3(45, 0.2, 12), 0.0],
		"Jaimin": [Vector3(12, 0.2, 12), PI],
		"Tola": [Vector3(-91, 0.2, 45), PI * 0.5]
	}
	for profile in CastData.PEOPLE:
		if profile.has("position"):
			placements[profile.name] = [profile.position, profile.yaw]
	for person_name in placements:
		var npc := CartoonCharacter.new()
		npc.name = person_name + "NPC"
		add_child(npc)
		npc.configure(CastData.by_name(person_name))
		npc.position = placements[person_name][0]
		# The forecourt and the park sit slightly above the lawn.
		npc.position.y = 0.10 if person_name in ["Eirini", "Axel", "Adrien", "Tola"] else -0.06
		npc.rotation.y = placements[person_name][1]
		npcs[person_name] = npc

func _add_interaction(interaction_id: String, title: String, pos: Vector3, accent: Color = Color("ffda62")) -> void:
	var interaction := WorldInteractable.new()
	interaction.name = interaction_id.to_pascal_case()
	interaction.interaction_id = interaction_id
	interaction.title = title
	interaction.accent = accent
	interaction.position = pos
	add_child(interaction)
	interactables[interaction_id] = interaction

func _build_interactions() -> void:
	# Existing fixtures become useful, discoverable interactions rather than set dressing.
	_add_interaction("checkout", "Use self-checkout", Vector3(-41, 0.2, -17), Color("73d9ca"))
	Toon.box(self, Vector3(1.0, 0.8, 0.12), Vector3(-41, 2.0, -19.5), Color("73d9ca"))
	_add_interaction("wifi", "Inspect the Wi-Fi", Vector3(48, 0.2, 12), Color("63e0d0"))
	Toon.box(self, Vector3(1.0, 0.65, 0.75), Vector3(48, 0.6, 12.6), Color("253c50"))
	for x in [47.75, 48.0, 48.25]:
		Toon.sphere(self, 0.055, Vector3(x, 0.7, 12.18), Color("63e0d0"))
	_add_interaction("bell", "Ring the school bell", Vector3(-17, 0.2, 66), Color("f7d34e"))
	Toon.cylinder(self, 0.09, 3.2, Vector3(-17, 1.6, 66.6), Color("586875"))
	Toon.cylinder(self, 0.48, 0.65, Vector3(-17, 2.85, 66.6), Color("e4b94e"), 0.25)
	_add_interaction("loop", "Inspect Infinite Loop", Vector3(44, 0.2, -66), Color("63e0b0"))
	_add_interaction("coffee", "Order an espresso", Vector3(-42, 0.2, 16), Color("f2a4c3"))
	Toon.box(self, Vector3(1.2, 1.6, 0.9), Vector3(-42, 0.95, 16.7), Color("394d5c"))
	Toon.cylinder(self, 0.25, 0.5, Vector3(-42, 0.7, 16.1), Color("f3e6c9"))
	_add_interaction("bike", "Use the paint stand", Vector3(-43, 0.2, -75), Color("ef8c70"))
	Toon.box(self, Vector3(1.8, 0.15, 0.4), Vector3(-43, 1.5, -75.7), Color("e95f59"))
	for x in [-43.7, -42.3]:
		Toon.cylinder(self, 0.08, 1.5, Vector3(x, 0.75, -75.7), Color("4a5b67"))
	_build_raccoon()
	_add_interaction("raccoon", "Talk to the raccoon", Vector3(-99, 0.2, 30), Color("c6b3e5"))
	_add_interaction("lake", "Visit the pier", Vector3(96, 0.2, 30), Color("82e1ed"))
	skipping_stone = Toon.sphere(self, 0.25, Vector3(96, 0.55, 30.4), Color("b9b7a7"), Vector3(1.3, 0.5, 1.0))
	stone_origin = skipping_stone.position
	_add_interaction("sign", "Read the town sign", Vector3(-75, 0.2, 35), Color("fff0b5"))
	_add_phone("phone_mart", Vector3(-27, 0.2, -10))
	_add_phone("phone_cache", Vector3(57, 0.2, 12))
	_add_phone("phone_school", Vector3(-12, 0.2, 62))
	_add_phone("phone_overlake", Vector3(142, 0.2, 40))
	_add_interaction("hidden_car", "Inspect the hidden Lake Launcher", Vector3(-119, 0.2, 85), Color("c6b3e5"))
	var hidden := Node3D.new()
	hidden.position = Vector3(-119, 0.35, 86.5)
	hidden.rotation.y = 0.4
	add_child(hidden)
	CarVisual.build(hidden, Color("8c68b5"), "launcher")
	for x in [-1.05, 1.05]:
		for z in [-1.35, 1.35]:
			var wheel := Node3D.new()
			wheel.position = Vector3(x, 0.1, z)
			hidden.add_child(wheel)
			CarVisual.wheel_mesh(wheel)
	Toon.label(hidden, "LAKE LAUNCHER", Vector3(0, 2.5, 0), 32, Color("fff0b5")).billboard = BaseMaterial3D.BILLBOARD_ENABLED

func _add_phone(interaction_id: String, pos: Vector3) -> void:
	_add_interaction(interaction_id, "Use the vehicle phone", pos, Color("73d9ca"))
	Toon.solid_box(self, Vector3(1.6, 2.8, 1.2), pos + Vector3(0, 1.4, 0.6), Color("315a75"))
	Toon.box(self,Vector3(1.88,0.22,1.53),pos+Vector3(0,2.84,0.6),Color("ffc145"))
	for side in [-1,1]:
		Toon.box(self,Vector3(0.1,1.81,0.9),pos+Vector3(side*0.8,1.43,0.6),Color("61c7cc"))
		Toon.label(self,"CARS",pos+Vector3(side*0.83,2.5,0.6),29,Color("ffdb64")).rotation.y = side*PI/2
	Toon.label(self,"CARS",pos+Vector3(0,2.4,1.24),37,Color("ffdb64"))
	Toon.box(self,Vector3(1.12,1.37,0.08),pos+Vector3(0,1.37,1.2),Color("61c7cc"))
	Toon.label(self,"24\nHRS",pos+Vector3(0,1.37,1.27),32,Color.WHITE)
	Toon.box(self, Vector3(1.2, 1.5, 0.08), pos + Vector3(0, 1.55, -0.04), Color("81d2dc"))
	Toon.box(self, Vector3(0.42, 0.65, 0.12), pos + Vector3(0.25, 1.55, -0.1), Color("263746"))
	Toon.label(self, "CARS", pos + Vector3(0, 2.45, -0.12), 32, Color("fff0b5"))

func _build_raccoon() -> void:
	raccoon = Node3D.new()
	raccoon.position = Vector3(-99, 0.25, 30)
	add_child(raccoon)
	var fur := Color("77778f")
	var dark := Color("292137")
	var belly := Color("ffefcb")
	Toon.sphere(raccoon,.55,Vector3(0,.45,0),fur,Vector3(.85,1.06,.88))
	Toon.sphere(raccoon,.41,Vector3(0,.47,-.223),belly,Vector3(.94,1,.72))
	Toon.sphere(raccoon,.647,Vector3(0,1.19,0),fur,Vector3(1.19,.97,.89))
	for s in [-1,1]:
		var ear := Toon.cylinder(raccoon,.28,.65,Vector3(s*.53,1.67,0),dark,.028)
		ear.rotation.z = -s*.42
		Toon.cylinder(ear,.16,.4,Vector3(0,.025,-.096),Color("bd8d99"),.02)
		Toon.sphere(raccoon,.31,Vector3(s*.294,1.215,-.44),dark,Vector3(1.26,.81,.57)).rotation.z = s*.2
		Toon.sphere(raccoon,.169,Vector3(s*.257,1.241,-.583),Color.WHITE)
		Toon.sphere(raccoon,.081,Vector3(s*.232,1.243,-.736),dark)
		Toon.sphere(raccoon,.179,Vector3(s*.392,.613,-.36),dark,Vector3(.85,1.31,.76))
		Toon.sphere(raccoon,.193,Vector3(s*.25,-.078,-.142),dark,Vector3(1,.81,1.32))
	Toon.sphere(raccoon,.282,Vector3(0,1,-.523),belly,Vector3(1,.76,.76))
	Toon.sphere(raccoon,.125,Vector3(0,1.057,-.724),dark)
	Toon.sphere(raccoon,.095,Vector3(0,.896,-.714),dark,Vector3(1,.52,.4))
	for i in range(7):
		Toon.sphere(raccoon,.227,Vector3(.17+i*.138,.29+i*.112,.247),dark if i%2==0 else fur)

func excite_raccoons() -> void:
	raccoon_excited = 4.0

func spin_loop() -> void:
	loop_spin_time = 5.0

func skip_stone() -> void:
	stone_time = 1.6

func _process(delta: float) -> void:
	for npc in npcs.values():
		npc.animate(delta, 0.0)
	if loop_spin_time > 0.0:
		loop_spin_time -= delta
		loop_sculpture.rotation.z += delta * 4.0
	if raccoon_excited > 0.0:
		raccoon_excited -= delta
		raccoon.position.y = 0.25 + absf(sin(raccoon_excited * 7.0)) * 0.8
		raccoon.rotation.y += delta * 5.0
	else:
		raccoon.position.y = lerpf(raccoon.position.y, 0.25, delta * 8.0)
	if stone_time > 0.0:
		stone_time -= delta
		var progress := 1.0 - stone_time / 1.6
		skipping_stone.position = stone_origin + Vector3(progress * 13.0, absf(sin(progress * PI * 3.0)) * 0.65, 0)
		if stone_time <= 0.0:
			skipping_stone.position = stone_origin
