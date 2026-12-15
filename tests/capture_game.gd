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
	game.hud.dialog_panel.hide()
	if "--car" in OS.get_cmdline_user_args():
		game._enter_car()
	for i in range(45):
		await physics_frame
	if "--dialogue" in OS.get_cmdline_user_args():
		game.open_character_dialogue("Eirini")
	# Let Movie Maker capture the settled gameplay scene.
	for i in range(4):
		await process_frame
	game.stop_audio()
	OS.delay_msec(100)
	quit()
