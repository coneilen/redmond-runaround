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
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--visit="):
			var id := arg.trim_prefix("--visit=")
			var spot: Vector2 = preload("res://scripts/town_guide.gd").SITES[id][1]
			game.player.position = Vector3(spot.x,.3,spot.y)
			game.chase_camera.global_position = game.player.position+Vector3.UP*2
			game.chase_camera.yaw = game.world.sights.sites[id].rotation.y if game.world.sights.sites.has(id) else 0.0
			game.chase_camera.pitch = .1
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
	if "--guide" in OS.get_cmdline_user_args():
		game.open_guide()
		game.hud.directory._page(2)
	if "--train" in OS.get_cmdline_user_args():
		game.player.reset_to(Vector3(-128,10.88,-126.5))
		game.world.sights.board(game.player)
		game.world.sights._ride(1.8)
	if "--tour" in OS.get_cmdline_user_args():
		await _tour(game)
	if "--animals" in OS.get_cmdline_user_args():
		await _portraits(game)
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

func _portraits(game) -> void:
	game.hud.root.hide()
	game.player.set_active(false)
	game.portrait_camera.current = true
	game.portrait_camera.fov = 42
	var sheet := Image.create_empty(1600,1000,false,Image.FORMAT_RGB8)
	var seen := []
	for animal in game.world.wildlife.animals:
		if animal.kind in seen:
			continue
		var i := seen.size()
		seen.append(animal.kind)
		game.portrait_camera.position = animal.origin + Vector3.UP*3
		await process_frame
		await process_frame
		var v: Vector3 = animal.root.scale
		var h := 1.1 if animal.kind in ["horse", "snake"] else .48 if animal.kind in ["lizard","lobster","hamster","mouse","duck"] else .82
		var front: Vector3 = animal.root.basis.z
		var dist := 4.76 if animal.kind in ["horse", "monkey"] else 3.85
		var turn := -.69 if animal.kind=="hamster" else .57
		game.portrait_camera.position = animal.root.position + front.rotated(Vector3.UP,turn)*dist + Vector3.UP*(h+.67)*v.y
		game.portrait_camera.look_at(animal.root.position+Vector3.UP*h*v.y)
		await RenderingServer.frame_post_draw
		var shot := root.get_texture().get_image()
		shot.convert(Image.FORMAT_RGB8)
		shot.save_png("res://build/pet-%s.png" % animal.kind)
		shot.resize(400,250)
		sheet.blit_rect(shot,Rect2i(0,0,400,250),Vector2i(i%4,i/4)*Vector2i(400,250))
	for mascot in [game.world.raccoon, game.world.sights._salmon[0]]:
		var fish: bool = mascot != game.world.raccoon
		var aim: Vector3 = mascot.position + (Vector3.ZERO if fish else Vector3.UP*.91)
		if fish:
			game.world.sights.set_process(false)
			mascot.position.y = 2.1
			mascot.rotation.z = .27
			aim = mascot.global_position
		game.portrait_camera.position = aim + (Vector3(1.6,1,3.14) if fish else Vector3(1.2,.6,-3.84))
		game.portrait_camera.look_at(aim)
		await process_frame
		await RenderingServer.frame_post_draw
		var closeup := root.get_texture().get_image()
		closeup.convert(Image.FORMAT_RGB8)
		closeup.resize(400,250)
		sheet.blit_rect(closeup,Rect2i(0,0,400,250),Vector2i(1200 if fish else 800,750))
	sheet.save_png("res://build/animals.png")

func _tour(game) -> void:
	var guide = preload("res://scripts/town_guide.gd")
	game.hud.root.hide()
	game.portrait_camera.current = true
	game.portrait_camera.fov = 56
	game.player.hide()
	game.player.controls_enabled = false
	for page in range(guide.PAGES.size()):
		var sheet := Image.create_empty(1440,600,false,Image.FORMAT_RGB8)
		for i in range(6):
			var id: String = guide.PAGES[page][i]
			var spot: Vector2 = guide.SITES[id][1]
			var front := Vector3(spot.x,0,spot.y)
			var site: Node3D = game.world.sights.sites.get(id)
			var aim := site.position+Vector3.UP*5 if site else front + Vector3.UP
			var distance := 29.0
			var yaw := site.rotation.y if site else 0.0
			if id in ["estate","power","steps","tower","lens","tires","dome","shade","recycle","fair","summit","ridge","ravine"]:
				distance = 58
				aim.y = 13
			if id == "steps":
				aim.z -= 21
				yaw = -1.07
				distance = 50
			if id == "lens":
				aim = Vector3(-39,20,-194)
				yaw = -.43
				distance = 44
			if id == "rail":
				aim = game.world.sights._train.global_position
				yaw = .57
				distance = 33
			if id == "lake":
				aim = Vector3(104,2,27)
			if id == "summit":
				distance = 104
				aim.y = 27
			if id == "tower":
				distance = 64
				aim.y = 23
			if id == "ravine":
				distance = 39
				aim.y = 6
			if not site or id == "southpaw":
				aim = front+Vector3.UP
				distance = 10
			if id == "southpaw":
				aim = Vector3(156,3,10)
			if id == "classroom":
				yaw = PI
				aim = Vector3(-43,1.72,84)
				distance = 6
			if id == "orchard":
				aim = Vector3(-129,1,-161)
				distance = 6
			if id == "tidal":
				aim = Vector3(107,1,98)
				distance = 7
				yaw = PI
			if id == "refuge":
				yaw = -PI/2
				aim = Vector3(-137,2,28)
				distance = 16
			if id == "stables":
				aim = Vector3(65,2,165)
				distance = 23
				yaw = PI
			game.player.position = front
			game.portrait_camera.position = aim + Vector3(.23,.22,1).rotated(Vector3.UP,yaw)*distance
			game.portrait_camera.look_at(aim)
			await process_frame
			await RenderingServer.frame_post_draw
			var shot := root.get_texture().get_image()
			shot.convert(Image.FORMAT_RGB8)
			shot.save_png("res://build/place-%s.png" % id)
			shot.resize(480,300)
			sheet.blit_rect(shot,Rect2i(0,0,480,300),Vector2i(i%3,i/3)*Vector2i(480,300))
		sheet.save_png("res://build/tour-%d.png" % page)
