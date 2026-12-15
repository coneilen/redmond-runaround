extends Node3D

var world: RedmondWorld
var player: ToonPlayer
var car: ArcadeCar
var chase_camera: ChaseCamera
var missions: MissionManager
var ruckus: RuckusManager
var hud: GameHUD
var dialogue: DialogueBox
var portrait_camera: Camera3D
var intro: IntroDirector
var intro_enabled := true
var dialogue_context: Dictionary = {}
var world_flags: Array = []
var car_color := "e75b56"
var traffic: Array[TrafficCar] = []
var crowd := preload("res://scripts/town_crowd.gd").new()
var pickups: Array[TownPickup] = []
var in_car := false
var started := false
var cups := 0
var collected_pickups: Array = []
var bonus_cards: Array[BonusCard] = []
var collected_cards: Array = []
var owned_cars: Array = ["comet"]
var selected_car := "comet"
var sound_player: AudioStreamPlayer
var music_player: AudioStreamPlayer
var muted := false
var save_path := "user://progress.cfg"

func _ready() -> void:
	get_tree().auto_accept_quit = false
	_setup_input()
	_build_environment()
	world = RedmondWorld.new()
	world.name = "Redmond"
	add_child(world)
	world.build()

	car = ArcadeCar.new()
	car.name = "PlayerCar"
	car.position = Vector3(-31, 0.9, 0)
	car.rotation.y = -PI * 0.5
	add_child(car)
	car.reckless_bump.connect(_on_reckless_bump)

	player = ToonPlayer.new()
	player.name = "Colin"
	player.position = Vector3(-40, 0.3, -5)
	add_child(player)

	chase_camera = ChaseCamera.new()
	chase_camera.name = "ChaseCamera"
	add_child(chase_camera)
	chase_camera.set_target(player, false)
	chase_camera.global_position = player.global_position + Vector3.UP * 2
	player.camera_rig = chase_camera
	world.wildlife.focus = player
	world.sights.walker = player
	world.sights.arrived.connect(_on_train_arrived)

	missions = MissionManager.new()
	missions.name = "Missions"
	add_child(missions)
	missions.setup_episode(self)
	missions.announcement.connect(_on_announcement)
	missions.completed_mission.connect(_on_mission_complete)
	missions.public_nuisance.connect(_on_reckless_bump)
	ruckus = RuckusManager.new()
	ruckus.name = "Ruckus"
	ruckus.target_car = car
	add_child(ruckus)
	ruckus.busted.connect(_on_busted)
	ruckus.chase_started.connect(func(): _on_announcement("PARKING ENFORCEMENT!", "Your ruckus meter filled! Outrun the enforcement car or stop and accept a 5-cup parking fine."))
	ruckus.chase_ended.connect(_on_chase_ended)

	hud = GameHUD.new()
	add_child(hud)
	hud.start_requested.connect(start_game)
	hud.intro_requested.connect(replay_intro)
	hud.pause_requested.connect(pause_game)
	hud.resume_requested.connect(resume_game)
	hud.restart_requested.connect(restart_game)
	hud.exit_requested.connect(exit_game)
	hud.guide_requested.connect(open_guide)
	hud.minimap.roads = world.road_rects

	dialogue = DialogueBox.new()
	portrait_camera = Camera3D.new()
	portrait_camera.fov = 45
	portrait_camera.near = 0.12
	add_child(portrait_camera)
	dialogue.option_chosen.connect(_on_dialogue_option)
	dialogue.closed.connect(_on_dialogue_closed)
	add_child(dialogue)

	_spawn_traffic()
	crowd.name = "BackgroundResidents"
	add_child(crowd)
	crowd.build(player, car, missions)
	world.sights.fill_escalator(crowd)
	_spawn_pickups()
	_spawn_bonus_cards()
	_setup_audio()
	_load_progress()
	for i in range(MissionManager.MISSIONS.size()):
		missions.completed[i] = bool(_loaded_completed[i]) if i < _loaded_completed.size() else false
	missions.episode.restore(config_story)
	player.controls_enabled = false
	car.controls_enabled = false
	_on_announcement("WELCOME TO REDMOND", "Talk to Eirini at Byte Size Mart and choose an errand. Look for name tags to find people you can talk to!")
	if intro_enabled:
		hud.root.hide()
		intro = IntroDirector.new()
		intro.finished.connect(_on_intro_finished)
		add_child(intro)
	else:
		play_music()

