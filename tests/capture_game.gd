extends SceneTree

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.save_path = "user://capture_progress.cfg"
	game.intro_enabled = false
	root.add_child(game)
	await process_frame
	game.start_game()
	game.chase_camera.input_enabled = false
	game.hud.dialog_panel.hide()
	if "--overlake" in OS.get_cmdline_user_args():
		game.player.position = Vector3(156, 0.3, 47)
		game.car.position = Vector3(161, 0.9, 50)
		game.chase_camera.yaw = 0.0
		game.chase_camera.global_position = game.player.position + Vector3(0, 2, 7)
	if "--car" in OS.get_cmdline_user_args():
		game._enter_car()
	for i in range(45):
		await physics_frame
	if "--dialogue" in OS.get_cmdline_user_args():
		game.open_character_dialogue("Eirini")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--talk="):
			game.open_character_dialogue(arg.trim_prefix("--talk="))
	if "--phone" in OS.get_cmdline_user_args():
		game.open_world_dialogue("phone_overlake")
	if "--cast" in OS.get_cmdline_user_args():
		var sheet := Image.create_empty(1000, 1280, false, Image.FORMAT_RGB8)
		var i := 0
		for person in game.world.npcs:
			game.open_character_dialogue(person)
			game.dialogue.speaker_node.speech_time = 0
			await process_frame
			await RenderingServer.frame_post_draw
			var shot := root.get_texture().get_image()
			shot.convert(Image.FORMAT_RGB8)
			shot.resize(512,320)
			sheet.blit_rect(shot,Rect2i(0,0,250,320),Vector2i(i%4,i/4)*Vector2i(250,320))
			game.dialogue.close()
			i += 1
		sheet.save_png("res://build/cast.png")
	# Let Movie Maker capture the settled gameplay scene.
	for i in range(4):
		await process_frame
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shot="):
			await RenderingServer.frame_post_draw
			var path := "res://build/" + arg.trim_prefix("--shot=").get_file() + ".png"
			var result := root.get_texture().get_image().save_png(path)
			if result != OK:
				push_error("Could not save " + path)
	game.stop_audio()
	OS.delay_msec(100)
	quit()
