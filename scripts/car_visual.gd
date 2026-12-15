class_name CarVisual
extends RefCounted

const INK := Color("212039")
const CHROME := Color("c7e3e9")

static func dimensions(model: String) -> Vector3:
	match model:
		"bus": return Vector3(2.54, 2.6, 7.9)
		"van": return Vector3(2.24, 2.14, 5.2)
		_: return Vector3(2.1, 1.38, 4.1)

static func axle(model: String) -> Vector2:
	match model:
		"bus": return Vector2(1.22, 2.59)
		"van": return Vector2(1.09, 1.7)
		_: return Vector2(1.05, 1.35)

# Join chamfered horizontal sections (height, half width, front, rear).
static func _shell(root: Node3D, sections: Array[Vector4], finish: Material) -> void:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for s in sections:
		var w := s.y
		var cut := 0.17
		for point in [Vector2(-w+cut,s.z), Vector2(w-cut,s.z), Vector2(w,s.z+cut), Vector2(w,s.w-cut),
			Vector2(w-cut,s.w), Vector2(-w+cut,s.w), Vector2(-w,s.w-cut), Vector2(-w,s.z+cut)]:
			surface.add_vertex(Vector3(point.x, s.x, point.y))
	var top := (sections.size()-1)*8
	for index in range(top):
		var next := index + 1 if index % 8 != 7 else index - 7
		for vertex in [index,next,index+8, next,next+8,index+8]:
			surface.add_index(vertex)
	for i in range(1,7):
		for vertex in [top,top+i,top+i+1, 0,i+1,i]:
			surface.add_index(vertex)
	surface.generate_normals()
	var panel := MeshInstance3D.new()
	panel.mesh = surface.commit()
	panel.material_override = finish
	root.add_child(panel)