func _build_environment() -> void:
	var environment_node := WorldEnvironment.new()
	var environment := Environment.new()
	var sky := Sky.new()
	var sky_material := ShaderMaterial.new()
	sky_material.shader = preload("res://scripts/daylight.gdshader")
	sky.sky_material = sky_material
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("ffedff")
	environment.ambient_light_energy = 0.59
	environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	environment.tonemap_exposure = 1.0
	environment.fog_enabled = true
	environment.fog_light_color = Color("9edfff")
	environment.fog_sky_affect = 0.0
	environment.fog_density = 0.0022
	environment_node.environment = environment
	add_child(environment_node)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -32, 0)
	sun.light_color = Color("fff0cf")
	sun.light_energy = 0.16
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 150.0
	add_child(sun)
	# Screen-space ink follows both the town tour and gameplay cameras.
	var ink := MeshInstance3D.new()
	ink.name = "Ink"
	var quad := QuadMesh.new()
	quad.size = Vector2(2, 2)
	ink.mesh = quad
	ink.extra_cull_margin = 512
	ink.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var stroke := ShaderMaterial.new()
	stroke.shader = preload("res://scripts/ink.gdshader")
	stroke.render_priority = -100
	ink.material_override = stroke
	add_child(ink)

func _spawn_traffic() -> void:
	_dispatch([Vector2(-53,53), Vector2(83,53), Vector2(83,-58), Vector2(-83,-58), Vector2(-83,53)], ["van", "traffic", "taxi", "cruiser", "bus"])
	# Straighten after the turn before passing the mart's pedestrian forecourt.
	_dispatch([Vector2(-77,-52), Vector2(-3,-52), Vector2(-3,-2.8), Vector2(-20,-2.8), Vector2(-56,-2.8), Vector2(-77,-2.8)], ["taxi", "van", "traffic"])
	_dispatch([Vector2(3,3), Vector2(77,3), Vector2(77,47), Vector2(3,47)], ["rally", "traffic", "cruiser"])
	_dispatch([Vector2(135,53), Vector2(201,53), Vector2(201,134), Vector2(135,134)], ["van", "taxi", "traffic", "cruiser"])
	_dispatch([Vector2(-157,-222), Vector2(157,-222), Vector2(157,-148), Vector2(-157,-148)], ["cruiser", "taxi", "van", "traffic"])
	# Merge with downtown southbound. The -77 lane runs north past the mart.
	_dispatch([Vector2(-83,134), Vector2(-157,134), Vector2(-157,-52), Vector2(-83,-52)], ["traffic", "van", "taxi"])
	_dispatch([Vector2(163,-222), Vector2(257,-222), Vector2(257,-148), Vector2(163,-148)], ["rally", "traffic"])

func _dispatch(points: Array[Vector2], models: Array[String]) -> void:
	var road: Array[Vector3] = []
	for p in points:
		road.append(Vector3(p.x, 0.2, p.y))
	var colors := ["5a9fc5", "efad4e", "9173b5", "61ae7f", "e46965"]
	for i in range(models.size()):
		var vehicle := TrafficCar.new()
		vehicle.model = models[i]
		vehicle.name = "Traffic%d" % traffic.size()
		vehicle.route = road
		vehicle.route_index = (i + 1) % road.size()
		vehicle.position = road[i]
		vehicle.cruise_speed = 7.5 + i*0.6
		vehicle.player_car = car
		vehicle.walker = player
		vehicle.fleet = traffic
		add_child(vehicle)
		var paint: String = {"bus":"ffb11d", "taxi":"ffd345", "van":"72d7bc"}.get(vehicle.model, colors[traffic.size()%colors.size()])
		vehicle.set_color(Color(paint))
		traffic.append(vehicle)

func _spawn_pickups() -> void:
	var positions := [
		Vector3(-42, 0.2, -20), Vector3(-54, 0.2, -20), Vector3(39, 0.2, 21),
		Vector3(-35, 0.2, 80), Vector3(-60, 0.2, 96), Vector3(35, 0.2, -82),
		Vector3(48, 0.2, -66), Vector3(-95, 0.2, 26), Vector3(-104, 0.2, 45),
		Vector3(96, 0.2, 30), Vector3(53, 0.2, 70), Vector3(-44, 0.2, 20),
		Vector3(-44, 0.2, -79), Vector3(7, 0.2, 0), Vector3(80, 0.2, 34),
		Vector3(-80, 0.2, -38), Vector3(0, 0.2, 48), Vector3(70, 0.2, -55),
		Vector3(-13, 0.2, 50), Vector3(-70, 0.2, 7)
	]
	for i in range(positions.size()):
		if collected_pickups.has(i):
			continue
		var pickup := TownPickup.new()
		pickup.name = "CoffeeCup%02d" % i
		pickup.position = positions[i]
		pickup.set_meta("pickup_id", i)
		add_child(pickup)
		pickup.collected.connect(_on_pickup)
		pickups.append(pickup)

func _spawn_bonus_cards() -> void:
	var positions := [
		Vector3(-54, 0.2, -26), Vector3(40, 0.2, 30), Vector3(-60, 0.2, 104),
		Vector3(62, 0.2, -106), Vector3(-119, 0.2, 91), Vector3(108, 0.2, 30),
		Vector3(174, 0.2, 144)
	]
	for i in range(positions.size()):
		if collected_cards.has(i):
			continue
		var card := BonusCard.new()
		card.name = "RaccoonCard%d" % i
		card.card_id = i
		card.position = positions[i]
		add_child(card)
		card.collected.connect(_on_bonus_card)
		bonus_cards.append(card)

func _setup_audio() -> void:
	sound_player = AudioStreamPlayer.new()
	sound_player.volume_db = -7
	add_child(sound_player)
	music_player = AudioStreamPlayer.new()
	music_player.volume_db = -17
	add_child(music_player)
	if ResourceLoader.exists("res://assets/audio/redmond_loop.wav"):
		var music_stream := load("res://assets/audio/redmond_loop.wav") as AudioStreamWAV
		music_stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		music_stream.loop_begin = 0
		music_stream.loop_end = int(music_stream.get_length() * music_stream.mix_rate)
		music_player.stream = music_stream

func play_music() -> void:
	if is_instance_valid(music_player) and music_player.stream and not music_player.playing:
		music_player.play()

func _on_intro_finished() -> void:
	chase_camera.camera.current = true
	hud.root.show()
	hud.title_overlay.show()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	play_music()
	intro = null

func replay_intro() -> void:
	if is_instance_valid(intro) and intro.active:
		return
	crowd.hide()
	started = false
	hud.started = false
	get_tree().paused = false
	player.controls_enabled = false
	car.controls_enabled = false
	chase_camera.input_enabled = false
	hud.root.hide()
	music_player.stop()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	intro = IntroDirector.new()
	intro.finished.connect(_on_intro_finished)
	add_child(intro)

func start_game() -> void:
	started = true
	crowd.show()
	hud.set_started()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	player.controls_enabled = not in_car
	car.controls_enabled = in_car
	chase_camera.input_enabled = true

func open_guide() -> void:
	if not started or get_tree().paused:
		return
	get_tree().paused = true
	chase_camera.input_enabled = false
	hud.game_layer.hide()
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	hud.directory.open(hud.minimap,hud.pin)

func pause_game() -> void:
	if not started:
		return
	get_tree().paused = true
	hud.set_pause(true)
	chase_camera.input_enabled = false

func resume_game() -> void:
	get_tree().paused = false
	hud.set_pause(false)
	chase_camera.input_enabled = true
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func restart_game() -> void:
	if is_instance_valid(missions.episode):
		missions.episode.cancel_job()
	missions.clear_objectives()
	missions.active_id = -1
	missions.time_left = 0.0
	missions.collected_count = 0
	missions.changed.emit()
	ruckus.chasing = false
	ruckus.value = 0.0
	ruckus.quiet_time = 0.0
	if is_instance_valid(ruckus.enforcer):
		ruckus.enforcer.pursuing = false
		ruckus.enforcer.hide()
	if in_car:
		_exit_car()
	if world.sights.riding:
		world.sights.riding = false
		player.set_active(true)
	car.apply_vehicle(selected_car)
	car.set_color(Color(car_color))
	car.rotation = Vector3(0, -PI * 0.5, 0)
	car.reset_car(Vector3(-31, 0.9, 0))
	player.boost_time = 0.0
	player.reset_to(Vector3(-40, 0.3, -5))
	player.avatar.rotation.y = 0.0
	chase_camera.camera.current = true
	chase_camera.set_target(player, false)
	chase_camera.yaw = 0.69
	chase_camera.global_position = player.global_position + Vector3.UP * 2
	hud.pin = ""
	hud.minimap.waypoint = Vector2.INF
	hud.set_pause(false)
	get_tree().paused = false
	start_game()
	_on_announcement("RESTARTED", "Back outside Byte Size Mart. Ready when you are!")

func exit_game() -> void:
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	stop_audio()
	await get_tree().create_timer(0.1).timeout
	get_tree().quit()

func _unhandled_input(event: InputEvent) -> void:
	if not started or get_tree().paused or (is_instance_valid(intro) and intro.active):
		return
	if is_instance_valid(missions.episode) and missions.episode.handle_input(event):
		return
	if event.is_action_pressed("interact"):
		if world.sights.riding:
			return
		if in_car:
			_exit_car()
		elif world.sights.station_at(player.position) >= 0:
			chase_camera.input_enabled = false
			world.sights.board(player)
		else:
			var target := _nearest_interaction_target()
			match target.get("kind", ""):
				"npc":
					open_character_dialogue(target.id)
					_play_sound("talk")
				"world":
					open_world_dialogue(target.id)
					_play_sound("talk")
				"car":
					_enter_car()
	elif event.is_action_pressed("recover") and not world.sights.riding:
		if in_car:
			car.reset_car()
		else:
			player.reset_to(player.last_safe_position + Vector3.UP)
	elif event.is_action_pressed("horn") and in_car:
		_play_sound("horn")
	elif event.is_action_pressed("mute"):
		muted = not muted
		AudioServer.set_bus_mute(0, muted)
		_on_announcement("AUDIO", "Muted" if muted else "Sound on")
	elif event is InputEventKey and event.pressed and event.keycode == KEY_F11:
		var mode := DisplayServer.window_get_mode()
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if mode == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)

func _on_train_arrived() -> void:
	chase_camera.camera.current = true
	chase_camera.input_enabled = true
	chase_camera.global_position = player.global_position + Vector3.UP*1.9
	chase_camera.yaw = PI
	chase_camera.pitch = -.17

func _enter_car() -> void:
	in_car = true
	player.set_active(false)
	car.controls_enabled = true
	chase_camera.set_target(car, true)
	_play_sound("door")

func _exit_car() -> void:
	if car.linear_velocity.length() > 7.0:
		_on_announcement("TOO FAST!", "Slow down before hopping out. Redmond's sidewalks thank you.")
		return
	in_car = false
	car.controls_enabled = false
	var exit_position := car.global_position + car.global_transform.basis.x * 2.8 + Vector3.UP * 0.5
	player.reset_to(exit_position)
	player.set_active(true)
	chase_camera.set_target(player, false)
	_play_sound("door")

func _nearest_interaction_target() -> Dictionary:
	var best: Dictionary = {}
	var best_distance := 4.5
	for person_name in world.npcs:
		var npc: CartoonCharacter = world.npcs[person_name]
		var distance := player.global_position.distance_to(npc.global_position)
		if distance < minf(4.2, best_distance):
			best_distance = distance
			best = {"kind": "npc", "id": person_name}
	for interaction_id in world.interactables:
		var interaction: WorldInteractable = world.interactables[interaction_id]
		var distance := player.global_position.distance_to(interaction.global_position)
		if distance < best_distance:
			best_distance = distance
			best = {"kind": "world", "id": interaction_id}
	var closest := car.to_local(player.global_position)
	var stretch := (CarVisual.dimensions(car.model).z - 4.1)/2
	closest.z -= clampf(closest.z, -stretch, stretch)
	var car_distance := closest.length()
	if car_distance < best_distance:
		best = {"kind": "car", "id": "player_car"}
	return best

func _nearest_npc_name() -> String:
	var nearest := ""
	var distance := INF
	for person_name in world.npcs:
		var npc: CartoonCharacter = world.npcs[person_name]
		var current := player.global_position.distance_to(npc.global_position)
		if current < distance:
			distance = current
			nearest = person_name
	return nearest

func _distance_to_npc(person_name: String) -> float:
	if person_name.is_empty():
		return INF
	return player.global_position.distance_to(world.npcs[person_name].global_position)

func _process(_delta: float) -> void:
	if not is_instance_valid(hud):
		return
	var prompt := ""
	if started and not get_tree().paused and is_instance_valid(missions.episode):
		prompt = missions.episode.prompt()
	if started and not get_tree().paused and prompt.is_empty():
		if world.sights.riding:
			prompt = "ONE-LINE  •  Next stop in a few seconds"
		elif in_car:
			prompt = "[E] Exit car" if car.linear_velocity.length() < 7.0 else "Slow down to exit"
		elif world.sights.station_at(player.position) >= 0:
			prompt = "[E] Ride the One-Line to the next station"
		else:
			var target := _nearest_interaction_target()
			match target.get("kind", ""):
				"npc":
					prompt = "[E] Talk to %s" % target.id
				"world":
					prompt = "[E] %s" % world.interactables[target.id].title
				"car":
					prompt = "[E] Drive the " + car.vehicle_name
	if player.boost_time > 0.0:
		prompt = "ESPRESSO BOOST %ds  •  %s" % [ceili(player.boost_time), prompt]
	var complete_count := missions.completed.count(true)
	hud.update_values(car.speed_kph() if in_car else 0, in_car, cups, missions.current_objective(), missions.time_left if missions.active_id >= 0 else 0.0, complete_count, prompt, ruckus.value, ruckus.chasing, collected_cards.size())
	hud.minimap.player_position = car.global_position if in_car else player.global_position
	hud.minimap.player_yaw = car.global_rotation.y if in_car else player.avatar.rotation.y
	hud.minimap.targets = missions.target_positions()

