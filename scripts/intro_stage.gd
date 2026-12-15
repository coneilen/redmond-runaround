extends Node3D
## The Great Donut Getaway. Stage coordinates face the lens (+Z); the whole
## set moves between real landmarks. Every pose is sampled from absolute time.

const MART := Vector3(-48, 0.13, -9)
const FRONT_ROW := ["Chau", "Eric", "Eirini", "Zeke", "Colin", "Elsy", "Hansel", "Omotola", "Theo", "John"]
var lineup: Array[String] = []
var riser: Node3D
var bus: Node3D
var actors: Dictionary[String, CartoonCharacter] = {}
var camera: Camera3D
var donut: Node3D
var cup: Node3D
var mascot: Node3D
var car: Node3D
var wheels: Array[Node3D] = []
var toll: Node3D
var price: Label3D
var scorecard: Node3D
var dust: Array[MeshInstance3D] = []
var sequence := -1

func build(lens: Camera3D, pastry: MeshInstance3D) -> void:
	camera = lens
	donut = pastry.duplicate() as Node3D
	add_child(donut)
	donut.show()
	lineup.assign(FRONT_ROW)
	for profile in CastData.PEOPLE:
		var person: String = profile.name
		if person not in FRONT_ROW:
			lineup.append(person)
		var actor := CartoonCharacter.new()
		actor.name = person
		add_child(actor)
		actor.configure(profile, false)
		actors[person] = actor
	riser = Toon.box(self,Vector3(19,1.95,1.86),Vector3(0,0.975,-2.02),Color("7d4e4d"))
	Toon.box(riser, Vector3(19.1,0.14,1.95), Vector3.UP*0.91, Color("e2a660"))
	bus = Node3D.new()
	add_child(bus)
	CarVisual.build(bus, Color("ffb11d"), "bus")
	var axle := CarVisual.axle("bus")
	for x in [-axle.x, axle.x]:
		for z in [-axle.y, axle.y]:
			var wheel := Node3D.new()
			wheel.position = Vector3(x,-0.22,z)
			bus.add_child(wheel)
			CarVisual.wheel_mesh(wheel)
	cup = Node3D.new()
	add_child(cup)
	Toon.cylinder(cup, 0.25, 0.68, Vector3.ZERO, Color("fff0d5"), 0.32)
	Toon.cylinder(cup, 0.30, 0.33, Vector3.ZERO, Color("ed455d"), 0.32)
	Toon.cylinder(cup, 0.37, 0.12, Vector3.UP * 0.35, Color("312039"))
	Toon.torus(cup, 0.06, 0.12, Vector3(0,0,0.31), Color("ffcb33")).rotation.x = PI/2
	_build_mascot()
	car = Node3D.new()
	add_child(car)
	CarVisual.build(car, Color("ed4545"))
	for x in [-1.05, 1.05]:
		for z in [-1.35, 1.35]:
			var wheel := Node3D.new()
			wheel.position = Vector3(x,-0.22,z)
			car.add_child(wheel)
			CarVisual.wheel_mesh(wheel)
			wheels.append(wheel)
	toll = Toon.box(self, Vector3(3.7,1.66,0.15), Vector3.ZERO, Color("292340"))
	Toon.box(toll, Vector3(3.52,1.48,0.12), Vector3(0,0,0.08), Color("a32b54"))
	Toon.cylinder(toll, 0.084, 3.8, Vector3(0,-1.9,-0.1), Color("79452e"))
	price = Toon.label(toll, "", Vector3(0,0,0.17), 40, Color("ffed7d"))
	scorecard = Toon.box(self, Vector3(1.35,1.1,0.11), Vector3.ZERO, Color("fff9d0"))
	Toon.cylinder(scorecard,0.055,0.91,Vector3(0,-0.93,-0.04),Color("764533"))
	Toon.label(scorecard, "10", Vector3(0,0,0.08), 64, Color("f74a50"))
	for i in range(10):
		dust.append(Toon.sphere(self, 0.4, Vector3.ZERO, Color("ffefcf")))

