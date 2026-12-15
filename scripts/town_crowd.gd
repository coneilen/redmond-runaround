class_name TownCrowd
extends Node3D
## Ambient residents live here, outside the story cast and interaction lists.
## Routes are closed two-way footpaths, sampled from a common clock. No
## physics bodies, pathfinding queries, input handlers or per-person nodes.

const LOOKS := 32
const LANE := 0.57
const TURN := PI * LANE
const VIEW_RADIUS := 96.0
const GROUND := -0.045
const PAVEMENT := 0.10
enum Activity { WALK, JOG, CHAT, CHEER }

class Resident:
	var look: int
	var activity: int
	var origin: Vector2
	var direction: Vector2
	var length := 0.0
	var phase: float
	var speed := 0.0
	var elevation: float
	var size: Vector3
	var point: Vector2
	var facing: Vector2
	var wave := 0.0
	var next_wave := 0.0
	var dodge := Vector2.ZERO

	func sample(clock: float) -> void:
		if length == 0:
			point = origin
			facing = direction
			return
		var half_loop := length + TURN
		var distance := fposmod(phase + speed*clock, 2*half_loop)
		var returning := distance >= half_loop
		var along := -direction if returning else direction
		var across := Vector2(-along.y, along.x)
		var start := origin + direction*length if returning else origin
		var local := fposmod(distance, half_loop)
		if local < length:
			point = start + along*local + across*LANE
			facing = along
		else:
			var angle := (local-length)/LANE
			point = start + along*length + (across*cos(angle) + along*sin(angle))*LANE
			facing = along*cos(angle) - across*sin(angle)

var people: Array[Resident] = []
var batches: Array[MultiMesh] = []
var _counts := PackedInt32Array()
var _rng := RandomNumberGenerator.new()
var _clock := 0.0
var _player: ToonPlayer
var _car: ArcadeCar
var _missions: MissionManager

func build(player: ToonPlayer, car: ArcadeCar, missions: MissionManager) -> void:
	_player = player
	_car = car
	_missions = missions
	_rng.seed = 87219
	_build_paths()
	_build_gatherings()
	_outer_blocks()
	_counts.resize(LOOKS)
	for person in people:
		_counts[person.look] += 1
	var builder := preload("res://scripts/crowd_mesh.gd").new()
	var ink := ShaderMaterial.new()
	ink.shader = preload("res://scripts/crowd.gdshader")
	for i in range(LOOKS):
		var mesh := MultiMesh.new()
		mesh.transform_format = MultiMesh.TRANSFORM_3D
		mesh.use_colors = true
		mesh.use_custom_data = true
		mesh.mesh = builder.build(i)
		mesh.instance_count = _counts[i]
		for slot in range(mesh.instance_count):
			mesh.set_instance_color(slot, Color.WHITE)
		mesh.visible_instance_count = 0
		batches.append(mesh)
		var batch := MultiMeshInstance3D.new()
		batch.multimesh = mesh
		batch.material_override = ink
		batch.extra_cull_margin = 1.0
		add_child(batch)
	hide()

func _resident(pos: Vector2, direction: Vector2, height: float, activity: int) -> Resident:
	var p := Resident.new()
	p.look = (people.size()*17 + 3) % LOOKS
	p.activity = activity
	p.origin = pos
	p.direction = direction
	p.elevation = height
	var width := _rng.randf_range(.73,.94)
	p.size = Vector3(width, _rng.randf_range(.79,1.035), width)
	p.phase = _rng.randf_range(0,TAU)
	people.append(p)
	return p

func _path(a: Vector2, b: Vector2, count: int, height := PAVEMENT, jog := false) -> void:
	var length := a.distance_to(b)
	var speed := _rng.randf_range(2.9,3.8) if jog else _rng.randf_range(1.22,1.96)
	var offset := _rng.randf()
	# Shared speed within one lane keeps neighbors from walking through each other.
	for i in range(count):
		var p := _resident(a, a.direction_to(b), height, Activity.JOG if jog else Activity.WALK)
		p.speed = speed
		p.length = length
		p.phase = (i + offset + _rng.randf_range(-.21,.21))*2*(length+TURN)/count

