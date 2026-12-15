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
const Art := preload("res://scripts/episode_art.gd")
var _arrows: Node3D

func _ready() -> void:
	visual = Node3D.new()
	add_child(visual)
	var accent := Art.TEAL
	if id in ["bounce", "toast"]:
		accent = Art.GOLD
	elif id in ["mix", "studio", "launch"]:
		accent = Art.CORAL
	var base := Toon.torus(self,1.21,1.63,Vector3.UP*.083,Art.INK)
	base.scale.y = .35
	var ring := Toon.torus(self,1.29,1.55,Vector3.UP*.143,accent)
	ring.scale.y = .44
	_arrows = Node3D.new()
	add_child(_arrows)
	for i in range(8):
		var angle := i*TAU/8
		Toon.box(_arrows,Vector3(.14,.072,.36),Vector3(sin(angle)*1.83,.063,cos(angle)*1.83),accent).rotation.y = angle
	for side in [-1,1]:
		for y in [0,.37]:
			var arm := Toon.box(visual,Vector3(.84,.29,.16),Vector3(side*.289,y,0),Art.INK)
			arm.rotation.z = side*.55
			Toon.box(arm,Vector3(.696,.161,.06),Vector3.BACK*.086,accent)
	tag = Toon.label(visual, title, Vector3.UP*1.01, 44, Art.PAPER)
	tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	tag.outline_modulate = Art.INK
	tag.outline_size = 15
	tag.pixel_size = 0.0095
	for part in find_children("*","MeshInstance3D",true,false):
		if part.material_override is StandardMaterial3D:
			part.material_override = CartoonCharacter._cel_finish(part.material_override.albedo_color)
		part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_update_beacon()

func _update_beacon() -> void:
	var lens := get_viewport().get_camera_3d()
	if lens:
		var gap := lens.global_position - global_position
		visual.rotation.y = atan2(gap.x,gap.z)
	var height := 4.96 if id == "refuge" else 3.46 if id == "ledger" else 3.07
	visual.position.y = height + sin(clock*3.4)*.16
	_arrows.rotation.y = clock*.52

func _process(delta: float) -> void:
	if done:
		return
	clock += delta
	_update_beacon()

func complete() -> void:
	done = true
	hide()
	queue_free()
