extends Node3D
## Small animated vignettes. Animals use scenery coordinates, never the
## mission collision layers or the cast's dialogue registry. Local +Z is front.
const INK := Color("292137")
const CREAM := Color("fff2c8")
const GINGER := Color("df7838")
const BROWN := Color("864530")
const LEAF := Color("71ba45")
const PINK := Color("fa9994")
const WOOD := Color("a3633a")

class Animal:
	var root: Node3D
	var head: Node3D
	var tail: Node3D
	var limbs: Array[Node3D] = []
	var eyes: Array[Node3D] = []
	var trunk: Node3D
	var tongue: Node3D
	var origin: Vector3
	var kind: String
	var pace: float
	var radius: float
	var phase: float
	var angle: float
	var presentation_yaw := INF

var animals: Array[Animal] = []
var focus: ToonPlayer
var _clock := 0.0
var _wheel: Node3D
var _board: Node3D

func build() -> void:
	name = "Wildlife"
	# The yard, the treehouse and a favorite spot on Colin's sofa.
	_pet("dog", Vector3(-129,.12,-161), GINGER,1.03,2.02)
	_pet("cat", Vector3(-129,1.21,-176.65), Color("6c7593"),.75)
	_pet("cat", Vector3(-143,5.22,-165.45), CREAM,.75)
	_pet("cat", Vector3(-90,.02,-163), GINGER,.83,1.17)
	_pet("cat", Vector3(-103,0,-162), INK,.83,1.35)
	_pet("cat", Vector3(-135,.03,-162), Color("ae8260"),.72,1.19)
	_pet("mouse", Vector3(-97,.09,-165), Color("a18aa8"),.43,1.13)
	# A board with a very small, very determined passenger at the arcade.
	_board = Toon.box(self,Vector3(1.95,.13,.61),Vector3.ZERO,Color("48a7a3"))
	for side in [-1,1]:
		Toon.cylinder(_board,.17,.68,Vector3(side*.66,-.166,0),INK).rotation.x = PI/2
	_pet("skater",Vector3(-34,.4,125),Color("f1c583"),.77,3.4)
	# Marymoor's orchard and west-side wildlife refuge.
	_fence(Vector3(68,0,170),25,15)
	_fence(Vector3(-137,0,23),10,26)
	_pet("horse",Vector3(58,0,166),BROWN,1.75,6.3)
	_pet("horse",Vector3(74,0,171),CREAM,1.46,5.31)
	_pet("pig",Vector3(54,0,159),PINK,1.03,3.97)
	_pet("collie",Vector3(67,0,160),GINGER,1.01,5.6)
	_pet("elephant",Vector3(-137,0,28),Color("9392b5"),2.43,4.64,-PI/2)
	_pet("monkey",Vector3(-137,0,11),BROWN,1.16,2.61,-PI/2)
	_pet("monkey",Vector3(-137,0,16),Color("795034"),1.01,2.26,-PI/2)
	_pet("monkey",Vector3(202,.02,-161),Color("a47646"),1.12,3.1)
	_pet("monkey",Vector3(137,.14,-163),BROWN,1.0,1.34)
	# The pavilion's warm stones, the school exercise wheel and the tide pool.
	for i in range(3):
		Toon.sphere(self,1.85,Vector3(20+i*5,0,-256),Color("867573"),Vector3(1.09,.37,.87))
		_pet("lizard",Vector3(20+i*5,.64,-256),[LEAF,Color("23aa98"),Color("9ecc53")][i],.74,0,.4-i*.45)
	_pet("snake",Vector3(25,0,-251),Color("46aa74"),1.18)
	_wheel = Node3D.new()
	add_child(_wheel)
	_wheel.position = Vector3(-43,1.66,84)
	Toon.torus(_wheel,1.21,1.44,Vector3.ZERO,Color("e66b4d")).rotation.x = PI/2
	for i in range(6):
		Toon.box(_wheel, Vector3(.077,2.5,.08), Vector3(0,0,.41), CREAM).rotation.z = i*PI/6
	Toon.box(self,Vector3(3.6,.33,1.6),Vector3(-43,.31,84),INK)
	Toon.label(self,"P.E. DEPARTMENT",Vector3(-43,3.65,84),32,CREAM).rotation.y = PI
	_pet("hamster",Vector3(-43,.48,83.97),GINGER,.79,0,-PI*.68)
	Toon.cylinder(self,4.77,.32,Vector3(107,.13,98),Color("728193"))
	Toon.cylinder(self,4.34,.13,Vector3(107,.29,98),Color("54cede"))
	_pet("lobster",Vector3(107,.35,98),Color("ed3d48"),1.21,2.37,PI)
	for i in range(5):
		_pet("duck",Vector3(104+3*i,.18,12+sin(i)*3),CREAM if i%2 else Color("eba839"),.79,1.2,PI/2)

