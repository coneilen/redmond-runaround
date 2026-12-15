class_name CartoonCharacter
extends Node3D

var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var head_root: Node3D
var walk_clock := 0.0
var person_name := ""

func configure(profile: Dictionary, show_name: bool = true) -> void:
	person_name = profile.name
	var skin := Color(profile.skin)
	var hair := Color(profile.hair)
	var shirt := Color(profile.shirt)
	var accent := Color(profile.accent)
	var dark := Color("202a38")

	# Chunky silhouette and shared pivots keep every cast member animatable.
	Toon.box(self, Vector3(0.82, 0.84, 0.48), Vector3(0, 1.18, 0), shirt)
	Toon.box(self, Vector3(0.48, 0.68, 0.035), Vector3(0, 1.18, -0.257), accent)
	Toon.cylinder(self, 0.15, 0.18, Vector3(0, 1.67, 0), skin)

	left_arm = _limb(Vector3(-0.54, 1.48, 0), shirt, skin, false)
	right_arm = _limb(Vector3(0.54, 1.48, 0), shirt, skin, false)
	left_leg = _limb(Vector3(-0.23, 0.82, 0), dark, dark, true)
	right_leg = _limb(Vector3(0.23, 0.82, 0), dark, dark, true)

	head_root = Node3D.new()
	add_child(head_root)
	Toon.sphere(head_root, 0.64, Vector3(0, 2.12, 0), skin, Vector3(0.98, 1.06, 0.9))
	Toon.sphere(head_root, 0.12, Vector3(-0.62, 2.12, 0), skin)
	Toon.sphere(head_root, 0.12, Vector3(0.62, 2.12, 0), skin)
	Toon.sphere(head_root, 0.13, Vector3(0, 2.04, -0.57), skin, Vector3(0.8, 1.0, 0.85))

	for side in [-1.0, 1.0]:
		Toon.sphere(head_root, 0.17, Vector3(side * 0.225, 2.24, -0.49), Color("fff9e9"), Vector3(1.0, 1.12, 0.52))
		Toon.sphere(head_root, 0.068, Vector3(side * 0.225, 2.24, -0.585), dark)
		var brow := Toon.box(head_root, Vector3(0.26, 0.045, 0.045), Vector3(side * 0.225, 2.45, -0.5), hair)
		brow.rotation.z = side * -0.08

	if profile.beard:
		Toon.sphere(head_root, 0.39, Vector3(0, 1.85, -0.37), hair, Vector3(1.12, 0.68, 0.48))
	Toon.box(head_root, Vector3(0.29, 0.065, 0.045), Vector3(0, 1.85, -0.59), Color("682f35"))
	Toon.box(head_root, Vector3(0.19, 0.035, 0.048), Vector3(0, 1.875, -0.616), Color("fff8e9"))

	_make_hair(profile.style, hair)
	if profile.glasses:
		_make_glasses()
	if show_name:
		var tag := Toon.label(self, profile.name.to_upper(), Vector3(0, 3.15, 0), 34, Color("fff4ce"))
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.pixel_size = 0.008
		tag.outline_size = 7

func _limb(pivot_pos: Vector3, limb_color: Color, end_color: Color, is_leg: bool) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = pivot_pos
	add_child(pivot)
	if is_leg:
		Toon.box(pivot, Vector3(0.3, 0.65, 0.34), Vector3(0, -0.31, 0), limb_color)
		Toon.box(pivot, Vector3(0.34, 0.2, 0.54), Vector3(0, -0.67, -0.1), end_color)
	else:
		Toon.box(pivot, Vector3(0.25, 0.64, 0.28), Vector3(0, -0.28, 0), limb_color)
		Toon.sphere(pivot, 0.15, Vector3(0, -0.65, 0), end_color)
	return pivot

func _make_hair(style: String, color: Color) -> void:
	if style == "bald":
		Toon.sphere(head_root, 0.22, Vector3(-0.51, 2.37, 0.12), color, Vector3(0.35, 0.8, 0.85))
		Toon.sphere(head_root, 0.22, Vector3(0.51, 2.37, 0.12), color, Vector3(0.35, 0.8, 0.85))
		return
	Toon.sphere(head_root, 0.59, Vector3(0, 2.57, 0.055), color, Vector3(1.0, 0.42, 0.9))
	if style in ["long", "bangs"]:
		Toon.sphere(head_root, 0.62, Vector3(0, 2.0, 0.35), color, Vector3(1.0, 1.25 if style == "long" else 0.8, 0.5))
		for side in [-1.0, 1.0]:
			Toon.sphere(head_root, 0.23, Vector3(side * 0.51, 1.95, -0.03), color, Vector3(0.7, 2.4 if style == "long" else 1.3, 0.8))
	if style == "bangs":
		for x in [-0.32, 0.0, 0.32]:
			Toon.sphere(head_root, 0.2, Vector3(x, 2.49, -0.43), color, Vector3(1.1, 0.7, 0.4))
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
		var ring := Toon.torus(head_root, 0.14, 0.178, Vector3(side * 0.225, 2.24, -0.62), frame)
		ring.rotation.x = PI * 0.5
	Toon.box(head_root, Vector3(0.14, 0.035, 0.035), Vector3(0, 2.24, -0.625), frame)

func animate(delta: float, speed: float) -> void:
	walk_clock += delta * (3.0 + speed * 1.4)
	var amount := clampf(speed / 6.0, 0.0, 1.0) * 0.65
	var swing := sin(walk_clock) * amount
	left_arm.rotation.x = lerpf(left_arm.rotation.x, swing, delta * 12.0)
	right_arm.rotation.x = lerpf(right_arm.rotation.x, -swing, delta * 12.0)
	left_leg.rotation.x = lerpf(left_leg.rotation.x, -swing, delta * 12.0)
	right_leg.rotation.x = lerpf(right_leg.rotation.x, swing, delta * 12.0)
	head_root.rotation.z = sin(walk_clock * 0.35) * 0.018
