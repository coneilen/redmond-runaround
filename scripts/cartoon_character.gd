class_name CartoonCharacter
extends Node3D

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
	match person_name:
		"Zeke", "Tola", "Colin":
			scale = Vector3(1.08, 0.98, 1.04)
			pants = Color("3e5791")
		"Andrew", "Jaimin", "Adrien":
			scale = Vector3(0.94, 1.06, 1.0)
		"Eirini", "Elsy":
			scale = Vector3(0.93, 0.95, 0.96)
			pants = Color("493960")
		"Omotola", "Camilo":
			scale = Vector3(1.0, 1.04, 1.0)
			pants = Color("414257")

	# Chunky silhouette and shared pivots keep every cast member animatable.
	var executive := person_name in ["Andrew", "Hansel"]
	var boss := person_name == "Hansel"
	Toon.cylinder(self, 0.45, 0.76, Vector3(0, 1.16, 0), shirt, 0.40).scale.z = 0.73
	Toon.sphere(self, 0.42, Vector3(0, 1.43, 0), shirt, Vector3(1.1,0.42,0.72))
	Toon.cylinder(self, 0.45, 0.065, Vector3(0, 0.83, 0), dark).scale.z = 0.74
	Toon.torus(self, 0.19, 0.27, Vector3(0, 1.56, 0), accent).scale.z = 0.83
	if executive:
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
	elif person_name in ["Eirini", "Axel"]:
		# Mart aprons and a stitched front pocket.
		var apron := Color("c8364d") if person_name == "Eirini" else Color("318d8e")
		for side in [-1,1]:
			Toon.box(self,Vector3(0.075,0.32,0.055),Vector3(side*0.174,1.44,-0.278),apron).rotation.z = -side*0.21
		Toon.cylinder(self,0.48,0.73,Vector3(0,1.01,0),apron,0.42).scale.z = 0.79
		Toon.box(self,Vector3(0.41,0.21,0.053),Vector3(0,0.89,-0.353),apron.lightened(0.19))
		Toon.torus(self,0.062,0.104,Vector3(0,1.19,-0.355),Color("ffb3bf")).rotation.x = PI/2
	elif person_name in ["Zeke", "Eric", "Jaimin", "Tola"]:
		Toon.sphere(self,0.37,Vector3(0,1.41,0.26),shirt.lightened(0.11),Vector3(1.34,0.61,0.66))
		for side in [-1,1]:
			Toon.cylinder(self,0.018,0.32,Vector3(side*0.104,1.33,-0.33),accent)
			Toon.sphere(self,0.033,Vector3(side*0.104,1.17,-0.33),accent)
		Toon.box(self,Vector3(0.46,0.22,0.08),Vector3(0,1,-0.297),shirt.lightened(0.14))
	elif person_name in ["Omotola", "Elsy"]:
		Toon.torus(self,0.26,0.38,Vector3(0,1.49,0),accent).scale.z = 0.94
		Toon.box(self,Vector3(0.17,0.54,0.065),Vector3(-0.12,1.26,-0.326),accent).rotation.z = 0.23
		Toon.cylinder(self,0.54,0.38,Vector3(0,0.87,0),shirt,0.43).scale.z = 0.78
	else:
		Toon.box(self,Vector3(0.17,0.16,0.045),Vector3(-0.20,1.22,-0.27),accent).rotation.y = 0.34
		for y in [1.13,1.3,1.47]:
			Toon.sphere(self,0.026,Vector3(0,y,-0.318),accent)
	Toon.cylinder(self, 0.15, 0.18, Vector3(0, 1.67, 0), skin)

	left_arm = _limb(Vector3(-0.54, 1.48, 0), shirt, skin, false)
	right_arm = _limb(Vector3(0.54, 1.48, 0), shirt, skin, false)
	left_leg = _limb(Vector3(-0.23, 0.82, 0), pants, dark, true)
	right_leg = _limb(Vector3(0.23, 0.82, 0), pants, dark, true)

	head_root = Node3D.new()
	add_child(head_root)
	if person_name in ["Hansel", "Camilo", "Adhiraj", "Omotola"]:
		head_root.scale.x = 0.91
	Toon.sphere(head_root, 0.64, Vector3(0, 2.12, 0), skin, Vector3(0.95, 1.08, 0.9))
	Toon.sphere(head_root, 0.12, Vector3(-0.62, 2.12, 0), skin)
	Toon.sphere(head_root, 0.12, Vector3(0.62, 2.12, 0), skin)
	Toon.sphere(head_root, 0.14, Vector3(0, 2.045, -0.65), skin, Vector3(0.89, 0.68, 1.39))
	Toon.sphere(head_root,0.425,Vector3(0,1.87,-0.316),skin,Vector3(1,0.78,0.73))
	blink_time = 1.0 + float(person_name.hash() % 300) * 0.01

	for side in [-1.0, 1.0]:
		Toon.sphere(head_root,0.061,Vector3(side*0.654,2.12,-0.093),skin.darkened(0.19),Vector3(0.75,1.05,0.38))
		var eye := Node3D.new()
		head_root.add_child(eye)
		eye.position = Vector3(side*0.206,2.235,-0.52)
		eyes.append(eye)
		var height := 0.81 if boss else 1.0
		Toon.sphere(eye,0.217,Vector3.ZERO,dark,Vector3(1,height,0.66))
		Toon.sphere(eye,0.207,Vector3(0,0,-0.016),Color("fffdf7"),Vector3(1,height,0.66))
		Toon.sphere(eye,0.043,Vector3(-side*0.041,-0.012,-0.154),Color("191221"),Vector3(1,1.09,0.51))
		var brow := Toon.sphere(head_root,0.15,Vector3(side*0.226,2.46 if boss else 2.49,-0.51),hair,Vector3(1,0.24,0.35))
		brow.rotation.z = side * (0.43 if boss else -0.12)
		if boss:
			brow.position.y = 2.442 if side < 0 else 2.406
			brow.position.z = -0.638
			brow.scale.y = 0.27
			brow.material_override = Toon.material(Color("1d1324"))
		if profile.style in ["long", "bangs"]:
			for i in range(2):
				Toon.box(eye,Vector3(0.021,0.099,0.029),Vector3(side*(0.126+0.048*i),0.19-0.047*i,-0.059),dark).rotation.z = -side*(0.33+0.46*i)
			Toon.sphere(head_root,0.052,Vector3(side*0.649,2.026,-0.091),accent)

	if profile.beard:
		Toon.sphere(head_root, 0.41, Vector3(0, 1.80, -0.37), hair, Vector3(1.12, 0.75, 0.68))
	_smile(boss)

	_make_hair(profile.style, hair)
	if profile.glasses:
		_make_glasses()
	for part in find_children("*", "MeshInstance3D", true, false):
		var base := part.material_override as StandardMaterial3D
		if base and base.shading_mode != BaseMaterial3D.SHADING_MODE_UNSHADED:
			part.material_override = _cel_finish(base.albedo_color)
	if show_name:
		tag = Toon.label(self, profile.name.to_upper(), Vector3(0, 3.39, 0), 34, Color("fff4ce"))
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.pixel_size = 0.008
		tag.outline_size = 7

