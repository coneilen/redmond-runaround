class_name WorldInteractable
extends Node3D

var interaction_id := ""
var title := "INTERACT"
var accent := Color("ffda62")
var clock := 0.0
var bounce := 0.0
var visual: Node3D

func _ready() -> void:
	visual = Node3D.new()
	add_child(visual)
	var ring := Toon.torus(visual, 0.48, 0.62, Vector3(0, 0.12, 0), accent)
	var tag := Toon.label(visual, "!", Vector3(0, 2.15, 0), 52, accent)
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.pixel_size = 0.009
	tag.outline_size = 8

func _process(delta: float) -> void:
	clock += delta
	visual.position.y = 0.08 + sin(clock * 2.8) * 0.09
	visual.rotation.y += delta * 0.45
	bounce = maxf(0.0, bounce - delta * 2.5)
	visual.scale = Vector3.ONE * (1.0 + sin(bounce * PI) * 0.5)

func celebrate() -> void:
	bounce = 1.0
