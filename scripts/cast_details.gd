extends RefCounted

# Called after the base hair and eyewear, before the shared cel finish.
static func add_details(actor: Node3D, profile: Dictionary) -> void:
	var head: Node3D = actor.head_root
	var hair := Color(profile.hair)
	var accent := Color(profile.accent)
	var shirt := Color(profile.shirt)
	match profile.name:
		"Elsy":
			Toon.box(actor,Vector3(.75,.7,.35),Vector3(0,1.28,.42),Color("ac5328"))
			for side in [-1,1]:
				var arm: Node3D = actor.left_arm if side<0 else actor.right_arm
				for i in range(3):
					Toon.sphere(arm,.169,Vector3(0,-.13-i*.147,0),accent.darkened(i*.07),Vector3(1,.61,1))
			for i in range(6):
				var x := .42+.042*sin(i*2.2)
				Toon.sphere(head,.135,Vector3(x,1.97-i*.158,-.309),hair.lightened(.035*(i%2)),Vector3(1.08-i*.068,1.27,.9)).rotation.z = -.23
		"Jaimin", "Eric":
			Toon.box(actor,Vector3(.12,.61,.055),Vector3(0,1.18,-.329),accent)
			Toon.box(actor,Vector3(.034,.65,.034),Vector3(0,1.18,-.372),shirt.darkened(.35))
			Toon.box(actor,Vector3(.072,.093,.046),Vector3(0,1.26,-.39),Color("c4dae3"))
		"Tola":
			Toon.torus(actor,.19,.26,Vector3(0,1.49,-.063),shirt.darkened(.2)).scale.z = .91
		"Andrew":
			for i in range(4):
				Toon.sphere(head,.135,Vector3(.24-i*.13,2.68+i*.021,-.366),hair.lightened(.026*i),Vector3(1.44,.6,.64)).rotation.z = .27
		"Camilo":
			# A warm streak following the rig's swept forelock.
			Toon.sphere(head, 0.29, Vector3(0.04, 2.78, -0.516), hair.lightened(0.12), Vector3(1.12, 0.21, 0.19)).rotation.z = 0.31
			for side in [-1, 1]:
				Toon.sphere(head, 0.13, Vector3(side * 0.55, 2.39, -0.09), hair, Vector3(0.52, 1.54, 1.25))
				Toon.cylinder(actor.left_arm if side < 0 else actor.right_arm, 0.144, 0.044, Vector3(0, -0.36, 0), accent)
		"Chaitanya":
			for i in range(4):
				Toon.sphere(head, 0.14, Vector3(-0.24 + i * 0.15, 2.82, -0.23), hair.lightened(0.04 * (i % 2)), Vector3(0.78, 0.84, 1.54)).rotation.x = 0.39
			for side in [-1, 1]:
				Toon.box(actor, Vector3(0.14, 0.2, 0.06), Vector3(side * 0.124, 1.45, -0.302), accent).rotation.z = side * 0.59
				Toon.sphere(head, 0.09, Vector3(side * 0.078, 1.974, -0.643), hair, Vector3(1.1, 0.32, 0.36)).rotation.z = -side * 0.13
		"Chau":
			_center_part(head, hair)
			# A long sweep over one shoulder, pinned with a small daisy.
			Toon.sphere(head, 0.22, Vector3(0.49, 1.74, -0.254), hair, Vector3(0.84, 2.94, 0.71)).rotation.z = -0.19
			for i in range(5):
				var angle := i * TAU / 5.0
				Toon.sphere(head, 0.046, Vector3(0.54 + cos(angle) * 0.063, 2.53 + sin(angle) * 0.063, -0.402), Color("fff5db"))
			Toon.sphere(head, 0.044, Vector3(0.54, 2.53, -0.436), Color("fbb639"))
		"David":
			Toon.sphere(head, 0.35, Vector3(-0.09, 2.78, -0.14), hair, Vector3(1.34, 0.52, 1.04)).rotation.z = 0.12
			# Hiking pack with contrast webbing and a chest buckle.
			Toon.box(actor, Vector3(0.82, 0.74, 0.42), Vector3(0, 1.22, 0.38), shirt.darkened(0.35))
			for side in [-1, 1]:
				Toon.box(actor, Vector3(0.09, 0.69, 0.096), Vector3(side * 0.31, 1.24, -0.226), shirt.lightened(0.22)).rotation.z = -side * 0.15
			Toon.box(actor, Vector3(0.6, 0.05, 0.06), Vector3(0, 1.36, -0.305), accent)
			Toon.box(actor, Vector3(0.13, 0.09, 0.05), Vector3(0, 1.36, -0.35), Color("202a38"))
		"John":
			var float_cup := Toon.cylinder(actor.right_arm,0.137,0.39,Vector3(0.17,-0.54,-0.21),Color("914623"),0.179)
			float_cup.rotation.x = -0.93
			Toon.torus(float_cup,0.14,0.19,Vector3.UP*0.19,Color("fff3d0"))
			Toon.sphere(float_cup,0.155,Vector3.UP*0.22,Color("fff3d0"))
			Toon.cylinder(float_cup,0.022,0.32,Vector3(0.1,0.37,0),accent).rotation.z = -0.33
			for side in [-1, 1]:
				Toon.sphere(head, 0.26, Vector3(side * 0.29, 2.71, -0.338), hair, Vector3(1.32, 0.67, 0.87)).rotation.z = -side * 0.54
				Toon.sphere(head, 0.19, Vector3(side * 0.56, 2.42, -0.13), Color("a59789"), Vector3(0.55, 1.34, 1.08)).rotation.z = side * 0.23
				Toon.cylinder(actor, 0.017, 0.37, Vector3(side * 0.119, 1.31, -0.337), accent)
			Toon.sphere(actor, 0.38, Vector3(0, 1.43, 0.28), shirt.lightened(0.14), Vector3(1.38, 0.6, 0.82))
			# Bubbles rising out of the pocket.
			for bubble in [Vector3(-0.21, 1.31, -0.31), Vector3(-0.275, 1.388, -0.28), Vector3(-0.2, 1.45, -0.31)]:
				Toon.torus(actor, 0.024, 0.041, bubble, Color("fff1d2")).rotation.x = PI / 2
		"Lin":
			var cap := Color("383345")
			Toon.sphere(head, 0.66, Vector3(0, 2.53, 0.04), cap, Vector3(1, 0.66, 0.99))
			Toon.sphere(head, 0.53, Vector3(0, 2.585, -0.53), cap.lightened(0.12), Vector3(1.13, 0.096, 0.86))
			Toon.sphere(head, 0.056, Vector3(0, 2.955, 0.04), accent)
			for x in [-0.07, 0.07]:
				Toon.box(head, Vector3(0.078, 0.144, 0.043), Vector3(x, 2.739, -0.54), accent).rotation.z = -0.38
		"Omotola":
			var badge := Toon.box(actor, Vector3(0.29,0.19,0.05), Vector3(0.215,1.25,-0.28),Color("fff8db"))
			badge.rotation.y = -0.35
			var title := Toon.label(badge,"PRINCIPAL",Vector3(0,0,-0.03),28,shirt)
			title.rotation.y = PI
			title.pixel_size = 0.0018
			title.outline_size = 0
			# Long, individually shaded twists with gold cuffs.
			var gold := Color("ffce63")
			for side in [-1, 1]:
				for i in range(3):
					var x: float = side * (0.48 + 0.091 * i)
					var z := -0.32 + 0.107 * i
					Toon.sphere(head, 0.088, Vector3(x, 2.025, z), hair.lightened(0.045 * (i + 1)), Vector3(1, 7.8 - i * 0.43, 1.2)).rotation.z = side * 0.082
					Toon.cylinder(head, 0.084, 0.066, Vector3(x + side * 0.034, 1.62 - i * 0.056, z), gold)
		"Theo":
			_center_part(head, hair)
			Toon.torus(head,0.66,0.72,Vector3(0,2.23,0.05),shirt).rotation.x = PI/2
			for side in [-1,1]:
				Toon.cylinder(head,0.218,0.17,Vector3(side*0.71,2.14,0),shirt).rotation.z = PI/2
				Toon.cylinder(head,0.164,0.17,Vector3(side*0.728,2.14,0),accent).rotation.z = PI/2
			Toon.sphere(head, 0.29, Vector3(0, 1.76, 0.57), hair, Vector3(1, 1.64, 1))
			for side in [-1, 1]:
				Toon.box(actor, Vector3(0.091, 0.69, 0.062), Vector3(side * 0.298, 1.21, -0.251), accent).rotation.z = -side * 0.11
			# An eighth-note pin on the driver's vest.
			Toon.sphere(actor, 0.055, Vector3(0.127, 1.235, -0.344), accent, Vector3(1, 0.74, 0.46))
			Toon.box(actor, Vector3(0.03, 0.172, 0.03), Vector3(0.166, 1.32, -0.34), accent)
			Toon.box(actor, Vector3(0.104, 0.045, 0.03), Vector3(0.204, 1.375, -0.34), accent).rotation.z = -0.43

static func _center_part(head: Node3D, hair: Color) -> void:
	for side in [-1, 1]:
		Toon.sphere(head, 0.3, Vector3(side * 0.316, 2.654, -0.284), hair, Vector3(1.22, 0.53, 0.64)).rotation.z = -side * 0.53