func _fence(center: Vector3, width: int, depth: int) -> void:
	for s in [-1,1]:
		for y in [.49,1.14]:
			Toon.box(self,Vector3(.23,.18,depth*2),center+Vector3(s*width,y,0),WOOD)
			Toon.box(self,Vector3(width*2,.18,.23),center+Vector3(0,y,s*depth),WOOD)
		for i in range(-width,width+1,5):
			Toon.box(self,Vector3(.37,1.68,.37),center+Vector3(i,.83,s*depth),CREAM)
		for j in range(-depth,depth,5):
			Toon.box(self,Vector3(.37,1.68,.37),center+Vector3(s*width,.83,j),CREAM)

func _pet(kind: String, pos: Vector3, fur: Color, size: float, radius := 0.0, angle := 0.0) -> void:
	var a := Animal.new()
	a.root = Node3D.new()
	a.head = Node3D.new()
	a.tail = Node3D.new()
	a.root.add_child(a.head)
	a.root.add_child(a.tail)
	add_child(a.root)
	a.root.position = pos
	a.root.scale = Vector3.ONE*size
	a.kind = kind
	a.origin = pos
	a.radius = radius
	a.angle = angle
	a.phase = animals.size()*2.4
	a.pace = 1.27 if radius<3 else .55
	animals.append(a)
	var low := kind in ["lizard", "lobster", "hamster", "mouse", "duck"]
	var belly := .36 if low else .99 if kind == "horse" else .67
	var head := a.head
	head.position = Vector3(0,belly+.28,.59)
	a.tail.position = Vector3(0,belly,-.62)
	if kind == "snake":
		for i in range(3):
			Toon.torus(a.root,.58-.12*i,1.03-.12*i,Vector3(0,.23+i*.3,0),fur if i%2==0 else LEAF)
		Toon.cylinder(a.root,.19,1.05,Vector3(0,1.12,.36),fur)
		head.position = Vector3(0,1.63,.45)
		a.tongue = Toon.box(head,Vector3(.061,.032,.42),Vector3(0,-.105,.68),PINK)
		for s in [-1,1]:
			Toon.box(a.tongue,Vector3(.041,.036,.19),Vector3(.043*s,0,.26),PINK).rotation.y = s*.58
		for i in range(14):
			var arc := i*TAU/14
			Toon.sphere(a.root,.086,Vector3(.76*cos(arc),.6,.76*sin(arc)),CREAM,Vector3(1,1.51,1))
	else:
		var body := Toon.sphere(a.root,1,Vector3.UP*belly,fur,Vector3(.479,.48,.75))
		if low:
			body.scale = Vector3(.41,.32,.63)
		match kind:
			"horse":
				body.scale = Vector3(.427,.514,.873)
				head.position = Vector3(0,1.92,.75)
				Toon.sphere(a.root,.36,Vector3(0,1.46,.529),fur,Vector3(.85,2.09,1)).rotation.x = .34
			"duck":
				body.position.y = .17
				body.scale = Vector3(.475,.38,.73)
				head.position = Vector3(0,.661,.34)
			"monkey":
				body.position = Vector3(0,.79,0)
				body.scale = Vector3(.417,.57,.352)
				head.position = Vector3(0,1.535,.052)
				a.tail.position = Vector3(0,.52,-.25)
			"elephant":
				body.scale = Vector3(.685,.686,.904)
				head.position = Vector3(0,1.19,.671)
			"lobster", "lizard":
				body.scale = Vector3(.366,.303,.71)
				head.position = Vector3(0,.435,.565)
			"pig":
				body.scale = Vector3(.61,.541,.73)
			"hamster":
				body.scale = Vector3(.503,.501,.57)
				body.position.y = .49
				head.position = Vector3(0,.82,.38)
			"cat":
				body.scale = Vector3(.353,.377,.622)
				head.position = Vector3(0,1.039,.465)
			"dog", "collie", "skater":
				body.scale = Vector3(.42,.41,.76)
				head.position.y = 1.09
				if kind == "collie":
					body.scale.y = .49
					body.position.y += .07
					head.position.y += .14
		if kind != "duck":
			_legs(a,fur,belly)
	var shape: Vector3 = {"horse":Vector3(.87,1.22,1.17), "elephant":Vector3(1.28,1.31,1.09),
		"cat":Vector3(1.14,1,.96), "monkey":Vector3(1.27,1.1,1.02), "lobster":Vector3(.93,.73,.98),
		"lizard":Vector3(1.15,.79,1.22), "snake":Vector3(1.16,.83,1.09), "mouse":Vector3(.86,.9,.92),
		"dog":Vector3(1.08,1.06,1.03), "hamster":Vector3(1.11,1.02,.91)}.get(kind,Vector3(1,1,.93))
	Toon.sphere(head,.45,Vector3.ZERO,fur,shape)
	for side in [-1,1]:
		_eye(a,side,shape)
		match kind:
			"cat", "horse", "collie", "pig":
				var ear := Toon.cylinder(head,.199,.455,Vector3(side*.289,.4,0),BROWN if kind == "collie" else fur,.022)
				ear.rotation.z = -side*(.77 if kind=="pig" else .31)
				Toon.cylinder(ear,.107,.27,Vector3(0,.012,.077),PINK,.01)
			"dog", "skater":
				Toon.sphere(head,.233,Vector3(side*.43,.032,.002),BROWN,Vector3(.72,1.81,1.18)).rotation.z = side*.25
			"elephant":
				Toon.sphere(head,.52,Vector3(side*.599,.031,-.063),fur,Vector3(1,1.24,.43))
				Toon.sphere(head,.423,Vector3(side*.64,.07,.047),Color("d59eb2"),Vector3(1,1.15,.37))
				Toon.sphere(head,.093,Vector3(side*.26,-.228,.47),CREAM,Vector3(1,1,1.87)).rotation.x = .46
			"lobster":
				Toon.sphere(head,.129,Vector3(side*.47,-.08,.06),fur,Vector3(2.54,.93,1)).rotation.z = side*.4
				var claw := Toon.sphere(head,.32,Vector3(side*.745,.116,.35),fur,Vector3(1,1.03,1.18))
				for half in [-1,1]:
					Toon.cylinder(claw,.182,.517,Vector3(0,half*.193,.41),fur,.02).rotation.x = PI/2-half*.28
				Toon.cylinder(head,.022,.94,Vector3(side*.24,.56,.09),fur).rotation.z = -side*.35
				Toon.sphere(head,.057,Vector3(side*.401,.99,.09),GINGER)
				Toon.cylinder(head,.049,.4,Vector3(side*.171,.28,.301),fur)
			"hamster", "mouse", "monkey":
				var r := .31 if kind=="mouse" else .245 if kind=="monkey" else .169
				var ear := Toon.sphere(head,r,Vector3(side*(.56 if kind=="monkey" else .36),.06 if kind=="monkey" else .33,0),fur,Vector3(1,1,.63))
				Toon.sphere(ear,r*.73,Vector3(0,0,r*.61),PINK,Vector3(1,1,.47))
	_features(a,fur)
	for mesh in a.root.find_children("*","MeshInstance3D",true,false):
		var material := mesh.material_override as StandardMaterial3D
		mesh.material_override = CartoonCharacter._cel_finish(material.albedo_color)

