class_name ArcadeCar
extends VehicleBody3D

signal reckless_bump(impact: float)

var controls_enabled := false
var max_speed := 27.0
var engine_power := 1750.0
var steering_max := 0.56
var vehicle_name := "Red Comet"
var model := "comet"
var chassis: CollisionShape3D
var collision_cooldown := 0.0
var spawn_transform: Transform3D
var engine_player: AudioStreamPlayer3D
var wheels: Array[VehicleWheel3D] = []

func _ready() -> void:
	mass = 720.0
	collision_layer = 4
	collision_mask = 1 | 2 | 4
	contact_monitor = true
	max_contacts_reported = 4
	body_entered.connect(_on_body_entered)
	linear_damp = 0.12
	angular_damp = 2.5
	center_of_mass_mode = RigidBody3D.CENTER_OF_MASS_MODE_CUSTOM
	center_of_mass = Vector3(0, -0.28, 0)
	chassis = Toon.collision_box(self, Vector3(2.1, 0.8, 4.1), Vector3(0, 0.25, 0))
	CarVisual.build(self, Color("e75b56"))
	_fit_wheels()
	spawn_transform = global_transform
	engine_player = AudioStreamPlayer3D.new()
	engine_player.unit_size = 8.0
	engine_player.max_distance = 45.0
	add_child(engine_player)
	if ResourceLoader.exists("res://assets/audio/engine.wav"):
		var engine_stream := load("res://assets/audio/engine.wav") as AudioStreamWAV
		engine_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		engine_stream.loop_begin = 0
		engine_stream.loop_end = int(engine_stream.get_length() * engine_stream.mix_rate)
		engine_player.stream = engine_stream
		engine_player.play()

func _fit_wheels() -> void:
	# VehicleWheel3D records its suspension origin when entering the tree.
	for wheel in wheels:
		wheel.free()
	wheels.clear()
	var axle := CarVisual.axle(model)
	for z in [-axle.y, axle.y]:
		for x in [-axle.x, axle.x]:
			_add_wheel(Vector3(x, -0.25, z), z < 0)

func _add_wheel(pos: Vector3, steering_wheel: bool) -> void:
	var wheel := VehicleWheel3D.new()
	wheel.position = pos
	wheel.use_as_steering = steering_wheel
	wheel.use_as_traction = not steering_wheel
	# The paved surface is raised above the world's collision plane.
	wheel.wheel_radius = 0.56 if model in ["bus", "van"] else 0.43
	wheel.wheel_rest_length = 0.22
	wheel.wheel_friction_slip = 3.4
	wheel.suspension_stiffness = 38.0
	wheel.suspension_max_force = 6500.0
	wheel.suspension_travel = 0.28
	wheel.damping_compression = 4.0
	wheel.damping_relaxation = 5.0
	add_child(wheel)
	CarVisual.wheel_mesh(wheel)
	wheels.append(wheel)

func _exit_tree() -> void:
	if is_instance_valid(engine_player):
		engine_player.stop()
		engine_player.stream = null

func _physics_process(delta: float) -> void:
	collision_cooldown = maxf(0.0, collision_cooldown - delta)
	if engine_player and engine_player.playing:
		engine_player.pitch_scale = lerpf(engine_player.pitch_scale, 0.75 + linear_velocity.length() * 0.055, delta * 4.0)
	if not controls_enabled:
		engine_force = 0.0
		brake = 2.5
		steering = lerpf(steering, 0.0, delta * 4.0)
		return
	var throttle := Input.get_axis("reverse", "accelerate")
	var steering_input := Input.get_axis("steer_right", "steer_left")
	var speed_ratio := clampf(linear_velocity.length() / max_speed, 0.0, 1.0)
	# Godot drives toward +Z; our headlights and camera face local -Z.
	engine_force = -throttle * engine_power * (1.0 - speed_ratio * 0.72)
	steering = lerpf(steering, steering_input * lerpf(steering_max, 0.28, speed_ratio), delta * 6.0)
	brake = 0.0
	if is_zero_approx(throttle):
		brake = 1.8
	if Input.is_action_pressed("handbrake"):
		brake = 12.0
		engine_force = 0.0
	# A modest downforce makes jumps and fast cornering forgiving.
	apply_central_force(Vector3.DOWN * linear_velocity.length() * 24.0)
	var flat_velocity := Vector3(linear_velocity.x, 0, linear_velocity.z)
	if flat_velocity.length() > max_speed:
		flat_velocity = flat_velocity.normalized() * max_speed
		linear_velocity.x = flat_velocity.x
		linear_velocity.z = flat_velocity.z

func apply_vehicle(vehicle_id: String) -> void:
	var body := get_node("Coachwork")
	if body.get_meta("model") != vehicle_id:
		var previous_axle := CarVisual.axle(model)
		model = vehicle_id
		body.free()
		CarVisual.build(self, Color.WHITE, vehicle_id)
		var size := CarVisual.dimensions(model)
		if model not in ["bus", "van"]:
			size.y = 0.8
		chassis.shape.size = size
		chassis.position.y = size.y/2 - 0.15
		if previous_axle != CarVisual.axle(model):
			_fit_wheels()
	match vehicle_id:
		"bus":
			vehicle_name = "Ridge School Bus"
			max_speed = 21.0
			engine_power = 2680.0
			steering_max = 0.72
			mass = 1050.0
			set_color(Color("ffb11d"))
		"van":
			vehicle_name = "Byte Size Express"
			max_speed = 25.0
			engine_power = 2150.0
			steering_max = 0.62
			mass = 860.0
			set_color(Color("72d7bc"))
		"cruiser":
			vehicle_name = "Campus Cruiser"
			max_speed = 24.0
			engine_power = 1500.0
			steering_max = 0.64
			mass = 650.0
			set_color(Color("459ec4"))
		"rally":
			vehicle_name = "Raccoon Rally"
			max_speed = 32.0
			engine_power = 2100.0
			steering_max = 0.58
			mass = 700.0
			set_color(Color("efb94f"))
		"launcher":
			vehicle_name = "Lake Launcher"
			max_speed = 35.0
			engine_power = 2350.0
			steering_max = 0.6
			mass = 760.0
			set_color(Color("8c68b5"))
		_:
			vehicle_name = "Red Comet"
			max_speed = 27.0
			engine_power = 1750.0
			steering_max = 0.56
			mass = 720.0
			set_color(Color("e75b56"))

func _on_body_entered(body: Node) -> void:
	if controls_enabled and collision_cooldown <= 0.0 and (body is TrafficCar or body is ParkingEnforcer):
		var impact := Vector3(linear_velocity.x, 0, linear_velocity.z).length()
		if impact > 4.0:
			collision_cooldown = 1.2
			reckless_bump.emit(clampf(impact * 3.0, 15.0, 38.0))

func set_color(color: Color) -> void:
	CarVisual.repaint(self, color)

func speed_kph() -> int:
	return int(Vector3(linear_velocity.x, 0, linear_velocity.z).length() * 3.6)

func reset_car(pos: Vector3 = Vector3.INF) -> void:
	var reset_pos := pos
	if not reset_pos.is_finite():
		reset_pos = global_position + Vector3(0, 2.2, 0)
	var yaw := global_rotation.y
	global_transform = Transform3D(Basis(Vector3.UP, yaw), reset_pos)
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
	engine_force = 0.0
	brake = 8.0

func respawn() -> void:
	global_transform = spawn_transform
	global_position += Vector3.UP * 0.5
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO
