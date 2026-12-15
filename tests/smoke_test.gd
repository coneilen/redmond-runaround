extends SceneTree

var failures: Array[String] = []

func _initialize() -> void:
	call_deferred("_run")

func check(condition: bool, message: String) -> void:
	if not condition:
		failures.append(message)
		push_error("SMOKE TEST: " + message)

func _run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.save_path = "user://smoke_test_progress.cfg"
	root.add_child(game)
	await process_frame
	await physics_frame
	check(game.world.npcs.size() == 12, "All 12 non-player cast members should be present")
	check(CastData.PEOPLE.size() == 13, "The complete cast should contain 13 people")
	check(is_instance_valid(game.car), "Player car should exist")
	check(game.traffic.size() == 4, "Four traffic vehicles should be active")
	check(game.pickups.size() == 20, "Twenty coffee cups should be available")
	game.start_game()
	check(game.player.controls_enabled, "Starting should enable on-foot controls")
	game._enter_car()
	await physics_frame
	check(game.in_car and game.car.controls_enabled, "Entering should transfer control to the car")
	check(not game.player.controls_enabled and not game.player.visible, "The driver should be hidden while driving")
	Input.action_press("accelerate")
	for i in range(90):
		await physics_frame
	Input.action_release("accelerate")
	check(game.car.speed_kph() > 15, "The car should accelerate under engine power")
	game.car.linear_velocity = Vector3.ZERO
	game._exit_car()
	await physics_frame
	check(not game.in_car and game.player.controls_enabled, "Exiting should restore on-foot control")

	for mission_id in range(3):
		game.missions.start_mission(mission_id)
		check(game.missions.active_id == mission_id, "Mission %d should start" % mission_id)
		var guard := 0
		while game.missions.active_id == mission_id and guard < 20:
			var current = game.missions.objectives.duplicate()
			for objective in current:
				if is_instance_valid(objective):
					game.missions._on_objective_entered(objective, game.car)
			await process_frame
			guard += 1
		check(game.missions.completed[mission_id], "Mission %d should be completable" % mission_id)
		check(game.missions.active_id == -1, "Mission %d should clear its active state" % mission_id)
	check(game.cups == 21, "Mission rewards should total 21 coffee cups")
	print("SMOKE TEST: %s (%d checks, %d failures)" % ["PASS" if failures.is_empty() else "FAIL", 14 + 3 * 3, failures.size()])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	game.stop_audio()
	OS.delay_msec(100)
	game.queue_free()
	for i in range(3):
		await process_frame
	quit(0 if failures.is_empty() else 1)