func _eye(a: Animal, side: int, shape: Vector3) -> void:
	var eye := Node3D.new()
	a.head.add_child(eye)
	a.eyes.append(eye)
	eye.position = Vector3(side*.167,.091,.35*shape.z)
	if a.kind == "lobster":
		eye.position = Vector3(side*.173,.47,.31)
	elif a.kind == "lizard":
		eye.position = Vector3(side*.293,.219,.245)
	if a.kind == "monkey":
		Toon.sphere(eye,.242,Vector3(0,0,-.094),Color("ffcc8d"),Vector3(1,1.13,.57))
	if a.kind in ["hamster","mouse"]:
		eye.scale.x = .89
	Toon.sphere(eye,.182,Vector3.ZERO,INK,Vector3(1,1.12,.71))
	Toon.sphere(eye,.168,Vector3(0,0,.021),Color.WHITE,Vector3(1,1.12,.72))
	var pupil := Toon.sphere(eye,.077,Vector3(-side*.019,-.003,.136),INK,Vector3(.93,1.19,.51))
	Toon.sphere(pupil,.024,Vector3(-.019,.026,.07),Color.WHITE)
	if a.kind not in ["lobster","lizard"]:
		var tilt := .21 if a.kind in ["cat","monkey"] else -.16
		Toon.sphere(a.head,.105,eye.position+Vector3(0,.236,-.033),INK,Vector3(1,.18,.3)).rotation.z = side*tilt