func open_character_dialogue(person_name: String) -> void:
	crowd.hide()
	var speaker: CartoonCharacter = world.npcs[person_name]
	for npc in world.npcs.values():
		npc.tag.hide()
	for eye in speaker.eyes:
		eye.scale.y = 1.0
	var frame := speaker.global_transform.orthonormalized()
	var center := speaker.head_root.to_global(Vector3(0,2.12,0)).y - speaker.global_position.y - 0.58
	var distance := maxf(1.0, speaker.scale.y * (1.0 + speaker.neck_offset*0.32))
	portrait_camera.global_position = frame * Vector3(0.73, center+0.61, -5.24*distance)
	portrait_camera.look_at(frame * Vector3(-2.24*distance, center, 0))
	portrait_camera.current = true
	for vehicle in traffic:
		vehicle.hide()
	player.hide()
	car.hide()
	hud.root.hide()
	dialogue_context = {"kind": "character", "id": person_name}
	var content := DialogueContent.character(person_name, missions.active_id, missions.completed)
	missions.episode.decorate(person_name, content)
	_open_dialogue(content)

func open_world_dialogue(interaction_id: String) -> void:
	dialogue_context = {"kind": "world", "id": interaction_id}
	if interaction_id.begins_with("phone"):
		_open_dialogue(DialogueContent.phone(owned_cars, selected_car, cups, collected_cards.size()))
	elif interaction_id == "bonus_race":
		var unlocked := collected_cards.size() >= 7
		var text := "The rival is warmed up and the gates are ready. Beat all ten gates before the rival finishes!" if unlocked else "The bonus race is locked. Find all seven hidden raccoon cards across Redmond and Overlake. You have %d / 7." % collected_cards.size()
		_open_dialogue({"speaker": "OVERLAKE OVERDRIVE", "text": text, "options": [
			{"text": "Start the rival race" if unlocked else "Where are the cards?", "action": "start_bonus" if unlocked else "chat", "response": "Cards hide inside Byte Size Mart and The Cache Bar, at the school playground, behind Infinite Loop, deep in Marymoor, on the lake pier, and by the stadium."},
			{"text": "Race driving tips", "action": "tutorial", "value": "driving"},
			{"text": "Maybe later", "action": "close"}
		]})
	elif interaction_id == "hidden_car":
		var unlocked := collected_cards.size() >= 7
		_open_dialogue({"speaker": "HIDDEN LAKE LAUNCHER", "text": "A purple prototype sits beneath the evergreens. Seven raccoon cards reveal its ignition code." if not owned_cars.has("launcher") else "Your Lake Launcher is registered at every CARS phone.", "options": [
			{"text": "Start it up" if unlocked else "Inspect the lock", "action": "unlock_hidden" if not owned_cars.has("launcher") else "select_car", "value": "launcher"},
			{"text": "Leave it hidden", "action": "close"}
		]})
	else:
		_open_dialogue(DialogueContent.world(interaction_id))

func _open_dialogue(content: Dictionary) -> void:
	player.controls_enabled = false
	car.controls_enabled = false
	chase_camera.input_enabled = false
	hud.dialogue_open = true
	get_tree().paused = true
	dialogue.open(content.speaker, content.text, content.options, world.npcs.get(dialogue_context.id))

