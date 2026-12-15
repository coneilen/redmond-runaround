extends Node3D
## Distinctive silhouettes around the outer ring roads. Local +Z faces the street.
const Guide := preload("res://scripts/town_guide.gd")
const INK := Color("30253f")
const CREAM := Color("fff0c5")
const GOLD := Color("ffbc35")
const RED := Color("db395d")
const TEAL := Color("248e95")
const SKY := Color("73dbed")
const WOOD := Color("954c34")
const LEAF := Color("41974c")
const GRAPE := Color("74479a")
const CHROME := Color("b1bcc7")
var sites: Dictionary[String,Node3D] = {}
var _town: Node3D
var _clock := 0.0
var story_time := -1.0
var _wheel: Node3D
var _baskets: Array[Node3D] = []
var _carousel: Node3D
var _train: Node3D
const STATIONS := [-128.0,40.0,208.0]
var riding := false
var _departure := 0.0
var _destination := 0.0
var _elapsed := 0.0
var _train_x := 40.0
var _camera: Camera3D
var _passenger: ToonPlayer
signal arrived
var _tower: Node3D
var _shade: Node3D
var _steam: Array[Node3D] = []
var _salmon: Array[Node3D] = []
var _steps: Array[Node3D] = []
const RISE := 30.0
const RUN := 42.0
const CLIMB_TIME := 13.0
const RIDER_CYCLE := 32.0
var _riders: Array[MultiMesh] = []
var _ramp: StaticBody3D
var _flames: Array[Node3D] = []
var _embers: Array[Node3D] = []
var _smoke: Array[Node3D] = []
var _beam: Node3D
var _toast: Node3D
var studio_headline: Label3D
var _garbage: Array[Node3D] = []
var _pad: StaticBody3D
var _bounce := 0.0
var _climbed := false
var walker: ToonPlayer

func build(town: Node3D) -> void:
	_town = town
	name = "OuterDistricts"
	_homes()
	_civic()
	_market()
	_experiments()
	_parks()
	_transit()
	for x in [-147,-113,-81,-42,12,67,111,149,177,240]:
		_town._streetlight(Vector3(x,0,-157))
		_town._tree(Vector3(x,0,-212),1.03)
	for x in [-147,-117,-94,-49,-11,36,95,119]:
		_town._streetlight(Vector3(x,0,125))
		_town._tree(Vector3(x,0,150),.9)
	for x in range(-218,371,14):
		_town._tree(Vector3(x,0,-310+6*sin(x)),1.3+.45*cos(x))
	for z in range(-265,199,13):
		_town._tree(Vector3(-231+6*cos(z),0,z),1.35+.4*sin(z))

func _site(id: String, x: float, z: float, yaw := 0.0) -> Node3D:
	var root := Node3D.new()
	root.name = id.to_pascal_case()
	root.position = Vector3(x,0,z)
	root.rotation.y = yaw
	add_child(root)
	sites[id] = root
	return root

func _block(parent: Node3D, size: Vector3, at: Vector3) -> void:
	var body := StaticBody3D.new()
	body.collision_mask = 0
	parent.add_child(body)
	Toon.collision_box(body,size,at)

func _store(id: String, x: float, z: float, yaw: float, wall: Color, trim: Color, slogan: String, width := 23.0) -> Node3D:
	var shop: Node3D = _town._open_store(id.to_pascal_case(),Vector3(x,0,z),Vector2(width,16),yaw,wall,trim,Guide.SITES[id][0].to_upper(),slogan)
	sites[id] = shop
	Toon.box(shop,Vector3(width+1,.12,4),Vector3(0,.022,10.4),Color("d4bfa8"))
	Toon.box(shop,Vector3(width-.6,.16,.13),Vector3(0,4.8,-7.63),trim)
	Toon.label(shop,slogan,Vector3(0,5.4,-7.66),48,CREAM)
	for side in [-1,1]:
		if id in ["lodge", "bistro", "hall", "jazz"]:
			Toon.cylinder(shop,.82,1.1,Vector3(side*3.3,.54,9.7),trim,.98)
			Toon.sphere(shop,1.04,Vector3(side*3.3,1.39,9.7),LEAF)
		elif id in ["burger", "bakery", "fish", "soda"]:
			for i in range(7):
				var length := (width/2-2)/7
				var pos := Vector3(side*(2+length*(i+.5)),4.87,9.48)
				var stripe := trim if i%2 else CREAM
				Toon.box(shop,Vector3(length,.15,2.7),pos,stripe).rotation.x = .29
				Toon.sphere(shop,.52,pos+Vector3(0,-.41,1.28),stripe,Vector3(length,.64,.26))
		elif id in ["comics", "arcade", "outfitters"]:
			Toon.box(shop,Vector3(width*.37,1.13,.26),Vector3(side*width*.295,1,8.41),INK)
			for i in range(9):
				Toon.box(shop,Vector3(.64,.61,.19),Vector3(side*(3.52+i*.91),1,8.59),[GOLD,RED,SKY][i%3])
	return shop

func _plaque(parent: Node3D, id: String, location: Vector3, color := TEAL) -> Node3D:
	var root := Node3D.new()
	parent.add_child(root)
	root.position = Vector3(location.x,0,location.z)
	var pos := Vector3.UP*location.y
	var text: String = Guide.SITES[id][0].to_upper()
	var width := text.length()*.51+1.2
	Toon.box(root,Vector3(width,1.62,.36),pos,INK)
	Toon.box(root,Vector3(width-.18,1.44,.17),pos+Vector3.BACK*.18,color)
	Toon.label(root,text,pos+Vector3.BACK*.29,61,CREAM)
	for s in [-1,1]:
		Toon.cylinder(root,.135,pos.y,Vector3(pos.x+s*width*.39,pos.y/2,pos.z),INK)
	return root

func _ramp_to(root: Node3D, width: float, rise: float, run: float, foot: Vector3) -> StaticBody3D:
	var body := Toon.solid_box(root,Vector3(width,.34,Vector2(run,rise).length()),foot+Vector3(0,rise/2-.17,-run/2),Color("c99762"))
	body.rotation.x = atan2(rise,run)
	for side in [-1,1]:
		Toon.box(body,Vector3(.19,.32,Vector2(run,rise).length()),Vector3(side*(width/2-.1),.24,0),CREAM)
	return body

func _sofa(parent: Node3D, location: Vector3, color: Color) -> Node3D:
	var root := Node3D.new()
	parent.add_child(root)
	root.position = location
	var pos := Vector3.ZERO
	Toon.solid_box(root,Vector3(5,1.1,1.85),pos+Vector3.UP*.55,color)
	Toon.box(root,Vector3(5,1.18,.47),pos+Vector3(0,1.46,-.69),color)
	for s in [-1,1]:
		Toon.box(root,Vector3(.51,.54,1.85),pos+Vector3(s*2.25,1.31,0),color)
		Toon.sphere(root,.65,pos+Vector3(s*1.42,1.46,.03),GOLD if s<0 else CREAM,Vector3(1,.84,.4)).rotation.z = s*.17
	return root

func _house(id: String, x: float, wall: Color, trim: Color) -> Node3D:
	var house := _site(id,x,-172)
	for s in [-1,1]:
		Toon.solid_box(house,Vector3(.4,6,14),Vector3(s*9,3,0),wall)
		Toon.solid_box(house,Vector3(6.6,6,.38),Vector3(s*5.8,3,7),wall)
		_town._window(house,Vector3(s*5.8,3.1,7.27),4.6,2.7)
	Toon.solid_box(house,Vector3(18,6,.4),Vector3(0,3,-7),wall)
	Toon.solid_box(house,Vector3(18.5,.43,14.5),Vector3(0,6,0),trim)
	Toon.box(house,Vector3(18,.12,14),Vector3(0,.025,0),Color("e9bc83"))
	Toon.box(house,Vector3(4.8,.12,10),Vector3(0,.02,12),CREAM)
	var floor_y := 6.0
	if id == "home":
		Toon.solid_box(house,Vector3(17,4.6,13),Vector3(0,8.4,0),wall)
		for x_pos in [-5.6,0,5.6]:
			_town._window(house,Vector3(x_pos,8.3,6.62),3.4,2.36)
		floor_y = 10.7
	for s in [-1,1]:
		Toon.box(house,Vector3(10.9,.51,15.5),Vector3(s*4.97,floor_y+2.04,0),trim).rotation.z = -s*.38
	var gable := Node3D.new()
	house.add_child(gable)
	gable.position.y = floor_y
	gable.scale.y = .4
	Toon.box(gable,Vector3(14,14,12.8),Vector3.ZERO,wall).rotation.z = PI/4
	Toon.box(house,Vector3(18,.25,14.6),Vector3(0,floor_y+.1,0),trim)
	Toon.box(house,Vector3(1.6,4.9,1.8),Vector3(6,floor_y+2.42,-3),WOOD)
	_plaque(house,id,Vector3(-6,1.75,13.5),trim)
	return house