func _build_paths() -> void:
	# Each segment ends before a junction. Breaks leave space for the phone
	# booths, bus bays, hydrants, pier, shop doors and street furniture.
	# Main Street and the mart forecourt.
	_path(Vector2(-62,-8.39),Vector2(-32,-8.39),6)
	_path(Vector2(-23,-8.39),Vector2(-11,-8.39),2)
	_path(Vector2(12,-8.39),Vector2(21,-8.39),2)
	_path(Vector2(27,-8.39),Vector2(68,-8.39),5)
	_path(Vector2(-68,8.39),Vector2(-33,8.39),5)
	_path(Vector2(-26,8.39),Vector2(-16,8.39),2)
	_path(Vector2(17,8.39),Vector2(26.5,8.39),2)
	_path(Vector2(51.5,8.39),Vector2(60,8.39),3)
	# Residential blocks, campus and the school road.
	for z in [-63.3,-46.65,41.65]:
		_path(Vector2(-67,z),Vector2(-12,z),5)
		_path(Vector2(12,z),Vector2(63,z),5)
	_path(Vector2(-68,58.45),Vector2(-32,58.45),4)
	_path(Vector2(12,58.45),Vector2(69,58.45),5)
	for x in [-71.65,-8.36,8.36,71.65]:
		_path(Vector2(x,-43),Vector2(x,-12),4)
		_path(Vector2(x,12),Vector2(x,35),3)
	_path(Vector2(88.35,-44),Vector2(88.35,-11),5)
	_path(Vector2(-88.35,-43),Vector2(-88.35,-12),4)
	_path(Vector2(-88.35,11),Vector2(-88.35,24),2)
	_path(Vector2(-93,-10),Vector2(-93,15),3,GROUND,true)
	_path(Vector2(-93,24),Vector2(-93,41),2,.12,true)
	_path(Vector2(10,-69),Vector2(24,-69),3,GROUND)
	_path(Vector2(15,73),Vector2(41,73),3,GROUND,true)
	_path(Vector2(-63,69),Vector2(-51,69),2,GROUND)
	_path(Vector2(-44,70),Vector2(-23,70),3,GROUND)
	# Overlake promenades and the stadium circuit.
	_path(Vector2(148,41.65),Vector2(156,41.65),2)
	_path(Vector2(170,41.65),Vector2(178,41.65),2)
	_path(Vector2(185,41.65),Vector2(199,41.65),3)
	for z in [58.4,128.6,145.4]:
		_path(Vector2(144,z),Vector2(192,z),5)
	_path(Vector2(152,78.65),Vector2(192,78.65),5)
	_path(Vector2(141,95.4),Vector2(161,95.4),4)
	_path(Vector2(184,95.4),Vector2(193,95.4),2)
	for x in [123.65,140.36,195.65,212.36]:
		if x != 123.65:
			_path(Vector2(x,62),Vector2(x,76),2)
		_path(Vector2(x,98),Vector2(x,126),3)
	_path(Vector2(86,66),Vector2(86,80),2,GROUND,true)
	_path(Vector2(149,34),Vector2(157,34),2,GROUND)
	_path(Vector2(170,37),Vector2(193,37),5,GROUND)
	_path(Vector2(145,65),Vector2(145,76),2,GROUND,true)

func _pair(x: float, z: float, height := GROUND) -> void:
	var axis := Vector2.RIGHT.rotated(_rng.randf_range(-.6,.6))
	for side in [-1,1]:
		_resident(Vector2(x,z)+axis*side, -axis*side, height, Activity.CHAT)

func _build_gatherings() -> void:
	# Window shoppers, patio conversations, school groups and campus breaks.
	_pair(-53,-11.7,.12)
	_pair(-37,-11.6,.12)
	_pair(-47,-22,.19)
	_pair(-32,15)
	_pair(24,14)
	_pair(52,13.5)
	_pair(40,23,.19)
	_pair(-50,-73)
	_pair(35,-72)
	_pair(58,-69)
	_pair(-57,65)
	_pair(-38,65)
	_pair(-23,65)
	_pair(-94,55, .12)
	_pair(104,30,.5)
	_pair(152,29)
	_pair(173,29)
	_pair(187,27.8)
	_pair(161,17,.19)
	_pair(175,17,.19)
	_pair(166,61)
	_pair(174,74)
	_pair(154,149)
	_pair(177,153)
	for x in [148,150,152,158,160,173,175,184,186,188]:
		_resident(Vector2(x,97.9), Vector2.UP, GROUND, Activity.CHEER)

func _outer_blocks() -> void:
	# The new outer streets have long blocks with gaps at cross streets.
	for z in [-233.4,-216.6,-153.4,-136.6]:
		_path(Vector2(-146,z),Vector2(-107,z),4)
		_path(Vector2(-86,z),Vector2(-13,z),6)
		_path(Vector2(14,z),Vector2(81,z),6)
		_path(Vector2(99,z),Vector2(143,z),4)
		_path(Vector2(178,z),Vector2(243,z),6)
	for z in [128.6,145.4]:
		_path(Vector2(-145,z),Vector2(-92,z),7)
		_path(Vector2(-68,z),Vector2(-12,z),7)
		_path(Vector2(13,z),Vector2(112,z),10)
	for x in [-168.4,251.6]:
		_path(Vector2(x,-125),Vector2(x,-70),4)
		_path(Vector2(x,-38),Vector2(x,33),6)
		_path(Vector2(x,65),Vector2(x,118),5)
	_path(Vector2(8.38,-127),Vector2(8.38,-68),6)
	_path(Vector2(-8.38,70),Vector2(-8.38,118),5)
	_pair(182,-169)
	_pair(211,-171)
	_pair(223,-157)
	_pair(54,-164)
	_pair(33,-164)
	_pair(-14,123)
	_pair(-74,153)
	_pair(51,151)
	_pair(-149,22)
	_pair(-148,34)