func _on_dialogue_option(option: Dictionary) -> void:
	var action: String = option.get("action", "close")
	match action:
		"close":
			dialogue.close()
		"chat":
			dialogue.set_response(option.get("response", "…"))
		"mission":
			var mission_id: int = option.get("value", 0)
			if not missions.can_start(mission_id):
				dialogue.set_response("Finish your current job and the previous chapter first.")
				return
			dialogue.close()
			if mission_id == 5:
				if not owned_cars.has("bus"):
					owned_cars.append("bus")
				_select_vehicle("bus")
				car.rotation = Vector3(0,-PI/2,0)
				car.reset_car(Vector3(-53, 1.1, 60.5))
				_enter_car()
			missions.start_mission(mission_id)
		"episode_start":
			var job_id: int = option.get("value", 7)
			dialogue.close()
			missions.start_mission(job_id)
		"evidence":
			missions.episode.choose_evidence(option.get("value", "studio"))
		"approach":
			missions.episode.choose_approach(option.get("value", "train"))
		"tutorial":
			var content := DialogueContent.tutorial(option.get("value", "root"))
			dialogue.set_response(content.text)
			dialogue.set_options(content.options)
		"back":
			if dialogue_context.kind == "character":
				open_character_dialogue(dialogue_context.id)
			else:
				open_world_dialogue(dialogue_context.id)
		"paint_menu":
			var content := DialogueContent.world("paint")
			dialogue.speaker_label.text = content.speaker
			dialogue.set_response(content.text)
			dialogue.set_options(content.options)
		_:
			var response := _apply_world_effect(action, option)
			dialogue.set_response(response)

func _apply_world_effect(action: String, option: Dictionary) -> String:
	if missions.active_id == 5 and action in ["buy_car","select_car","unlock_hidden"]:
		return "Finish Theo's route before changing vehicles."
	var object_id: String = dialogue_context.get("id", "")
	if world.interactables.has(object_id):
		world.interactables[object_id].celebrate()
	match action:
		"start_bonus":
			if missions.active_id >= 0:
				return "Finish your current errand before entering the race."
			if collected_cards.size() >= 7:
				dialogue.close()
				missions.start_mission(3)
				return "Race started!"
			return "Find all seven cards first. You currently have %d / 7." % collected_cards.size()
		"unlock_hidden":
			if collected_cards.size() < 7:
				return "The ignition display shows seven empty card slots. You have found %d / 7." % collected_cards.size()
			if not owned_cars.has("launcher"):
				owned_cars.append("launcher")
			_select_vehicle("launcher")
			return "The Lake Launcher roars to life! It is now available at every CARS phone."
		"buy_car":
			var cost: int = option.get("cost", 0)
			var vehicle_id: String = option.get("value", "comet")
			if cups < cost:
				return "You need %d more cups for this vehicle. Complete missions and explore for collectibles." % (cost - cups)
			cups -= cost
			if not owned_cars.has(vehicle_id):
				owned_cars.append(vehicle_id)
			_select_vehicle(vehicle_id)
			_play_sound("success")
			dialogue.set_options(DialogueContent.phone(owned_cars, selected_car, cups, collected_cards.size()).options)
			return "%s purchased and selected for %d cups. Enjoy the new ride!" % [car.vehicle_name, cost]
		"select_car":
			var vehicle_id: String = option.get("value", "comet")
			if not owned_cars.has(vehicle_id):
				return "That vehicle is still locked."
			_select_vehicle(vehicle_id)
			dialogue.set_options(DialogueContent.phone(owned_cars, selected_car, cups, collected_cards.size()).options)
			return "%s selected. It will be waiting right where you left your car." % car.vehicle_name
		"locked_car":
			return "Find all seven raccoon cards to reveal the Lake Launcher in Marymoor Meadows."
		"scan_donut":
			_play_sound("pickup")
			return _discovery_reward("checkout", "DONUT SCANNED. UNEXPECTED ITEM IN BAGGING AREA: one perfectly good coffee cup.")
		"reboot":
			_play_sound("success")
			return _discovery_reward("wifi", "The router reboots, downloads 47 updates, and briefly displays a picture of a raccoon. Wi-Fi restored!")
		"ring_bell":
			world.excite_raccoons()
			_play_sound("bell")
			return "CLANG! The raccoons scatter in formation. Omotola marks this down as either a fire drill or a science result."
		"spin_loop":
			world.spin_loop()
			_play_sound("pickup")
			return _discovery_reward("loop", "The Infinite Loop spins with the grace of a status meeting that could have been an email.")
		"brew_coffee":
			player.boost_time = 15.0
			_play_sound("pickup")
			return _discovery_reward("coffee", "ESPRESSO ACQUIRED! Your walking and sprinting speed increases for 15 seconds.")
		"car_color":
			car_color = option.get("value", "e75b56")
			car.set_color(Color(car_color))
			_play_sound("door")
			_save_progress()
			return "Fresh paint applied! Your car is now ready for extremely low-speed fashion emergencies."
		"feed_raccoon":
			world.excite_raccoons()
			_play_sound("success")
			return _discovery_reward("raccoon", "The raccoon accepts the snack, performs a small victory dance, and leaves you a coffee cup as tax.")
		"skip_stone":
			world.skip_stone()
			_play_sound("pickup")
			return _discovery_reward("lake", "One skip, two skips, three—splash! A fish returns a coffee cup with a note: 'Nice form.'")
	return "Nothing happens. Very suspicious."

