class_name MissionObjective
extends Area3D

signal entered(objective: MissionObjective, body: Node3D)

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
	shape.radius = 2.3
	collision.shape = shape
	collision.position.y = 1.1
	add_child(collision)
	visual = Node3D.new()
	add_child(visual)
	base_y = position.y
	var color := Color("f7d34e") if kind != "deliver" else Color("63e0b0")
	if kind == "spam":
		color = Color("ef6670")
	var ring := Toon.torus(visual, 1.25, 1.5, Vector3(0, 0.18, 0), color)
	if kind == "checkpoint":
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
	var tag := Toon.label(visual, caption, Vector3(0, 3.0, 0), 36, color)
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.pixel_size = 0.009
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	if consumed:
		return
	clock += delta
	visual.rotation.y += delta * 0.7
	visual.position.y = sin(clock * 2.5) * 0.12

func _on_body_entered(body: Node3D) -> void:
	if consumed:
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
