class_name EpisodeMarker
extends Node3D
## A story waypoint with no collision or auto-collection. The episode decides
## when a player is close enough and what the interaction means.

var id := ""
var title := "LOOK HERE"
var radius := 4.0
var done := false
var clock := 0.0
var visual: Node3D
var tag: Label3D

func _ready() -> void:
	visual = Node3D.new()
	add_child(visual)
	var ring := Toon.torus(visual, 1.3, 1.55, Vector3(0, 0.16, 0), Color("73d9ca"))
	tag = Toon.label(visual, title, Vector3(0, 2.6, 0), 34, Color("fff0b5"))
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.pixel_size = 0.009

func _process(delta: float) -> void:
	if done:
		return
	clock += delta
	visual.rotation.y += delta * 0.6
	visual.position.y = sin(clock * 2.6) * 0.12

func complete() -> void:
	done = true
	hide()
	queue_free()
