extends RefCounted
## Reusable, low-detail character silhouettes for the background population.
## Bake the parts once per outfit rather than creating nodes per limb per person.

const SKIN := ["ffd746", "e2a337", "a95e32", "ffc643", "ffe163", "874732"]
const HAIR := ["392237", "6b372b", "251f31", "ca602f", "ffb52d", "beb0ad", "392d43"]
const CLOTH := ["ec5260", "39bca7", "8775cd", "ec923c", "4482c4", "c9548b", "659c46", "227684", "9d4563", "f6c344", "534686"]
const INK := Color("241f37")
const IVORY := Color("fff7d9")

var _round: Array
var _box: Array
var _vertices := PackedVector3Array()
var _normals := PackedVector3Array()
var _colors := PackedColorArray()
var _joints := PackedVector2Array()
var _indices := PackedInt32Array()

func _init() -> void:
	var sphere := SphereMesh.new()
	sphere.radius = 1
	sphere.height = 2
	sphere.radial_segments = 10
	sphere.rings = 5
	_round = sphere.get_mesh_arrays()
	_box = BoxMesh.new().get_mesh_arrays()

func _part(shape: Array, center: Vector3, size: Vector3, color: Color, joint := 0, angle := 0.0) -> void:
	var offset := _vertices.size()
	var points: PackedVector3Array = shape[Mesh.ARRAY_VERTEX]
	var normals: PackedVector3Array = shape[Mesh.ARRAY_NORMAL]
	var rotation := Basis(Vector3.BACK, angle)
	var pivot := 1.31 if abs(joint) == 1 else 0.74
	for i in range(points.size()):
		_vertices.append(center + rotation * (points[i] * size))
		_normals.append((rotation * (normals[i] / size)).normalized())
		_colors.append(color)
		_joints.append(Vector2(joint, pivot))
	for index in shape[Mesh.ARRAY_INDEX]:
		_indices.append(offset + index)

func build(style: int) -> ArrayMesh:
	var skin := Color(SKIN[(style*5 + style/7) % SKIN.size()])
	var hair := Color(HAIR[(style*3 + 1) % HAIR.size()])
	var shirt := Color(CLOTH[style % CLOTH.size()])
	var trim := Color(CLOTH[(style+5) % CLOTH.size()])
	var pants := [INK, Color("3c5484"), Color("66405a"), Color("615047"), Color("305567")]
	var suit: Color = pants[(style/2) % pants.size()]
	_part(_round, Vector3(0,1.07,0), Vector3(.438,.512,.31), shirt)
	_part(_round, Vector3(0,1.39,0), Vector3(.34,.132,.275), IVORY if style%3 else trim)
	_part(_round, Vector3(0,1.92,0), Vector3(.53,.598,.493), skin, 3)
	_part(_round, Vector3(0,1.84,-.556), Vector3(.101,.081,.157), skin, 3)
	_part(_round, Vector3(0,1.67,-.461), Vector3(.151,.04,.037), INK, 3, .08)
	for side in [-1,1]:
		_part(_round, Vector3(side*.19,.455,0), Vector3(.157,.38,.165), suit, side*2)
		_part(_round, Vector3(side*.19,.126,-.072), Vector3(.172,.134,.256), INK if style%2 else IVORY, side*2)
		_part(_round, Vector3(side*.428,1.11,0), Vector3(.131,.31,.14), shirt, side, side*.14)
		_part(_round, Vector3(side*.473,.8,0), Vector3(.122,.176,.137), skin, side)
		_part(_round, Vector3(side*.508,1.92,0), Vector3(.099,.105,.086), skin, 3)
		_part(_round, Vector3(side*.175,2.014,-.442), Vector3(.183,.19,.124), Color.WHITE, 3)
		_part(_round, Vector3(side*.147,2.005,-.559), Vector3(.046,.054,.029), INK, 3)
		_part(_round, Vector3(side*.19,2.239,-.418), Vector3(.122,.024,.032), hair, 3, -side*.16)
	_part(_round, Vector3(0,2.134,.148), Vector3(.55,.422,.443), hair, 3)
	match style % 8:
		0: # Ball cap
			_part(_round, Vector3(0,2.326,0), Vector3(.56,.31,.54), trim, 3)
			_part(_round, Vector3(0,2.286,-.458), Vector3(.47,.054,.37), trim, 3)
		1: # Ponytail
			_part(_round, Vector3(0,2.23,.52), Vector3(.248,.39,.251), hair, 3)
			_part(_round, Vector3(0,2.34,-.13), Vector3(.535,.21,.419), hair, 3, .14)
		2: # Swept forelock
			_part(_round, Vector3(.075,2.405,-.23), Vector3(.515,.216,.343), hair, 3, -.24)
		3: # Curls
			for i in range(7):
				var a := TAU*i/7
				_part(_round, Vector3(.382*cos(a),2.38,.335*sin(a)), Vector3(.229,.227,.216), hair, 3)
		4: # Knit hat
			_part(_round, Vector3(0,2.36,0), Vector3(.578,.368,.532), shirt, 3)
			_part(_round, Vector3(0,2.32,0), Vector3(.594,.111,.564), trim, 3)
			_part(_round, Vector3(0,2.734,0), Vector3.ONE*.119, IVORY, 3)
		5: # Bob
			_part(_round, Vector3(0,1.972,.23), Vector3(.613,.617,.431), hair, 3)
			for side in [-1,1]:
				_part(_round, Vector3(side*.46,2,-.13), Vector3(.148,.509,.227), hair, 3, side*.07)
		6: # Headphones
			for side in [-1,1]:
				_part(_round, Vector3(side*.546,1.962,0), Vector3(.123,.215,.193), trim, 3)
			_part(_round, Vector3(0,2.36,-.129), Vector3(.525,.233,.41), hair, 3)
		7: # Top knot
			_part(_round, Vector3(0,2.566,.146), Vector3(.257,.26,.267), hair, 3)
	match style % 5:
		0: # Backpack
			_part(_box, Vector3(0,1.08,.312), Vector3(.63,.69,.304), trim)
			for side in [-1,1]:
				_part(_box, Vector3(side*.252,1.181,-.231), Vector3(.075,.465,.064), trim)
		1: # Shopping bag
			_part(_box, Vector3(-.578,.512,0), Vector3(.307,.486,.401), trim, -1)
			_part(_box, Vector3(-.578,.705,0), Vector3(.319,.083,.413), IVORY, -1)
		2:
			_part(_round, Vector3(0,.984,0), Vector3(.448,.116,.32), trim)
		3:
			_part(_box, Vector3(-.136,1.205,-.289), Vector3(.122,.44,.056), IVORY, 0, .24)
		4:
			_part(_box, Vector3(0,1.08,-.308), Vector3(.04,.55,.04), IVORY)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _vertices
	arrays[Mesh.ARRAY_NORMAL] = _normals
	arrays[Mesh.ARRAY_COLOR] = _colors
	arrays[Mesh.ARRAY_TEX_UV] = _joints
	arrays[Mesh.ARRAY_INDEX] = _indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	_vertices.clear()
	_normals.clear()
	_colors.clear()
	_joints.clear()
	_indices.clear()
	return mesh
