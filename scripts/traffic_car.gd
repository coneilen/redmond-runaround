class_name TrafficCar
extends CharacterBody3D

signal finished

var route: Array[Vector3] = []
var loop_route := true
var route_index := 0
var cruise_speed := 7.0
var active := true
var player_car: ArcadeCar
var walker: ToonPlayer
var model := "traffic"
var school_wait := 0.0
var vehicle_length := 4.1
var fleet: Array[TrafficCar] = []
var wheels: Array[Node3D] = []

const STOP_GAP := 1.65
const BRAKING := 12.0
const LOOK_AHEAD := 20.0
var _width: float
var _stopped := 0.0
var _retry := 0.0
var _pass_end := Vector3.INF
var _reverse := 0.0
var _probe := PhysicsShapeQueryParameters3D.new()
var _nearby: Array[Node3D] = []

func _ready() -> void:
	collision_layer = 4
	collision_mask = 1 | 2 | 4
	var size := CarVisual.dimensions(model)
	_width = size.x
	_probe.shape = BoxShape3D.new()
	_probe.collision_mask = collision_mask
	_probe.exclude = [get_rid()]
	vehicle_length = size.z
	size.y += 0.45
	Toon.collision_box(self, size, Vector3(0, size.y/2, 0))
	CarVisual.build(self, Color("59a7c7"), model)
	$Coachwork.position.y = 0.65
	var axle := CarVisual.axle(model)
	for x in [-axle.x, axle.x]:
		for z in [-axle.y, axle.y]:
			var wheel := Node3D.new()
			wheel.position = Vector3(x, 0.61, z)
			add_child(wheel)
			CarVisual.wheel_mesh(wheel)
			wheels.append(wheel)
	if not route.is_empty():
		look_at(Vector3(route[route_index].x, position.y, route[route_index].z))

func _physics_process(delta: float) -> void:
	if not active or route.is_empty():
		return
	if school_wait > 0.0:
		school_wait -= delta
		return
	var target := route[route_index]
	var flat_target := Vector3(target.x, global_position.y, target.z)
	var difference := flat_target - global_position
	var lane := _lane_direction() if loop_route else difference.normalized()
	var remaining := difference.dot(lane)
	# Cross the waypoint plane even if a detour put us alongside the marker.
	if remaining < (2.7 if loop_route else 3.0) and (not _pass_end.is_finite() or _straight_ahead()):
		if model == "bus" and route_index == 0:
			school_wait = 3.5
			velocity = Vector3.ZERO
		if not loop_route and route_index >= route.size() - 1:
			active = false
			velocity = Vector3.ZERO
			finished.emit()
			return
		route_index = (route_index + 1) % route.size()
		return
	var drive := lane * cruise_speed
	if loop_route:
		drive = _drive_lane(lane, difference, remaining, delta)
	var heading := lane if drive.is_zero_approx() else drive.normalized()
	if _pass_end.is_finite():
		heading = (lane * 6 + drive).normalized()
	rotation.y = lerp_angle(rotation.y, atan2(-heading.x, -heading.z), delta * (5.0 if loop_route else 3.5))
	velocity.x = move_toward(velocity.x, drive.x, delta * BRAKING)
	velocity.z = move_toward(velocity.z, drive.z, delta * BRAKING)
	velocity.y -= 18.0 * delta
	move_and_slide()
	var travel := get_position_delta().dot(lane)
	var moved := Vector2(get_position_delta().x, get_position_delta().z).length()
	_stopped = _stopped + delta if moved < .5 * delta else 0.0
	for wheel in wheels:
		wheel.rotate_x(-travel/0.43)

func _scan_nearby() -> void:
	_nearby.clear()
	if is_instance_valid(player_car):
		_nearby.append(player_car)
	if is_instance_valid(walker) and walker.collision_layer:
		_nearby.append(walker)
	for other in fleet:
		if other != self and other.active and global_position.distance_squared_to(other.global_position) < LOOK_AHEAD * LOOK_AHEAD:
			_nearby.append(other)

