extends SceneTree
## End-to-end episode coverage: both evidence routes, both Paper Trail
## approaches, both endings, timing windows, retry and save restoration.

var failures: Array[String] = []
var checks_run := 0
var game: Node
var save_path := ""

func _initialize() -> void:
	call_deferred("_run")

func check(condition: bool, message: String) -> void:
	checks_run += 1
	if not condition:
		failures.append(message)
		push_error("EPISODE TEST: " + message)

func _new_game(path: String) -> Node:
	var instance = load("res://scenes/main.tscn").instantiate()
	instance.save_path = path
	instance.intro_enabled = false
	root.add_child(instance)
	await process_frame
	await physics_frame
	instance.start_game()
	return instance

func _skip_scene() -> void:
	var episode = game.missions.episode
	if is_instance_valid(episode.scene) and episode.scene.active:
		episode.scene.finish_scene()
	await process_frame
	await process_frame

func _start(job: int) -> void:
	game.missions.start_mission(job)
	check(game.missions.active_id == job, "Job %d should start" % job)
	if job >= 7:
		check(game.missions.episode.active_job == job, "Episode should own job %d" % job)
	await _skip_scene()

func _interact() -> void:
	game.missions.episode._try_interact()

func _stop_objective() -> void:
	for objective in game.missions.objectives.duplicate():
		if is_instance_valid(objective) and objective.kind == "stop":
			objective.dwell = MissionObjective.STOP_TIME
			game.missions._on_objective_entered(objective, game.car)
			await process_frame
			return
	check(false, "Expected a bus stop objective")

func _finish_photos() -> void:
	await _start(7)
	var episode = game.missions.episode
	game.player.reset_to(GoingUpEpisode.VANTAGE_BOUNCE)
	_interact()
	check(episode.camera_mode.active, "The first vantage should raise the camera")
	game.world.sights._clock = 1.0
	var missed: Dictionary = episode.take_photo("bounce")
	check(not missed.ok and not episode.photos.bounce, "A badly timed photo should not count as evidence")
	game.world.sights._clock = 13.95
	var bounced: Dictionary = episode.take_photo("bounce")
	check(bounced.ok and episode.photos.bounce, "A rider in the frame should count as evidence")
	episode.camera_mode.close()
	game.player.reset_to(GoingUpEpisode.VANTAGE_TOAST)
	_interact()
	game.world.sights._clock = PI / (2.0 * 0.9)
	var toast: Dictionary = episode.take_photo("toast")
	check(toast.ok and episode.photos.toast, "The full lens flare should count as evidence")
	if not episode.photos.sign:
		# The sign is a separate framing requirement; use a deliberate wide shot.
		episode.camera_mode.close()
		game.player.reset_to(GoingUpEpisode.VANTAGE_BOUNCE)
		_interact()
		game.world.sights._clock = 13.95
		episode.take_photo("bounce")
	check(episode.photos.sign, "The fee sign should be captured with a rider")
	await process_frame
	await _skip_scene()
	check(episode.phase == "deliver", "All three photos should lead to Chau's evidence choice")

func _handoff() -> void:
	var episode = game.missions.episode
	game.player.reset_to(GoingUpEpisode.REFUGE_POINT)
	episode._physics_process(0.016)
	check(episode.phase == "handoff", "The refuge should begin the elephant handoff")
	episode.elephant.trunk.rotation.x = -0.28
	_interact()
	check(episode.phase == "handoff", "An early envelope grab should be rejected")
	for i in range(35):
		await physics_frame
	episode.elephant.trunk.rotation.x = 0.0
	_interact()
	await process_frame

