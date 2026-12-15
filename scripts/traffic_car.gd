class_name TrafficCar
extends CharacterBody3D

signal finished

var route: Array[Vector3] = []
var loop_route := true
var route_index := 0
var cruise_speed := 7.0
var active := true
var player_car: ArcadeCar

func _ready() -> void:
	collision_layer = 4
	collision_mask = 1 | 2 | 4
	Toon.collision_box(self, Vector3(2.0, 1.25, 4.0), Vector3(0, 0.65, 0))
	CarVisual.build(self, Color("59a7c7"))
	for x in [-1.05, 1.05]:
		for z in [-1.35, 1.35]:
			var wheel := Node3D.new()
			wheel.position = Vector3(x, 0.43, z)
			add_child(wheel)
			CarVisual.wheel_mesh(wheel)

func _physics_process(delta: float) -> void:
	if not active or route.is_empty():
		return
	var target := route[route_index]
	var flat_target := Vector3(target.x, global_position.y, target.z)
	var difference := flat_target - global_position
	if difference.length() < 3.0:
		if not loop_route and route_index >= route.size() - 1:
			active = false
			velocity = Vector3.ZERO
			finished.emit()
			return
		route_index = (route_index + 1) % route.size()
		return
	var direction := difference.normalized()
	var desired_speed := cruise_speed
	if is_instance_valid(player_car):
		var to_player := player_car.global_position - global_position
		if to_player.length() < 8.0 and direction.dot(to_player.normalized()) > 0.65:
			desired_speed = 0.0
	rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 3.5)
	velocity.x = move_toward(velocity.x, direction.x * desired_speed, delta * 8.0)
	velocity.z = move_toward(velocity.z, direction.z * desired_speed, delta * 8.0)
	velocity.y -= 18.0 * delta
	move_and_slide()

func set_color(color: Color) -> void:
	# Tint only the main body; glass and trim keep their shared palette.
	for child in get_children():
		if child is MeshInstance3D and child.mesh is BoxMesh and child.position.y == 0.24:
			child.material_override = Toon.material(color)