func _drive_lane(lane: Vector3, difference: Vector3, remaining: float, delta: float) -> Vector3:
	var right := lane.cross(Vector3.UP)
	var speed := minf(cruise_speed, 3.5 + remaining * .46)
	_retry -= delta
	if _reverse > 0:
		_reverse -= delta
		if _reverse > 0 and _clear(global_position, -lane, .7):
			return -lane * 2.4
		_reverse = 0
	if _pass_end.is_finite() and ((_pass_end - global_position).dot(lane) <= 0 or _stopped > 2.5):
		_pass_end = Vector3.INF
	var lead: Node3D
	var gap := 16.0
	var pass_offset := 0.0
	var pass_width := 0.0
	var keep_right := 0.0
	_scan_nearby()
	for other in _nearby:
		var offset := other.global_position - global_position
		var ahead := offset.dot(lane)
		if ahead <= 0 or ahead > LOOK_AHEAD or absf(offset.y) > 3:
			continue
		var extent := _extent(other)
		var distance := ahead - vehicle_length*.5 - extent.dot(lane.abs())
		var lateral := offset.dot(right)
		var clearance := _width*.5 + extent.dot(right.abs()) + .28
		if other is TrafficCar and other._pass_end.is_finite():
			var alignment := lane.dot(other._lane_direction())
			if alignment < -.9 and not _pass_end.is_finite():
				# Give an oncoming detour room to clear a wide obstruction.
				keep_right = 1.5
			elif alignment > .9 and absf(lateral) < 5:
				# Don't fill the space the passing driver needs to merge back.
				clearance = 5
		if absf(lateral) > clearance:
			if _yield_at_crossing(other, lane, ahead, lateral, clearance):
				speed = minf(speed, maxf(0, distance - STOP_GAP)*1.5)
		elif distance < gap:
			lead = other
			gap = distance
			pass_offset = lateral
			pass_width = clearance + .22
	if lead:
		# Leave a bumper gap plus roughly 0.7 seconds of travel at speed.
		speed = minf(speed, maxf(0, gap - STOP_GAP)*1.45)
	if not _pass_end.is_finite() and remaining < 14 and _corner_blocked(lane) and _stopped < 3:
		# Look through the turn before committing the nose of a long vehicle.
		var turn_at := vehicle_length*.5 + _extent(player_car).dot(lane.abs()) + STOP_GAP + .6
		if remaining <= turn_at and _turn_early(lane):
			return Vector3.ZERO
		speed = minf(speed, maxf(0,remaining - turn_at + .5)*1.6)
	elif _retry <= 0 and not _pass_end.is_finite():
		var parked: bool = lead is ArcadeCar and lead.linear_velocity.length() < .45 and gap < 10
		if parked or (_stopped > 1.1 and not _waiting_in_line(lead, lane)):
			_plan_pass(lane, right, remaining, gap, pass_offset, pass_width)
	return _steer(lane, difference.dot(right), speed, gap, keep_right)

func _waiting_in_line(lead: Node3D, lane: Vector3) -> bool:
	if not lead is TrafficCar:
		return false
	# Give a queue time to move off, but break a face-to-face standoff sooner.
	var patience := 6.0 if lane.dot(-lead.basis.z) > .6 else 3.0
	return lead.school_wait > 0 or lead._stopped < patience

func _steer(lane: Vector3, lateral_error: float, speed: float, gap: float, keep_right: float) -> Vector3:
	# Track a short point on the lane, rather than cutting diagonally all
	# the way to a distant corner after turning or passing.
	var right := lane.cross(Vector3.UP)
	lateral_error += keep_right
	if _pass_end.is_finite():
		lateral_error = (_pass_end-global_position).dot(right)
		speed = minf(speed, 5.5)
		if absf(lateral_error) > .05:
			speed = minf(speed, maxf(1.4,gap*.65))
			return lane * speed + right * clampf(lateral_error*2.4,-3.4,3.4)
	elif keep_right > 0 and lateral_error > .1:
		return lane * speed + right * minf(2.5,lateral_error*2.4)
	return (lane*5 + right*lateral_error).normalized() * speed

func _lane_direction() -> Vector3:
	return (route[route_index] - route[route_index-1]).normalized()

func _straight_ahead() -> bool:
	return (route[(route_index+1)%route.size()] - route[route_index]).dot(_lane_direction()) > 0

