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

func _choose_chapter(game, giver: String, chapter: int) -> void:
	game.open_character_dialogue(giver)
	for option in game.dialogue.current_options:
		if option.action == "mission" and option.value == chapter:
			game._on_dialogue_option(option)
			return
	check(false, "%s did not offer chapter %d" % [giver, chapter])
	game.dialogue.close()

func _press(action: String) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = true
	root.push_input(event)
	event.pressed = false
	root.push_input(event)

func _check_town(game) -> void:
	const Guide := preload("res://scripts/town_guide.gd")
	var sights = game.world.sights
	var wildlife = game.world.wildlife
	var directory = game.hud.directory
	var all_ids := []
	_press("guide")
	await process_frame
	check(paused and directory.visible and not game.hud.game_layer.visible, "Guide should pause the town while browsing")
	for page in range(Guide.PAGES.size()):
		check(directory.section == page and directory.map.page_sites.size() == 6, "Guide page %d should be navigable" % page)
		for id in Guide.PAGES[page]:
			var data: Array = Guide.SITES[id]
			var point: Vector2 = directory.map.map_point(Vector3(data[1].x,0,data[1].y))
			check(Rect2(Vector2.ZERO,directory.map.size).has_point(point) and not all_ids.has(id), "Guide entry %s should have a unique visible pin" % id)
			if page < 6:
				check(sights.sites.has(id) and sights.sites[id].is_inside_tree(), "Guide place %s must actually exist in the town" % id)
			all_ids.append(id)
		_press("ui_right")
	check(all_ids.size() == Guide.SITES.size() and directory.section == 0, "All destinations should be available before the guide wraps")
	_press("ui_right")
	_press("ui_right")
	_press("ui_down")
	_press("ui_accept")
	check(not paused and game.hud.pin == "tower" and game.hud.minimap.waypoint == Guide.SITES.tower[1], "Choosing a guide site should resume with the tower marked")
	_press("guide")
	_press("interact")
	check(not paused and game.hud.pin.is_empty() and not game.hud.minimap.waypoint.is_finite(), "Players should be able to clear a map pin without interacting with the town")
	var original: Vector3 = game.player.position
	var lens: Transform3D = game.chase_camera.global_transform
	var yaw: float = game.chase_camera.yaw
	var pitch: float = game.chase_camera.pitch
	var animals := {}
	var off_road := true
	for a in wildlife.animals:
		animals[a.kind] = true
		for road in game.world.road_rects:
			if road.has_point(Vector2(a.origin.x,a.origin.z)):
				off_road = false
	check(animals.has_all(["dog","cat","mouse","skater","collie","pig","horse","monkey","snake","lizard","elephant","lobster","duck","hamster"]), "Each animal family should have a model")
	check(off_road and wildlife.find_children("*","CollisionObject3D",true,false).is_empty(), "Pets should live away from roads and never trigger jobs or collisions")
	var dog = wildlife.animals[0]
	game.player.reset_to(dog.origin+Vector3.BACK*2)
	game.chase_camera.global_position = game.player.position+Vector3.UP*2
	await physics_frame
	await process_frame
	await process_frame
	check(dog.root.visible and is_equal_approx(dog.head.rotation.z,.18), "Waffles should notice a nearby Colin")
	check(sights._riders.size() >= 10, "The escalator should have a continuous stream of riders")
	var old_time: float = sights._clock
	sights._clock = 12.98
	var top: Vector3 = sights._ride_stairs(0)
	sights._clock = 14.94
	var bottom: Vector3 = sights._ride_stairs(0)
	check(top.y-bottom.y > 25 and bottom.z < top.z, "Escalator riders should go over the end and drop to the pastry")
	sights._clock = old_time
	check(sights._ramp.constant_linear_velocity.y > 2 and sights._ramp.constant_linear_velocity.z < 0, "The moving staircase should carry Colin uphill")
	game.player.reset_to(Vector3(40,10.82,-126.5))
	_press("interact")
	check(sights.riding and not game.player.visible and sights._camera.current, "A platform interaction should board the One-Line")
	if sights.riding:
		sights._ride(12.0)
	check(not sights.riding and sights.station_at(game.player.position) == 2 and game.chase_camera.camera.current and game.player.controls_enabled, "The train should restore Colin and his camera at the next station")
	game.player.reset_to(original)
	game.player.last_safe_position = original
	game.chase_camera.global_transform = lens
	game.chase_camera.yaw = yaw
	game.chase_camera.pitch = pitch