func _legs(a: Animal, fur: Color, belly: float) -> void:
	var kind := a.kind
	var radius := .215 if kind == "elephant" else .072 if kind in ["lizard","lobster","mouse"] else .124
	for side in [-1,1]:
		for end in [-1,1]:
			var leg := Node3D.new()
			a.root.add_child(leg)
			var length := belly
			leg.position = Vector3(side*.244,belly,end*.354)
			if kind == "elephant":
				leg.position = Vector3(side*.34,belly,end*.453)
			elif kind == "monkey":
				leg.position = Vector3(side*.166,.48,0) if end<0 else Vector3(side*.357,1.08,.053)
				length = .48 if end<0 else .65
				leg.rotation.z = side*.46 if end>0 else side*.09
			elif kind == "horse":
				leg.position.z = end*.54
			elif kind in ["lizard","lobster"]:
				leg.rotation.z = side*.73
				length *= 1.25
			Toon.cylinder(leg,radius,length,Vector3.DOWN*length*.5,fur,radius*1.23)
			var paw: Color = INK if kind in ["horse","pig"] else CREAM if kind in ["dog","collie","cat","monkey","hamster","elephant"] else fur
			Toon.sphere(leg,radius*1.25,Vector3(0,-length+radius*.68,.036),paw,Vector3(1,.67,1.21))
			a.limbs.append(leg)