func _extent(other: Node3D) -> Vector3:
	# Project both axes: a van parked across a lane is wide, not long.
	if other is ToonPlayer:
		return Vector3(.5, 1, .5)
	var size := CarVisual.dimensions(other.model)
	return (other.global_basis.z.abs() * size.z + other.global_basis.x.abs() * size.x) * .5

func _yield_at_crossing(other: Node3D, lane: Vector3, ahead: float, lateral: float, clearance: float) -> bool:
	var motion: Vector3 = other.linear_velocity if other is ArcadeCar else other.velocity
	var across := motion.dot(lane.cross(Vector3.UP))
	if lateral * across >= 0 or absf(across) < .5:
		return false
	# The closer driver proceeds; dispatch order breaks ties. Always give
	# the player priority if they will enter the lane before we clear it.
	if other is TrafficCar:
		if is_equal_approx(ahead, absf(lateral)):
			return get_index() > other.get_index()
		if ahead < absf(lateral):
			return false
	var entry := (absf(lateral)-clearance)/absf(across)
	return entry <= (ahead + vehicle_length*.5)/maxf(3, velocity.dot(lane))

func _corner_blocked(lane: Vector3) -> bool:
	if not is_instance_valid(player_car) or player_car.linear_velocity.length() >= .45:
		return false
	var next := (route[(route_index+1)%route.size()] - route[route_index]).normalized()
	var offset := player_car.global_position - route[route_index]
	return (absf(next.dot(lane)) < .1 and absf(offset.y) < 3 and absf(offset.dot(lane)) < 2
		and offset.dot(next) >= -1 and offset.dot(next) < 8)

func _turn_early(lane: Vector3) -> bool:
	# Route around the inside of a blocked corner instead of passing it
	# on the outside and turning straight back into the obstruction.
	var next := (route[(route_index+1)%route.size()] - route[route_index]).normalized()
	var half := _extent(player_car).dot(lane.abs())
	var inside := player_car.global_position - lane * (half + _width*.5 + .5)
	inside.y = global_position.y
	if not _on_road(inside + next*9):
		inside += lane * (half*2 + _width + 1)
	if not _on_road(inside + next*9) or not _clear(inside,next,9):
		return false
	_pass_end = inside + next*9
	route_index = (route_index + 1) % route.size()
	return true

func _plan_pass(lane: Vector3, right: Vector3, remaining: float, gap: float, offset: float, clearance: float) -> void:
	_retry = .6
	# Check the whole passing corridor, including the rear swing. Recheck
	# after a delay if another vehicle currently occupies the escape lane.
	var distance := minf(gap,10) + vehicle_length + 6
	if not _straight_ahead():
		distance = minf(remaining, distance)
	var shifts: Array[float] = [offset+clearance, offset-clearance, 2.7, -2.7, -4.0]
	for shift in shifts:
		if absf(shift) < .2:
			continue
		var start := global_position + right * shift
		if not _on_road(start) or not _on_road(start + lane*distance*.5) or not _on_road(start + lane*distance):
			continue
		if not _clear(start, lane, distance) or not _clear(global_position, right*signf(shift), absf(shift), true):
			continue
		_pass_end = start + lane*distance
		# A physics contact (e.g. a courier outside the fleet) can stop us
		# even when no tracked vehicle is in front. Make room to steer.
		var pinned := gap < 2.6 or (_stopped > 1.1 and is_on_wall())
		_stopped = 0
		if pinned and _on_road(global_position - lane*2.5) and _clear(global_position,-lane,2.5):
			_reverse = .85
		return

func _on_road(point: Vector3) -> bool:
	for road in RedmondWorld.ROAD_RECTS:
		if road.grow(-_width*.5).has_point(Vector2(point.x,point.z)):
			return true
	return false

func _clear(start: Vector3, direction: Vector3, distance: float, sideways := false) -> bool:
	var box: BoxShape3D = _probe.shape
	var length := _width if sideways else vehicle_length
	var width := vehicle_length if sideways else _width
	box.size = Vector3(width + (-.15 if sideways else .6), 1.0, length+distance)
	_probe.transform = Transform3D(Basis.looking_at(direction), start + direction*distance*.5 + Vector3.UP)
	return get_world_3d().direct_space_state.intersect_shape(_probe,1).is_empty()

func set_color(color: Color) -> void:
	CarVisual.repaint(self, color)
