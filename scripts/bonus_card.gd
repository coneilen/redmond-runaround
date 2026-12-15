class_name BonusCard
extends Area3D

signal collected(card: BonusCard)

var card_id := 0
var taken := false
var visual: Node3D
var clock := 0.0

func _ready() -> void:
	collision_layer = 8
	collision_mask = 2 | 4
	var collision := CollisionShape3D.new()
	var shape := SphereShape3D.new()
	shape.radius = 1.25
	collision.shape = shape
	collision.position.y = 0.8
	add_child(collision)
	visual = Node3D.new()
	add_child(visual)
	Toon.box(visual, Vector3(0.8, 1.1, 0.09), Vector3(0, 0.85, 0), Color("775ba7"))
	Toon.box(visual, Vector3(0.66, 0.85, 0.04), Vector3(0, 0.85, -0.065), Color("f0d272"))
	var tag := Toon.label(visual, "R\n★", Vector3(0, 0.9, -0.1), 40, Color("553e75"))
	tag.pixel_size = 0.007
	var name_tag := Toon.label(visual, "RACCOON CARD", Vector3(0, 1.8, 0), 28, Color("fff0b5"))
	name_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	name_tag.pixel_size = 0.007
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	clock += delta
	visual.rotation.y += delta * 1.5
	visual.position.y = 0.2 + sin(clock * 2.5) * 0.14

func _on_body_entered(body: Node3D) -> void:
	if taken or not (body is ToonPlayer or body is ArcadeCar):
		return
	taken = true
	set_deferred("monitoring", false)
	collected.emit(self)
	queue_free()