func _features(a: Animal, fur: Color) -> void:
	var head := a.head
	var kind := a.kind
	match kind:
		"elephant":
			a.trunk = Node3D.new()
			head.add_child(a.trunk)
			a.trunk.position = Vector3(0,-.128,.47)
			for i in range(13):
				var arc := i/12.0*2.47
				Toon.sphere(a.trunk,.194-.006*i,Vector3(0,-.577*sin(arc),.45*(1-cos(arc))),fur.darkened(.06 if i%3==2 else 0))
			Toon.sphere(a.trunk,.066,Vector3(0,-.276,.881),INK)
			for i in range(3):
				Toon.sphere(head,.072,Vector3((i-1)*.066,.577,0),INK,Vector3(.55,1.46,.69)).rotation.z = (1-i)*.49
		"lobster":
			for i in range(4):
				Toon.sphere(a.root,.35,Vector3(0,.384,.26-i*.258),fur.darkened(.09*i),Vector3(1.15,.91,.77))
			for side in [-1,0,1]:
				Toon.sphere(a.tail,.26,Vector3(side*.22,0,-.364),fur,Vector3(.64,.39,1.29)).rotation.y = -side*.58
			Toon.sphere(head,.095,Vector3(0,-.047,.439),INK,Vector3(1,.53,.43))
		"lizard":
			Toon.cylinder(a.tail,.226,1.48,Vector3(0,0,-.64),fur,.012).rotation.x = -PI/2
			for i in range(6):
				Toon.cylinder(a.root,.115,.34,Vector3(0,.726,.26-.163*i),CREAM,.01)
			for side in [-1,1]:
				for i in range(4):
					Toon.sphere(a.root,.068,Vector3(side*.35,.409,.234-.17*i),Color("ffcf47"))
			Toon.sphere(head,.22,Vector3(0,-.126,.327),CREAM,Vector3(1.55,.56,1))
			Toon.sphere(head,.2,Vector3(0,-.073,.443),INK,Vector3(1,.124,.52))
		"snake":
			Toon.sphere(head,.213,Vector3(0,-.127,.29),CREAM,Vector3(1.55,.5,1))
			for side in [-1,1]:
				Toon.sphere(head,.033,Vector3(side*.075,-.045,.484),INK)
		"pig":
			Toon.sphere(head,.217,Vector3(0,-.137,.409),Color("e86480"),Vector3(1.29,.85,.79))
			for side in [-1,1]:
				Toon.sphere(head,.052,Vector3(side*.088,-.13,.561),INK)
				Toon.sphere(head,.099,Vector3(side*.306,-.107,.314),Color("e67585"),Vector3(1,.65,.49))
				Toon.sphere(a.root,.206,Vector3(side*.543,.63,-.11),BROWN,Vector3(.33,.89,1.32))
			Toon.torus(a.tail,.075,.138,Vector3(0,.12,-.18),fur).rotation.z = PI/2
		"duck":
			Toon.sphere(head,.251,Vector3(0,-.131,.469),GINGER,Vector3(1,.39,1.26))
			Toon.sphere(head,.238,Vector3(0,-.196,.487),BROWN,Vector3(1,.17,1.17))
			Toon.sphere(head,.242,Vector3(0,-.223,.467),GINGER,Vector3(1,.2,1.17))
			for side in [-1,1]:
				Toon.sphere(a.root,.25,Vector3(side*.42,.255,-.087),fur.darkened(.16),Vector3(.59,.78,1.99)).rotation.x = .27
			Toon.sphere(a.root,.2,Vector3(0,.306,-.58),fur,Vector3(1,.55,1.84)).rotation.x = .48
		"horse":
			var mane := Color("40223a") if fur == BROWN else Color("a66133")
			for i in range(6):
				Toon.sphere(a.root,.209,Vector3(0,2.08-.162*i,.343-.071*i),mane,Vector3(.88,1.7,1.29))
			Toon.sphere(head,.214,Vector3(0,.473,.16),mane,Vector3(1.41,.81,1.2)).rotation.z = .3
			Toon.sphere(head,.31,Vector3(0,-.244,.345),fur,Vector3(.95,1.29,1.45)).rotation.x = -.48
			Toon.sphere(head,.312,Vector3(0,-.443,.667),Color("d9a077"),Vector3(1.12,.87,.98))
			for side in [-1,1]:
				Toon.sphere(head,.058,Vector3(side*.134,-.4,.94),INK)
			Toon.sphere(head,.119,Vector3(0,-.554,.946),INK,Vector3(1,.13,.31))
			Toon.sphere(a.tail,.226,Vector3(0,-.216,-.321),mane,Vector3(.77,2.56,.86)).rotation.x = .41
		"cat", "hamster", "mouse", "monkey":
			var snout := Color("ffcb80") if kind=="monkey" else CREAM
			for side in [-1,1]:
				Toon.sphere(head,.17,Vector3(.112*side,-.142,.34),snout,Vector3(1.1,.85,.84))
				if kind != "monkey":
					for i in range(3):
						Toon.box(head,Vector3(.39,.015,.019),Vector3(side*.349,-.117-i*.049,.451),INK).rotation.z = side*(.24-i*.24)
			Toon.sphere(head,.077,Vector3(0,-.073,.489),PINK if kind != "monkey" else INK,Vector3(1,.71,.61))
			Toon.sphere(head,.094,Vector3(0,-.211,.439),INK,Vector3(1,.41,.35))
			if kind == "monkey":
				Toon.sphere(a.root,.33,Vector3(0,.765,.228),snout,Vector3(.82,1.31,.48))
				Toon.sphere(head,.169,Vector3(.034,.466,.087),fur,Vector3(.7,1.56,1)).rotation.z = .71
				Toon.sphere(a.tail,.082,Vector3(0,.18,-.351),fur,Vector3(1,1,5.46)).rotation.x = .47
				Toon.torus(a.tail,.158,.288,Vector3(0,.579,-.752),fur).rotation.z = PI/2
			elif kind == "hamster":
				for side in [-1,1]:
					Toon.sphere(head,.204,Vector3(side*.302,-.123,.263),CREAM)
					Toon.box(head,Vector3(.062,.115,.073),Vector3(side*.035,-.247,.474),Color.WHITE)
			elif kind == "mouse":
				Toon.sphere(a.tail,.041,Vector3(0,.116,-.5),PINK,Vector3(1,1,15)).rotation.x = .2
			else:
				Toon.sphere(a.root,.251,Vector3(0,.626,.463),CREAM,Vector3(1,1.23,.58))
				if fur == INK:
					Toon.sphere(head,.154,Vector3(0,.151,.341),CREAM,Vector3(.49,1.61,.63))
				elif fur == CREAM:
					Toon.sphere(head,.232,Vector3(-.28,.242,.147),GINGER)
					Toon.sphere(a.root,.226,Vector3(.2,.833,-.19),INK)
				for i in range(3):
					Toon.sphere(head,.054,Vector3((i-1)*.11,.34,.248),fur.darkened(.36),Vector3(.78,1.55,1.24))
				for i in range(9):
					Toon.sphere(a.tail,.097,Vector3(0,i*.116,-.28*sin(i*.36)),CREAM if i%3==2 else fur)
		_:
			Toon.sphere(head,.242,Vector3(0,-.162,.412),CREAM,Vector3(1.13,.82,1.18))
			Toon.sphere(head,.11,Vector3(0,-.113,.685),INK,Vector3(1.2,.88,1))
			Toon.sphere(head,.164,Vector3(0,-.276,.577),INK,Vector3(1,.67,.53))
			a.tongue = Toon.sphere(head,.099,Vector3(0,-.35,.62),PINK,Vector3(1,1.31,.52))
			Toon.sphere(a.tail,.158,Vector3(0,.213,-.278),fur,Vector3(.74,2.49,.73)).rotation.x = -.72
			Toon.sphere(a.tail,.122,Vector3(0,.514,-.556),CREAM)
			Toon.torus(a.root,.35,.43,Vector3(0,.767,.49),Color("1ebeb6"))
			Toon.cylinder(a.root,.105,.067,Vector3(0,.618,.861),Color("ffbc35")).rotation.x = PI/2
			for side in [-1,1]:
				Toon.sphere(a.root,.245,Vector3(.34*side,.76,-.142),BROWN,Vector3(.46,1,.86))
			if kind == "collie":
				for i in range(8):
					Toon.sphere(a.root,.212,Vector3(.369*cos(i*.785),.92+.35*sin(i*.785),.453),CREAM)
				Toon.sphere(head,.15,Vector3(0,.29,.285),CREAM,Vector3(.54,1.11,.68))
			elif kind == "skater":
				Toon.sphere(head,.521,Vector3(0,.328,0),Color("873cbc"),Vector3(1,.64,1))
				Toon.sphere(head,.482,Vector3(0,.354,.257),Color("ffcc35"),Vector3(1,.095,1))