static func build(parent: Node3D, color: Color, model := "comet") -> void:
	var root := Node3D.new()
	root.name = "Coachwork"
	parent.add_child(root)
	if parent is CharacterBody3D:
		root.position.y = 0.46
	var paint := Toon.material(color).duplicate() as StandardMaterial3D
	root.set_meta("paint", paint)
	root.set_meta("model", model)
	if model in ["bus", "van"]:
		_fleet_body(root, paint, model)
		return
	_shell(root, [Vector4(-0.09,0.98,-1.96,1.98), Vector4(0.13,1.12,-2.09,2.09),
		Vector4(0.48,1.11,-2.06,2.05),Vector4(0.61,0.98,-1.92,1.94)], paint)
	var wagon := model == "cruiser"
	var rear := 1.77 if wagon else 1.38
	var roof := 1.51 if wagon else 1.30
	var slope := 0.13 if wagon else 0.39
	_shell(root, [Vector4(0.60,1.0,-1.18,rear),Vector4(roof,0.83,-0.61,rear-slope)], Toon.material(Color("38658b")))
	_shell(root, [Vector4(roof-0.05,0.88,-0.69,rear-slope+0.08),Vector4(roof+0.08,0.81,-0.6,rear-slope)], paint)
	Toon.box(root,Vector3(2.2,0.12,4.04),Vector3(0,0.09,0),INK)
	for side in [-1.0,1.0]:
		Toon.box(root,Vector3(2.06,0.13,0.16),Vector3(0,0.04,side*2.1),CHROME)
		Toon.box(root,Vector3(0.12,0.11,0.25),Vector3(side*1.09,0.75,-0.68),INK)
		Toon.sphere(root,0.13,Vector3(side*1.19,0.81,-0.68),color,Vector3(1.35,0.77,0.74)).material_override = paint
		Toon.box(root,Vector3(0.09,roof-0.57,0.12),Vector3(side*0.92,(roof+0.6)/2,0.14),INK).rotation.z = side*atan(0.17/(roof-0.6))
		Toon.box(root,Vector3(0.05,0.06,0.27),Vector3(side*1.11,0.44,-0.09),CHROME)
		for end in [-1,1]:
			var lamp := Vector3(side*0.69,0.34,end*2.075)
			Toon.box(root,Vector3(0.47,0.26,0.09),lamp,INK)
			Toon.box(root,Vector3(0.4,0.18,0.11),lamp,Color("ffef9d") if end < 0 else Color("d41443"))
			Toon.box(root,Vector3(0.12,0.18,0.12),lamp+Vector3(side*0.14,0,0),Color("ff9925"))
			var rake := slope if end > 0 else 0.57
			var pillar := Toon.box(root,Vector3(0.14,Vector2(rake,roof-0.6).length(),0.14),Vector3(side*0.84,(roof+0.6)/2,(rear if end>0 else -1.18)-end*rake/2),color)
			pillar.material_override = paint
			pillar.rotation.x = -end*atan(rake/(roof-0.6))
			pillar.rotation.z = side*0.19
	# Reflected sky stripes across the sloping back glass.
	for y in [0.74,0.86]:
		var z: float = rear - slope*(y-0.6)/(roof-0.6)
		Toon.box(root,Vector3(1.46,0.055 if y<0.8 else 0.13,0.025),Vector3(0,y,z),Color("79def0")).rotation.x = -atan(slope/(roof-0.6))
	Toon.box(root,Vector3(0.78,0.24,0.07),Vector3(0,0.32,-2.08),INK)
	Toon.box(root,Vector3(0.63,0.27,0.075),Vector3(0,0.275,2.09),INK)
	Toon.box(root,Vector3(0.56,0.205,0.08),Vector3(0,0.275,2.10),Color("ffcf47"))
	var plate := Toon.label(root,"LATTE",Vector3(0,0.275,2.15),48,INK)
	plate.pixel_size = 0.0028
	plate.outline_size = 0
	if model == "taxi":
		Toon.box(root, Vector3(0.94, 0.32, 0.38), Vector3(0,1.53,0), Color("fff6b2"))
		for side in [-1, 1]:
			Toon.label(root, "TAXI", Vector3(0,1.54,0.2*side), 30, INK).rotation.y = PI if side < 0 else 0.0
			for i in range(8):
				Toon.box(root, Vector3(0.035,0.14,0.26), Vector3(side*1.12,0.34,i*0.26-0.91), INK if i%2 else Color.WHITE)
	elif model == "rally":
		for x in [-0.7,0.7]:
			Toon.box(root,Vector3(0.09,0.4,0.16),Vector3(x,0.8,1.78),INK)
		Toon.box(root,Vector3(2.2,0.12,0.36),Vector3(0,1,1.78),INK)
	elif wagon:
		for z in [-0.31,1.23]:
			Toon.box(root,Vector3(1.86,0.08,0.13),Vector3(0,1.64,z),INK)
	elif model == "launcher":
		for x in [-0.98,0.98]:
			Toon.sphere(root,0.36,Vector3(x,0.59,1.43),Color("ff9f49"),Vector3(0.36,1.2,1.5)).rotation.x = 0.62
	elif model == "comet":
		for x in [-0.17,0.17]:
			Toon.box(root,Vector3(0.2,0.022,1.52),Vector3(x,roof+0.08,0.19),Color("ffedbb"))
			Toon.box(root,Vector3(0.2,0.022,0.57),Vector3(x,0.61,1.65),Color("ffedbb"))