func _homes() -> void:
	var home := _house("home",-129,Color("f7c685"),Color("326478"))
	_sofa(home,Vector3(0,.1,-4.8),Color("318883"))
	Toon.cylinder(home,3.4,.06,Vector3(0,.135,-1.1),RED).scale.z = .62
	Toon.label(home,"HOME SWEET HOTSPOT",Vector3(0,3.68,-6.75),51,CREAM)
	var wagon := Node3D.new()
	home.add_child(wagon)
	wagon.position = Vector3(6,.65,11.4)
	wagon.rotation.y = PI+.23
	CarVisual.build(wagon,TEAL,"cruiser")
	_block(wagon,Vector3(2,1.3,4),Vector3(0,.54,0))
	for x in [-1.05,1.05]:
		for z in [-1.35,1.35]:
			var wheel := Node3D.new()
			wagon.add_child(wheel)
			wheel.position = Vector3(x,-.24,z)
			CarVisual.wheel_mesh(wheel)
	var tree := Vector3(-14,0,4)
	Toon.cylinder(home,.91,10,tree+Vector3.UP*5,WOOD,.55)
	Toon.sphere(home,4.6,tree+Vector3.UP*10.9,LEAF)
	Toon.solid_box(home,Vector3(6,.45,6),tree+Vector3.UP*5,WOOD)
	Toon.box(home,Vector3(5,3.6,4.5),tree+Vector3.UP*7,Color("d5884c"))
	_town._window(home,tree+Vector3(0,7,2.35),2.4,1.55)
	for i in range(10):
		Toon.box(home,Vector3(1.45,.14,.24),tree+Vector3(0,.35+i*.5,3),CREAM)
	for s in [-1,1]:
		Toon.box(home,Vector3(.13,5,.17),tree+Vector3(s*.64,2.5,3),WOOD)
	var garden := _house("garden",-97,Color("a2d9c9"),Color("774678"))
	_sofa(garden,Vector3(-4,.1,-4.4),GRAPE)
	Toon.solid_box(garden,Vector3(5,1.08,2.9),Vector3(3,.6,-1.4),TEAL)
	Toon.box(garden,Vector3(.13,.49,3),Vector3(3,1.39,-1.4),CREAM)
	for side in [-1,1]:
		for i in range(4):
			Toon.sphere(garden,1.08,Vector3(side*3.5,1,9+i*2),LEAF)
	Toon.cylinder(garden,2.22,.45,Vector3(6,.28,12),INK)
	Toon.box(garden,Vector3(2.82,.18,2.54),Vector3(6,.55,12),CHROME)
	Toon.label(garden,"STORM CELLAR",Vector3(6,1.15,13.44),30,CREAM)
	var estate := _site("estate",-99,-273)
	Toon.solid_box(estate,Vector3(61,8,38),Vector3(0,3.92,0),Color("508b55"))
	_ramp_to(estate,10,8,20,Vector3(0,0,39))
	Toon.solid_box(estate,Vector3(35,16,18),Vector3(0,16,-2),Color("604e72"))
	Toon.box(estate,Vector3(36,1.5,19),Vector3(0,24,-2),INK)
	for side in [-1,1]:
		for x in [5,10]:
			_town._window(estate,Vector3(x*side,17,7.12),2.6,8)
		var spire := Vector3(side*16,0,6)
		Toon.cylinder(estate,4.8,21,spire+Vector3.UP*18.5,Color("83628a"))
		Toon.cylinder(estate,5.7,12,spire+Vector3.UP*35,INK,.08)
		Toon.sphere(estate,.69,spire+Vector3.UP*41,GOLD)
		var dog := Vector3(6.1*side,8,15)
		Toon.box(estate,Vector3(2.3,1,2.3),dog+Vector3.UP*.5,INK)
		Toon.sphere(estate,1.25,dog+Vector3.UP*2.2,CHROME,Vector3(.8,1.3,.93))
		Toon.sphere(estate,1.09,dog+Vector3(0,3.71,.4),CHROME)
		Toon.sphere(estate,.56,dog+Vector3(0,3.51,1.33),INK)
		for ear in [-1,1]:
			Toon.cylinder(estate,.46,1.28,dog+Vector3(ear*.63,4.66,.4),CHROME,.02)
			Toon.sphere(estate,.14,dog+Vector3(ear*.43,3.99,1.36),INK)
	Toon.box(estate,Vector3(5.5,8,.56),Vector3(0,12,7.1),WOOD)
	_town._marquee(estate,"HANSEL HEIGHTS","BY APPOINTMENT • WITH YOUR BANK",Vector3(0,21,7.5),GRAPE)
	var lodge := _store("lodge",-193,-104,PI/2,Color("ebac7c"),TEAL,"NO ALARMS BEFORE NOON",33)
	Toon.box(lodge,Vector3(29,5.6,13),Vector3(0,10,0),Color("ebac7c"))
	Toon.box(lodge,Vector3(31,.61,15),Vector3(0,13,0),TEAL)
	for x in [-11,-6,0,6,11]:
		_town._window(lodge,Vector3(x,10.83,6.6),3.4,2.5)
	_sofa(lodge,Vector3(-6,.1,-3),RED)
	_sofa(lodge,Vector3(6,.1,-3),TEAL)
	for i in range(8):
		for j in range(8):
			Toon.box(lodge,Vector3(1,.09,1),Vector3(9+i,.03,13+j),CREAM if (i+j)%2 else INK)
		for row in [0,7]:
			var square := Vector3(9+i,0,13+row)
			Toon.cylinder(lodge,.4,.84,square+Vector3.UP*.5,INK if row else WOOD,.21)
			Toon.sphere(lodge,.29,square+Vector3.UP*.98,INK if row else WOOD)

