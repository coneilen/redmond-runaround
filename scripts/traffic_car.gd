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

func _ready() -> void:
	collision_layer = 4
	collision_mask = 1 | 2 | 4
	var size := CarVisual.dimensions(model)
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
	if difference.length() < 3.0:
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
	var direction := difference.normalized()
	var desired_speed := minf(cruise_speed, 3.5 + difference.length()*0.46) if loop_route else cruise_speed
	if is_instance_valid(player_car):
		desired_speed = minf(desired_speed, _following_speed(player_car, direction, CarVisual.dimensions(player_car.model).z))
	if is_instance_valid(walker) and walker.controls_enabled:
		desired_speed = minf(desired_speed, _following_speed(walker, direction, 1.0))
	for other in fleet:
		if other != self and other.active and global_position.distance_squared_to(other.global_position) < 256:
			# At a crossing, the earlier dispatch has priority. Always queue in lane.
			if direction.dot(-other.basis.z) > 0.6 or other.get_index() < get_index():
				desired_speed = minf(desired_speed, _following_speed(other, direction, other.vehicle_length))
	rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 3.5)
	velocity.x = move_toward(velocity.x, direction.x * desired_speed, delta * 12.0)
	velocity.z = move_toward(velocity.z, direction.z * desired_speed, delta * 12.0)
	velocity.y -= 18.0 * delta
	move_and_slide()
	for wheel in wheels:
		wheel.rotate_x(-get_position_delta().length()/0.43)

func _following_speed(other: Node3D, direction: Vector3, length: float) -> float:
	var gap := other.global_position - global_position
	gap.y = 0
	var ahead := direction.dot(gap)
	var clearance := CarVisual.dimensions(model).x/2 + (0.74 if other is ToonPlayer else 1.36)
	if ahead <= 0.0 or (gap - direction*ahead).length() > clearance:
		return cruise_speed
	return maxf(0.0, (ahead - (length + vehicle_length)*0.5 - 1.2)*1.35)

func set_color(color: Color) -> void:
	CarVisual.repaint(self, color)
