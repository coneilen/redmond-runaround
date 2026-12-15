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
	# Headless windows default to a tiny dummy surface. Use the shipping aspect ratio.
	root.size = Vector2i(1280, 800)
	var game = load("res://scenes/main.tscn").instantiate()
	game.save_path = "user://smoke_test_progress.cfg"
	root.add_child(game)
	await process_frame
	await physics_frame
	check(game.intro != null and game.intro.active, "The cinematic intro should play on launch")
	var film: IntroDirector = game.intro
	var first_stage_id := film.stage.get_instance_id()
	check(absf(film.music.stream.get_length() - IntroDirector.INTRO_DURATION) < 0.03, "The score should last for the entire edit")
	var completions := [0]
	film.finished.connect(func(): completions[0] += 1)
	film.seek_picture(41 * IntroDirector.BEAT)
	check(film.stage.cup.visible and film.stage.cup.position.y > 3 and film.stage.actors.Zeke.visible, "Zeke should end up wearing the coffee cup")
	film.seek_picture(51.125 * IntroDirector.BEAT)
	var belly := film.stage.mascot.to_global(Vector3.UP * 0.8)
	check(belly.distance_to(film.stage.donut.global_position) < 0.1, "The raccoon should pass through the middle of the rolling donut")
	film.seek_picture(63 * IntroDirector.BEAT)
	check(film.stage.car.visible and not game.car.visible and not game.player.visible, "Stunt doubles should replace the gameplay car and player")
	film.seek_picture(84 * IntroDirector.BEAT)
	check("$5" in film.stage.price.text, "Andrew should show the initial toll")
	film.seek_picture(96 * IntroDirector.BEAT)
	check(film.stage.donut.position.y < 1.0 and "$5" in film.stage.price.text, "The 5/4 stumble should resolve on Hansel at bar 25")
	film.seek_picture(104 * IntroDirector.BEAT)
	check("$10" in film.stage.price.text and film.stage.donut.position.y < 1.1, "Andrew should double the fee after the donut lands")
	var skip := InputEventKey.new()
	skip.keycode = KEY_SPACE
	skip.pressed = true
	film._unhandled_input(skip)
	film.finish_intro()
	check(completions[0] == 1 and not film.stage.visible and not film.music.playing, "Skip should stop the film exactly once")
	check(game.world.rooftop_donut.visible and game.player.visible and game.car.visible and game.world.npcs.Hansel.visible, "Skipping must restore the real cast, car and rooftop sign immediately")
	await process_frame
	await process_frame
	check(game.hud.root.visible and game.hud.title_overlay.visible, "Skipping the intro should reveal the title screen")
	game.replay_intro()
	await process_frame
	check(game.intro != null and game.intro.active, "The title screen should be able to replay the intro")
	var replay: IntroDirector = game.intro
	check(replay.stage.sequence == 0 and replay.stage.get_instance_id() != first_stage_id, "Replay should start from the clouds with a fresh stage")
	replay.seek_picture(123 * IntroDirector.BEAT)
	check(replay._flash.color.a > 0.99 and not replay._stamp.visible, "The shutter flash should lead the stinger by one beat")
	replay.seek_picture(124 * IntroDirector.BEAT)
	check(replay._stamp.visible and replay.stage.mascot.visible and replay.stage.actors.Colin.visible, "The raccoon should photobomb the cast photo")
	replay.seek_picture(IntroDirector.INTRO_DURATION - 0.001)
	replay._process(0.01)
	check(not replay.active and game.chase_camera.camera.current and game.car.engine_player.volume_db > -80, "Natural completion should restore the gameplay lens and engine mix")
	await process_frame
	await process_frame
	check(game.hud.title_overlay.visible, "Replay should return to the title screen")
	check(game.world.npcs.size() == 13, "All 13 non-player cast members should be present")
	check(CastData.PEOPLE.size() == 14, "The complete cast should contain 14 people")
	check(is_instance_valid(game.car), "Player car should exist")
	check(game.traffic.size() == 4, "Four traffic vehicles should be active")
	check(game.pickups.size() == 20, "Twenty coffee cups should be available")
	check(game.bonus_cards.size() == 7, "Seven hidden raccoon cards should be available")
	check(game.world.interactables.size() >= 14, "Redmond and Overlake objects should be interactive")
	game.start_game()
	check(game.player.controls_enabled, "Starting should enable on-foot controls")

	for person_name in game.world.npcs:
		game.open_character_dialogue(person_name)
		await process_frame
		var speaker: CartoonCharacter = game.world.npcs[person_name]
		check(root.get_camera_3d() == game.portrait_camera and game.dialogue.speaker_node == speaker and not speaker.tag.visible, "%s should have a close-up without a name tag" % person_name)
		var face: Vector2 = game.portrait_camera.unproject_position(speaker.to_global(Vector3(0, 2.2, -0.5)))
		check(face.x > 0 and face.x < game.dialogue.panel.position.x and face.y > 0 and face.y < root.size.y, "%s's portrait should be clear of the choices" % person_name)
		check(game.dialogue.active and game.dialogue.current_options.size() >= 4, "%s should offer conversation choices" % person_name)
		game._on_dialogue_option({"action": "tutorial", "value": "foot"})
		check("ON FOOT" in game.dialogue.body_label.text, "%s should explain how to play" % person_name)
		game.dialogue.close()
		check(game.chase_camera.camera.current and speaker.tag.visible and game.player.visible and game.car.visible and game.hud.root.visible, "Closing the portrait should restore the gameplay camera and cast")
		check(not paused, "Closing conversation should resume play")
	game.open_character_dialogue("Hansel")
	game._on_dialogue_option(game.dialogue.current_options[0])
	check("Andrew" in game.dialogue.body_label.text and game.missions.active_id == -1, "Hansel should point to his aide without starting a mission")
	game.dialogue.close()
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
	var traffic_paint: StandardMaterial3D = game.traffic[0].get_node("Coachwork").get_meta("paint")
	var original_color := traffic_paint.albedo_color
	game._on_dialogue_option({"action": "car_color", "value": "459ec4"})
	check(game.car_color == "459ec4", "The paint stand should change and save the car color")
	check(game.car.get_node("Coachwork").get_meta("paint").albedo_color.is_equal_approx(Color("459ec4")) and traffic_paint.albedo_color == original_color, "New paint should reach the player's bodywork without tinting traffic")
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
			check("Hansel" in game.dialogue.body_label.text, "Andrew should introduce the mall boss")
			for option in game.dialogue.current_options:
				if option.action == "mission":
					game._on_dialogue_option(option)
					break
			game.open_character_dialogue("Hansel")
			check("close button" in game.dialogue.body_label.text, "Hansel should react to the kiosk mission")
			game.dialogue.close()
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
	game.open_character_dialogue("Hansel")
	check("Six kiosks gone" in game.dialogue.body_label.text, "Hansel should remember the completed mission")
	game.dialogue.close()
	game.open_world_dialogue("phone_overlake")
	game._on_dialogue_option({"action": "buy_car", "value": "cruiser", "cost": 10})
	check(game.owned_cars.has("cruiser") and game.selected_car == "cruiser", "The phone should sell and select the Campus Cruiser")
	game._on_dialogue_option({"action": "buy_car", "value": "rally", "cost": 25})
	check(game.owned_cars.has("rally") and game.selected_car == "rally", "The phone should sell and select Raccoon Rally")
	check(game.car.get_node("Coachwork").get_meta("model") == "rally" and game.car.wheels.size() == 4, "Swapping bodywork should retain four physics wheels")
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
