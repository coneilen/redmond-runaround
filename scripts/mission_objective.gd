class_name MissionObjective
extends Area3D

signal entered(objective: MissionObjective, body: Node3D)

const STOP_TIME := 0.75
var dwell := 0.0
var tag: Label3D

var mission_id := 0
var kind := "collect"
var order := 0
var caption := "SUPPLIES"
var consumed := false
var visual: Node3D
var base_y := 0.0
var clock := 0.0

func _ready() -> void:
	collision_layer = 8
	collision_mask = 2 | 4
	monitoring = true
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 4.2 if kind == "stop" else 2.3
	collision.shape = shape
	collision.position.y = 1.1
	add_child(collision)
	visual = Node3D.new()
	add_child(visual)
	base_y = position.y
	var color := Color("63e0b0") if kind in ["deliver", "console"] else Color("f7d34e")
	if kind == "spam":
		color = Color("ef6670")
	var ring := Toon.torus(visual, 1.25, 1.5, Vector3(0, 0.18, 0), color)
	if kind == "stop":
		ring.scale = Vector3(3,1,3)
		Toon.cylinder(visual,0.07,3.2,Vector3(0,1.6,4),Color("273449"))
		Toon.box(visual,Vector3(1.6,0.94,0.12),Vector3(0,3,4),Color("273449"))
		Toon.label(visual,"BUS 07",Vector3(0,3,4.09),33,color)
	elif kind == "dish":
		Toon.cylinder(visual,0.21,1.6,Vector3.UP*0.8,Color("524382"))
		var dish := Toon.cylinder(visual,0.31,0.54,Vector3.UP*1.65,Color("bfa8ff"),1.25)
		dish.rotation.z = 0.78
		Toon.cylinder(dish,0.06,1.1,Vector3.UP*0.55,Color.WHITE)
		Toon.sphere(dish,0.17,Vector3.UP*1.15,color)
	elif kind == "console":
		Toon.box(visual,Vector3(1.4,1.3,0.65),Vector3.UP*0.65,Color("273449"))
		Toon.cylinder(visual,0.42,0.25,Vector3.UP*1.36,color)
	elif kind == "checkpoint":
		Toon.box(visual, Vector3(0.18, 4.8, 0.18), Vector3(-2.1, 2.4, 0), color)
		Toon.box(visual, Vector3(0.18, 4.8, 0.18), Vector3(2.1, 2.4, 0), color)
		Toon.box(visual, Vector3(4.4, 0.18, 0.18), Vector3(0, 4.8, 0), color)
	elif kind == "deliver":
		Toon.cylinder(visual, 1.25, 0.18, Vector3(0, 0.15, 0), color)
		Toon.cylinder(visual, 0.1, 4.0, Vector3(0, 2.0, 0), color)
		Toon.box(visual, Vector3(1.7, 0.85, 0.08), Vector3(0.8, 3.6, 0), color)
	elif kind == "spam":
		Toon.box(visual, Vector3(1.1, 1.7, 0.8), Vector3(0, 0.9, 0), Color("34485a"))
		Toon.box(visual, Vector3(0.88, 0.85, 0.06), Vector3(0, 1.05, -0.43), color)
		Toon.label(visual, "ADS!\nCLICK?", Vector3(0, 1.1, -0.48), 28, Color("fff2c4"))
	else:
		Toon.box(visual, Vector3(1.0, 0.85, 1.0), Vector3(0, 0.75, 0), Color("d99a59"))
		Toon.box(visual, Vector3(1.08, 0.16, 1.08), Vector3(0, 1.2, 0), color)
		Toon.box(visual, Vector3(0.16, 0.9, 1.04), Vector3(0, 0.75, 0), color)
	tag = Toon.label(visual, caption, Vector3(0, 4.35 if kind == "stop" else 3.0, 0), 36, color)
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.pixel_size = 0.009
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	if consumed:
		return
	clock += delta
	if kind != "stop":
		visual.rotation.y += delta * 0.7
	visual.position.y = sin(clock * 2.5) * 0.12

func _physics_process(delta: float) -> void:
	if consumed or kind != "stop":
		return
	for body in get_overlapping_bodies():
		if body is ArcadeCar and body.model == "bus" and body.controls_enabled and body.global_position.distance_to(global_position) < 4.4:
			if body.linear_velocity.length() > 1.25:
				dwell = 0
				tag.text = "BRAKE HERE"
			else:
				dwell += delta
				tag.text = "FREE RIDE  %d%%" % mini(100, int(100*dwell/STOP_TIME))
				if dwell >= STOP_TIME:
					entered.emit(self, body)
			return
	dwell = 0
	tag.text = caption

func _on_body_entered(body: Node3D) -> void:
	if consumed or kind == "stop":
		return
	if kind == "spam":
		if not body is ArcadeCar or body.linear_velocity.length() < 3.0:
			return
	if body is ToonPlayer or body is ArcadeCar:
		entered.emit(self, body)

func consume() -> void:
	consumed = true
	set_deferred("monitoring", false)
	hide()
	queue_free()