func _check_crowd(game) -> void:
	var crowd: TownCrowd = game.crowd
	var districts := [0,0]
	var clear_roads := true
	var clear_stops := true
	var clear_cast := true
	var moving := 0
	for p in crowd.people:
		districts[int(p.origin.x > 120)] += 1
		if p.speed > 0:
			moving += 1
		# Sample both lanes and both turns around every block.
		var samples := 64 if p.speed > 0 else 1
		for i in range(samples):
			p.sample(i * 2.0 * (p.length+TownCrowd.TURN) / samples / maxf(.01,p.speed))
			for road in game.world.road_rects:
				if road.grow(.35).has_point(p.point):
					clear_roads = false
			for stop in MissionManager.BUS_STOPS:
				if p.point.distance_squared_to(Vector2(stop[1].x,stop[1].z)) < 4.7*4.7:
					clear_stops = false
			for npc in game.world.npcs.values():
				if p.point.distance_squared_to(Vector2(npc.position.x,npc.position.z)) < 2.25:
					clear_cast = false
	check(districts[0] >= 125 and districts[1] >= 80 and moving >= 150, "Both districts should have busy pedestrian routes")
	check(clear_roads and clear_stops and clear_cast, "Ambient routes must leave lanes, bus stops and named characters clear")
	check(crowd.find_children("*", "CollisionObject3D", true, false).is_empty(), "Extras should not block movement or trigger missions")
	var original: Vector3 = game.player.position
	var p := crowd.people[0]
	p.sample(crowd._clock)
	var before := p.point
	var approach := p.point + p.facing*2.5
	game.player.position = Vector3(approach.x,0.2,approach.y)
	p.next_wave = 0
	crowd._process(.15)
	check(p.point != before and p.wave > crowd._clock, "A passing resident should wave at Colin and keep walking")
	game.player.position = original
	var visible_count := 0
	for batch in crowd.batches:
		visible_count += batch.visible_instance_count
	check(visible_count > 0 and visible_count < crowd.people.size(), "Crowds should only draw residents within view range")
	check(game.world.npcs.size() == 19 and not game.dialogue.active and game.missions.active_id == -1, "A wave must not add dialogue targets or start a job")

