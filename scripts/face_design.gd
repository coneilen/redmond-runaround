extends RefCounted

# Each outline is sculpted from horizontal sections. The brow and mouth
# controls stay in head space, so the same face works in a close-up or a stunt.
#            cheek radius, jaw corner, chin breadth, chin height
const OUTLINES := {
	"Colin": Vector4(.63,.53,.33,1.46), "Eirini": Vector4(.55,.41,.21,1.51),
	"Zeke": Vector4(.63,.50,.28,1.48), "Adhiraj": Vector4(.57,.49,.30,1.43),
	"Adrien": Vector4(.58,.46,.24,1.49), "Andrew": Vector4(.58,.51,.28,1.45),
	"Hansel": Vector4(.62,.44,.21,1.48), "Axel": Vector4(.58,.48,.27,1.42),
	"Camilo": Vector4(.54,.40,.21,1.43), "Elsy": Vector4(.59,.43,.19,1.52),
	"Eric": Vector4(.57,.43,.21,1.45), "Jaimin": Vector4(.58,.47,.27,1.49),
	"Omotola": Vector4(.62,.44,.23,1.49), "Tola": Vector4(.57,.47,.24,1.45),
	"Chaitanya": Vector4(.60,.48,.29,1.48), "Chau": Vector4(.57,.40,.18,1.54),
	"David": Vector4(.61,.53,.32,1.47), "John": Vector4(.66,.55,.34,1.46),
	"Lin": Vector4(.60,.49,.22,1.5), "Theo": Vector4(.59,.42,.20,1.46),
}

# Eye spacing, brow slope, brow thickness, corner lift of the smile.
const EXPRESSION := {
	"Colin": Vector4(.223,-.10,.022,.026), "Eirini": Vector4(.211,-.22,.021,.018),
	"Zeke": Vector4(.218,.01,.022,.032), "Adhiraj": Vector4(.202,.13,.041,.004),
	"Adrien": Vector4(.219,.04,.032,.018), "Andrew": Vector4(.198,-.16,.029,.002),
	"Hansel": Vector4(.204,.43,.045,.054), "Axel": Vector4(.210,.20,.037,-.009),
	"Camilo": Vector4(.193,.02,.036,.012), "Elsy": Vector4(.215,.07,.027,-.026),
	"Eric": Vector4(.204,.05,.035,.009), "Jaimin": Vector4(.189,.10,.039,.017),
	"Omotola": Vector4(.208,-.08,.026,.012), "Tola": Vector4(.222,-.03,.024,.006),
	"Chaitanya": Vector4(.198,.12,.036,-.014), "Chau": Vector4(.225,.02,.024,.013),
	"David": Vector4(.189,.18,.047,-.012), "John": Vector4(.228,-.23,.034,-.027),
	"Lin": Vector4(.222,-.01,.023,-.016), "Theo": Vector4(.216,-.10,.026,.003),
}

static func sculpt(head: Node3D, person: String, skin: Color, hair: Color, facial_hair: bool) -> void:
	var p: Vector4 = OUTLINES[person]
	# Height, half width, depth towards camera, depth at back of skull.
	var rings: Array[Vector4] = [
		Vector4(p.w,.008,.14,-.13), Vector4(p.w+.045,p.z,.42,.15),
		Vector4(1.66,p.y*.88,.545,.31), Vector4(1.77,p.y,.60,.408),
		Vector4(1.91,lerpf(p.y,p.x,.67),.628,.496), Vector4(2.035,p.x,.59,.535),
		Vector4(2.16,lerpf(p.x,.598,.42),.553,.568), Vector4(2.32,.59,.527,.554),
		Vector4(2.46,.56,.47,.494), Vector4(2.59,.50,.398,.422),
		Vector4(2.71,.38,.31,.335), Vector4(2.78,.22,.16,.215), Vector4(2.81,.006,.005,.005)
	]
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	const SIDES := 36
	for ring in rings:
		for i in range(SIDES):
			var a := TAU*i/SIDES
			var depth := (ring.z + ring.w)/2
			surface.add_vertex(Vector3(ring.y*sin(a),ring.x,(ring.w-ring.z)/2-depth*cos(a)))
	for row in range(rings.size()-1):
		for i in range(SIDES):
			var left := row*SIDES+i
			var right := row*SIDES+(i+1)%SIDES
			for index in [left,right,left+SIDES,right,right+SIDES,left+SIDES]:
				surface.add_index(index)
	surface.generate_normals()
	var face := MeshInstance3D.new()
	face.name = "Face"
	face.mesh = surface.commit()
	face.material_override = Toon.material(skin)
	head.add_child(face)
	var features: Vector4 = EXPRESSION[person]
	var brow_color := hair.darkened(.18)
	if person == "Zeke":
		brow_color = Color("80503e")
	elif person == "Colin":
		brow_color = Color("695648")
	for side in [-1,1]:
		var ear_x: float = side*(p.x+.01)
		Toon.sphere(head,.11,Vector3(ear_x,2.11,-.015),skin,Vector3(1,1.19,1))
		Toon.sphere(head,.062,Vector3(ear_x+side*.023,2.12,-.108),skin.darkened(.19),Vector3(.75,1.04,.38))
		var brow_y: float = 2.488 + features.w*side
		if person == "Hansel":
			brow_y = 2.442 if side<0 else 2.406
		var brow_z := -.443+(brow_y-2.48)*.53
		if person == "Hansel":
			brow_z = -.61
		var brow := Toon.sphere(head,1,Vector3(side*(features.x+.016),brow_y,brow_z),brow_color,Vector3(.155,features.z,.043))
		brow.rotation.z = side*features.y
		brow.rotation.y = -side*.412
		if person in ["Colin", "Zeke", "John"]:
			var crease := Toon.sphere(head,1,Vector3(side*.425,2.012,-.437),skin.darkened(.3),Vector3(.046,.009,.012))
			crease.rotation.y = -side*.73
			crease.rotation.z = -side*.27
	if person == "Colin":
		Toon.sphere(head,.088,Vector3(-.211,2.675,-.278),Color("fff191"),Vector3(.95,.52,.38)).rotation.z = .42
	if facial_hair or person in ["Zeke", "Camilo", "Jaimin"]:
		_facial_hair(head, person, skin, hair, p)