func _civic() -> void:
	sites.school = _town.get_node("RedmondRidgeSchool")
	var shed := _site("grounds",-68,85,PI/2)
	Toon.solid_box(shed,Vector3(7,4,6),Vector3(0,2,0),TEAL)
	Toon.box(shed,Vector3(7.8,.37,7),Vector3(0,4.2,0),RED).rotation.x = .15
	Toon.box(shed,Vector3(2.6,3,.17),Vector3(0,1.5,3.03),WOOD)
	Toon.label(shed,"GROUNDS • NO PAWS",Vector3(0,3.39,3.19),33,CREAM)
	for i in range(3):
		Toon.cylinder(shed,.46,1.3,Vector3(-2, .65, 4+i),GOLD,.38)
	var hall := _store("hall",43,-180,0,Color("e0b16c"),Color("36649a"),"HOURS: BETWEEN MEETINGS",36)
	for x in [-15,-11,-7,7,11,15]:
		Toon.cylinder(hall,.68,8,Vector3(x,4,10),CREAM)
		Toon.cylinder(hall,1.02,.72,Vector3(x,.36,10),CHROME)
	Toon.box(hall,Vector3(35,.62,3),Vector3(0,7.72,10),CREAM)
	Toon.cylinder(hall,6,4,Vector3(0,9.4,0),CREAM)
	Toon.sphere(hall,6.3,Vector3(0,11.15,0),TEAL,Vector3(1,.77,1))
	Toon.cylinder(hall,.14,5,Vector3(0,17.24,0),INK)
	Toon.box(hall,Vector3(3.8,1.92,.08),Vector3(1.9,18.73,0),RED)
	Toon.cylinder(hall,4.5,.44,Vector3(0,.21,18.9),CHROME)
	Toon.cylinder(hall,3.3,1.11,Vector3(0,.84,18.9),INK)
	for side in [-1,1]:
		Toon.torus(hall,1.47,1.78,Vector3(2.42*side,3.12,18.9),GOLD).rotation.x = PI/2
		Toon.box(hall,Vector3(.23,3.8,.24),Vector3(side*1.45,4.35,18.9),GOLD).rotation.z = side*.53
	Toon.box(hall,Vector3(3.65,.29,.23),Vector3(0,5.36,18.9),GOLD)
	Toon.box(hall,Vector3(1.53,.23,.46),Vector3(-1.41,6.12,18.9),WOOD)
	Toon.box(hall,Vector3(.21,1.95,.24),Vector3(1.5,5.94,18.9),GOLD).rotation.z = -.31
	Toon.label(hall,"OUR FIRST LEFT TURN",Vector3(0,.98,22.27),38,CREAM)
	var patrol := _store("patrol",90,-173,0,Color("6d9fc7"),Color("384572"),"PARKING ENFORCEMENT • PAY IN CUPS")
	var meter := Toon.cylinder(patrol,.44,7,Vector3(0,10,0),CHROME)
	Toon.cylinder(meter,3,.91,Vector3(0,4,0),INK).rotation.x = PI/2
	Toon.cylinder(meter,2.6,.98,Vector3(0,4,0),CREAM).rotation.x = PI/2
	Toon.box(meter,Vector3(.17,2.4,.16),Vector3(.66,4.55,.54),RED).rotation.z = -.74
	Toon.label(meter,"EXPIRED",Vector3(0,2.86,.59),57,RED)
	Toon.solid_box(patrol,Vector3(12,1.5,2),Vector3(0,.76,-3),INK)
	for i in range(5):
		Toon.torus(patrol,.16,.49,Vector3(3,1.71+i*.31,-3),GOLD if i%2 else RED)
		Toon.box(patrol,Vector3(1.8,.27,1.2),Vector3(-3,1.68+i*.28,-3),CREAM).rotation.y = sin(i)*.15
	var studio := _store("studio",129,-174,0,Color("b78bd9"),RED,"LIVE • UNLESS IT'S RAINING",26)
	for s in [-1,1]:
		Toon.box(studio,Vector3(3.8,1.78,.42),Vector3(s*10,6.24,8.33),INK)
		Toon.label(studio,"ON AIR",Vector3(s*10,6.26,8.63),55,Color("ff7670"))
	Toon.solid_box(studio,Vector3(10,1.6,2.8),Vector3(0,.88,-3),TEAL)
	Toon.label(studio,"RAIN CHECK   /   LIVE",Vector3(0,1,-1.5),53,CREAM)
	Toon.box(studio,Vector3(14,4,.22),Vector3(0,3,-7.57),Color("396eaa"))
	studio_headline = Toon.label(studio,"TODAY: 100% WEATHER",Vector3(0,3,-7.31),62,CREAM)
	for side in [-1,1]:
		Toon.cylinder(studio,.18,2.1,Vector3(side*4,1,3),INK)
		Toon.box(studio,Vector3(1.44,1.04,1.74),Vector3(side*4,2.51,3),INK)
		Toon.cylinder(studio,.44,.56,Vector3(side*4,2.54,2),SKY).rotation.x = PI/2
	var dish := Toon.cylinder(studio,1.22,3.5,Vector3(0,11,0),CREAM,5.1)
	dish.rotation = Vector3(.86,0,.49)
	Toon.cylinder(dish,.18,5,Vector3.UP*2.5,INK)
	Toon.sphere(dish,.76,Vector3.UP*5,RED)
	var works := _store("power",215,-261,0,Color("79b7c7"),Color("3b5276"),"POWERED BY PASSWORD RESETS",34)
	for s in [-1,1]:
		var stack := Vector3(s*12,0,-13)
		Toon.cylinder(works,8,19,stack+Vector3.UP*9.5,CHROME,5.6)
		Toon.cylinder(works,5.6,8,stack+Vector3.UP*23,CREAM,7.5)
		Toon.torus(works,6.7,8,stack+Vector3.UP*27,TEAL)
		_vapor(works,stack+Vector3.UP*27,2.7)
		for i in range(5):
			Toon.box(works,Vector3(1.35,4.6,1.6),Vector3(s*7+i*1.59-3,2.4,-4),INK)
			for j in range(4):
				Toon.box(works,Vector3(.95,.16,.15),Vector3(s*7+i*1.59-3,1+j,-3.17),SKY)

func _vapor(root: Node3D, pos: Vector3, radius: float) -> void:
	for i in range(6):
		var cloud := Toon.sphere(root,radius,pos,Color("e9faff"))
		cloud.set_meta("start",pos)
		cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_steam.append(cloud)

