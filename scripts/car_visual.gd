class_name CarVisual
extends RefCounted

static func build(parent: Node3D, color: Color) -> void:
	var dark := Color("1d2b39")
	var glass := Color("79bfd0")
	Toon.box(parent, Vector3(2.15, 0.58, 4.1), Vector3(0, 0.24, 0), color)
	Toon.box(parent, Vector3(1.85, 0.76, 2.05), Vector3(0, 0.88, 0.25), color)
	Toon.box(parent, Vector3(1.58, 0.54, 0.08), Vector3(0, 0.93, -0.81), glass).rotation.x = -0.18
	Toon.box(parent, Vector3(1.58, 0.52, 0.08), Vector3(0, 0.93, 1.3), glass).rotation.x = 0.18
	for side in [-1.0, 1.0]:
		Toon.box(parent, Vector3(0.08, 0.48, 0.78), Vector3(side * 0.94, 0.94, -0.15), glass)
		Toon.box(parent, Vector3(0.08, 0.48, 0.72), Vector3(side * 0.94, 0.94, 0.78), glass)
		Toon.box(parent, Vector3(0.42, 0.2, 0.08), Vector3(side * 0.68, 0.32, -2.07), Color("fff1b0"))
		Toon.box(parent, Vector3(0.38, 0.2, 0.08), Vector3(side * 0.68, 0.32, 2.07), Color("ef5757"))
		Toon.box(parent, Vector3(0.12, 0.16, 0.32), Vector3(side * 1.19, 0.9, -0.45), color)
	Toon.box(parent, Vector3(2.25, 0.16, 0.18), Vector3(0, 0.03, -2.1), dark)
	Toon.box(parent, Vector3(2.25, 0.16, 0.18), Vector3(0, 0.03, 2.1), dark)
	Toon.box(parent, Vector3(0.7, 0.22, 0.05), Vector3(0, 0.14, 2.2), Color("f5e9c9"))

static func wheel_mesh(parent: Node3D, radius: float = 0.43) -> void:
	var tire := Toon.cylinder(parent, radius, 0.34, Vector3.ZERO, Color("1b2530"))
	tire.rotation.z = PI * 0.5
	var hub := Toon.cylinder(parent, radius * 0.53, 0.36, Vector3.ZERO, Color("c4c8bd"))
	hub.rotation.z = PI * 0.5
