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

func detail(game: Node, eye: Vector3, target: Vector3, fov := 46.0) -> void:
	game.hud.root.hide()
	game.crowd.hide()
	game.player.hide()
	game.portrait_camera.global_position = eye
	game.portrait_camera.look_at(target)
	game.portrait_camera.fov = fov
	game.portrait_camera.current = true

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
		"opening", "long-line":
			game.missions.start_mission(7)
			if mode == "long-line":
				episode.scene._elapsed = 4.15
		"photo", "print", "miss", "toast", "marker":
			game.missions.start_mission(7)
			await skip_scene(game)
			if mode == "marker":
				var target := GoingUpEpisode.VANTAGE_BOUNCE
				detail(game, target + Vector3(-6,3,8),target + Vector3.UP*2)
			else:
				game.player.reset_to(GoingUpEpisode.VANTAGE_TOAST if mode == "toast" else GoingUpEpisode.VANTAGE_BOUNCE)
				episode._try_interact()
				game.world.sights._clock = 1.55 if mode == "toast" else 13.95
				if mode in ["print", "miss"]:
					if mode == "miss":
						game.world.sights._clock = 1.0
					await RenderingServer.frame_post_draw
					await RenderingServer.frame_post_draw
					episode.camera_mode.snap()
					episode.camera_mode._flash = 0
		"mix", "mix-andrew", "mix-john":
			episode.completed_jobs = [7, 8]
			episode.route = "studio"
			game.missions.start_mission(9)
			await skip_scene(game)
			await stop_objective(game)
			await stop_objective(game)
			game.player.reset_to(GoingUpEpisode.STUDIO_POINT)
			episode._try_interact()
			if mode != "mix":
				episode.mixer.choose(0)
			if mode == "mix-john":
				episode.mixer.choose(1)
				episode.mixer.choose(0)
		"aftermath", "director", "board", "demo":
			episode.ending = "demonstration" if mode in ["demo","director"] else "broadcast"
			episode.apply_aftermath()
			if mode == "director":
				detail(game,Vector3(-73.45,1.75,-148.1),Vector3(-73,1.66,-153))
			elif mode == "board":
				detail(game,Vector3(-31.7,2.55,-10),Vector3(-30,1.94,-16))
			else:
				detail(game,Vector3(-92,6,-198),Vector3(-78,7.15,-205),39.0)
		"envelope", "courier":
			episode.completed_jobs = [7]
			episode.route = "studio"
			game.missions.start_mission(8)
			await skip_scene(game)
			if mode == "courier":
				for vehicle in game.traffic:
					vehicle.hide()
				episode.elephant.trunk.rotation.x = 0.1
				episode._try_handoff()
				await skip_scene(game)
				var at: Vector3 = episode.van.global_position
				detail(game,at+Vector3(-6,4,8),at+Vector3.UP*1.52,35)
			else:
				game.player.reset_to(Vector3(-125,0.2,25))
				detail(game,Vector3(-120,3.86,23.2),Vector3(-131,2.83,26),40)
				# Time the shot on a real handoff dip, rather than forcing a pose.
				var animal = episode.elephant
				game.world.wildlife._clock = (PI/6-animal.phase+TAU*6)/animal.pace - .13
	for i in range(8):
		await process_frame
	if "--still" in OS.get_cmdline_user_args():
		await RenderingServer.frame_post_draw
		var path := "res://build/episode-%s.png" % mode.get_file()
		var result := root.get_texture().get_image().save_png(path)
		if result != OK:
			push_error("Could not write " + path)
	game.stop_audio()
	OS.delay_msec(100)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	quit()
