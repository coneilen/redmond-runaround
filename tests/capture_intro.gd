extends SceneTree

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.save_path = "user://capture_intro_progress.cfg"
	root.add_child(game)
	if "--film" in OS.get_cmdline_user_args():
		game.intro._skip.hide()
		game.intro.set_process_unhandled_input(false)
		await game.intro.finished
		game.stop_audio()
		OS.delay_msec(100)
		quit()
		return
	await process_frame
	var at_time := 1.0
	for argument in OS.get_cmdline_user_args():
		if argument.is_valid_float():
			at_time = argument.to_float()
	game.intro.set_process(false)
	if "--sheet" in OS.get_cmdline_user_args():
		var beats := [6, 13, 18, 23, 30, 35, 41, 51.125, 59, 67, 76, 84, 91, 99, 104, 112, 118, 122.5, 125, 127]
		var sheet := Image.create_empty(1600,1250,false,Image.FORMAT_RGB8)
		for i in range(beats.size()):
			game.intro.seek_picture(beats[i] * IntroDirector.BEAT)
			await process_frame
			await RenderingServer.frame_post_draw
			var shot := root.get_texture().get_image()
			shot.convert(Image.FORMAT_RGB8)
			shot.resize(400,250)
			sheet.blit_rect(shot,Rect2i(0,0,400,250),Vector2i(i%4,i/4)*Vector2i(400,250))
		sheet.save_png("res://build/storyboard.png")
	game.intro.seek_picture(at_time)
	for i in range(4):
		await process_frame
	game.stop_audio()
	OS.delay_msec(100)
	quit()
