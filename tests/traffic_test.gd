extends SceneTree
## Exercise the actual seven circuits, including the shared west-side merge.
## Run with --fixed-fps 60 so long queues can be tested faster than real time.

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func _check(ok: bool, message: String) -> void:
	if not ok:
		failures.append(message)
		push_error(message)

func _run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.save_path = "user://traffic_test_%d.cfg" % OS.get_process_id()
	game.intro_enabled = false
	root.add_child(game)
	game.start_game()
	# Keep physics, scenery and colliders. Skip cosmetic animation and HUD work.
	for node in [game, game.hud, game.crowd, game.world, game.world.sights, game.world.wildlife]:
		node.set_process(false)
	game.car.freeze = true
	game.car.rotation.y = 0
	game.car.reset_car(Vector3(-83, 1, -52))
	game.player.reset_to(Vector3(-42, .2, -2.8))
	var fleet: Array[TrafficCar] = game.traffic
	_check(fleet.size() == 24, "Expected the full traffic fleet")
	var progress := {}
	for car in fleet:
		progress[car] = {"index": car.route_index, "gates": 0, "last": car.position, "stuck": 0, "worst": 0}
	var stop_time := 0.0
	var contacts := {}
	var off_road := {}
	var fps := Engine.physics_ticks_per_second
	for tick in range(150 * fps):
		await physics_frame
		for car in fleet:
			if car.school_wait > 0:
				stop_time += 1.0 / fps
			for i in car.get_slide_collision_count():
				var body := car.get_slide_collision(i).get_collider()
				if body == game.car or body == game.player:
					contacts[car.name] = true
			if tick % fps != 0:
				continue
			var stats: Dictionary = progress[car]
			if car.route_index != stats.index:
				stats.gates += 1
				stats.index = car.route_index
			if car.position.distance_to(stats.last) < 1 and car.school_wait <= 0:
				stats.stuck += 1
				stats.worst = maxi(stats.worst, stats.stuck)
			else:
				stats.stuck = 0
			stats.last = car.position
			var point := Vector2(car.position.x, car.position.z)
			if not RedmondWorld.ROAD_RECTS.any(func(road): return road.has_point(point)):
				off_road[car.name] = point
	for car in fleet:
		var stats: Dictionary = progress[car]
		_check(stats.gates >= car.route.size(), "%s failed to complete a circuit" % car.name)
		_check(stats.worst < 8, "%s stalled for %d seconds" % [car.name, stats.worst])
	_check(stop_time >= 3.4, "School bus must still stop at school")
	_check(contacts.is_empty(), "Traffic hit the parked car or pedestrian: %s" % contacts)
	_check(off_road.is_empty(), "Drivers left the road: %s" % off_road)
	print("TRAFFIC TEST: %s (%d vehicles, %d failures)" % ["PASS" if failures.is_empty() else "FAIL", fleet.size(), failures.size()])
	game.stop_audio()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	game.queue_free()
	await process_frame
	await process_frame
	quit(0 if failures.is_empty() else 1)