func _discovery_reward(flag: String, text: String) -> String:
	if not world_flags.has(flag):
		world_flags.append(flag)
		cups += 1
		_save_progress()
		return text + "  +1 coffee cup discovery bonus!"
	return text

func _select_vehicle(vehicle_id: String) -> void:
	selected_car = vehicle_id
	var defaults := {"comet": "e75b56", "cruiser": "459ec4", "rally": "efb94f", "launcher": "8c68b5", "bus": "ffb11d", "van": "72d7bc"}
	car_color = defaults.get(vehicle_id, "e75b56")
	car.apply_vehicle(vehicle_id)
	_save_progress()

func _on_dialogue_closed() -> void:
	if portrait_camera.current:
		crowd.visible = started
		for vehicle in traffic:
			vehicle.show()
		for npc in world.npcs.values():
			npc.tag.show()
		chase_camera.camera.current = true
		player.visible = not in_car
		car.show()
		hud.root.show()
	hud.dialogue_open = false
	get_tree().paused = false
	player.controls_enabled = started and not in_car
	car.controls_enabled = started and in_car
	chase_camera.input_enabled = started
	if started:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _on_announcement(title: String, detail: String) -> void:
	if is_instance_valid(hud):
		hud.show_dialog(title, detail)

func _on_mission_complete(_mission_id: int, reward: int) -> void:
	cups += reward
	_play_sound("success")
	_save_progress()

func _on_pickup(pickup: TownPickup) -> void:
	cups += 1
	collected_pickups.append(pickup.get_meta("pickup_id"))
	pickups.erase(pickup)
	_play_sound("pickup")
	_save_progress()

func _on_bonus_card(card: BonusCard) -> void:
	if not collected_cards.has(card.card_id):
		collected_cards.append(card.card_id)
	bonus_cards.erase(card)
	cups += 2
	_play_sound("success")
	_save_progress()
	if collected_cards.size() >= 7:
		_on_announcement("ALL SEVEN CARDS!", "Overlake Overdrive and the hidden Lake Launcher are now unlocked. The rival race is waiting across the bridge!")
	else:
		_on_announcement("RACCOON CARD %d / 7" % collected_cards.size(), "+2 cups. Find all seven to unlock the Overlake rival race and a hidden vehicle.")

func _on_reckless_bump(amount: float) -> void:
	ruckus.add_ruckus(amount)

func _on_busted(fine: int) -> void:
	cups = maxi(0, cups - fine)
	car.reset_car()
	_play_sound("door")
	_save_progress()
	_on_announcement("PARKING FINE", "Enforcement caught up while you were slow. -%d cups. The ruckus meter has cleared." % fine)

func _on_chase_ended(escaped: bool) -> void:
	if escaped:
		_on_announcement("ENFORCEMENT EVADED", "Nice escape! Stay out of trouble while the ruckus meter cools down.")

func _play_sound(sound_name: String) -> void:
	var path := "res://assets/audio/%s.wav" % sound_name
	if ResourceLoader.exists(path) and is_instance_valid(sound_player):
		sound_player.stream = load(path)
		sound_player.play()

var _loaded_completed: Array = []
var config_story: Dictionary = {}

func _load_progress() -> void:
	var config := ConfigFile.new()
	if config.load(save_path) != OK:
		return
	cups = int(config.get_value("progress", "cups", 0))
	collected_pickups = config.get_value("progress", "pickups", [])
	_loaded_completed = config.get_value("progress", "missions", [])
	world_flags = config.get_value("progress", "world_flags", [])
	car_color = config.get_value("progress", "car_color", "e75b56")
	owned_cars = config.get_value("progress", "owned_cars", ["comet"])
	selected_car = config.get_value("progress", "selected_car", "comet")
	collected_cards = config.get_value("progress", "cards", [])
	config_story = config.get_value("story", "going_up", {})
	car.apply_vehicle(selected_car)
	car.set_color(Color(car_color))
	for card in bonus_cards.duplicate():
		if collected_cards.has(card.card_id):
			bonus_cards.erase(card)
			card.queue_free()
	# Rebuild pickups after discovering which ones were previously collected.
	for pickup in pickups.duplicate():
		if collected_pickups.has(pickup.get_meta("pickup_id")):
			pickups.erase(pickup)
			pickup.queue_free()

