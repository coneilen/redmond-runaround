class_name CartoonCharacter
extends Node3D

const Faces := preload("res://scripts/face_design.gd")

var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var head_root: Node3D
var walk_clock := 0.0
var person_name := ""
var tag: Label3D
var eyes: Array[Node3D] = []
var blink_time := 0.0
var mouth: Node3D
var speech_time := 0.0
var neck_offset := 0.0
static var _inks: Dictionary = {}

static func _cel_finish(color: Color) -> ShaderMaterial:
	if not _inks.has(color):
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://scripts/cel.gdshader")
		mat.set_shader_parameter("pigment",color)
		_inks[color] = mat
	return _inks[color]

func configure(profile: Dictionary, show_name: bool = true) -> void:
	person_name = profile.name
	var reference := Color(profile.skin)
	var warmth := smoothstep(0.46,0.91,reference.v)
	var skin := Color.from_hsv(lerpf(0.065,0.14,warmth),0.81,minf(reference.v*1.13,1.0))
	var hair := Color(profile.hair)
	var shirt := Color(profile.shirt)
	var accent := Color(profile.accent)
	var dark := Color("202a38")
	var pants := dark
	var proportions: Array = CastData.SHAPES[person_name]
	var cut: Vector4 = CastData.TAILOR[person_name]
	var leg_length: float = proportions[2]
	scale = Vector3(proportions[0], proportions[1], sqrt(proportions[0]))
	match person_name:
		"Zeke", "Tola", "Theo":
			pants = Color("3e5791")
		"Eirini", "Elsy", "Chau":
			pants = Color("493960")
		"Omotola", "Camilo", "Lin":
			pants = Color("414257")
		"David", "Chaitanya":
			pants = Color("645842")

	# Chunky silhouette and shared pivots keep every cast member animatable.
	var executive := person_name in ["Andrew", "Hansel"]
	var boss := person_name == "Hansel"
	var torso := Toon.cylinder(self, 0.45*cut.y, 0.76, Vector3(0, 1.16, 0), shirt, 0.40*cut.x)
	torso.scale.z = 0.73 / cut.x
	if person_name == "Colin":
		torso.rotation.x = .14
		torso.position.z = .065
	Toon.sphere(self, 0.42, Vector3(0, 1.43, 0), shirt, Vector3(1.1*cut.x,0.42,0.72))
	Toon.cylinder(self, 0.45*cut.y, 0.065, Vector3(0, 0.83, 0), dark).scale.z = 0.74 / cut.x
	Toon.torus(self, 0.19, 0.27, Vector3(0, 1.56, 0), accent).scale.z = 0.83
	if person_name == "Colin":
		_colin_suit(shirt, accent)
	elif executive:
		Toon.cylinder(self, 0.025, 0.59, Vector3(0,1.29,-0.285),accent if boss else Color("fff4df"),0.23).scale.z = 0.32
		for side in [-1,1]:
			Toon.box(self,Vector3(0.1,0.55,0.06),Vector3(side*0.15,1.28,-0.31),shirt.lightened(0.18)).rotation.z = -side*0.38
		if boss:
			Toon.box(self,Vector3(0.14,0.035,0.06),Vector3(-0.29,1.32,-0.276),Color("ffce47")).rotation.z = -0.21
			for side in [-1,1]:
				Toon.box(self,Vector3(0.098,0.19,0.04),Vector3(side*0.108,1.43,-0.354),Color("edf3ff")).rotation.z = side*0.46
		else:
			Toon.cylinder(self, 0.08, 0.43, Vector3(0,1.24,-0.354),accent,0.04).scale.z = 0.34
			Toon.box(self,Vector3(0.11,0.11,0.06),Vector3(0,1.45,-0.35),accent).rotation.z = PI/4
			var board := Toon.box(self,Vector3(0.49,0.62,0.06),Vector3(-0.33,1.13,-0.41),Color("904930"))
			board.rotation.z = 0.18
			Toon.box(board,Vector3(0.42,0.54,0.01),Vector3(0,0,-0.034),Color("fff5d9"))
			Toon.box(board,Vector3(0.21,0.09,0.05),Vector3(0,0.29,-0.05),dark)
			for i in range(4):
				Toon.box(board,Vector3(0.29,0.018,0.01),Vector3(0,0.13-i*0.09,-0.045),shirt)
	elif person_name == "Eirini":
		# Mart aprons and a stitched front pocket.
		var apron := Color("c8364d")
		Toon.torus(self,.26,.39,Vector3(0,1.5,0),accent).scale.z = 1.03
		Toon.box(self,Vector3(.16,.42,.06),Vector3(.24,1.34,-.34),accent).rotation.z = -.18
		for side in [-1,1]:
			Toon.box(self,Vector3(0.075,0.32,0.055),Vector3(side*0.174,1.44,-0.278),apron).rotation.z = -side*0.21
		Toon.cylinder(self,0.48,0.73,Vector3(0,1.01,0),apron,0.42).scale.z = 0.79
		Toon.box(self,Vector3(0.41,0.21,0.053),Vector3(0,0.89,-0.353),apron.lightened(0.19))
		Toon.torus(self,0.062,0.104,Vector3(0,1.19,-0.355),Color("ffb3bf")).rotation.x = PI/2
	elif person_name == "Zeke":
		Toon.cylinder(self,0.49,0.43,Vector3(0,0.91,0),Color("226b6e"),0.46).scale.z = 0.77
		Toon.box(self,Vector3(0.21,0.43,0.046),Vector3(0.19,0.9,-0.338),Color("ffebc6")).rotation.y = -0.31
		for side in [-1,1]:
			Toon.box(self,Vector3(0.15,0.12,0.07),Vector3(side*0.084,1.43,-0.34),accent).rotation.z = side*0.26
	elif person_name in ["Eric", "Jaimin"]:
		Toon.sphere(self,0.37,Vector3(0,1.41,0.26),shirt.lightened(0.11),Vector3(1.34,0.61,0.66))
		for side in [-1,1]:
			Toon.cylinder(self,0.018,0.32,Vector3(side*0.104,1.33,-0.33),accent)
			Toon.sphere(self,0.033,Vector3(side*0.104,1.17,-0.33),accent)
		Toon.box(self,Vector3(0.46,0.22,0.08),Vector3(0,1,-0.297),shirt.lightened(0.14))
	elif person_name in ["Omotola", "Elsy"]:
		Toon.torus(self,0.26,0.38,Vector3(0,1.49,0),accent).scale.z = 0.94
		Toon.box(self,Vector3(0.17,0.54,0.065),Vector3(-0.12,1.26,-0.326),accent).rotation.z = 0.23
		Toon.cylinder(self,0.54,0.38,Vector3(0,0.87,0),shirt,0.43).scale.z = 0.78
	elif person_name in ["Axel", "Adhiraj"]:
		Toon.box(self,Vector3(.36,.72,.07),Vector3(0,1.18,-.31),accent)
		for side in [-1,1]:
			Toon.box(self,Vector3(.14,.69,.08),Vector3(side*.2,1.18,-.338),shirt.lightened(.13)).rotation.z = -side*.24
			Toon.box(self,Vector3(.13,.16,.054),Vector3(side*.078,1.43,-.38),accent).rotation.z = side*.59
		if person_name == "Adhiraj":
			for y in [1.18,1.01]:
				Toon.sphere(self,.085,Vector3(0,y,-.391),Color("423447"),Vector3(.95,1,.4))
	elif person_name == "Adrien":
		Toon.box(self,Vector3(.41,.23,.04),Vector3(0,1.2,-.315),accent)
		for i in range(3):
			Toon.box(self,Vector3(.22,.017,.02),Vector3(0,1.13+i*.056,-.34),shirt).rotation.z = .18
	elif person_name not in ["Tola", "Camilo", "Chau", "Lin", "John", "Theo", "David"]:
		Toon.box(self,Vector3(0.17,0.16,0.045),Vector3(-0.20,1.22,-0.27),accent).rotation.y = 0.34
		for y in [1.13,1.3,1.47]:
			Toon.sphere(self,0.026,Vector3(0,y,-0.318),accent)
	Toon.cylinder(self, 0.15, 0.18, Vector3(0, 1.67, 0), skin)

	left_arm = _limb(Vector3(-0.54, 1.48, 0), shirt, skin, false)
	right_arm = _limb(Vector3(0.54, 1.48, 0), shirt, skin, false)
	left_leg = _limb(Vector3(-0.23, 0.82, 0), pants, dark, true)
	right_leg = _limb(Vector3(0.23, 0.82, 0), pants, dark, true)
	for arm in [left_arm, right_arm]:
		arm.position.x *= cut.x
		arm.scale = Vector3(cut.x,cut.z,cut.x)
	for leg in [left_leg,right_leg]:
		leg.position.x *= cut.w
		leg.scale.x = cut.w
		for item in leg.get_children():
			if item.position.y < -0.5:
				item.position.y -= .82*(leg_length-1.0)
			else:
				item.scale.y = 1.0 + .82*(leg_length-1.0)/.65
				item.position.y -= .41*(leg_length-1.0)

	head_root = Node3D.new()
	add_child(head_root)
	head_root.scale = Vector3(proportions[3], proportions[4], 1.0)
	Faces.sculpt(head_root, person_name, skin, hair, profile.beard)
	var nose := Toon.sphere(head_root, 0.14, Vector3(0, 2.052, -0.65), skin, Vector3(0.84*proportions[5], 0.67, 1.39*proportions[6]))
	if person_name in ["Colin", "Andrew", "Camilo", "Hansel", "Adrien"]:
		nose.rotation.x = -.23
		nose.scale.y *= 1.13
	if person_name == "Colin":
		head_root.position.z = .11
	var expression: Vector4 = Faces.EXPRESSION[person_name]
	blink_time = 1.0 + float(person_name.hash() % 300) * 0.01

	for side in [-1.0, 1.0]:
		var eye := Node3D.new()
		head_root.add_child(eye)
		eye.position = Vector3(side*expression.x,2.235,-0.52)
		eyes.append(eye)
		var height: float = proportions[7]
		Toon.sphere(eye,0.217,Vector3.ZERO,dark,Vector3(1,height,0.66))
		Toon.sphere(eye,0.207,Vector3(0,0,-0.016),Color("fffdf7"),Vector3(1,height,0.66))
		Toon.sphere(eye,0.043,Vector3(-side*0.041,-0.012,-0.154),Color("191221"),Vector3(1,1.09,0.51))
		if profile.style in ["long", "bangs"]:
			for i in range(2):
				Toon.box(eye,Vector3(0.021,0.099,0.029),Vector3(side*(0.126+0.048*i),0.19-0.047*i,-0.059),dark).rotation.z = -side*(0.33+0.46*i)
			Toon.sphere(head_root,0.052,Vector3(side*0.649,2.026,-0.091),accent)

	_smile(expression.w)
	mouth.scale.x *= proportions[8]

	_make_hair(profile.style, hair)
	if profile.glasses:
		Faces.glasses(head_root,person_name,profile.get("square_frames",false))
	preload("res://scripts/cast_details.gd").add_details(self, profile)
	# Keep both soles on the floor and scale the head around the neck.
	var rise := 0.82*(leg_length-1.0)
	for part in get_children():
		part.position.y += rise
	neck_offset = rise + 1.56*(1.0-head_root.scale.y)
	head_root.position.y = neck_offset
	for part in find_children("*", "MeshInstance3D", true, false):
		var base := part.material_override as StandardMaterial3D
		if base and base.shading_mode != BaseMaterial3D.SHADING_MODE_UNSHADED:
			part.material_override = _cel_finish(base.albedo_color)
	if show_name:
		tag = Toon.label(self, profile.name.to_upper(), Vector3(0, 3.39*head_root.scale.y+neck_offset, 0), 34, Color("fff4ce"))
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.pixel_size = 0.008
		tag.outline_size = 7

