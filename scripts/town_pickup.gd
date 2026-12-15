class_name TownPickup
extends Area3D

signal collected(pickup: TownPickup)

var taken := false
var clock := 0.0
var visual: Node3D

func _ready() -> void:
	collision_layer = 8
	collision_mask = 2 | 4
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 1.35
	collision.shape = shape
	collision.position.y = 0.8
	add_child(collision)
	visual = Node3D.new()
	add_child(visual)
	Toon.cylinder(visual, 0.28, 0.65, Vector3(0, 0.65, 0), Color("f6e7c7"), 0.36)
	Toon.cylinder(visual, 0.38, 0.1, Vector3(0, 1.0, 0), Color("293d50"))
	Toon.cylinder(visual, 0.31, 0.3, Vector3(0, 0.65, 0), Color("df6759"), 0.34)
	var tag := Toon.label(visual, "R", Vector3(0, 0.68, -0.32), 28, Color("fff0c9"))
	tag.pixel_size = 0.006
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	clock += delta
	visual.rotation.y += delta * 1.8
	visual.position.y = 0.2 + sin(clock * 3.0) * 0.15

func _on_body_entered(body: Node3D) -> void:
	if taken or not (body is ToonPlayer or body is ArcadeCar):
		return
	taken = true
	set_deferred("monitoring", false)
	collected.emit(self)
	queue_free()