func _market() -> void:
	sites.mart = _town.get_node("ByteSizeMart")
	sites.cache = _town.get_node("CacheBar")
	sites.southpaw = _town.get_node("CloudNineMall")
	for i in range(5):
		var pos := Vector3(-14.5+i*1.25,2.93,-5)
		Toon.cylinder(sites.southpaw,.35,.72,pos,RED if i%2 else GOLD)
		Toon.torus(sites.southpaw,.15,.24,pos+Vector3.LEFT*.41,TEAL).rotation.x = PI/2
	Toon.label(sites.southpaw,"LEFT-HANDED MUGS • ALWAYS RIGHT",Vector3(-12,4.3,-4.2),29,CREAM)
	var burger := _store("burger",19,112,0,Color("ffbf44"),Color("cb3450"),"PLEASE KEEP YOUR TRAY TABLE UPRIGHT")
	var layers := [Color("e29441"),WOOD,GOLD,LEAF,RED,WOOD,GOLD,LEAF]
	for i in range(layers.size()):
		Toon.cylinder(burger,4.49+.18*sin(3*i),.59,Vector3(0,8+i*.56,0),layers[i])
	Toon.sphere(burger,4.56,Vector3(0,12.2,0),Color("efa140"),Vector3(1,.56,1))
	for i in range(12):
		Toon.sphere(burger,.22,Vector3(3*cos(i*.53),14.08,3*sin(i*.53)),CREAM,Vector3(1,.74,1.8))
	var bakery := _store("bakery",-132,112,0,Color("f4a4bb"),GRAPE,"RAIN OR SHINE • MOSTLY RAIN")
	Toon.cylinder(bakery,1.19,15,Vector3(0,11,0),WOOD).rotation.z = PI/2
	for i in range(6):
		Toon.torus(bakery,1.28,3.5,Vector3(i*1.86-4.65,11,0),[GRAPE,CREAM,RED][i%3]).rotation.z = PI/2
	for food in [burger,bakery]:
		Toon.solid_box(food,Vector3(14,1.3,2),Vector3(0,.68,-2),TEAL)
		for i in range(6):
			var p := Vector3(i*2-5,1.41,-2)
			Toon.cylinder(food,.71,.08,p,CREAM)
			if food == bakery:
				Toon.torus(food,.19,.53,p+Vector3.UP*.18,GRAPE if i%2 else RED)
			else:
				Toon.cylinder(food,.43,.42,p+Vector3.UP*.24,GOLD)
				Toon.cylinder(food,.47,.13,p+Vector3.UP*.27,WOOD)
	var books := _store("comics",-101,112,0,Color("9bd4d7"),Color("3d4583"),"FIRST ISSUES • SECOND OPINIONS")
	for i in range(3):
		var comic := Toon.box(books,Vector3(4,.46,6),Vector3(-4+i*4,10.6,0),[RED,GRAPE,TEAL][i])
		comic.rotation = Vector3(-PI/2,0,(1-i)*.24)
		Toon.label(comic,["ZAP!","#01","WOW!"][i],Vector3(0,-.26,0),83,GOLD).rotation.x = PI/2
	for side in [-1,1]:
		for j in range(3):
			Toon.box(books,Vector3(7,.19,1.1),Vector3(side*5,.43+j*1.31,-4.6),WOOD)
			for i in range(5):
				var book := Toon.box(books,Vector3(.88,1.08,.16),Vector3(side*5-2.5+i*1.25,1.05+j*1.31,-4.6),[RED,TEAL,GOLD,GRAPE][(i+j)%4])
				Toon.label(book,"#%d" % (i+5*j+1),Vector3(0,0,.11),22,CREAM)
	var arcade := _store("arcade",-28,112,0,Color("52437c"),TEAL,"INSERT COIN • REPEAT AS NEEDED")
	Toon.solid_box(arcade,Vector3(7,1,6),Vector3(0,8.15,0),INK)
	Toon.cylinder(arcade,.54,5,Vector3(0,10.2,0),CHROME).rotation.z = -.25
	Toon.sphere(arcade,2.24,Vector3(.71,12.93,0),RED)
	for side in [-1,1]:
		for i in range(4):
			var cab := Toon.solid_box(arcade,Vector3(2.3,3.5,1.91),Vector3(side*7,1.83,i*3.25-5),INK)
			cab.rotation.y = -side*PI/2
			Toon.box(cab,Vector3(1.97,1.42,.18),Vector3(0,.52,1),[TEAL,GRAPE,RED][i%3])
			Toon.label(cab,"PLAY?",Vector3(0,.58,1.12),37,GOLD)
			Toon.box(cab,Vector3(2.24,.21,.73),Vector3(0,-.35,1.25),CHROME)
			Toon.sphere(cab,.14,Vector3(-.45,-.095,1.37),RED)
	var theater := _store("theater",-62,164,PI,Color("ffc16c"),RED,"NOW PLAYING • THE GREAT DONUT GETAWAY",29)
	for side in [-1,1]:
		for i in range(3):
			Toon.box(theater,Vector3(.94,13-i*1.6,2),Vector3(side*(9+i*1.2),6.5-i*.8,8.31),RED if i%2 else GOLD)
		for i in range(10):
			Toon.sphere(theater,.17,Vector3(side*(.6+i*.82),5.96,8.55),CREAM)
		for i in range(3):
			_sofa(theater,Vector3(side*4,.12,-1+i*2.88),RED).rotation.y = PI
	Toon.box(theater,Vector3(20,5,.28),Vector3(0,3.17,-7.53),CREAM)
	Toon.label(theater,"THE END?",Vector3(0,3,-7.32),119,INK)
	var outfit := _store("outfitters",-24,164,PI,Color("e39b51"),Color("356853"),"RUST IS A FEATURE")
	_tent(outfit,Vector3(0,7.55,0),GOLD)
	for i in range(5):
		Toon.box(outfit,Vector3(1.9,2,.8),Vector3(-6+i*3,1.23,-4),[LEAF,WOOD,TEAL][i%3])
		Toon.cylinder(outfit,.42,2.5,Vector3(-6+i*3,2.51,-4),CREAM).rotation.z = PI/2
	var fish := _store("fish",107,112,0,Color("79bfc6"),Color("30496e"),"ALL YOU CAN EAT • ONE FIN AT A TIME")
	_fish(fish,Vector3(0,11,0),3.1)
	var bistro := _store("bistro",27,164,PI,Color("f6d5ad"),Color("76314f"),"TINY PLATES • ENORMOUS OCCASIONS")
	Toon.sphere(bistro,3.5,Vector3(0,10.69,0),CHROME)
	Toon.sphere(bistro,2.34,Vector3(0,13.75,0),CHROME)
	Toon.cylinder(bistro,.23,2.2,Vector3(.27,16.65,0),WOOD).rotation.z = -.31
	Toon.sphere(bistro,1.11,Vector3(1.2,16.72,0),LEAF,Vector3(1.4,.43,.68)).rotation.z = .4
	for restaurant in [fish,bistro]:
		for x in [-6,0,6]:
			Toon.cylinder(restaurant,.18,1.41,Vector3(x,.78,-2),WOOD)
			Toon.cylinder(restaurant,1.75,.18,Vector3(x,1.55,-2),CREAM)
			for side in [-1,1]:
				Toon.cylinder(restaurant,.53,.07,Vector3(x,1.68,-2+side),SKY)
				Toon.cylinder(restaurant,.62,.81,Vector3(x,.49,-2+side*2.6),RED)
	var soda := _store("soda",-130,166,PI,Color("c87854"),Color("633552"),"ROOT BEER • ZERO ROOT ACCESS",30)
	for x in [-9,0,9]:
		Toon.cylinder(soda,3.51,9,Vector3(x,11,0),WOOD)
		Toon.cylinder(soda,3.55,4,Vector3(x,11,0),RED if x else TEAL)
		Toon.label(soda,"FIZZ!",Vector3(x,11,3.64),97,CREAM)
		for i in range(7):
			Toon.sphere(soda,1.65,Vector3(x+2.32*cos(i),15.55+.48*sin(i*4),2.32*sin(i)),CREAM)
	for side in [-1,1]:
		Toon.cylinder(soda,2.05,4.4,Vector3(side*6,2.28,-2),CHROME)
		Toon.torus(soda,1.96,2.26,Vector3(side*6,3.9,-2),TEAL)

func _tent(root: Node3D, pos: Vector3, cloth: Color) -> void:
	for side in [-1,1]:
		Toon.box(root,Vector3(6.7,.42,8.2),pos+Vector3(side*2.16,2.46,0),cloth).rotation.z = -side*.84
	Toon.box(root,Vector3(8.8,.18,8.2),pos+Vector3.UP*.1,WOOD)
	Toon.cylinder(root,.14,5.2,pos+Vector3(0,2.6,3.9),INK)