func _suit_depth(x: float, y: float) -> float:
	return -.14-.615*sqrt(maxf(0,1-pow(x/.63,2)-pow((y-1.014)/.557,2)))

func _colin_suit(jacket: Color, shirt: Color) -> void:
	# Low-slung round belly protrudes through an open suit jacket. Fit the
	# shirt panel, tie and belt to the same curved surface, including in profile.
	var belly := Vector3(0,1.014,-.14)
	Toon.sphere(self,1,belly,jacket,Vector3(.63,.557,.615))
	Toon.sphere(self,1,Vector3(0,.713,-.12),Color("1a2339"),Vector3(.57,.289,.535))
	Toon.sphere(self,1,Vector3(0,.70,-.15),Color("422e2c"),Vector3(.551,.09,.54))
	Toon.box(self,Vector3(.18,.114,.04),Vector3(0,.705,-.69),Color("e6b651"))
	for layer in range(3):
		var surf := SurfaceTool.new()
		surf.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in range(21):
			var t := i/20.0
			var y := 1.55-t*(.69 if layer==2 else .79)
			var half_width := .13 + .118*sin(PI*t*.84)
			if layer == 1:
				half_width -= .052
			if layer == 2:
				half_width = .046+.037*t if i < 20 else .001
			for j in range(11):
				var x := (j-5)*half_width/5
				surf.add_vertex(Vector3(x,y,_suit_depth(x,y)-.006-layer*.007))
				if i > 0 and j > 0:
					var k := i*11+j
					for index in [k-12,k-1,k-11,k-11,k-1,k]:
						surf.add_index(index)
		var strip := MeshInstance3D.new()
		strip.mesh = surf.commit()
		var material := Toon.material([jacket.lightened(.17),shirt,Color("293f69")][layer],true)
		material.cull_mode = BaseMaterial3D.CULL_DISABLED
		strip.material_override = material
		add_child(strip)
	for i in range(6):
		var y := 1.376-i*.082
		var z := _suit_depth(0,y)-.022
		Toon.sphere(self,.013,Vector3(-.018 if i%2 else .018,y,z),Color("97b8e5"))
	for side in [-1,1]:
		Toon.box(self,Vector3(.14,.245,.063),Vector3(.11*side,1.461,-.508),shirt).rotation = Vector3(.9,0,side*.52)
	Toon.box(self,Vector3(.115,.108,.081),Vector3(0,1.442,-.581),Color("293f69")).rotation.z = PI/4