static func _fleet_body(root: Node3D, paint: StandardMaterial3D, model: String) -> void:
	var bus := model == "bus"
	var size := dimensions(model)
	var w := size.x / 2
	var z := size.z / 2
	var h := size.y
	var glass := Color("366188")
	var cab := -z + (1.32 if bus else 0.64)
	var branding := Node3D.new()
	branding.name = "Branding"
	root.add_child(branding)
	_shell(root, [Vector4(-0.12,w-0.11,-z,z), Vector4(0.14,w,-z,z), Vector4(0.86,w,-z+0.05,z)], paint)
	_shell(root, [Vector4(0.85,w,cab,z), Vector4(h-0.12,w-0.05,cab,z), Vector4(h,w-0.2,cab+0.09,z-0.12)], paint)
	Toon.box(root, Vector3(size.x-0.14,0.13,z-cab), Vector3(0,h,(z+cab)/2), Color("fff0c9"))
	Toon.box(root, Vector3(size.x-0.28,0.91,0.1), Vector3(0,1.49,cab), glass)
	Toon.box(root, Vector3(0.08,0.91,0.14), Vector3(0,1.49,cab), INK)
	Toon.box(root, Vector3(1.16,0.5,0.09), Vector3(0,0.45,-z), INK)
	for y in [0.32,0.45,0.58]:
		Toon.box(root, Vector3(1.02,0.04,0.12), Vector3(0,y,-z), CHROME)
	for side in [-1,1]:
		Toon.box(root, Vector3(size.x+0.1,0.2,0.22), Vector3(0,0.05,z*side), INK)
		Toon.box(root, Vector3(0.1,0.14,size.z-0.36), Vector3(side*w,0.48,0), INK if bus else Color("f45354"))
		Toon.box(root, Vector3(0.32,0.22,0.14), Vector3(side*(w-0.39),0.48,-z), Color("fff9ba"))
		Toon.box(root, Vector3(0.24,0.41,0.12), Vector3(side*(w-0.32),0.53,z), Color("ed2350"))
		Toon.box(root, Vector3(0.45,0.08,0.09), Vector3(side*(w+0.1),1.49,cab+0.16), INK)
		Toon.box(root, Vector3(0.15,0.42,0.24), Vector3(side*(w+0.29),1.62,cab+0.16), INK)
		Toon.box(root, Vector3(w-0.39,0.84,0.1), Vector3(side*0.48,1.52,z), glass)
		var count := 7 if bus else 1
		for i in range(count):
			var pane := Toon.box(root, Vector3(0.12,0.85,0.78 if bus else 1.24), Vector3(side*(w-0.01),1.54,cab+0.56+i*0.9), glass)
			Toon.box(pane, Vector3(0.14,0.11,0.73), Vector3(0,-0.23,0), Color("72cde2"))
		var decal := Toon.label(branding, "REDMOND RIDGE   •   07" if bus else "BYTE SIZE\nEXPRESS", Vector3(side*(w+0.04),0.85 if bus else 1.43,0.82), 36 if bus else 41, INK)
		decal.rotation.y = side*PI/2
		decal.outline_size = 0
		if bus:
			Toon.box(root, Vector3(0.1,0.09,z-cab), Vector3(side*w,1.06,(z+cab)/2), INK)
			for lamp in [-1,1]:
				Toon.cylinder(root,0.12,0.13,Vector3(lamp*0.94,2.24,z if side>0 else cab), Color("dd2645")).rotation.x = PI/2
			var board := Toon.box(root, Vector3(1.56,0.37,0.1), Vector3(0,2.25,z if side>0 else cab), INK)
			board.rotation.y = PI if side < 0 else 0.0
			var sign_text := Toon.label(board,"SCHOOL BUS",Vector3(0,0,0.061),34,Color("ffdb55"))
			sign_text.pixel_size = 0.006
		else:
			Toon.box(root, Vector3(0.06,1.33,0.1), Vector3(0,1.17,z+0.02), INK)
	if not bus:
		Toon.torus(branding,0.23,0.48,Vector3(0,2.21,0.61), Color("ff72aa")).rotation.x = PI/2

static func repaint(parent: Node3D, color: Color) -> void:
	var paint: StandardMaterial3D = parent.get_node("Coachwork").get_meta("paint")
	paint.albedo_color = color

static func wheel_mesh(parent: Node3D, radius: float = 0.43) -> void:
	Toon.cylinder(parent, radius, 0.34, Vector3.ZERO, INK).rotation.z = PI * 0.5
	Toon.cylinder(parent, radius * 0.68, 0.36, Vector3.ZERO, CHROME).rotation.z = PI * 0.5
	Toon.cylinder(parent, radius * 0.45, 0.38, Vector3.ZERO, Color("495271")).rotation.z = PI * 0.5
	Toon.cylinder(parent, radius * 0.25, 0.40, Vector3.ZERO, CHROME).rotation.z = PI * 0.5