func _experiments() -> void:
	var stairs := _site("steps",-70,-159)
	_ramp = _ramp_to(stairs,5,RISE,RUN,Vector3.ZERO)
	_ramp.constant_linear_velocity = Vector3(0,RISE,-RUN)/CLIMB_TIME
	var length := Vector2(RISE,RUN).length()
	Toon.box(_ramp,Vector3(5.28,1.4,length),Vector3(0,-.86,0),INK)
	for i in range(62):
		var tread := Toon.box(stairs,Vector3(4.64,.56,.71),Vector3.ZERO,Color("475571"))
		Toon.box(tread,Vector3(4.61,.075,.13),Vector3(0,.27,.33),GOLD)
		_steps.append(tread)
	for side in [-1,1]:
		Toon.box(_ramp,Vector3(.33,2.81,length),Vector3(side*2.53,.04,0),TEAL)
		Toon.box(_ramp,Vector3(.38,.29,length),Vector3(side*2.53,1.48,0),INK)
		Toon.box(_ramp,Vector3(.38,.18,length),Vector3(side*2.53,-.78,0),GOLD)
		for end in [-1,1]:
			Toon.cylinder(_ramp,1.46,.38,Vector3(side*2.53,.09,end*length*.5),INK).rotation.z = PI/2
			Toon.cylinder(_ramp,1.12,.4,Vector3(side*2.53,.09,end*length*.5),GOLD).rotation.z = PI/2
		for j in [1,2,3]:
			var height: float = RISE*j/5-1
			Toon.cylinder(stairs,.45,height,Vector3(side*1.81,height/2,-RUN*j/5),CHROME)
			Toon.box(stairs,Vector3(1.71,.6,2.25),Vector3(side*1.81,.32,-RUN*j/5),INK)
		var logo := Toon.label(_ramp,"↑    NEXT FLOOR: 404    ↑",Vector3(side*2.76,.44,0),94,CREAM)
		logo.rotation.y = side*PI/2
	# Open air beyond the final tread, with a soft landing at street level.
	_pad = Toon.solid_box(stairs,Vector3(10,.68,10),Vector3(0,.29,-46),Color("ef7388"))
	Toon.torus(stairs,2.84,4.99,Vector3(0,1,-46),Color("ff669d"))
	Toon.cylinder(stairs,3.5,.25,Vector3(0,.66,-46),CREAM)
	for i in range(14):
		Toon.box(stairs,Vector3(.28,.21,.95),Vector3(3.86*cos(i*.45),2.03,-46+3.86*sin(i*.45)),SKY if i%2 else GOLD).rotation.y = i*.8
	_plaque(stairs,"steps",Vector3(8,2.22,-1))
	var plaza := _site("tower",-24,-182)
	_block(plaza,Vector3(12,50,12),Vector3.UP*25)
	_tower = Node3D.new()
	plaza.add_child(_tower)
	for floor_num in range(11):
		var y := floor_num*4.6
		Toon.box(_tower,Vector3(13,.4,13),Vector3(0,y+.19,0),WOOD)
		for face in range(4):
			var frame := Node3D.new()
			_tower.add_child(frame)
			frame.rotation.y = face*PI/2
			_stick(frame,Vector3(0,y+.41,6.21),0,Color("ffcb78"))
			_stick(frame,Vector3(0,y+2.51,6.13),.33 if (floor_num+face)%2 else -.33,CREAM)
			Toon.box(frame,Vector3(.84,4.73,.42),Vector3(5.92,y+2.41,5.92),Color("db8744"))
	Toon.box(_tower,Vector3(13,.46,13),Vector3.UP*50.62,WOOD)
	for i in range(3):
		var frozen := Toon.box(_tower,Vector3(3.21,6,2.06),Vector3(-4+i*4,56,0),[RED,TEAL,GOLD][i])
		Toon.sphere(frozen,1.61,Vector3.UP*3,[RED,TEAL,GOLD][i],Vector3(1,1,.64))
		Toon.box(frozen,Vector3(.95,3,.46),Vector3.DOWN*4,CREAM)
	_plaque(plaza,"tower",Vector3(0,2.8,9),WOOD)
	var lens := _site("lens",-50,-201,.94)
	Toon.solid_box(lens,Vector3(13,2,8),Vector3.UP,GRAPE)
	var handle := Toon.cylinder(lens,1.33,9.82,Vector3(-1.1,6,0),WOOD,1.07)
	handle.rotation.z = -.27
	for y in [-3.6,-2.5,3.7]:
		Toon.cylinder(handle,1.45,.54,Vector3.UP*y,GOLD)
	Toon.torus(lens,6.89,7.62,Vector3(2.14,17,0),INK).rotation.x = PI/2
	Toon.torus(lens,6.92,7.51,Vector3(2.14,17,.17),GOLD).rotation.x = PI/2
	var glass := Toon.sphere(lens,7,Vector3(2.14,17,0),SKY,Vector3(1,1,.18))
	_tint(glass,Color("61d6ff95"))
	for x in [-3,-.9]:
		Toon.box(lens,Vector3(1 if x==-3 else .42,8.5,.21),Vector3(2.14+x,18,1.27),CREAM).rotation.z = -.51
	_plaque(lens,"lens",Vector3(0,3.16,5),GRAPE)
	_beam = Toon.cylinder(lens,6.66,1,Vector3.ZERO,GOLD,.29)
	_tint(_beam,Color("fff35288"))
	_toast = Node3D.new()
	_tower.add_child(_toast)
	_toast.position = Vector3(-6.5,16,-5.9)
	for i in range(5):
		_flame(_toast,Vector3(-i*.4,1.4,.41*i),.86)
	Toon.label(_toast,"TOASTY!",Vector3(0,6,0),115,GOLD).billboard = BaseMaterial3D.BILLBOARD_ENABLED
	var tires := _site("tires",126,-258)
	_block(tires,Vector3(30,5,6),Vector3.UP*2.5)
	for i in range(8):
		for j in range(8-i):
			var tire := Toon.torus(tires,1.26,2.71,Vector3((j-(7-i)*.5)*4.62,i*2.14+1.5,1.6*sin(j*3+i)),INK.lightened(.032*(j%3)))
			tire.rotation = Vector3(.6+.64*sin(i+2*j),0,.28*sin(i+j))
	for i in range(9):
		var x := (i-4)*3.7
		Toon.torus(tires,1.19,2.43,Vector3(x,2.4,4.6),INK).rotation.x = 1.41+.38*sin(i)
		_flame(tires,Vector3(x,17-absf(x)*.76,1.65),1.2+.41*cos(i))
		_flame(tires,Vector3(x,3.59,3.34),.83)
	for i in range(20):
		var puff := Toon.sphere(tires,3.14,Vector3.ZERO,Color("595568") if i%2 else Color("443d58"))
		puff.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_smoke.append(puff)
	for i in range(24):
		var spark := Toon.sphere(tires,.155,Vector3.ZERO,GOLD)
		spark.material_override = Toon.material(GOLD,true)
		_embers.append(spark)
	_plaque(tires,"tires",Vector3(0,2.62,12),RED)
	Toon.label(tires,"DAYS WITHOUT SMOKE: 0",Vector3(0,1.08,12.35),42,CREAM)
	var shade := _site("shade",79,-262)
	_block(shade,Vector3(2,26,2),Vector3.UP*13)
	Toon.cylinder(shade,1.26,27,Vector3.UP*13.5,INK)
	_shade = Node3D.new()
	shade.add_child(_shade)
	_shade.position.y = 26
	Toon.cylinder(_shade,18,6,Vector3.UP*3,GRAPE,.4)
	for i in range(12):
		var spoke := Node3D.new()
		_shade.add_child(spoke)
		spoke.rotation.y = i*TAU/12
		Toon.box(spoke,Vector3(.33,.32,19),Vector3(0,3.12,9),GOLD).rotation.x = .32
		Toon.sphere(spoke,4.78,Vector3(0,0,17),RED if i%2 else GRAPE,Vector3(1,.51,.41))
	Toon.sphere(_shade,1.41,Vector3.UP*6.7,GOLD)
	# The 'sun blocker' is permanently stuck between open and closed.
	Toon.cylinder(_shade,10,.57,Vector3.DOWN*.53,CHROME)
	Toon.torus(_shade,8.1,9.56,Vector3.DOWN*.84,INK)
	for j in range(4):
		Toon.box(shade,Vector3(2.6,1,2.6),Vector3.UP*(4.1+j*4.4),GOLD if j%2 else CHROME)
	Toon.box(shade,Vector3(7.5,2.4,.67),Vector3(0,6.33,1.36),INK)
	Toon.label(shade,"SHADE:  1%",Vector3(0,6.33,1.76),74,GOLD)
	_plaque(shade,"shade",Vector3(0,2.5,13),GRAPE)
	var dome := _site("dome",25,-264)
	var pane := Toon.sphere(dome,21,Vector3.ZERO,SKY)
	_tint(pane,Color("57dccc53"))
	for i in range(6):
		var rib := Toon.torus(dome,20.81,21.17,Vector3.ZERO,CREAM)
		rib.rotation = Vector3(PI/2,i*PI/6,0)
	for y in [5,12,17]:
		var r := sqrt(441-y*y)
		Toon.torus(dome,r-.19,r+.19,Vector3.UP*y,TEAL)
	for i in range(9):
		_town._tree(dome.position+Vector3(11*sin(i*2.4),0,11*cos(i*2.4)),1+.53*absf(sin(i)))
	Toon.cylinder(dome,5,.13,Vector3.ZERO,SKY)
	Toon.box(dome,Vector3(7.72,1.31,.48),Vector3(0,5.31,20.63),INK)
	Toon.label(dome,"LEAKS:  2,704",Vector3(0,5.31,20.91),56,GOLD)
	_plaque(dome,"dome",Vector3(9,2.44,21))
	var dump := _site("recycle",171,-262)
	_block(dump,Vector3(27,10,27),Vector3.UP*5)
	Toon.cylinder(dump,19,22,Vector3.UP*11,Color("545441"),3)
	for i in range(89):
		var angle := i*2.4
		var radius := 18.04-i*.19
		var junk := Vector3(cos(angle)*radius,i*.246+1.21,sin(angle)*radius)
		match i%6:
			0:
				var monitor := Toon.box(dump,Vector3(5,3.7,4),junk,CHROME)
				monitor.rotation = Vector3(.3*sin(i),PI/2-angle,.4*cos(i))
				Toon.box(monitor,Vector3(4.36,2.83,.16),Vector3.BACK*2,Color("192949"))
				Toon.label(monitor,"404",Vector3.BACK*2.15,71,SKY)
			1, 3, 5:
				var sack := Toon.sphere(dump,2.5,junk,Color("323548") if i%4>1 else Color("4b6a57"),Vector3(1,1.14,.97))
				Toon.cylinder(sack,.53,1.17,Vector3.UP*2.86,INK,1.04)
				Toon.cylinder(sack,.75,.24,Vector3.UP*2.56,GOLD)
			2:
				var can := Toon.cylinder(dump,1.55,4,junk,RED)
				can.rotation.z = angle
				for s in [-1,1]:
					Toon.cylinder(can,1.62,.24,Vector3.UP*2*s,CHROME)
				Toon.cylinder(can,1.57,.86,Vector3.ZERO,CREAM)
			4:
				var box := Toon.box(dump,Vector3(4,3.6,4),junk,Color("b77f50"))
				box.rotation.z = angle
				Toon.box(box,Vector3(.76,3.68,4.08),Vector3.ZERO,CREAM)
	for i in range(9):
		_garbage.append(Toon.box(dump,Vector3(1.22,.06,1.44),Vector3.ZERO,CREAM if i%2 else LEAF))
	_plaque(dump,"recycle",Vector3(0,3,21),TEAL)
	Toon.label(dump,"REDUCE • REUSE • REGRET",Vector3(0,1.53,21.2),41,CREAM)

