class_name ParkingEnforcer
extends CharacterBody3D

signal caught_driver
signal driver_escaped

var target: ArcadeCar
var pursuing := false:
	set(value):
		pursuing = value
		collision_layer = 4 if value else 0
		collision_mask = (1 | 2 | 4) if value else 0
var close_time := 0.0
var escape_time := 0.0
var flash_clock := 0.0
var red_light: MeshInstance3D
var blue_light: MeshInstance3D

func _ready() -> void:
	# A hidden patrol car must not leave a solid obstacle at its last stop.
	pursuing = false
	Toon.collision_box(self, Vector3(2.0, 1.25, 4.0), Vector3(0, 0.65, 0))
	CarVisual.build(self, Color("f0eee1"), "patrol")
	var body := get_node("Coachwork") as Node3D
	Toon.box(body, Vector3(2.25, 0.28, 2.6), Vector3(0, 0.42, 0.1), Color("315d87"))
	Toon.box(body, Vector3(1.3, 0.12, 0.35), Vector3(0, 1.42, 0.2), Color("202c3a"))
	red_light = Toon.box(body, Vector3(0.52, 0.2, 0.3), Vector3(-0.34, 1.55, 0.2), Color("ef5159"))
	blue_light = Toon.box(body, Vector3(0.52, 0.2, 0.3), Vector3(0.34, 1.55, 0.2), Color("4b9ee6"))
	for x in [-1.05, 1.05]:
		for z in [-1.35, 1.35]:
			var wheel := Node3D.new()
			wheel.position = Vector3(x, 0.43, z)
			add_child(wheel)
			CarVisual.wheel_mesh(wheel)
	hide()

func _physics_process(delta: float) -> void:
	flash_clock += delta
	red_light.visible = pursuing and int(flash_clock * 7) % 2 == 0
	blue_light.visible = pursuing and not red_light.visible
	if not pursuing or not is_instance_valid(target):
		return
	var to_target := target.global_position - global_position
	to_target.y = 0
	var distance := to_target.length()
	var direction := to_target.normalized()
	rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 4.0)
	var speed := 12.5 if distance > 10.0 else 8.0
	velocity.x = direction.x * speed
	velocity.z = direction.z * speed
	velocity.y -= 18.0 * delta
	move_and_slide()
	if distance < 4.3 and target.linear_velocity.length() < 10.0:
		close_time += delta
	else:
		close_time = maxf(0.0, close_time - delta * 2.0)
	if close_time > 1.8:
		pursuing = false
		hide()
		caught_driver.emit()
		return
	if distance > 48.0:
		escape_time += delta
	else:
		escape_time = 0.0
	if escape_time > 5.0:
		pursuing = false
		hide()
		driver_escaped.emit()

func begin(target_car: ArcadeCar) -> void:
	target = target_car
	var behind := target.global_transform.basis.z * 13.0
	global_position = target.global_position + behind + Vector3.UP
	rotation.y = target.global_rotation.y
	close_time = 0.0
	escape_time = 0.0
	pursuing = true
	show()