func _smile(tilt: float) -> void:
	# A curved ribbon of teeth and a tapered lower lip that follow the cheeks.
	mouth = Node3D.new()
	head_root.add_child(mouth)
	mouth.position.y = 1.897
	var grin := 0.171
	if person_name in ["John", "Axel", "Elsy", "Lin"]:
		grin = 0.018
		mouth.scale.x = 0.79
	elif person_name in ["Adhiraj", "Andrew", "Chaitanya", "Eirini", "Camilo", "David"]:
		grin = 0.055
		mouth.scale.x = 0.82
	elif person_name in ["Hansel", "Colin", "Zeke", "Adrien", "Chau", "Jaimin", "Eric"]:
		grin = 0.115
	var teeth := .45 if person_name in ["Hansel", "Omotola", "Chaitanya"] else .82
	for band in range(3):
		var mesh := ImmediateMesh.new()
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in range(21):
			var t := (i-10)*0.1
			var y := (0.045 if grin > .08 else .023)*t*t + t*tilt
			var depth := -0.642 + 0.040*t*t
			var height := (1.0-t*t)*grin
			var levels := [y+0.008,y-0.011,y-0.011-height*teeth,y-0.021-height]
			for edge in [band,band+1]:
				mesh.surface_add_vertex(Vector3(t*0.25,levels[edge],depth+maxf(0,-levels[edge]-.05)*.2))
		mesh.surface_end()
		var part := MeshInstance3D.new()
		part.mesh = mesh
		var finish := Toon.material([Color("42203a"),Color("fff9e6"),Color("63223a")][band], true)
		finish.cull_mode = BaseMaterial3D.CULL_DISABLED
		part.material_override = finish
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mouth.add_child(part)