func _save_progress() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "cups", cups)
	config.set_value("progress", "pickups", collected_pickups)
	config.set_value("progress", "missions", missions.completed)
	config.set_value("progress", "world_flags", world_flags)
	config.set_value("progress", "car_color", car_color)
	config.set_value("progress", "owned_cars", owned_cars)
	config.set_value("progress", "selected_car", selected_car)
	config.set_value("progress", "cards", collected_cards)
	config.set_value("story", "going_up", missions.episode.serialize())
	config.save(save_path)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and is_instance_valid(hud):
		stop_audio()
		# Give the audio server one mixing interval to release WAV playbacks.
		await get_tree().create_timer(0.1).timeout
		get_tree().quit()

func stop_audio() -> void:
	# Stop WAV playback explicitly so engine shutdown releases it cleanly.
	if is_instance_valid(sound_player):
		sound_player.stop()
	if is_instance_valid(music_player):
		music_player.stop()
	if is_instance_valid(car) and is_instance_valid(car.engine_player):
		car.engine_player.stop()
	if is_instance_valid(intro) and is_instance_valid(intro.music):
		intro.music.stop()

func _exit_tree() -> void:
	stop_audio()
	OS.delay_msec(100)
	if is_instance_valid(sound_player):
		sound_player.stream = null
	if is_instance_valid(music_player):
		music_player.stream = null

func _setup_input() -> void:
	_bind_keys("move_forward", [KEY_W, KEY_UP])
	_bind_keys("move_back", [KEY_S, KEY_DOWN])
	_bind_keys("move_left", [KEY_A, KEY_LEFT])
	_bind_keys("move_right", [KEY_D, KEY_RIGHT])
	_bind_keys("accelerate", [KEY_W, KEY_UP])
	_bind_keys("reverse", [KEY_S, KEY_DOWN])
	_bind_keys("steer_left", [KEY_A, KEY_LEFT])
	_bind_keys("steer_right", [KEY_D, KEY_RIGHT])
	_bind_keys("jump", [KEY_SPACE])
	_bind_keys("handbrake", [KEY_SPACE])
	_bind_keys("sprint", [KEY_SHIFT])
	_bind_keys("interact", [KEY_E])
	_bind_keys("recover", [KEY_R])
	_bind_keys("horn", [KEY_H])
	_bind_keys("mute", [KEY_M])
	_bind_keys("pause", [KEY_ESCAPE])
	_bind_keys("guide", [KEY_TAB])
	_bind_button("guide", JOY_BUTTON_BACK)
	_bind_button("jump", JOY_BUTTON_A)
	_bind_button("handbrake", JOY_BUTTON_A)
	_bind_button("sprint", JOY_BUTTON_RIGHT_SHOULDER)
	_bind_button("interact", JOY_BUTTON_X)
	_bind_button("recover", JOY_BUTTON_Y)
	_bind_button("horn", JOY_BUTTON_B)
	_bind_button("pause", JOY_BUTTON_START)
	_bind_axis("move_left", JOY_AXIS_LEFT_X, -1.0)
	_bind_axis("move_right", JOY_AXIS_LEFT_X, 1.0)
	_bind_axis("move_forward", JOY_AXIS_LEFT_Y, -1.0)
	_bind_axis("move_back", JOY_AXIS_LEFT_Y, 1.0)
	_bind_axis("steer_left", JOY_AXIS_LEFT_X, -1.0)
	_bind_axis("steer_right", JOY_AXIS_LEFT_X, 1.0)
	_bind_axis("accelerate", JOY_AXIS_TRIGGER_RIGHT, 1.0)
	_bind_axis("reverse", JOY_AXIS_TRIGGER_LEFT, 1.0)
	_bind_axis("camera_left", JOY_AXIS_RIGHT_X, -1.0)
	_bind_axis("camera_right", JOY_AXIS_RIGHT_X, 1.0)
	_bind_axis("camera_up", JOY_AXIS_RIGHT_Y, -1.0)
	_bind_axis("camera_down", JOY_AXIS_RIGHT_Y, 1.0)

func _bind_keys(action: StringName, keys: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	for key in keys:
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)

func _bind_button(action: StringName, button: JoyButton) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventJoypadButton.new()
	event.button_index = button
	InputMap.action_add_event(action, event)

func _bind_axis(action: StringName, axis: JoyAxis, value: float) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action)
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	InputMap.action_add_event(action, event)