func _process(delta: float) -> void:
	if not is_instance_valid(focus):
		return
	_clock += delta
	_wheel.rotation.z = _clock*3.2
	var viewer := get_viewport().get_camera_3d()
	if not viewer:
		return
	for a in animals:
		a.root.visible = viewer.global_position.distance_squared_to(a.origin) < 92*92
		if not a.root.visible:
			continue
		var cycle := _clock*a.pace + a.phase
		var step := _clock*8 + a.phase
		var dir := Vector3(cos(a.angle),0,-sin(a.angle))
		a.root.position = a.origin + dir*a.radius*sin(cycle)
		a.root.rotation.y = a.angle + (atan(cos(cycle)*4.5) if a.radius > 0 else 0.0)
		if is_finite(a.presentation_yaw):
			a.root.rotation.y = a.presentation_yaw + .13*sin(cycle)
		var interested := focus.controls_enabled and a.root.position.distance_squared_to(focus.position) < 25
		var glance := a.root.to_local(focus.position)
		a.head.rotation.y = clampf(atan2(glance.x,glance.z),-.91,.91) if interested else .19*sin(cycle*2)
		a.head.rotation.z = .18 if interested else .06*sin(cycle)
		var blink := clampf(absf(fmod(_clock+a.phase,3.64)-1.82)*14,.055,1)
		for eye in a.eyes:
			eye.scale.y = blink
		if a.trunk:
			a.trunk.rotation.x = -.28+.34*sin(cycle*3)
			a.trunk.rotation.z = .26*cos(cycle*2)
		if a.tongue:
			if a.kind == "snake":
				a.tongue.scale.z = .51+.45*sin(step*2.7)
			else:
				a.tongue.position.y = -.35+.037*sin(step*1.6)
		a.tail.rotation.y = sin(step*(1.65 if interested else .6))*.79
		if a.kind == "skater":
			_board.position = a.root.position-Vector3.UP*.177
		elif a.kind == "monkey":
			a.root.position.y += absf(sin(step*.45))*.62
			a.limbs[1].rotation.z = -1.75+.9*cos(step*.9)
			a.limbs[3].rotation.z = 1.75-.9*cos(step*.9)
		elif a.kind == "duck":
			a.root.position.y += sin(cycle*2)*.088
		elif a.kind == "lobster":
			a.root.rotation.y = PI+.24*sin(cycle)
			for i in range(a.limbs.size()):
				a.limbs[i].rotation.z = (-1 if i<2 else 1)*(.67+.14*sin(2*step+i))
		else:
			for i in range(a.limbs.size()):
				var walking := absf(cos(cycle)) if a.radius > 0 else 1.0 if a.kind == "hamster" else 0.0
				a.limbs[i].rotation.x = sin(step)*walking*(.48 if i in [0,3] else -.48)
	_board.visible = viewer.global_position.distance_squared_to(Vector3(-34,0,125)) < 92*92