func _limb(pivot_pos: Vector3, limb_color: Color, end_color: Color, is_leg: bool) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = pivot_pos
	add_child(pivot)
	if is_leg:
		Toon.cylinder(pivot,0.16,0.65,Vector3(0,-0.31,0),limb_color,0.19)
		Toon.sphere(pivot,0.2,Vector3(0,-0.63,-0.09),end_color.lightened(0.12),Vector3(1,0.78,1.55))
		Toon.cylinder(pivot,0.195,0.084,Vector3(0,-0.756,-0.09),Color("ffedcf")).scale.z = 1.55
	else:
		pivot.position.x *= 0.88
		pivot.rotation.z = signf(pivot_pos.x)*0.12
		Toon.sphere(pivot,0.163,Vector3.ZERO,limb_color)
		Toon.cylinder(pivot,0.122,0.53,Vector3(0,-0.265,0),limb_color,0.162)
		Toon.cylinder(pivot,0.14,0.08,Vector3(0,-0.51,0),limb_color.lightened(0.25))
		Toon.sphere(pivot, 0.144, Vector3(0, -0.648, 0), end_color)
		for finger in [-1,0,1]:
			Toon.sphere(pivot,0.065,Vector3(finger*0.087,-0.735+absf(finger)*0.026,-0.062),end_color,Vector3(1,1.52,1.1))
		Toon.sphere(pivot,0.082,Vector3(0,-0.62,-0.125),end_color)
	return pivot

