class_name ChaseCamera
extends Node3D

var target: Node3D
var camera: Camera3D
var arm: SpringArm3D
# Open on the mart facade with Eirini beside Colin rather than behind him.
var yaw := 0.69
var pitch := -0.10
var driving := false
var input_enabled := false
var manual_time := 0.0

func _ready() -> void:
	arm = SpringArm3D.new()
	arm.spring_length = 5.5
	arm.margin = 0.3
	arm.collision_mask = 1 | 4
	var shape := SphereShape3D.new()
	shape.radius = 0.22
	arm.shape = shape
	add_child(arm)
	camera = Camera3D.new()
	camera.fov = 68.0
	camera.near = 0.12
	camera.far = 450.0
	camera.current = true
	arm.add_child(camera)

func set_target(new_target: Node3D, in_car: bool) -> void:
	target = new_target
	driving = in_car
	arm.spring_length = 8.5 if in_car else 7.0
	camera.fov = 73.0 if in_car else 70.0
	arm.clear_excluded_objects()
	if target is CollisionObject3D:
		arm.add_excluded_object(target.get_rid())
	if in_car:
		yaw = target.global_rotation.y
		pitch = -0.22
		if target is ArcadeCar and target.model in ["bus", "van"]:
			arm.spring_length = 13.5 if target.model == "bus" else 10.5
			pitch = -0.31

func _unhandled_input(event: InputEvent) -> void:
	if not input_enabled:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x * 0.0032
		pitch = clampf(pitch - event.relative.y * 0.0025, -0.85, 0.1)
		manual_time = 2.5

func _physics_process(delta: float) -> void:
	if not is_instance_valid(target):
		return
	manual_time -= delta
	if input_enabled:
		var look := Input.get_vector("camera_left", "camera_right", "camera_up", "camera_down")
		if look.length_squared() > 0.02:
			yaw -= look.x * delta * 2.7
			pitch = clampf(pitch - look.y * delta * 2.0, -0.85, 0.1)
			manual_time = 2.5
	if driving and manual_time <= 0.0 and target is ArcadeCar and target.linear_velocity.length() > 2.0:
		yaw = lerp_angle(yaw, target.global_rotation.y, delta * 1.8)
	rotation = Vector3(pitch, yaw, 0)
	var height := 1.4 if driving else 1.9
	if driving and target is ArcadeCar:
		height = maxf(height, CarVisual.dimensions(target.model).y)
	var desired := target.global_position + Vector3.UP * height
	global_position = global_position.lerp(desired, 1.0 - exp(-delta * 12.0))