func _smile(smirk: bool) -> void:
	# A curved ribbon of teeth and a tapered lower lip that follow the cheeks.
	mouth = Node3D.new()
	head_root.add_child(mouth)
	mouth.position.y = 1.897
	var grin := 0.171
	if person_name in ["Jaimin", "Axel", "Eirini", "Camilo"]:
		grin = 0.055
		mouth.scale.x = 0.82
	elif smirk or person_name in ["Adrien", "Elsy"]:
		grin = 0.115
	elif person_name in ["Zeke", "Tola"]:
		mouth.scale.x = 1.14
	for band in range(3):
		var mesh := ImmediateMesh.new()
		mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in range(21):
			var t := (i-10)*0.1
			var y := 0.044*t*t + t*(0.055 if smirk else 0.009)
			var depth := -0.667 + 0.049*t*t
			var height := (1.0-t*t)*grin
			var levels := [y+0.012,y-0.014,y-0.014-height*0.45,y-0.016-height]
			for edge in [band,band+1]:
				mesh.surface_add_vertex(Vector3(t*0.25,levels[edge],depth))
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
		Toon.sphere(head_root,0.52,Vector3(0,2.14,0.32),color,Vector3(1.12,0.43,0.56))
		for side in [-1, 1]:
			var lock := Toon.sphere(head_root, 0.24, Vector3(side*0.495, 2.28, 0.186), color, Vector3(0.51, 0.81, 1.31))
			lock.rotation.x = 0.48
		return
	Toon.sphere(head_root, 0.63, Vector3(0, 2.54, 0.055), color, Vector3(1.0, 0.5, 0.94))
	Toon.sphere(head_root,0.61,Vector3(0,2.31,0.19),color,Vector3(1.03,0.83,0.79))
	if style == "short":
		if person_name == "Tola":
			Toon.sphere(head_root,0.53,Vector3(0,2.66,-0.04),color,Vector3(1.06,0.41,0.91))
		elif person_name == "Jaimin":
			for i in range(5):
				Toon.sphere(head_root,0.205,Vector3(-0.4+i*0.2,2.69,-0.23),color,Vector3(0.85,1.31,1)).rotation.z = 0.34
		else:
			var swoop := 0.31 if person_name in ["Camilo", "Adrien"] else -0.26
			Toon.sphere(head_root,0.34,Vector3(0.045,2.76,-0.27),color,Vector3(1.38,0.68,0.85)).rotation.z = swoop
	elif style == "crop":
		for side in [-1,1]:
			Toon.sphere(head_root,0.19,Vector3(side*0.536,2.43,-0.03),color,Vector3(0.48,1.24,1.26))
		for i in range(5):
			Toon.sphere(head_root,0.17,Vector3(-0.36+i*0.168,2.654+i*0.019,-0.319),color,Vector3(1.18,0.79,0.94)).rotation.z = 0.32
	if style in ["long", "bangs"]:
		Toon.sphere(head_root, 0.62, Vector3(0, 2.0, 0.35), color, Vector3(1.0, 1.25 if style == "long" else 0.8, 0.5))
		for side in [-1.0, 1.0]:
			Toon.sphere(head_root, 0.23, Vector3(side * 0.51, 1.95, -0.03), color, Vector3(0.7, 2.4 if style == "long" else 1.3, 0.8))
		if person_name == "Omotola":
			Toon.sphere(head_root,0.37,Vector3(0,2.91,0.24),color)
			Toon.torus(head_root,0.28,0.37,Vector3(0,2.8,0.19),Color("ef5971"))
		elif person_name == "Elsy":
			Toon.sphere(head_root,0.34,Vector3(0.32,2.61,-0.34),color,Vector3(1.13,0.51,0.54)).rotation.z = -0.53
	if style == "bangs":
		for x in [-0.32, 0.0, 0.32]:
			Toon.sphere(head_root, 0.22, Vector3(x, 2.645, -0.42), color, Vector3(1.1, 0.75, 0.69)).rotation.z = -0.27
	elif style == "curly":
		for i in range(13):
			var angle := float(i) * TAU / 13.0
			Toon.sphere(head_root, 0.22, Vector3(cos(angle) * 0.47, 2.67 + sin(angle * 2.0) * 0.08, sin(angle) * 0.38), color)
	elif style == "spiky":
		for i in range(9):
			var angle := float(i) * TAU / 9.0
			var spike := Toon.cylinder(head_root, 0.13, 0.4, Vector3(cos(angle) * 0.4, 2.86, sin(angle) * 0.32), color, 0.0)
			spike.rotation.z = cos(angle) * 0.35
			spike.rotation.x = sin(angle) * 0.35
	elif style == "slick":
		var wave := Toon.sphere(head_root, 0.38, Vector3(0.12, 2.75, -0.05), color, Vector3(1.35, 0.5, 0.85))
		wave.rotation.z = -0.18

func _make_glasses() -> void:
	var frame := Color("263442")
	for side in [-1.0, 1.0]:
		var ring := Toon.torus(head_root, 0.187, 0.218, Vector3(side * 0.222, 2.24, -0.712), frame)
		ring.rotation.x = PI * 0.5
		Toon.box(head_root,Vector3(0.04,0.046,0.74),Vector3(side*0.535,2.24,-0.36),frame).rotation.y = side*0.32
	Toon.box(head_root, Vector3(0.08, 0.035, 0.035), Vector3(0, 2.24, -0.712), frame)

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
	head_root.position.y = sin(walk_clock)*0.016 + absf(swing)*0.08
	if person_name == "Andrew":
		left_arm.rotation.x = 0.72
		left_arm.rotation.z = 0.27
		head_root.rotation.z += 0.052
	elif person_name == "Hansel":
		right_arm.rotation.z = 0.48
		right_arm.rotation.x = 1.13 + sin(walk_clock)*0.12
		head_root.rotation.z -= 0.067