func _make_hair(style: String, color: Color) -> void:
	if style == "bald":
		Toon.sphere(head_root,0.52,Vector3(0,2.14,0.311),color,Vector3(1.12,0.39,0.53))
		for side in [-1, 1]:
			var lock := Toon.sphere(head_root, 0.24, Vector3(side*0.502, 2.28, 0.164), color, Vector3(0.48, 0.81, 1.31))
			lock.rotation.x = 0.48
		return
	var cropped := person_name in ["Zeke", "Tola", "Adrien", "Andrew", "Camilo", "Hansel", "David"]
	var base := color.darkened(.36) if style == "curly" else color
	Toon.sphere(head_root, .63, Vector3(0, 2.6, .072), base, Vector3(.94,.395,.809) if cropped else Vector3(1,.465,.89))
	Toon.sphere(head_root,.61,Vector3(0,2.31,.19),base,Vector3(.99,.79,.75) if cropped else Vector3(1.03,.83,.79))
	if style == "short":
		if person_name == "Tola":
			for side in [-1,1]:
				Toon.sphere(head_root,.12,Vector3(side*.55,2.39,.03),color,Vector3(.48,1.64,1.94))
			for i in range(9):
				Toon.sphere(head_root,.102,Vector3((i-4)*.1,2.666-.045*cos(i*PI/4),-.387+.015*pow(i-4,2)),color.lightened(.027*(i%2)))
		elif person_name == "Adrien":
			for i in range(6):
				var length := .19+.03*cos(3*i)
				var lock := Toon.cylinder(head_root,.09,length,Vector3(-.19+i*.101,2.574+.022*sin(i),-.482),color.lightened(.04*(i%2)),.008)
				lock.rotation.z = 2.75
		elif person_name == "Jaimin":
			for i in range(5):
				Toon.sphere(head_root,0.205,Vector3(-0.4+i*0.2,2.69,-0.23),color,Vector3(0.85,1.31,1)).rotation.z = 0.34
		elif person_name != "Andrew":
			var swoop := .22 if person_name == "Camilo" else -.24
			Toon.sphere(head_root,.34,Vector3(.045,2.698,-.247),color,Vector3(1.38,.48,.85)).rotation.z = swoop
	elif style == "crop":
		for side in [-1,1]:
			Toon.sphere(head_root,0.19,Vector3(side*0.536,2.43,-0.03),color,Vector3(0.48,1.24,1.26))
		for i in range(5):
			Toon.sphere(head_root,0.17,Vector3(-0.36+i*0.168,2.654+i*0.019,-0.319),color,Vector3(1.18,0.79,0.94)).rotation.z = 0.32
	if style in ["long", "bangs"]:
		Toon.sphere(head_root, 0.62, Vector3(0, 2.0, 0.35), color, Vector3(1.0, 1.34, 0.5))
		for side in [-1.0, 1.0]:
			Toon.sphere(head_root, 0.23, Vector3(side * 0.51, 1.95, -0.03), color, Vector3(0.7, 2.71, 0.8))
		if person_name == "Omotola":
			for i in range(7):
				var x := (i-3)*.14
				Toon.sphere(head_root,.114,Vector3(x,2.67-.64*x*x,-.36),color.lightened(.042*(i%3)),Vector3(1,2.02,1.1)).rotation.z = -x
		elif person_name == "Elsy":
			Toon.sphere(head_root,0.34,Vector3(0.32,2.61,-0.34),color,Vector3(1.13,0.51,0.54)).rotation.z = -0.53
	if style == "bangs":
		for i in range(7):
			var fringe := Toon.sphere(head_root,.132,Vector3(-.39+i*.13,2.625+.041*sin(i*2.0),-.448),color.lightened(.075*(i%3)),Vector3(.8,1.48,.76))
			fringe.rotation.z = -.52+.1*i
		for side in [-1,1]:
			for i in range(5):
				Toon.sphere(head_root,.154,Vector3(side*(.588+.051*sin(2*i)),2.29-i*.213,-.246),color.lightened(.065*(i%2)),Vector3(.84,1.66,.83)).rotation.z = side*.34*cos(2*i)
	elif style == "curly":
		for i in range(16):
			var angle := i * TAU / 16.0
			var tuft := Toon.sphere(head_root,.169,Vector3(cos(angle)*.472,2.755+sin(angle*5)*.072,sin(angle)*.341),color.lightened(.105*(i%3)),Vector3(1.19,.97,.92))
			tuft.rotation.z = .52*sin(2*angle)
		for i in range(7):
			var lock := Toon.sphere(head_root,.12,Vector3(-.39+i*.126,2.828+.047*cos(i*2.6),-.26),color.lightened(.07*(i%4)),Vector3(.7,1.55,.88))
			lock.rotation.z = -.68+.38*sin(i*3.8)
		for side in [-1,1]:
			Toon.sphere(head_root,.19,Vector3(side*.566,2.386,.0),Color("68484e"),Vector3(.34,1.07,1.32))
			Toon.sphere(head_root,.134,Vector3(side*.555,2.656,-.15),color)
	elif style == "spiky":
		for i in range(7):
			var spike := Toon.cylinder(head_root,.146,.42+.074*sin(i*2),Vector3(-.44+i*.137,2.76+.048*cos(i),-.19),color.lightened(.027*(i%3)),0)
			spike.rotation.z = .93-.15*i
			spike.rotation.x = -.26
	elif style == "slick":
		var wave := Toon.sphere(head_root, 0.38, Vector3(0.12, 2.75, -0.05), color, Vector3(1.35, 0.5, 0.85))
		wave.rotation.z = -0.18

