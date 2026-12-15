class_name ToonPlayer
extends CharacterBody3D

var avatar: CartoonCharacter
var camera_rig: ChaseCamera
var controls_enabled := true
var speed := 7.0
var sprint_speed := 10.5
var last_safe_position := Vector3.ZERO
var boost_time := 0.0

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1 | 4
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.4
	capsule.height = 2.25
	collision.shape = capsule
	collision.position.y = 1.12
	add_child(collision)
	avatar = CartoonCharacter.new()
	avatar.position.y = 0.14
	add_child(avatar)
	avatar.configure(CastData.by_name("Colin"), false)
	last_safe_position = global_position

func _physics_process(delta: float) -> void:
	if not controls_enabled:
		return
	if not is_on_floor():
		velocity.y -= 18.0 * delta
	else:
		last_safe_position = global_position
		if Input.is_action_just_pressed("jump"):
			velocity.y = 6.5
	var input := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := Basis(Vector3.UP, camera_rig.yaw if camera_rig else 0.0) * Vector3(input.x, 0, input.y)
	boost_time = maxf(0.0, boost_time - delta)
	var target_speed := (sprint_speed if Input.is_action_pressed("sprint") else speed) * (1.35 if boost_time > 0.0 else 1.0)
	velocity.x = move_toward(velocity.x, direction.x * target_speed, delta * 35.0)
	velocity.z = move_toward(velocity.z, direction.z * target_speed, delta * 35.0)
	if direction.length_squared() > 0.01:
		avatar.rotation.y = lerp_angle(avatar.rotation.y, atan2(-direction.x, -direction.z), delta * 12.0)
	move_and_slide()
	avatar.animate(delta, Vector2(velocity.x, velocity.z).length())
	if global_position.y < -8.0:
		reset_to(last_safe_position + Vector3.UP)

func set_active(value: bool) -> void:
	controls_enabled = value
	visible = value
	collision_layer = 2 if value else 0
	collision_mask = (1 | 4) if value else 0
	if not value:
		velocity = Vector3.ZERO

func reset_to(pos: Vector3) -> void:
	global_position = pos
	velocity = Vector3.ZERO