func _process(delta: float) -> void:
	if not is_visible_in_tree():
		return
	_clock += delta
	var driving := _car.controls_enabled
	var focus := _car.global_position if driving else _player.global_position
	var center := Vector2(focus.x,focus.z)
	var car_pos := Vector2(_car.position.x,_car.position.z)
	var forward := Vector2(-_car.basis.z.x,-_car.basis.z.z).normalized()
	var dimensions := CarVisual.dimensions(_car.model)
	var velocity := Vector2(_car.linear_velocity.x,_car.linear_velocity.z).limit_length(18)
	_counts.fill(0)
	for p in people:
		p.sample(_clock)
		if p.point.distance_squared_to(center) > VIEW_RADIUS*VIEW_RADIUS:
			continue
		var to_player := center - p.point
		var goal := Vector2.ZERO
		# Step out of the path of a car taking a shortcut, or give Colin room
		# to walk. Background residents cannot be hit or push a physics body.
		var from_car := p.point-car_pos
		if from_car.length_squared() < 144:
			var next := from_car - velocity*clampf(from_car.dot(velocity)/maxf(velocity.length_squared(),.01),0,.38)
			var near := next - forward*clampf(next.dot(forward),-dimensions.z*.5,dimensions.z*.5)
			var space := dimensions.x*.5 + 1.26
			if near.length() < space:
				var away := near.normalized() if near.length() > .1 else forward.orthogonal()
				goal = away*(space-near.length())
		if not driving and to_player.length_squared() < 2.25:
			var yield_dir := -to_player.normalized() if to_player.length_squared() > 0.01 else p.facing.orthogonal()
			goal += yield_dir*(1.5-to_player.length())
		for objective in _missions.objectives:
			var away := p.point - Vector2(objective.position.x,objective.position.z)
			if away.length_squared() < 4:
				goal += away.normalized()*(2.0-away.length())
		# Yield toward the block, never into a lane of moving traffic.
		if goal != Vector2.ZERO:
			for road in RedmondWorld.ROAD_RECTS:
				var edge: Rect2 = road.grow(.58)
				if edge.has_point(p.point+goal):
					if edge.size.x > edge.size.y:
						goal.y = -goal.y
					else:
						goal.x = -goal.x
		p.dodge = p.dodge.move_toward(goal, delta*(6.8 if goal != Vector2.ZERO else 2.2))
		_pose(p, to_player, driving)
	for i in range(LOOKS):
		batches[i].visible_instance_count = _counts[i]

func _pose(p: Resident, to_player: Vector2, driving: bool) -> void:
	var phase := p.phase + _clock*(p.speed*4.3 if p.speed > 0 else 2.8)
	var stride := minf(.85,p.speed*.265)
	var gesture := 0.0
	var glance := sin(phase*.44)*.09
	if p.activity == Activity.CHAT:
		gesture = maxf(0,sin(phase*.43))*(.72 + .27*cos(phase*2))
	elif p.activity == Activity.CHEER:
		gesture = 1.15 + .97*sin(phase*1.75)
	if not driving and to_player.length_squared() < 22 and p.facing.dot(to_player) > 0:
		glance = clampf(p.facing.angle_to(to_player),-.68,.68)
		if _clock >= p.next_wave and p.activity != Activity.JOG:
			p.wave = _clock + 1.24
			p.next_wave = _clock + 7.5
	if p.wave > _clock:
		var remaining := p.wave - _clock
		var lift := smoothstep(0,.22,minf(remaining,1.24-remaining))
		gesture = lerpf(gesture,2.43+.33*sin(remaining*15),lift)
	var point := p.point + p.dodge
	var basis := Basis(Vector3.UP,atan2(-p.facing.x,-p.facing.y)).scaled_local(p.size)
	var batch := batches[p.look]
	var slot := _counts[p.look]
	batch.set_instance_transform(slot,Transform3D(basis,Vector3(point.x,p.elevation,point.y)))
	batch.set_instance_custom_data(slot,Color(fposmod(phase,TAU),stride,gesture,glance))
	_counts[p.look] += 1