func _stick(parent: Node3D, pos: Vector3, tilt: float, tint: Color) -> void:
	var stick := Toon.box(parent,Vector3(12.38,.82,.32),pos,tint)
	stick.rotation.z = tilt
	for side in [-1,1]:
		Toon.cylinder(stick,.41,.32,Vector3(side*6.19,0,0),tint).rotation.x = PI/2
		Toon.cylinder(stick,.118,.37,Vector3(side*5.65,0,0),WOOD).rotation.x = PI/2

func _flame(parent: Node3D, pos: Vector3, factor: float) -> void:
	var flame := Node3D.new()
	parent.add_child(flame)
	flame.position = pos
	flame.set_meta("height",factor)
	for i in range(3):
		var tint: Color = [Color("f43b27"),Color("ff852d"),Color("ffe647")][i]
		var h := 5.4-1.23*i
		var surface := SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		# A swaying teardrop with a hooked tip rather than a rigid cone.
		for row in range(9):
			var t := row/8.0
			var r := (1.83-.41*i)*(.015+pow(sin(PI*t),.64)*(1.54-t*1.43))
			for j in range(10):
				var angle := TAU*j/10
				var x := cos(angle)*r+.77*sin(t*6.1+i*.55)*t
				surface.add_vertex(Vector3(x,h*(t-.16),sin(angle)*r+i*.59))
				if row > 0:
					var a := (row-1)*10+j
					var b := (row-1)*10+(j+1)%10
					for index in [a,b,a+10,b,b+10,a+10]:
						surface.add_index(index)
		var tongue := MeshInstance3D.new()
		tongue.mesh = surface.commit()
		tongue.material_override = Toon.material(tint,true)
		tongue.material_override.cull_mode = BaseMaterial3D.CULL_DISABLED
		tongue.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		flame.add_child(tongue)
	_flames.append(flame)

func _tint(mesh: MeshInstance3D, color: Color) -> void:
	var mat := Toon.material(color,true)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mesh.material_override = mat
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _fish(root: Node3D, pos: Vector3, size: float) -> Node3D:
	var fish := Node3D.new()
	root.add_child(fish)
	fish.position = pos
	fish.scale = Vector3.ONE*size
	Toon.sphere(fish,1,Vector3.ZERO,Color("f38168"),Vector3(1.73,.84,.72))
	for s in [-1,1]:
		Toon.sphere(fish,.51,Vector3(-1.77,s*.39,0),RED,Vector3(1.49,.59,.33)).rotation.z = -s*.69
	Toon.sphere(fish,.69,Vector3(.06,-.34,0),CREAM,Vector3(1.91,.79,.93))
	Toon.cylinder(fish,.53,.78,Vector3(0,.91,0),TEAL,.03).rotation.z = .49
	for side in [-1,1]:
		Toon.sphere(fish,.39,Vector3(1,.17,side*.51),INK)
		Toon.sphere(fish,.348,Vector3(1,.17,side*.59),CREAM)
		Toon.sphere(fish,.145,Vector3(1.14,.16,side*.829),INK)
		Toon.sphere(fish,.38,Vector3(-.49,-.069,side*.626),TEAL,Vector3(1.4,.59,.35)).rotation.z = .42
		for i in range(4):
			Toon.sphere(fish,.088,Vector3(-.9+i*.39,.391,side*.565),RED)
	Toon.sphere(fish,.24,Vector3(1.61,-.13,0),INK,Vector3(.61,.25,1.35))
	return fish