func _build_mascot() -> void:
	mascot = Node3D.new()
	add_child(mascot)
	var ink := Color("272138")
	var fur := Color("787892")
	var cream := Color("fff0cd")
	Toon.sphere(mascot, 0.41, Vector3(0,0.46,0), fur, Vector3(1,1.15,0.85))
	Toon.sphere(mascot, 0.28, Vector3(0,0.42,0.176), cream)
	Toon.sphere(mascot, 0.56, Vector3(0,1,0), fur, Vector3(1.14,0.91,0.86))
	for side in [-1,1]:
		var ear := Toon.cylinder(mascot, 0.23, 0.47, Vector3(side*0.43,1.38,0), ink, 0.04)
		ear.rotation.z = -side*0.34
		Toon.sphere(mascot, 0.25, Vector3(side*0.26,1.04,0.374), ink, Vector3(1.25,0.8,0.46)).rotation.z = side*0.16
		Toon.sphere(mascot, 0.127, Vector3(side*0.216,1.08,0.472), Color.WHITE)
		Toon.sphere(mascot, 0.063, Vector3(side*0.194,1.09,0.584), ink)
		Toon.sphere(mascot, 0.18, Vector3(side*0.23,0.126,0.13), ink, Vector3(1,0.69,1.2))
		Toon.sphere(mascot, 0.14, Vector3(side*0.435,0.61,0.26), ink)
	Toon.sphere(mascot, 0.234, Vector3(0,0.84,0.438), cream, Vector3(1.16,0.86,0.8))
	Toon.sphere(mascot, 0.108, Vector3(0,0.92,0.61), ink)
	Toon.sphere(mascot, 0.089, Vector3(0,0.771,0.61), ink, Vector3(1.04,0.7,0.31))
	for i in range(6):
		Toon.sphere(mascot, 0.18, Vector3(0.23+i*0.105,0.29+i*0.105,-0.27), ink if i%2 else fur)

func perform(next: int, fraction: float) -> void:
	if sequence != next:
		for actor in actors.values():
			actor.hide()
		for prop in [donut, cup, mascot, car, toll, scorecard, bus, riser]:
			prop.hide()
		sequence = next
	# Poses use the original 3.2-unit choreography, independent of shot length.
	var t := fraction * 3.2
	for puff in dust:
		puff.hide()
	rotation.y = 0.0
	match sequence:
		0: _mart(0)
		1: _mart(t)
		2: _coffee(t)
		3: _school(t)
		4: _pursuit(t)
		5: _toll_booth(t)
		6: _toll_booth(3.2+t)
		7: _photo(t)
		8: _photo(minf(4.4, 3.2+t))

func _frame(eye: Vector3, aim: Vector3, fov: float, roll := 0.0) -> void:
	camera.position = eye
	camera.basis = Basis.looking_at(aim - eye)
	camera.rotate_object_local(Vector3.BACK, roll)
	camera.fov = fov

func _actor(person: String, pos: Vector3, time: float, arms := 0.0, run := 0.0, turn := 0.0) -> CartoonCharacter:
	var a := actors[person]
	a.show()
	var stride := sin(16*time)*run
	a.position = pos + Vector3.UP * (0.23*absf(stride))
	a.rotation = Vector3(0, PI + turn, 0)
	a.left_leg.rotation.x = stride
	a.right_leg.rotation.x = -stride
	a.left_arm.rotation = Vector3(-stride,0,-0.13-arms)
	a.right_arm.rotation = Vector3(stride,0,0.13+arms)
	a.head_root.rotation = Vector3(0,0,0.054*sin(5*time))
	a.head_root.position.y = a.neck_offset + 0.035*sin(6*time)
	if person == "John":
		a.right_arm.rotation = Vector3(0.93,0,0.16)
	a.mouth.scale.y = 0.84 + 0.23*cos(9*time)
	for eye in a.eyes:
		eye.scale.y = clampf(absf(fmod(time + person.length()*0.23, 2.5)-1.25)*16, 0.06, 1)
	return a

func _ring(pos: Vector3, spin: float, tilt := PI/2, size := 1.0) -> void:
	donut.show()
	donut.position = pos
	donut.basis = Basis(Vector3.RIGHT, tilt) * Basis(Vector3.UP, spin)
	donut.scale = Vector3.ONE * size

func _coon(pos: Vector3, tilt: float, size := 1.0) -> void:
	mascot.show()
	mascot.position = pos
	mascot.rotation = Vector3(0,0,tilt)
	mascot.scale = Vector3.ONE * size

func _poof(origin: Vector3, age: float) -> void:
	if age < 0.0 or age >= 0.7:
		return
	for i in range(dust.size()):
		var angle := TAU*i/dust.size()
		var p := dust[i]
		p.show()
		p.position = origin + Vector3(cos(angle)*(0.4+age*4),0.23+age*(i%3),sin(angle))
		p.scale = Vector3.ONE * (1.45-age*2)

