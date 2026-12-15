extends SceneTree

func _initialize() -> void:
	call_deferred("capture")

func skip_scene(game: Node) -> void:
	if is_instance_valid(game.missions.episode.scene) and game.missions.episode.scene.active:
		game.missions.episode.scene.finish_scene()
	await process_frame
	await process_frame

func stop_objective(game: Node) -> void:
	for objective in game.missions.objectives.duplicate():
		if is_instance_valid(objective) and objective.kind == "stop":
			objective.dwell = MissionObjective.STOP_TIME
			game.missions._on_objective_entered(objective, game.car)
			await process_frame
			return

func capture() -> void:
	root.size = Vector2i(1440, 900)
	var game = load("res://scenes/main.tscn").instantiate()
	game.save_path = "user://capture_episode_%d.cfg" % OS.get_process_id()
	game.intro_enabled = false
	root.add_child(game)
	await process_frame
	game.start_game()
	game.hud.dialog_panel.hide()
	var mode := "opening"
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--mode="):
			mode = arg.trim_prefix("--mode=")
	var episode = game.missions.episode
	match mode:
		"opening":
			game.missions.start_mission(7)
		"photo":
			game.missions.start_mission(7)
			await skip_scene(game)
			game.player.reset_to(GoingUpEpisode.VANTAGE_BOUNCE)
			episode._try_interact()
			game.world.sights._clock = 13.95
		"mix":
			episode.completed_jobs = [7, 8]
			episode.route = "studio"
			game.missions.start_mission(9)
			await skip_scene(game)
			await stop_objective(game)
			await stop_objective(game)
			game.player.reset_to(GoingUpEpisode.STUDIO_POINT)
			episode._try_interact()
		"aftermath":
			episode.ending = "broadcast"
			episode.apply_aftermath()
			game.player.reset_to(Vector3(-86, 0.3, -202))
			game.chase_camera.yaw = 0.2
			game.chase_camera.pitch = 0.05
			game.chase_camera.global_position = game.player.position + Vector3.UP * 4
	for i in range(8):
		await process_frame
	game.stop_audio()
	OS.delay_msec(100)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	quit()
