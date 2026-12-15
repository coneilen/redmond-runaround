extends SceneTree

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var game = load("res://scenes/main.tscn").instantiate()
	game.save_path = "user://capture_intro_progress.cfg"
	root.add_child(game)
	await process_frame
	var at_time := 1.0
	for argument in OS.get_cmdline_user_args():
		if argument.is_valid_float():
			at_time = argument.to_float()
	game.intro._elapsed = at_time
	for i in range(4):
		await process_frame
	game.stop_audio()
	OS.delay_msec(100)
	quit()