func _parks() -> void:
	sites.lake = _site("water",111,0)
	for i in range(6):
		_salmon.append(_fish(sites.lake,Vector3(0,0,-35+i*12),.57))
	var cut := _site("ravine",211,-88,PI/2)
	for side in [-1,1]:
		for i in range(8):
			var base := Vector3(side*(13+sin(i)*2),0,i*7.5-26)
			var layers := 3+i%3
			for j in range(layers):
				var rock := Toon.cylinder(cut,7.92-j*.68,4.22,base+Vector3.UP*(2+j*4),[Color("a44a42"), Color("d07645"),Color("e59d69")][j%3],7.42-j*.68)
				rock.mesh.radial_segments = 7
			Toon.cylinder(cut,5.38,.5,base+Vector3.UP*(4*layers),LEAF)
			_block(cut,Vector3(11,4,7),base+Vector3.UP*2)
	Toon.box(cut,Vector3(5,.16,60),Vector3.ZERO,SKY)
	Toon.solid_box(cut,Vector3(17,.41,4),Vector3.UP*9.71,WOOD)
	for x in range(-8,9):
		Toon.box(cut,Vector3(.9,.17,4.2),Vector3(x,10,0),Color("e7a967"))
	for side in [-1,1]:
		Toon.box(cut,Vector3(17,.18,.14),Vector3(0,11.44,2*side),CREAM)
		for x in range(-8,9,4):
			Toon.cylinder(cut,.1,1.7,Vector3(x,10.79,side*2),INK)
	_plaque(cut,"ravine",Vector3(8,2.29,32),WOOD)
	var ridge := _site("ridge",309,-204)
	Toon.cylinder(ridge,35,19,Vector3(0,9.4,-7),Color("486972"),20)
	Toon.solid_box(ridge,Vector3(38,19,31),Vector3.UP*9.47,Color("486972"))
	Toon.box(ridge,Vector3(38,.2,31),Vector3.UP*18.97,LEAF)
	_ramp_to(ridge,9,19,32,Vector3(0,0,47.5))
	for i in range(7):
		var letter := Toon.label(ridge,"REDMOND"[i],Vector3(-15+i*5,23.42,-1),114,CREAM)
		letter.pixel_size = .053
		letter.outline_size = 13
		Toon.cylinder(ridge,.22,5.2,Vector3(-15+i*5,21.3,-1.3),WOOD)
	_plaque(ridge,"ridge",Vector3(10,2.4,44),TEAL)
	var peak := _site("summit",361,-85,-PI/2)
	for i in range(3):
		var h := 73.0 if i == 1 else 42.0+i*4
		var center := Vector3(-28+i*28,0,-6+i*4)
		_block(peak,Vector3(30,18,39),center+Vector3.UP*9)
		var mountain := Toon.cylinder(peak,30,h,center+Vector3.UP*h/2,Color("586789"),.1)
		mountain.mesh.radial_segments = 8
		var snow := Toon.cylinder(peak,9.7,h*.31,center+Vector3.UP*h*.845,Color("e2f7ff"),.14)
		snow.mesh.radial_segments = 8
	_tent(peak,Vector3(-15,0,30),RED)
	for i in range(7):
		_town._tree(peak.to_global(Vector3(4+i*4,0,31+sin(i)*3)),1.1+.3*cos(i))
	_plaque(peak,"summit",Vector3(-7,2.2,33),GRAPE)
	var fair := _site("fair",209,-180)
	_block(fair,Vector3(15,7,5),Vector3(-14,3.5,0))
	_block(fair,Vector3(16,6,16),Vector3(14,3,1))
	_wheel = Node3D.new()
	fair.add_child(_wheel)
	_wheel.position = Vector3(-14,19,0)
	for side in [-1,1]:
		Toon.box(fair,Vector3(1.3,21,1.24),Vector3(-14+side*4,9.5,-1.81),TEAL).rotation.z = side*.39
	Toon.torus(_wheel,14.7,15.45,Vector3.ZERO,RED).rotation.x = PI/2
	Toon.torus(_wheel,11.65,12.05,Vector3.ZERO,GOLD).rotation.x = PI/2
	Toon.cylinder(_wheel,2.5,3.33,Vector3.ZERO,GOLD).rotation.x = PI/2
	for i in range(12):
		var a := i*TAU/12
		var point := Vector3(cos(a),sin(a),0)*15
		Toon.box(_wheel,Vector3(15,.31,.33),point*.5,CREAM).rotation.z = a
		var pod := Node3D.new()
		_wheel.add_child(pod)
		pod.position = point+Vector3.BACK*1.91
		_baskets.append(pod)
		var color: Color = [GRAPE,TEAL,GOLD,RED][i%4]
		Toon.box(pod,Vector3(3.7,1.74,2.31),Vector3.DOWN*1.77,color)
		Toon.box(pod,Vector3(3.42,1.31,2),Vector3.DOWN*.48,SKY)
		Toon.box(pod,Vector3(4,.39,2.59),Vector3.UP*.26,color)
	_carousel = Node3D.new()
	fair.add_child(_carousel)
	_carousel.position = Vector3(14,0,1)
	Toon.cylinder(_carousel,10,1,Vector3.UP*.56,GRAPE)
	Toon.cylinder(_carousel,11,5,Vector3.UP*10.6,RED,.35)
	Toon.sphere(_carousel,1,Vector3.UP*13.45,GOLD)
	for i in range(10):
		var p := Vector3(cos(i*TAU/10),0,sin(i*TAU/10))*7.61
		Toon.cylinder(_carousel,.142,8,p+Vector3.UP*4.5,GOLD)
		_fish(_carousel,p+Vector3.UP*3.2,1.03).rotation.y = PI/2-i*TAU/10
		Toon.sphere(_carousel,1.48,p*1.29+Vector3.UP*8,CREAM if i%2 else RED)
	for side in [-1,1]:
		_tent(fair,Vector3(side*16,0,16),TEAL if side>0 else GOLD)
	_town._marquee(fair,"MARYMOOR MIDWAY","PLEASE SECURE YOUR SNACKS",Vector3(0,7,20),RED)
	for x in [-7,7]:
		Toon.cylinder(fair,.42,7,Vector3(x,3.5,20),GOLD)
	var garden := _site("memorial",-199,29,PI/2)
	for s in [-1,1]:
		for i in range(4):
			_town._tree(garden.to_global(Vector3(s*18,0,i*9-15)),1.5)
			for j in range(3):
				var p := Vector3(s*(4+i*3.35),0,j*7-8)
				Toon.box(garden,Vector3(1.91,1.83,.54),p+Vector3.UP*.94,CHROME)
				Toon.sphere(garden,.96,p+Vector3.UP*1.81,CHROME,Vector3(1,1,.26))
				Toon.sphere(garden,.23,p+Vector3(0,.32,.68),CREAM if i%2 else RED)
	Toon.box(garden,Vector3(4,.11,39),Vector3(0,0,2),Color("e5bf7b"))
	_plaque(garden,"memorial",Vector3(7,2.46,18),LEAF)
	var jazz := _store("jazz",-199,85,-PI/2,GRAPE,Color("532848"),"ALL AGES • BRING YOUR OWN RHYTHM")
	for i in range(7):
		var note := Vector3(-14,2.5+sin(i),-8+i*3.1)
		Toon.sphere(jazz,.54,note,GRAPE,Vector3(1,.63,1))
		Toon.cylinder(jazz,.11,1.8,note+Vector3(.34,.81,0),GRAPE)
	Toon.cylinder(jazz,5,.63,Vector3(0,.31,-2),WOOD)
	for i in range(7):
		Toon.cylinder(jazz,.62,2+i%3,Vector3(i-3,1.45,-4),GOLD)
	Toon.cylinder(jazz,.071,2,Vector3(0,1.65,.3),CHROME)
	Toon.sphere(jazz,.3,Vector3(0,2.66,.3),INK)
	_plaque(jazz,"jazz",Vector3(-8,2.2,-17),GRAPE).rotation.y = PI

func _transit() -> void:
	var rail := _site("rail",40,-132)
	Toon.box(rail,Vector3(369,.84,2.71),Vector3(0,10.3,0),CHROME)
	Toon.box(rail,Vector3(369,.26,2.78),Vector3(0,10.35,0),TEAL)
	for x in range(-180,181,24):
		if abs(x+40)>10 and abs(x-120)>10:
			Toon.cylinder(rail,.69,10,Vector3(x,5,0),CHROME)
	for station in STATIONS:
		var x: float = station - rail.position.x
		Toon.solid_box(rail,Vector3(19,.63,6),Vector3(x,10.3,5.42),TEAL)
		for s in [-1,1]:
			Toon.cylinder(rail,.66,10,Vector3(x+s*7,5,5),CHROME)
		Toon.label(rail,"ONE-LINE  •  PLATFORM 1",Vector3(x,9.4,8.56),63,GOLD)
		Toon.label(rail,"ONE-LINE     ↑     FREE RIDES",Vector3(x,13.6,3),64,GOLD)
		_ramp_to(rail,4,10.78,16.3,Vector3(x,0,24.41))
	_train = Node3D.new()
	rail.add_child(_train)
	_camera = Camera3D.new()
	_camera.far = 580
	_camera.fov = 59
	add_child(_camera)
	for x in [-6.2,6.2]:
		Toon.box(_train,Vector3(11.93,3.66,3.81),Vector3(x,0,0),CREAM)
		Toon.box(_train,Vector3(12,.62,3.93),Vector3(x,-1.15,0),RED)
		Toon.box(_train,Vector3(11.3,.13,3.34),Vector3(x,1.91,0),INK)
		Toon.sphere(_train,1.94,Vector3(2*x-.42*signf(x),0,0),TEAL,Vector3(1.4,.94,.97))
		for j in range(5):
			Toon.box(_train,Vector3(1.63,1.55,3.94),Vector3(x-4.2+j*2.1,.41,0),Color("355678"))
	# A stranded prototype and an abandoned spur beside the working line.
	var spur := _site("spur",104,-119)
	Toon.box(spur,Vector3(31,.67,2.48),Vector3(0,5,0),CHROME).rotation.z = -.14
	for side in [-1,1]:
		var height: float = 5.0-side*1.29
		Toon.cylinder(spur,.65,height,Vector3(side*9,height/2,0),CHROME)
	var coach := Toon.box(spur,Vector3(13.5,3.71,4),Vector3(11.6,4.37,0),GOLD)
	coach.rotation.z = -.55
	for i in range(5):
		Toon.box(coach,Vector3(1.71,1.7,4.1),Vector3(-5+i*2.5,.34,0),INK)
	Toon.box(coach,Vector3(11.7,.23,3.6),Vector3.UP*1.98,Color("305579"))
	Toon.box(spur,Vector3(13.17,1.57,.25),Vector3(0,2.04,2.77),INK)
	Toon.label(spur,"SOLAR EXPRESS • AWAITING SUN",Vector3(0,2.09,2.93),51,CREAM)

func station_at(pos: Vector3) -> int:
	if pos.y < 9.5 or absf(pos.z+126.58)>3.5:
		return -1
	for i in range(STATIONS.size()):
		if absf(pos.x-STATIONS[i]) < 9.5:
			return i
	return -1

