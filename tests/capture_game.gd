extends SceneTree

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.save_path = "user://capture_%d.cfg" % OS.get_process_id()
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
	if "--bus" in OS.get_cmdline_user_args():
		game.missions.completed[4] = true
		game.open_character_dialogue("Theo")
		game._on_dialogue_option({"action":"mission", "value":5})
		game.chase_camera.yaw -= 0.86
		game.hud.dialog_panel.hide()
		game.chase_camera.input_enabled = false
	if "--moon" in OS.get_cmdline_user_args():
		game.missions.completed[4] = true
		game.missions.completed[5] = true
		game.missions.start_mission(6)
		game.player.position = Vector3(168,0.3,44)
		game.chase_camera.yaw = PI
		game.chase_camera.pitch = 0.1
		game.hud.dialog_panel.hide()
	for i in range(45):
		await physics_frame
	if "--dialogue" in OS.get_cmdline_user_args():
		game.open_character_dialogue("Eirini")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--talk="):
			game.open_character_dialogue(arg.trim_prefix("--talk="))
	if "--phone" in OS.get_cmdline_user_args():
		game.open_world_dialogue("phone_overlake")
	if "--colin" in OS.get_cmdline_user_args():
		game.crowd.hide()
		game.hud.root.hide()
		game.portrait_camera.current = true
		game.portrait_camera.global_position = game.player.global_position + Vector3(0,1.86,-4.67)
		game.portrait_camera.look_at(game.player.global_position + Vector3.UP*1.57)
		var angles := [0, PI*0.27, PI*0.5, PI]
		var views := Image.create_empty(1440,660,false,Image.FORMAT_RGB8)
		for i in range(angles.size()):
			game.player.avatar.rotation.y = angles[i]
			await process_frame
			await RenderingServer.frame_post_draw
			var portrait := root.get_texture().get_image()
			portrait.convert(Image.FORMAT_RGB8)
			portrait.resize(1056,660)
			views.blit_rect(portrait,Rect2i(348,0,360,660),Vector2i(i*360,0))
		views.save_png("res://build/colin.png")
	if "--cast" in OS.get_cmdline_user_args():
		# Stand Colin in front of the mart using the same portrait rig as the NPCs.
		var stand_in := CartoonCharacter.new()
		game.world.add_child(stand_in)
		stand_in.configure(CastData.by_name("Colin"))
		stand_in.position = Vector3(-49,0.1,-11)
		stand_in.rotation.y = PI
		game.world.npcs.Colin = stand_in
		var caption := Label.new()
		caption.position = Vector2(0, 850)
		caption.size = Vector2(588, 50)
		caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		caption.add_theme_color_override("font_color", Color("ffda62"))
		caption.add_theme_font_size_override("font_size", 35)
		var bar := StyleBoxFlat.new()
		bar.bg_color = Color("241c36")
		caption.add_theme_stylebox_override("normal", bar)
		game.dialogue.add_child(caption)
		var sheet := Image.create_empty(1470, 450 * ceili(CastData.PEOPLE.size()/5.0), false, Image.FORMAT_RGB8)
		var i := 0
		for profile in CastData.PEOPLE:
			var person: String = profile.name
			caption.text = person.to_upper()
			game.open_character_dialogue(person)
			game.dialogue.speaker_node.speech_time = 0
			await process_frame
			await RenderingServer.frame_post_draw
			var shot := root.get_texture().get_image()
			shot.convert(Image.FORMAT_RGB8)
			shot.resize(720,450)
			sheet.blit_rect(shot,Rect2i(0,0,294,450),Vector2i(i%5,i/5)*Vector2i(294,450))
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
	if FileAccess.file_exists(game.save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	game.stop_audio()
	OS.delay_msec(100)
	quit()