func animate(delta: float, speed: float) -> void:
	speech_time = maxf(speech_time - delta, 0)
	mouth.scale.y = 0.68 + 0.38*sin(24*speech_time) if speech_time > 0 else 1.0
	blink_time -= delta
	if blink_time < -0.09:
		blink_time = 3.2 + sin(walk_clock)
	for eye in eyes:
		eye.scale.y = clampf(absf(blink_time)*11,0.06,1)
	walk_clock += delta * (3.0 + speed * 1.4)
	var amount := clampf(speed / 6.0, 0.0, 1.0) * 0.65
	var swing := sin(walk_clock) * amount
	left_arm.rotation.x = lerpf(left_arm.rotation.x, swing, delta * 12.0)
	right_arm.rotation.x = lerpf(right_arm.rotation.x, -swing, delta * 12.0)
	left_leg.rotation.x = lerpf(left_leg.rotation.x, -swing, delta * 12.0)
	right_leg.rotation.x = lerpf(right_leg.rotation.x, swing, delta * 12.0)
	head_root.rotation.z = sin(walk_clock * 0.35) * 0.018
	head_root.position.y = neck_offset + sin(walk_clock)*0.016 + absf(swing)*0.08
	if person_name == "John":
		right_arm.rotation.x = 0.93 + sin(walk_clock)*0.09
		head_root.rotation.z += 0.076
	elif person_name == "Theo":
		head_root.rotation.z += sin(3.0*walk_clock)*0.068
		left_arm.rotation.x = 0.53 + sin(3.0*walk_clock)*0.32
	elif person_name == "Omotola":
		right_arm.rotation.x = 0.55
		right_arm.rotation.z = -0.32
	if person_name == "Andrew":
		left_arm.rotation.x = 0.72
		left_arm.rotation.z = 0.27
		head_root.rotation.z += 0.052
	elif person_name == "Hansel":
		right_arm.rotation.z = 0.48
		right_arm.rotation.x = 1.13 + sin(walk_clock)*0.12
		head_root.rotation.z -= 0.067
