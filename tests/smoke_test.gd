extends SceneTree

var failures: Array[String] = []
var checks_run := 0

func _initialize() -> void:
	call_deferred("_run")

func check(condition: bool, message: String) -> void:
	checks_run += 1
	if not condition:
		failures.append(message)
		push_error("SMOKE TEST: " + message)

func _run() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.save_path = "user://smoke_test_progress.cfg"
	root.add_child(game)
	await process_frame
	await physics_frame
	check(game.intro != null and game.intro.active, "The cinematic intro should play on launch")
	game.intro.finish_intro()
	await process_frame
	await process_frame
	check(game.hud.root.visible and game.hud.title_overlay.visible, "Skipping the intro should reveal the title screen")
	game.replay_intro()
	await process_frame
	check(game.intro != null and game.intro.active, "The title screen should be able to replay the intro")
	game.intro.finish_intro()
	await process_frame
	await process_frame
	check(game.hud.title_overlay.visible, "Replay should return to the title screen")
	check(game.world.npcs.size() == 12, "All 12 non-player cast members should be present")
	check(CastData.PEOPLE.size() == 13, "The complete cast should contain 13 people")
	check(is_instance_valid(game.car), "Player car should exist")
	check(game.traffic.size() == 4, "Four traffic vehicles should be active")
	check(game.pickups.size() == 20, "Twenty coffee cups should be available")
	check(game.bonus_cards.size() == 7, "Seven hidden raccoon cards should be available")
	check(game.world.interactables.size() >= 14, "Redmond and Overlake objects should be interactive")
	game.start_game()
	check(game.player.controls_enabled, "Starting should enable on-foot controls")

	for person_name in game.world.npcs:
		game.open_character_dialogue(person_name)
		check(game.dialogue.active and game.dialogue.current_options.size() >= 4, "%s should offer conversation choices" % person_name)
		game._on_dialogue_option({"action": "tutorial", "value": "foot"})
		check("ON FOOT" in game.dialogue.body_label.text, "%s should explain how to play" % person_name)
		game.dialogue.close()
		check(not paused, "Closing conversation should resume play")
	for interaction_id in game.world.interactables:
		game.open_world_dialogue(interaction_id)
		check(game.dialogue.active and game.dialogue.current_options.size() >= 2, "%s should have an interactive dialogue" % interaction_id)
		game.dialogue.close()

	var cups_before_discovery: int = game.cups
	game.open_world_dialogue("checkout")
	game._on_dialogue_option({"action": "scan_donut"})
	check(game.cups == cups_before_discovery + 1, "First object discovery should award a coffee cup")
	game._on_dialogue_option({"action": "scan_donut"})
	check(game.cups == cups_before_discovery + 1, "Object discoveries should not be farmable")
	game.dialogue.close()
	game.open_world_dialogue("coffee")
	game._on_dialogue_option({"action": "brew_coffee"})
	check(game.player.boost_time > 14.0, "Espresso should grant a real speed boost")
	game.dialogue.close()
	game.open_world_dialogue("bell")
	game._on_dialogue_option({"action": "ring_bell"})
	check(game.world.raccoon_excited > 0.0, "The school bell should animate the raccoon")
	game.dialogue.close()
	game.open_world_dialogue("bike")
	game._on_dialogue_option({"action": "car_color", "value": "459ec4"})
	check(game.car_color == "459ec4", "The paint stand should change and save the car color")
	game.dialogue.close()
	var cups_before_cards: int = game.cups
	for card in game.bonus_cards.duplicate():
		game._on_bonus_card(card)
	await process_frame
	check(game.collected_cards.size() == 7 and game.bonus_cards.is_empty(), "All seven cards should be collectible")
	check(game.cups == cups_before_cards + 14, "Each card should award two cups")
	game.open_world_dialogue("hidden_car")
	game._on_dialogue_option({"action": "unlock_hidden", "value": "launcher"})
	check(game.owned_cars.has("launcher") and game.selected_car == "launcher", "Cards should unlock the hidden Lake Launcher")
	game.dialogue.close()
	game.open_world_dialogue("phone_mart")
	game._on_dialogue_option({"action": "select_car", "value": "comet"})
	check(game.selected_car == "comet", "The phone should select an owned vehicle")
	game.dialogue.close()
	var cups_before_missions: int = game.cups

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

	for mission_id in [0, 1, 2, 4, 3]:
		if mission_id == 0:
			game.open_character_dialogue("Eirini")
			game._on_dialogue_option({"action": "mission", "value": 0})
		elif mission_id == 4:
			game.open_character_dialogue("Andrew")
			game._on_dialogue_option({"action": "mission", "value": 4})
		elif mission_id == 3:
			game.open_world_dialogue("bonus_race")
			game._on_dialogue_option({"action": "start_bonus"})
			check(game.missions.rival.active, "The bonus race should spawn an active rival")
		else:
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
	check(game.cups == cups_before_missions + 43, "All five mission rewards should total 43 coffee cups")
	game.open_world_dialogue("phone_overlake")
	game._on_dialogue_option({"action": "buy_car", "value": "cruiser", "cost": 10})
	check(game.owned_cars.has("cruiser") and game.selected_car == "cruiser", "The phone should sell and select the Campus Cruiser")
	game._on_dialogue_option({"action": "buy_car", "value": "rally", "cost": 25})
	check(game.owned_cars.has("rally") and game.selected_car == "rally", "The phone should sell and select Raccoon Rally")
	game.dialogue.close()
	game.ruckus.add_ruckus(100.0)
	check(game.ruckus.chasing, "A full ruckus meter should start enforcement")
	var cups_before_fine: int = game.cups
	game.ruckus.resolve_busted()
	check(game.cups == cups_before_fine - 5 and not game.ruckus.chasing, "Getting caught should charge a fine and end the chase")
	print("SMOKE TEST: %s (%d checks, %d failures)" % ["PASS" if failures.is_empty() else "FAIL", checks_run, failures.size()])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	game.stop_audio()
	OS.delay_msec(100)
	game.queue_free()
	for i in range(3):
		await process_frame
	quit(0 if failures.is_empty() else 1)