func board(player: ToonPlayer) -> void:
	var index := station_at(player.global_position)
	if index < 0 or riding:
		return
	riding = true
	_passenger = player
	_passenger.set_active(false)
	_departure = STATIONS[index]
	_destination = STATIONS[(index+1)%STATIONS.size()]
	_elapsed = 0.0
	_camera.current = true
	_ride(0)

func _ride(delta: float) -> void:
	_elapsed += delta
	var seconds := absf(_destination-_departure)/32.0
	_train_x = lerpf(_departure,_destination,smoothstep(0,seconds,_elapsed))
	var pos := Vector3(_train_x,12.58,-132)
	_passenger.global_position = pos
	_camera.global_position = pos+Vector3(-13,10,25)
	_camera.look_at(pos+Vector3.UP*2)
	if _elapsed >= seconds:
		_passenger.reset_to(Vector3(_destination,10.85,-126.5))
		_passenger.set_active(true)
		riding = false
		arrived.emit()

func fill_escalator(crowd: TownCrowd) -> void:
	# Reuse the crowd's already baked costumes, with one pose for each rider.
	for i in range(16):
		var look := (5*i+2)%crowd.LOOKS
		var rider := MultiMeshInstance3D.new()
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		batch.use_colors = true
		batch.use_custom_data = true
		batch.mesh = crowd.batches[look].mesh
		batch.instance_count = 1
		batch.set_instance_color(0,Color.WHITE)
		rider.multimesh = batch
		rider.material_override = crowd.get_child(look).material_override
		sites.steps.add_child(rider)
		_riders.append(batch)

func _ride_stairs(i: int) -> Vector3:
	var t := fposmod(_clock+i*RIDER_CYCLE/_riders.size(),RIDER_CYCLE)
	var spot: Vector3
	var yaw := 0.0
	var roll := 0.0
	var stride := 0.0
	var wave := .3
	if t < CLIMB_TIME:
		var progress := t/CLIMB_TIME
		spot = Vector3(1.16,RISE*progress+.14,-RUN*progress)
		wave = .11 + smoothstep(11.3,13,t)*2.32
	elif t < 15.0:
		var drop := (t-CLIMB_TIME)/2
		spot = Vector3(1.16,RISE+.14+1.25*drop-30.6*drop*drop,-RUN-4*drop)
		roll = TAU*smoothstep(.05,.95,drop)
		wave = 2.54
	elif t < 16.5:
		var rebound := (t-15)/1.5
		spot = Vector3(lerpf(1.16,-6.48,rebound),.79*(1-rebound)+5.2*sin(PI*rebound),-46+2*rebound)
		yaw = PI*rebound
		wave = 2.5*(1-rebound)
	else:
		var return_leg := (t-16.5)/15.5
		var corner := smoothstep(.81,1,return_leg)
		spot = Vector3(lerpf(-6.48,1.16,corner),0,lerpf(-44,0,minf(1,return_leg/.87)))
		yaw = PI-PI*.5*smoothstep(.8,.89,return_leg)-PI*.5*smoothstep(.96,1,return_leg)
		stride = .72
		wave = .03
	var basis := Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,roll)
	var pivot := Vector3.UP*1.26
	var pose := Transform3D(basis,spot+pivot-basis*pivot)
	_riders[i].set_instance_transform(0,pose)
	_riders[i].set_instance_custom_data(0,Color(fposmod(11*t,TAU),stride,wave,.1*sin(t)))
	return pose.origin

func _physics_process(_delta: float) -> void:
	if not is_instance_valid(walker) or not walker.controls_enabled:
		return
	var here := sites.steps.to_local(walker.global_position)
	if absf(here.x) > 5 or here.z > -34 or here.z < -52:
		_climbed = false
	elif here.y > RISE-1.35:
		_climbed = true
	elif _climbed and here.y < 1.54 and here.z < -41:
		_climbed = false
		walker.velocity = Vector3(0,8.7,-4.1)
		_bounce = .51

func _animate_projects(delta: float) -> void:
	for i in range(_riders.size()):
		_ride_stairs(i)
	_bounce = maxf(0,_bounce-delta)
	_pad.get_child(0).scale.y = 1-.55*sin(_bounce*PI/.51)
	var toast := smoothstep(.12,.4,sin(_clock*.9))
	_beam.visible = toast > .01
	var source := Vector3(2.14,17,0)
	var target: Vector3 = sites.lens.to_local(_toast.global_position)
	var axis := target-source
	_beam.position = (source+target)*.5
	_beam.basis = Basis(Quaternion(Vector3.UP,axis.normalized())).scaled_local(Vector3(1,axis.length(),1))
	_toast.visible = _beam.visible
	_toast.scale = Vector3.ONE*maxf(.01,toast)
	for i in range(_flames.size()):
		var f := _flames[i]
		var flicker := _clock*6+i*1.63
		f.scale.y = float(f.get_meta("height"))*(.9+.21*sin(flicker)+.09*sin(2.54*flicker))
		f.rotation.z = sin(flicker*.67)*.24
	for i in range(_smoke.size()):
		var age := fposmod(_clock*.13+i*.05,1.0)
		var puff := _smoke[i]
		puff.position = Vector3(4*sin(i*2.41)+12*age*age,16+age*32,cos(i)*3)
		puff.scale = Vector3.ONE*(.16+1.61*sin(PI*age))
	for i in range(_embers.size()):
		var age := fposmod(_clock*.65+i*.134,1.0)
		var x := 14*sin(i*2.73)
		_embers[i].position = Vector3(x+age*2,18-absf(x)*.76+age*7,3+sin(i*7.2))
	for i in range(_garbage.size()):
		var age := clampf(fposmod(_clock*.21+i*.012,1.0)*1.9,0,1)
		_garbage[i].position = Vector3(sin(i*4)*age*12,22+15*sin(PI*age)-12*age,cos(i*4)*age*12)
		_garbage[i].rotation = Vector3(i+age*14,age*3,i+age*11)
		_garbage[i].visible = age < 1

func _process(delta: float) -> void:
	if story_time < 0.0:
		_clock += delta
	else:
		_clock = story_time
	_animate_projects(delta)
	_wheel.rotation.z = _clock*.33
	for pod in _baskets:
		pod.rotation.z = -_wheel.rotation.z
	_carousel.rotation.y = _clock*.64
	_tower.rotation.z = .041*sin(_clock*1.56)
	_shade.rotation.y = _clock*.24
	_shade.rotation.x = .24*sin(_clock*.5)
	if riding:
		_ride(delta)
	else:
		_train_x = move_toward(_train_x,40+168*sin(_clock*.13),delta*23)
	_train.position = Vector3(_train_x-40,12.58,0)
	for i in range(_steps.size()):
		var progress := fposmod(float(i)/_steps.size()+_clock/CLIMB_TIME,1)
		_steps[i].position = Vector3(0,progress*RISE-.11,-RUN*progress)
	for i in range(_steam.size()):
		var cloud := _steam[i]
		var age := fposmod(_clock*.21+i/6.0,1)
		cloud.position = cloud.get_meta("start")+Vector3(age*age*6,age*18,cos(i)*1.71)
		cloud.scale = Vector3.ONE*(.01+sin(PI*age)*1.4)
	for i in range(_salmon.size()):
		var leap := fposmod(_clock*.41+i*.421,1)
		_salmon[i].position.x = -6+leap*12
		_salmon[i].position.y = sin(PI*leap)*4-1.53
		_salmon[i].rotation.z = 1.15-2.3*leap

func rider_phase(index: int) -> float:
	return fposmod(_clock + index * RIDER_CYCLE / maxf(1.0, _riders.size()), RIDER_CYCLE)

func airborne_riders() -> Array[Vector3]:
	var result: Array[Vector3] = []
	for i in range(_riders.size()):
		var phase_time := rider_phase(i)
		if phase_time > 13.8 and phase_time < 14.65:
			var local := _ride_stairs(i)
			result.append(sites.steps.to_global(local))
	result.sort_custom(func(a: Vector3, b: Vector3): return a.y > b.y)
	return result

func toast_strength() -> float:
	return sin(_clock * 0.9)

func toast_point() -> Vector3:
	return _toast.global_position + Vector3.UP * 2.0