func _run() -> void:
	root.size = Vector2i(1280, 800)
	save_path = "user://episode_test_%d.cfg" % OS.get_process_id()
	game = await _new_game(save_path)
	var episode = game.missions.episode
	check(episode.ending.is_empty() and episode.completed_jobs.is_empty(), "A fresh save should have no episode outcome")
	check(not episode.fee_sign.visible, "Hansel's fee sign should not exist before the episode")
	await _finish_photos()
	game.open_character_dialogue("Chau")
	var has_studio := false
	for option in game.dialogue.current_options:
		if option.get("action") == "evidence" and option.get("value") == "studio":
			has_studio = true
			game._on_dialogue_option(option)
			break
	check(has_studio and episode.route == "studio", "Chau should offer the studio evidence route")
	check(episode.completed_jobs.has(7) and game.missions.active_id == -1, "Exhibit A should complete exactly once")

	# Studio: live courier pursuit and delivery.
	await _start(8)
	await _handoff()
	await _skip_scene()
	check(episode.phase == "tail" and is_instance_valid(episode.van), "The studio route should spawn a courier van")
	episode.van.position = episode.van_route[-1]
	episode.van_index = episode.van_route.size() - 1
	episode._update_tail(0.016)
	check(episode.van_parked and episode.phase == "ledger", "The courier should park at Trash Summit")
	game.player.reset_to(episode.van.global_position)
	_interact()
	check(episode.phase == "deliver_studio", "The ledger should become a studio delivery objective")
	game.player.reset_to(GoingUpEpisode.STUDIO_POINT)
	_interact()
	check(episode.completed_jobs.has(8) and episode.route == "studio", "The studio Paper Trail should complete")

	# Hearing: wrong microphone, then all five correct cues.
	await _start(9)
	check(game.in_car and game.car.model == "bus", "The hearing should provide a loaner bus")
	await _stop_objective()
	await _stop_objective()
	check(episode.phase == "mix_ready", "The studio hearing should reach the mixing desk")
	game.player.reset_to(GoingUpEpisode.STUDIO_POINT)
	_interact()
	check(episode.mixer.active, "The mixer should become playable")
	episode.mixer.choose(2)
	check(episode.mixer.index == 0 and episode.mixer.mistakes == 1, "A wrong microphone should repeat the cue")
	var guard := 0
	while episode.mixer.active and guard < 10:
		var channel: int = episode.mixer.cues[episode.mixer.index].channel
		episode.mixer.choose(channel)
		guard += 1
	await _skip_scene()
	check(episode.ending == "broadcast" and episode.completed_jobs.has(9), "The broadcast ending should complete the episode")
	check("CLOSED FOR CORRECTION" in episode.fee_label.text and "CORRECTION" in episode.headline.text, "The broadcast should change the sign and TV headline")

	# Andrew route: fan-club bus, with the player's own vehicle restored.
	episode.route = "andrew"
	await _start(8)
	await _handoff()
	var options: Array = game.dialogue.current_options
	var chose_fans := false
	for option in options:
		if option.get("action") == "approach" and option.get("value") == "fans":
			chose_fans = true
			game._on_dialogue_option(option)
			break
	check(chose_fans and episode.approach == "fans" and game.car.model == "bus", "Andrew should offer the fan-club bus approach")
	await _stop_objective()
	await _stop_objective()
	check(episode.completed_jobs.has(8) and not game.in_car and game.car.model == "comet", "Finishing the fan route should restore Colin's car and on-foot control")

	# Andrew route: paw print and the One-Line.
	episode.route = "andrew"
	await _start(8)
	await _handoff()
	var chose_train := false
	for option in game.dialogue.current_options:
		if option.get("action") == "approach" and option.get("value") == "train":
			chose_train = true
			game._on_dialogue_option(option)
			break
	check(chose_train and episode.phase == "paw", "Andrew should offer the One-Line approach")
	game.player.reset_to(GoingUpEpisode.COON_POINT)
	_interact()
	check(episode.phase == "train", "The raccoon should provide the paw print")
	game.player.reset_to(GoingUpEpisode.STATION_POINT)
	game.world.sights.board(game.player)
	game.world.sights._ride(12.0)
	check(episode.phase == "hall", "Arriving at Civic Station should advance the train route")
	game.player.reset_to(GoingUpEpisode.HALL_POINT)
	_interact()
	check(episode.completed_jobs.has(8), "Civic Hall should complete the One-Line route")

	# Demonstration: climb, step off and land on the pastry.
	episode.route = "andrew"
	await _start(9)
	await _stop_objective()
	await _stop_objective()
	check(episode.phase == "launch", "The demonstration should reach the escalator")
	game.player.reset_to(GoingUpEpisode.LAUNCH_POINT)
	_interact()
	check(episode.phase == "riding", "The demonstration should start the escalator ride")
	game.player.reset_to(Vector3(-70, 31, -201))
	episode._physics_process(0.016)
	game.player.reset_to(Vector3(-70, 0.5, -205))
	episode._physics_process(0.016)
	await _skip_scene()
	check(episode.ending == "demonstration", "Landing on the pastry should trigger the demonstration ending")
	check(episode.director_coon.visible and "STILL MISSING" in episode.fee_label.text, "The demonstration should appoint the raccoon and change the sign")

	# Failure and replay must clean up temporary actors and never duplicate flags.
	await _start(8)
	episode._fail("test retry")
	check(game.missions.active_id == -1 and episode.staged.is_empty() and episode.van == null, "Failure should clear the pursuit and staged actors")
	check(episode.completed_jobs.count(8) == 1, "Failure and replay must not duplicate one-off completion flags")
	await _start(8)
	episode._fail("second retry")
	check(episode.elephant == null, "Failure should restore Marigold's ordinary routine")
	await _start(8)
	game.missions._process(500.0)
	check(game.missions.active_id == -1 and episode.active_job == 0 and episode.elephant == null, "Running out of time should clean up the episode job cleanly")
	for entry in [["Chau", 7], ["David", 8], ["Zeke", 9]]:
		game.open_character_dialogue(entry[0])
		var can_replay: bool = game.dialogue.current_options.any(func(opt): return opt.get("action") == "episode_start" and opt.get("value") == entry[1])
		check(can_replay, "%s should offer replay for episode job %d" % [entry[0], entry[1]])
		game.dialogue.close()

	var saved := ConfigFile.new()
	saved.load(save_path)
	check(saved.get_value("story", "going_up", {}).get("ending", "") == "demonstration", "The ending should be serialized")
	game.stop_audio()
	game.queue_free()
	await process_frame
	await process_frame
	game = await _new_game(save_path)
	check(game.missions.episode.ending == "demonstration", "A reloaded save should preserve the ending")
	check(game.missions.episode.completed_jobs == [7, 8, 9], "A reloaded save should preserve every completed episode job")
	check("STILL MISSING" in game.missions.episode.fee_label.text and game.missions.episode.director_coon.visible, "The aftermath should be rebuilt after loading")

	print("EPISODE TEST: %s (%d checks, %d failures)" % ["PASS" if failures.is_empty() else "FAIL", checks_run, failures.size()])
	game.stop_audio()
	OS.delay_msec(100)
	game.queue_free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	for i in range(3):
		await process_frame
	quit(0 if failures.is_empty() else 1)