func _mart(t: float) -> void:
	position = MART
	var dive := smoothstep(0,1.53,t)
	var fall := clampf((t-1.22)/0.78,0,1)
	var roll := maxf(0,t-2)
	var x := -10 + 3*fall + 15*roll
	var y := 9.22 - 6.74*fall*fall + 0.92*absf(sin(roll*7))*exp(-2*roll)
	_ring(Vector3(x,y,-5.25+fall*6), sin(27*t)*0.12*dive - 6*roll)
	_poof(Vector3(-7,0,0.75), t-2)
	var panic := smoothstep(1.3,1.65,t)
	var clerk := _actor("Eirini", Vector3(-2.5, maxf(0,sin((t-1.55)*5))*panic,-1.5), t, panic*2.27)
	clerk.mouth.scale.y = 1.0 + panic*1.35
	clerk.head_root.rotation.y = 0.61 - smoothstep(2.1,2.54,t)*1.12
	_actor("Axel", Vector3(-9,0,-2), t+0.2, 1.96*panic)
	_actor("Chau", Vector3(0.2,0,-2.1), t, 1.2*panic,0,-0.52)
	if t < 1.6:
		_frame(Vector3(-19,24,29).lerp(Vector3(-11,10,3),dive), Vector3(-3,5,-6).lerp(Vector3(-9,8.7,-5),dive), 55-12*dive, 0.1*(1-dive))
	else:
		_frame(Vector3(-6,1.1,9), Vector3(-6+smoothstep(1.9,2.9,t)*4,2.55,0), 48, -0.065)

func _coffee(t: float) -> void:
	position = Vector3(35,0.14,3)
	rotation.y = PI
	var jump := clampf((t-0.8)/1.6,0,1)
	var alarm := smoothstep(0.64,0.94,t)
	var zeke := _actor("Zeke", Vector3(0,0,0), t, 1.04 + alarm*1.17)
	zeke.head_root.rotation.x = -0.17*sin(jump*PI)
	zeke.mouth.scale.y = 1.0 - alarm*0.9
	var regular := _actor("John",Vector3(2.32,0,-0.26),t,1.52*alarm,0,-0.31)
	regular.head_root.rotation.z = -0.18*alarm
	_actor("Eric",Vector3(-2.96,0,-0.62),t+0.7,alarm*1.8)
	cup.show()
	cup.position = Vector3(-1.18*(1-jump),lerpf(1.67,3.25,jump)+3.1*sin(jump*PI),0.13)
	cup.rotation.z = -TAU*jump
	if t < 1.6:
		_ring(Vector3(-11+t*14,2.48,2.9),-t*5.6)
		_frame(Vector3(0,1.45,9.5),Vector3(0,2.38,0),40)
	else:
		donut.hide()
		var down := smoothstep(1.6,2.47,t)
		_frame(Vector3(0.44,3.02,6.4-.78*down),Vector3(0,4.33-1.84*down,0),41-5*down,0.03)

func _school(t: float) -> void:
	position = Vector3(-35,0.08,61)
	rotation.y = PI
	var jump := clampf((t-0.44)/1.52,0,1)
	var cheer := smoothstep(1.67,1.98,t)
	bus.show()
	bus.position = Vector3(-7.1,0.65,-4)
	bus.rotation.y = PI/2
	_actor("Theo", Vector3(-3.34,0,-1.45),t,0.81+0.46*sin(9*t))
	_actor("Elsy", Vector3(-1.83,0,-1.53),t,1.92*sin(jump*PI))
	var teacher := _actor("Omotola",Vector3(3.65,0.25*absf(sin(8*t))*cheer,-0.35),t,2.1*cheer,0,-0.26)
	teacher.head_root.rotation.y = 0.3
	# A brief speed ramp lets the audience see the flip through the hole.
	var beat := t-1.2
	var travel := beat*(0.85+7.4*beat*beat)
	_ring(Vector3(travel,2.48,0),-travel/2.48)
	# Rotate around the belly, not the feet, to clear the inside of the ring.
	_coon(Vector3(0,0.8+1.68*sin(jump*PI),-2.42+4.84*jump),-TAU*jump)
	mascot.position -= mascot.basis.y*0.8
	scorecard.visible = cheer > 0
	scorecard.position = Vector3(4.54,0.43+3.04*cheer,0.4)
	scorecard.rotation.z = -0.12
	if t < 1.82:
		_frame(Vector3(-1.7+t,2.0,12.4-1.5*t),Vector3(-0.35,2.18,0),45,-0.045)
	else:
		_frame(Vector3(2,1.65,9.5),Vector3(1.86,1.93,1),37-t)