static func _facial_hair(head: Node3D, person: String, skin: Color, hair: Color, shape: Vector4) -> void:
	var beard := person in ["Axel", "Adhiraj"]
	var color := hair if beard else skin.darkened(.32)
	if person == "Adrien":
		color = Color("775138")
	if person in ["Zeke", "Jaimin", "Adrien"]:
		for i in range(15):
			var x := (i-7)*.042
			var y := 1.642 + .72*x*x + .013*(i%2)
			Toon.sphere(head,.011,Vector3(x,y,-.55+.85*x*x),color,Vector3(.78,1.65,1))
	if person == "Zeke":
		Toon.torus(head,.031,.046,Vector3(-.7,2.02,-.09),Color("cce3f0")).rotation.x = PI/2
		return
	for side in [-1,1]:
		var width := .124 if beard else .084
		var whisker := Toon.sphere(head,1,Vector3(side*width*.91,1.968,-.633),color,Vector3(width,.039 if beard else .021,.034))
		whisker.rotation.z = -side*.19
		if beard:
			var burn := Toon.sphere(head,.13,Vector3(side*shape.y*.91,1.838,-.171),hair,Vector3(.85,1.76,1.59))
			burn.rotation.z = -side*.44
			var cheek := Toon.sphere(head,.19,Vector3(side*shape.y*.66,1.716,-.32),hair,Vector3(1.01,.85,1.04))
			cheek.rotation.z = side*.43
	if beard:
		var chin := Toon.sphere(head,.31,Vector3(0,1.61,-.351),hair,Vector3(1.3,.62 if person == "Adhiraj" else .51,.74))
		Toon.sphere(chin,.162,Vector3(0,.069,-.241),hair)
	elif person == "Adrien":
		Toon.sphere(head,.072,Vector3(0,1.701,-.572),hair,Vector3(.91,.54,.39))

static func glasses(head: Node3D, person: String, square: bool) -> void:
	var thin := person in ["Colin", "Chau", "Zeke", "Theo"]
	var wire := Color("6c5341") if thin else Color("241f2b")
	if person == "Zeke":
		wire = Color("51445e")
	var thickness := .011 if thin else .023
	var radius := .205
	var height := .164 if square else .2
	var gap: float = EXPRESSION[person].x+.018
	for side in [-1,1]:
		# A superellipse gives square frames with rounded corners.
		var hoop := SurfaceTool.new()
		hoop.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in range(40):
			var a := TAU*i/40
			var exponent := .48 if square else 1.0
			var x := signf(cos(a))*pow(absf(cos(a)),exponent)
			var y := signf(sin(a))*pow(absf(sin(a)),exponent)
			for offset in [-thickness, thickness]:
				hoop.add_vertex(Vector3(side*gap+x*(radius+offset),2.232+y*(height+offset),-.718))
			var next := (i+1)%40*2
			for idx in [2*i,2*i+1,next,next,2*i+1,next+1]:
				hoop.add_index(idx)
		hoop.generate_normals()
		var lens := MeshInstance3D.new()
		lens.mesh = hoop.commit()
		var rim := Toon.material(wire,true)
		rim.cull_mode = BaseMaterial3D.CULL_DISABLED
		lens.material_override = rim
		head.add_child(lens)
		var arm := Color("e1ca9d") if person == "Lin" else wire
		Toon.box(head,Vector3(thickness*2,thickness*2.5,.74),Vector3(side*.535,2.253,-.36),arm).rotation.y = side*.28
	Toon.box(head,Vector3(.108,thickness*2.3,.035),Vector3(0,2.26,-.719),wire)