func _run() -> void:
	# Headless windows default to a tiny dummy surface. Use the shipping aspect ratio.
	root.size = Vector2i(1280, 800)
	var game = load("res://scenes/main.tscn").instantiate()
	game.save_path = "user://smoke_test_progress_%d.cfg" % OS.get_process_id()
	var legacy := ConfigFile.new()
	legacy.set_value("progress", "missions", [false, true, false, false, false])
	legacy.save(game.save_path)
	root.add_child(game)
	check(game.missions.completed == [false, true, false, false, false, false, false, false, false, false], "A five-job save should preserve its completed jobs and append the three episode chapters")
	await process_frame
	await physics_frame
	check(game.intro != null and game.intro.active, "The cinematic intro should play on launch")
	check(not game.crowd.visible, "The film set should be clear of ambient pedestrians")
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
	# This test scrubs the picture without advancing the physical audio device.
	replay._sync_to_music = false
	check(replay.stage.sequence == 0 and replay.stage.get_instance_id() != first_stage_id, "Replay should start from the clouds with a fresh stage")
	replay.seek_picture(116 * IntroDirector.BEAT)
	for profile in CastData.PEOPLE:
		var double: CartoonCharacter = replay.stage.actors[profile.name]
		var face_point := double.head_root.to_global(Vector3(0,2.24,-0.5))
		check(double.is_visible_in_tree() and replay.cinematic_camera.is_position_in_frustum(face_point), "%s should make the group photo" % profile.name)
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
	check(game.world.npcs.size() == 19, "All 19 non-player cast members should be present")
	check(CastData.PEOPLE.size() == 20, "The complete cast should contain 20 people")
	var heights := {}
	for profile in CastData.PEOPLE:
		var rig: CartoonCharacter = game.player.avatar if profile.name == "Colin" else game.world.npcs[profile.name]
		heights[profile.name] = rig.head_root.to_global(Vector3.UP*2.81).y - rig.global_position.y
	var tall: float = minf(heights.Andrew, heights.Camilo)
	heights.erase("Andrew")
	heights.erase("Camilo")
	check(tall > heights.values().max(), "Andrew and Camilo should stand taller than the rest of the cast")
	check(is_instance_valid(game.car), "Player car should exist")
	check(game.traffic.size() == 24, "The original and outer districts should have regular traffic")
	var fleet := {}
	var starting_positions := {}
	for vehicle in game.traffic:
		fleet[vehicle.model] = true
		starting_positions[vehicle] = vehicle.position
	check(fleet.has_all(["bus", "taxi", "van", "traffic", "cruiser", "rally"]), "Traffic should include six kinds of vehicles")
	check(game.pickups.size() == 20, "Twenty coffee cups should be available")
	check(game.bonus_cards.size() == 7, "Seven hidden raccoon cards should be available")
	check(game.world.interactables.size() >= 14, "Redmond and Overlake objects should be interactive")
	game.start_game()
	await _check_town(game)
	_check_crowd(game)
	check(not game.missions.can_start(5) and not game.missions.can_start(6), "Andrew's first job should precede both new chapters")
	check(game.player.controls_enabled, "Starting should enable on-foot controls")

	for person_name in game.world.npcs:
		game.open_character_dialogue(person_name)
		await process_frame
		var speaker: CartoonCharacter = game.world.npcs[person_name]
		check(root.get_camera_3d() == game.portrait_camera and game.dialogue.speaker_node == speaker and not speaker.tag.visible, "%s should have a close-up without a name tag" % person_name)
		var face: Vector2 = game.portrait_camera.unproject_position(speaker.to_global(Vector3(0, 2.2, -0.5)))
		check(face.x > 0 and face.x < game.dialogue.panel.position.x and face.y > 0 and face.y < root.size.y, "%s's portrait should be clear of the choices" % person_name)
		check(game.dialogue.active and game.dialogue.current_options.size() >= 4, "%s should offer conversation choices" % person_name)
		check(game.dialogue.body_label.text != "Hi Colin!", "%s should have a personal greeting" % person_name)
		game._on_dialogue_option({"action": "tutorial", "value": "foot"})
		check("ON FOOT" in game.dialogue.body_label.text, "%s should explain how to play" % person_name)
		game.dialogue.close()
		check(game.chase_camera.camera.current and speaker.tag.visible and game.player.visible and game.car.visible and game.hud.root.visible, "Closing the portrait should restore the gameplay camera and cast")
		check(not paused, "Closing conversation should resume play")
	game.open_character_dialogue("Hansel")
	check(not game.crowd.visible, "Passersby should stay out of character close-ups")
	game._on_dialogue_option(game.dialogue.current_options[0])
	check("Andrew" in game.dialogue.body_label.text and game.missions.active_id == -1, "Hansel should point to his aide without starting a mission")
	game.dialogue.close()
	check(game.crowd.visible, "Closing a portrait should bring the crowd back")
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
	check(game.car.linear_velocity.dot(-game.car.global_basis.z) > 3, "The car should move nose first, got %s" % game.car.linear_velocity)
	for vehicle in game.traffic:
		check(vehicle.position.distance_to(starting_positions[vehicle]) > 1, "%s should leave its first stop" % vehicle.name)
		var on_road := true
		for i in range(vehicle.route.size()):
			for n in range(64):
				var point: Vector3 = vehicle.route[i-1].lerp(vehicle.route[i],n/64.0)
				if not game.world.road_rects.any(func(road): return road.grow(.01).has_point(Vector2(point.x,point.z))):
					on_road = false
		check(on_road, "%s should only target paved lanes" % vehicle.name)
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
	check(game.missions.can_start(5) and not game.missions.can_start(6), "Theo should unlock before the moon advert")
	_choose_chapter(game, "Theo", 5)
	check(game.in_car and game.car.model == "bus" and game.missions.active_id == 5, "Fare Game should dispatch Colin in a real school bus")
	check(game.car.chassis.shape.size.z > 7 and absf(game.car.wheels[0].position.z) > 2.4, "Bus chassis and axles should match the long body")
	check(game.chase_camera.arm.spring_length > 11, "Driving a bus should move the camera back")
	Input.action_press("accelerate")
	for i in range(90):
		await physics_frame
	Input.action_release("accelerate")
	check(game.car.linear_velocity.dot(-game.car.global_basis.z) > 3, "The bus should move nose first toward the route, got %s" % game.car.linear_velocity)
	var straight: Vector3 = -game.car.global_basis.z
	Input.action_press("steer_left")
	for i in range(30):
		await physics_frame
	Input.action_release("steer_left")
	check(straight.signed_angle_to(-game.car.global_basis.z, Vector3.UP) > 0.025, "Steer left should turn the bus to the driver's left")
	if game.missions.active_id == 5:
		game.car.reset_car(MissionManager.BUS_STOPS[0][1] + Vector3.UP*0.8)
		game.car.linear_velocity = Vector3.RIGHT*9
		for i in range(12):
			await physics_frame
		check(game.missions.step == 0 and game.missions.objectives[0].dwell == 0, "A drive-through must not count as a stop")
		Input.action_press("handbrake")
		for i in range(MissionManager.BUS_STOPS.size()):
			game.car.rotation.y = PI if i == 2 else -PI/2
			game.car.reset_car(MissionManager.BUS_STOPS[i][1] + Vector3.UP*0.8)
			for tick in range(100):
				await physics_frame
				if game.missions.step > i:
					break
			check(game.missions.step == i+1, "Bus stop %d must register a parked bus at %s (speed %.2f)" % [i, game.car.position,game.car.linear_velocity.length()])
		Input.action_release("handbrake")
	check(game.missions.completed[5] and game.owned_cars.has("bus"), "The free route should give Colin the school bus")
	game.car.linear_velocity = Vector3.ZERO
	game._exit_car()
	_choose_chapter(game, "Andrew", 6)
	if game.missions.active_id == 6:
		check(is_instance_valid(game.missions.moon_ad) and game.missions.moon_ad.visible, "Hansel should project his lunar billboard")
		check(game.missions.objectives.size() == 3, "The lunar ad needs three dishes")
		var dishes: Array = game.missions.objectives.duplicate()
		dishes.reverse()
		for dish in dishes:
			dish._on_body_entered(game.car)
		await process_frame
		var terminal: MissionObjective = game.missions.objectives[0]
		terminal._on_body_entered(game.car)
		await process_frame
		check(game.missions.active_id == 6 and not terminal.consumed, "The stadium console requires Colin on foot")
		terminal._on_body_entered(game.player)
		await process_frame
		check(game.missions.moon_ad == null, "Cancelling the ad should clear the sky")
		check(game.missions.completed[6] and game.cups == cups_before_missions + 70, "The complete story should award all seven jobs' rewards")
		game.open_character_dialogue("Andrew")
		check("I quit" in game.dialogue.body_label.text, "Andrew's final choice should survive mission completion")
		game.dialogue.close()
		var saved := ConfigFile.new()
		saved.load(game.save_path)
		check(saved.get_value("progress","missions").count(true) == 7 and saved.get_value("progress","selected_car") == "bus", "The campaign and vehicle should be saved")
	game.open_world_dialogue("phone_overlake")
	game._on_dialogue_option({"action": "buy_car", "value": "van", "cost": 14})
	check(game.car.model == "van" and game.car.chassis.shape.size.z < 6, "Switching from the bus to the delivery van should resize the chassis")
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
	game.missions.start_mission(0)
	game.ruckus.add_ruckus(100.0)
	game.player.reset_to(Vector3(10, 0.3, 10))
	var esc_press := InputEventAction.new()
	esc_press.action = "pause"
	esc_press.pressed = true
	game.hud._input(esc_press)
	var pause_buttons: Array[String] = []
	for btn in game.hud.pause_overlay.find_children("*", "Button", true, false):
		pause_buttons.append((btn as Button).text)
	check(paused and game.hud.pause_overlay.visible and "RESUME" in pause_buttons and "RESTART" in pause_buttons and "EXIT GAME" in pause_buttons, "Escape should open the pause menu with Resume, Restart, and Exit Game")
	game.hud.restart_requested.emit()
	check(not paused and not game.hud.pause_overlay.visible and game.missions.active_id == -1 and not game.ruckus.chasing and game.player.global_position.distance_to(Vector3(-40, 0.3, -5)) < 1.0, "Restart should clear active missions/chases and return Colin outside Byte Size Mart")
	print("SMOKE TEST: %s (%d checks, %d failures)" % ["PASS" if failures.is_empty() else "FAIL", checks_run, failures.size()])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(game.save_path))
	game.stop_audio()
	OS.delay_msec(100)
	game.queue_free()
	for i in range(3):
		await process_frame
	quit(0 if failures.is_empty() else 1)