func _pursuit(t: float) -> void:
	position = Vector3(40,0.15,-55)
	var x := -22+14*t
	var bounce := 0.06*absf(sin(16*t))
	car.show()
	car.position = Vector3(x,0.66+bounce,0)
	car.rotation.y = -PI/2
	for wheel in wheels:
		wheel.rotation.x = -x/0.43
	_coon(Vector3(x,2.04+bounce,0),0.1*sin(8*t),0.91)
	_ring(Vector3(x+7,2.48,0),-x/2.48)
	var colin := _actor("Colin",Vector3(x-5-t*1.6,0,0),t,0,1,1.29)
	colin.mouth.scale.y = 0.18
	var crowd := ["Adhiraj", "Camilo", "Chaitanya", "Jaimin", "Adrien", "Tola"]
	for i in range(crowd.size()):
		var spot := -19.0 + i*6.4
		var react := smoothstep(spot-8, spot, x)
		var fan := _actor(crowd[i], Vector3(spot,0,-8.2),t+i,react*1.95)
		fan.head_root.rotation.y = clampf((x-spot)*0.085,-0.55,0.55)
	if t < 1.6:
		_frame(Vector3(x+6,1.42,8.7),Vector3(x+2.2,1.78,0),41,0.07)
	else:
		var reveal := smoothstep(1.6,2.58,t)
		_frame(Vector3(x-1-5*reveal,2.05,9.2),Vector3(x-1-8*reveal,1.69,0),42,-0.047)

func _toll_booth(t: float) -> void:
	position = Vector3(164,0,36)
	var hit := smoothstep(3.17,3.32,t)
	var flip := smoothstep(4.14,4.68,t)
	_actor("David", Vector3(-4.62,0,-1.26),t,1.34*hit,0,0.4)
	_actor("Lin", Vector3(-6.35,0,-1.46),t,2.13*hit,0,0.3)
	var boss := _actor("Hansel", Vector3(0,0,0),t,1.2+1.13*hit)
	boss.mouth.scale.y = 1.0 - hit*0.96
	boss.head_root.rotation.z += hit*0.15
	var aide := _actor("Andrew",Vector3(3.4,0,0),t,0.0,0,-0.12)
	aide.left_arm.rotation = Vector3(0.71,0,0.24)
	aide.right_arm.rotation.z = 1.34
	toll.show()
	toll.position = Vector3(2.27,4.32+0.09*sin(t*6),-0.26)
	toll.rotation.y = (flip - (1 if flip >= 0.5 else 0))*PI
	price.text = "DONUT TOLL\n$5" if flip < 0.5 else "HOLE FEE\n$10"
	var flight := clampf((t-1.6)/1.6,0,1)
	var settle := maxf(0,t-3.2)
	var center := Vector3(-10*pow(1-flight,2),2.48-1.53*flight+5.8*sin(PI*flight)+0.54*absf(sin(10*settle))*exp(-4*settle),0)
	_ring(center,-flight*5+0.4*settle,(1-smoothstep(0.12,0.74,flight))*PI/2,0.91)
	_poof(Vector3.ZERO,settle if t>=3.2 else -1.0)
	if t < 1.6:
		_frame(Vector3(-1,1.22,9.35-t),Vector3(1.74,2.47,0),42)
	elif t < 3.2:
		_frame(Vector3(-2,2.2,14),Vector3(-1.1,3.98,0),46,0.06)
	else:
		var punch := smoothstep(3.2,3.55,t)
		_frame(Vector3(-1.1,3.68,10.8-punch),Vector3(1.1,2.43,0),40-3*punch,0.04*exp(-6*settle)*sin(36*settle))

func _photo(t: float) -> void:
	position = MART
	riser.show()
	var rush := 1.0 - smoothstep(0,1.4,t)
	for i in range(lineup.size()):
		var back := i >= FRONT_ROW.size()
		var x := (i%10-4.5)*1.74 + (0.35 if back else -0.15)
		var spot := Vector3(x*(1+0.98*rush),1.95 if back else 0.0,-2.02 if back else 0.0)
		var pose := _actor(lineup[i], spot, t+i,0.28+0.22*sin(t*5+i),rush,-0.028*x)
		if back:
			pose.left_arm.rotation.z = -2.38 - 0.31*sin(t*8+i)
		if lineup[i] == "Andrew":
			pose.left_arm.rotation = Vector3(0.71,0,0.24)
		if lineup[i] == "Hansel":
			pose.mouth.scale.y = 0.1
		if rush < 0.05:
			for eye in pose.eyes:
				eye.scale.y = 1.0
	var jump := smoothstep(3.46,4.4,t)
	var pull := smoothstep(0,1.4,t)
	_frame(Vector3(0,3.8,9+10*pull),Vector3(0,2.55,0),41-7*pull,0.017*sin(4*t))
	_coon(camera.transform*Vector3(0,-3.15+2.22*jump,-3.25),-0.15*jump,1.06)
