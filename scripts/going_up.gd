class_name GoingUpEpisode
extends Node
## The Department of Going Up: a three-job, branching sitcom episode.
## Story flags are small and serializable; each job's actors and markers are
## temporary and are restored on completion, retry or failure.

const VANTAGE_BOUNCE := Vector3(-92, 0.2, -198)
const VANTAGE_TOAST := Vector3(-43, 0.2, -166)
const REFUGE_POINT := Vector3(-130, 0.2, 26)
const STUDIO_POINT := Vector3(129, 0.2, -163)
const HALL_POINT := Vector3(43, 0.2, -160)
const LAUNCH_POINT := Vector3(-70, 0.2, -153)
const COON_POINT := Vector3(-99, 0.2, 30)
const STATION_POINT := Vector3(-128, 10.85, -126.5)

var game: Node
var active_job := 0
var phase := ""
var route := ""
var approach := ""
var ending := ""
var completed_jobs: Array = []
var scene: StoryScene
var camera_mode: PhotoCamera
var mixer: LiveMix
var markers: Array[EpisodeMarker] = []
var staged: Dictionary = {}
var photos := {"bounce": false, "toast": false, "sign": false}
var bell_clock := 0.0
var bell_index := -1
var fee_sign: Node3D
var fee_label: Label3D
var bulletin: Label3D
var headline: Label3D
var director_coon: Node3D
var director_tag: Label3D
var elephant
var elephant_origin := Vector3.ZERO
var elephant_radius := 0.0
var envelope: Node3D
var handoff_cooldown := 0.0
var van: TrafficCar
var van_route: Array[Vector3] = [
	Vector3(-157, 0.2, -55), Vector3(-157, 0.2, -148), Vector3(-157, 0.2, -222),
	Vector3(-80, 0.2, -222), Vector3(0, 0.2, -222), Vector3(80, 0.2, -222),
	Vector3(160, 0.2, -222)
]
var van_index := 0
var van_parked := false
var lost_time := 0.0
var loaned := false
var saved_car_model := ""
var saved_car_color := Color.WHITE
var bus_stops: Array = []
var launch_peak := 0.0
var launch_started := false

func setup(game_ref: Node) -> void:
	game = game_ref
	camera_mode = PhotoCamera.new()
	camera_mode.setup(game, self)
	add_child(camera_mode)
	mixer = LiveMix.new()
	mixer.setup(game, {})
	add_child(mixer)
	mixer.finished.connect(_on_mix_finished)
	mixer.aborted.connect(_on_mix_aborted)
	_build_aftermath()
	game.world.sights.arrived.connect(_on_train_arrived)
	apply_aftermath()

func can_start(job_id: int) -> bool:
	if game.missions.active_id >= 0:
		return false
	match job_id:
		7: return true
		8: return completed_jobs.has(7)
		9: return completed_jobs.has(8)
	return false

func next_job() -> int:
	for id in [7, 8, 9]:
		if not completed_jobs.has(id):
			return id
	return 10

func begin(job_id: int) -> void:
	if active_job != 0:
		return
	if job_id == 8 and not completed_jobs.has(7):
		return
	if job_id == 9 and not completed_jobs.has(8):
		return
	_cleanup_job()
	active_job = job_id
	phase = "scene"
	photos = {"bounce": false, "toast": false, "sign": false}
	van_index = 0
	van_parked = false
	lost_time = 0.0
	handoff_cooldown = 0.0
	launch_peak = 0.0
	launch_started = false
	bus_stops.clear()
	match job_id:
		7: _start_photos()
		8: _start_trail()
		9: _start_hearing()

func _start_photos() -> void:
	fee_sign.show()
	fee_label.text = "DEPARTMENT OF GOING UP\n404 FLOORS • 1 CUP EACH\nNEXT FLOOR: 404"
	_stage("Chaitanya", Vector3(-82, 0.0, -205), -PI / 2)
	_play(_opening_shots(), _after_opening)

func _after_opening() -> void:
	phase = "photos"
	_marker("bounce", "CAMERA • RIDER DROP", VANTAGE_BOUNCE)
	_marker("toast", "CAMERA • LENS TOAST", VANTAGE_TOAST)
	_announce("EXHIBIT A", "Chau: Three exhibits, Colin! Catch a rider in mid-air, the lens toasting the tower, and Hansel's sign with a rider behind it. Chaitanya rings his bell at each jump.")

func _start_trail() -> void:
	_stage("David", Vector3(-129, 0.0, 27), -PI / 2)
	for animal in game.world.wildlife.animals:
		if animal.kind == "elephant":
			elephant = animal
			elephant_origin = animal.origin
			elephant_radius = animal.radius
			animal.origin = Vector3(-131.8, 0, 26)
			animal.radius = 0.55
			envelope = Node3D.new()
			animal.trunk.add_child(envelope)
			Toon.box(envelope, Vector3(0.34, 0.05, 0.48), Vector3(0, -0.30, 0.89), Color("fff3cf"))
			Toon.box(envelope, Vector3(0.35, 0.02, 0.12), Vector3(0, -0.27, 0.89), Color("a33650"))
			break
	_play(_refuge_shots(), func():
		phase = "refuge"
		_marker("refuge", "MEET MARIGOLD", REFUGE_POINT)
		_announce("PAPER TRAIL", "David: Marigold has the only refund envelope. Approach her fence and press E when her trunk dips. She is particular about handoffs.")
	)

func _start_hearing() -> void:
	_play(_hearing_shots(), func():
		_loan_bus(Vector3(51, 1.1, 10))
		phase = "hearing_bus"
		_spawn_stop(Vector3(-24, 0.2, 57.6), "RIDGE SCHOOL • THEO")
		_announce("LIVE FROM FLOOR 404", "Theo: First stop, school! Then we're taking this hearing to %s. Hold the brake in each gold ring." % ("Raincheck TV" if route == "studio" else "The Missing Floor"))
	)

func _opening_shots() -> Array:
	return [
		{"length": 4.0, "speaker": "HANSEL", "line": "People of Redmond! I give you... the Department of Going Up.", "eye": Vector3(-103, 16, -133), "aim": Vector3(-70, 12, -174), "fov": 55, "cast": {"Hansel": [Vector3(-66, 0, -156), PI + 0.2, 0.8], "Andrew": [Vector3(-62, 0, -156), PI, 0.0], "Colin": [Vector3(-70, 0, -152), 0.0, 0.0], "Chau": [Vector3(-74, 0, -152), 0.0, 0.2]}},
		{"length": 4.2, "speaker": "HANSEL", "line": "The building was cancelled, but the escalator has twelve exciting floors. One cup per floor. The lift is free. The arrival is our premium tier.", "eye": Vector3(-67, 3.1, -146), "aim": Vector3(-65, 2.1, -156), "fov": 47, "cast": {"Hansel": [Vector3(-66, 0, -156), PI + 0.2, 1.2], "Andrew": [Vector3(-62, 0, -156), PI, 0.0], "Colin": [Vector3(-70, 0, -152), 0.0, 0.0]}},
		{"length": 4.0, "speaker": "COLIN", "line": "Sign me up. I've never been billed for a floor I didn't use.  Andrew: That's the first thing he's said that needed a lawyer.", "eye": Vector3(-70, 2.6, -145), "aim": Vector3(-68, 2.0, -155), "fov": 47, "cast": {"Colin": [Vector3(-70, 0, -152), PI, 0.7], "Andrew": [Vector3(-62, 0, -156), PI, 0.4], "Hansel": [Vector3(-66, 0, -156), PI, 0.0]}},
		{"length": 4.4, "speaker": "HANSEL", "line": "Perfectly safe. The emergency pastry is municipal grade.", "eye": Vector3(-94, 10, -187), "aim": Vector3(-70, 20, -201), "fov": 52, "story_time": 14.35, "cast": {"Hansel": [Vector3(-66, 0, -156), PI, 0.8], "Andrew": [Vector3(-62, 0, -156), PI, 0.0], "Colin": [Vector3(-70, 0, -152), 0.0, 0.0]}}
	]

func _refuge_shots() -> Array:
	return [
		{"length": 4.2, "speaker": "DAVID", "line": "Colin! Marigold found this under her hay. A refund cheque, signed by Hansel himself. Pay to the order of... a raccoon.", "eye": Vector3(-124, 3.0, 31), "aim": Vector3(-133, 2.0, 26), "fov": 50, "cast": {"David": [Vector3(-129, 0, 27), -PI / 2, 0.7]}},
		{"length": 4.0, "speaker": "ANDREW (PHONE)", "line": "Of course. Clause twelve: anybody who never reached the next floor gets a full refund. The raccoon reached a doughnut. Don't ask how.", "eye": Vector3(155, 3.0, 44), "aim": Vector3(160, 2.2, 36), "fov": 48, "cast": {"Andrew": [Vector3(160, 0, 36), PI, 0.8], "Hansel": [Vector3(164, 0, 35), PI, 0.0]}},
		{"length": 3.8, "speaker": "DAVID", "line": "She'll hand it over when her trunk dips. Wait for the moment. She's very professional about envelopes.", "eye": Vector3(-126, 2.3, 29), "aim": Vector3(-132, 1.6, 26), "fov": 48, "cast": {"David": [Vector3(-129, 0, 27), -PI / 2, 0.3]}}
	]

func _lin_shots() -> Array:
	return [
		{"length": 4.0, "speaker": "LIN", "line": "Hansel's courier has the master ledger! He's taking it to the shredder at Trash Summit. Follow the van, but don't bump it—we need the paper in one piece.", "eye": Vector3(170, 3.2, 104), "aim": Vector3(179, 2.0, 97), "fov": 48, "cast": {"Lin": [Vector3(179, 0, 97), 0.0, 0.8]}},
		{"length": 3.8, "speaker": "LIN", "line": "If he gets too far ahead he'll wait at the lights. Keep him in sight. The fans are already chanting ‘itemized! itemized!’", "eye": Vector3(171, 2.7, 103), "aim": Vector3(179, 2.0, 97), "fov": 47, "cast": {"Lin": [Vector3(179, 0, 97), 0.0, 1.0]}}
	]

func _hearing_shots() -> Array:
	return [
		{"length": 4.0, "speaker": "HANSEL", "line": "A public hearing? Wonderful. I'll bring the building.  Andrew: It's about the building you didn't build.  Hansel: Then I'll bring the escalator. It's more persuasive.", "eye": Vector3(32, 4.0, -153), "aim": Vector3(43, 3.0, -174), "fov": 53, "cast": {"Hansel": [Vector3(39, 0, -164), PI, 0.9], "Andrew": [Vector3(46, 0, -164), PI, 0.4]}},
		{"length": 4.0, "speaker": "THEO", "line": "Hearing's at six. Zeke's on sound, John's bringing his own bubbles, and I've got a bus with all the microphone stands. First stop, school!", "eye": Vector3(-25, 2.7, 61), "aim": Vector3(-30, 2.0, 67), "fov": 49, "cast": {"Theo": [Vector3(-30, 0, 67), 0.0, 0.8], "Omotola": [Vector3(-34, 0, 67), 0.0, 0.0]}},
		{"length": 3.8, "speaker": "ANDREW", "line": "Colin, you drive. I need to find out whether a hearing can be held in a building that technically isn't there.", "eye": Vector3(39, 2.8, -157), "aim": Vector3(45, 2.1, -164), "fov": 47, "cast": {"Andrew": [Vector3(46, 0, -164), PI, 0.6], "Hansel": [Vector3(39, 0, -164), PI, 0.0]}}
	]

func _broadcast_shots() -> Array:
	var andrew_line := "Refunds for everyone. Even the raccoon." if not game.missions.completed[6] else "As an independent auditor, I approve every refund. Especially the raccoon's."
	return [
		{"length": 4.0, "speaker": "HANSEL", "line": "I have been... informed that there is no floor. This is a temporary structural misunderstanding.", "eye": Vector3(129.6, 2.75, -171.6), "aim": Vector3(129.6, 2.0, -175.4), "fov": 76, "cast": {"Hansel": [Vector3(128.6, 0, -175.1), PI, 0.5], "Andrew": [Vector3(130.6, 0, -175.1), PI - 0.1, 0.3], "Zeke": [Vector3(126.9, 0, -174.9), PI + 0.18, 0.0], "John": [Vector3(132.4, 0, -174.9), PI - 0.18, 0.0]}},
		{"length": 4.0, "speaker": "ANDREW", "line": andrew_line, "eye": Vector3(130.4, 2.6, -171.6), "aim": Vector3(130.6, 2.1, -175.1), "fov": 54, "cast": {"Andrew": [Vector3(130.6, 0, -175.1), PI - 0.1, 0.8], "Hansel": [Vector3(128.6, 0, -175.1), PI, 0.0]}},
		{"length": 4.4, "speaker": "COLIN", "line": "And that's why I always read the floor plan before I buy a floor.  Zeke: And that's a wrap. The raccoon gets the refund cheque.", "eye": Vector3(129.6, 2.75, -171.5), "aim": Vector3(129.6, 2.0, -175.3), "fov": 78, "cast": {"Zeke": [Vector3(126.9, 0, -174.9), PI + 0.18, 0.6], "John": [Vector3(132.4, 0, -174.9), PI - 0.18, 1.0], "Colin": [Vector3(129.6, 0, -174.5), PI, 0.7]}}
	]

func _demo_shots() -> Array:
	return [
		{"length": 4.0, "speaker": "ANDREW", "line": "Public demonstration complete. The next floor is officially unavailable. Refund approved.", "eye": Vector3(-59, 3.0, -148), "aim": Vector3(-63, 2.0, -154), "fov": 47, "cast": {"Andrew": [Vector3(-61, 0, -153), PI, 0.8], "Hansel": [Vector3(-64, 0, -153), PI, 0.0], "Theo": [Vector3(-76, 0, -153), PI, 0.5], "John": [Vector3(-79, 0, -153), PI, 0.0]}},
		{"length": 7.5, "speaker": "HANSEL", "line": "Fine! I'll inspect the premium arrival myself. No refunds for executives!", "eye": Vector3(-92, 15, -176), "aim": Vector3(-70, 15, -194), "fov": 52, "action": _hansel_stunt, "cast": {"Andrew": [Vector3(-61, 0, -153), PI, 0.3], "Theo": [Vector3(-76, 0, -153), PI, 0.8], "John": [Vector3(-79, 0, -153), PI, 0.0]}},
		{"length": 4.0, "speaker": "ANDREW", "line": "The executive has landed. The raccoon is now director of the Department of Going Up. Its first policy: more doughnuts.", "eye": Vector3(-76, 3.0, -198), "aim": Vector3(-70, 1.0, -205), "fov": 48, "cast": {"Andrew": [Vector3(-61, 0, -153), PI, 0.6], "Theo": [Vector3(-76, 0, -153), PI, 0.8]}}
	]

func _hansel_stunt(time: float, director: StoryScene) -> void:
	var t := time * 1.9
	var pos: Vector3
	var yaw := 0.0
	var roll := 0.0
	if t < 13.0:
		var p := t / 13.0
		pos = Vector3(1.16, 30.0 * p + 0.14, -42.0 * p)
	elif t < 15.0:
		var p := (t - 13.0) / 2.0
		pos = Vector3(1.16, 30.14 + 1.25 * p - 30.6 * p * p, -42.0 - 4.0 * p)
		roll = TAU * smoothstep(0.05, 0.95, p)
	else:
		var p := clampf((t - 15.0) / 1.5, 0.0, 1.0)
		pos = Vector3(lerpf(1.16, -6.48, p), 0.79 * (1.0 - p) + 5.2 * sin(PI * p), -46.0 + 2.0 * p)
		yaw = PI * p
	var world_pos: Vector3 = game.world.sights.sites.steps.to_global(pos)
	director.pose_actor("Hansel", world_pos + Vector3.UP * 0.2, yaw, 1.8, 0.0, time)
	director.actors.Hansel.rotate_object_local(Vector3.RIGHT, roll)

func _play(shots: Array, after: Callable) -> void:
	phase = "scene"
	game.missions.timer_hold = true
	var names: Array = []
	for shot in shots:
		for person in shot.get("cast", {}):
			if not names.has(person):
				names.append(person)
	for node in staged.values():
		node.actor.hide()
	for marker in markers:
		marker.hide()
	scene = StoryScene.new()
	scene.setup(game, names, shots)
	add_child(scene)
	scene.finished.connect(func():
		for node in staged.values():
			if is_instance_valid(node.actor):
				node.actor.show()
		for marker in markers:
			if is_instance_valid(marker):
				marker.show()
		scene = null
		game.missions.timer_hold = false
		after.call()
	)

func camera_closed() -> void:
	if active_job == 7 and phase == "viewfinder":
		phase = "photos"

func handle_input(event: InputEvent) -> bool:
	if is_instance_valid(scene) and scene.active:
		scene._unhandled_input(event)
		return true
	if camera_mode.active:
		return camera_mode.handle_input(event)
	if mixer.active:
		mixer._unhandled_input(event)
		return true
	if event.is_action_pressed("interact"):
		return _try_interact()
	if event.is_action_pressed("recover") and phase == "riding":
		return true
	return false

func _try_interact() -> bool:
	match phase:
		"photos":
			var vantage := _near_vantage()
			if not vantage.is_empty():
				camera_mode.open(vantage)
				phase = "viewfinder"
				return true
		"handoff":
			if game.player.global_position.distance_to(REFUGE_POINT) < 6.0:
				_try_handoff()
				return true
		"paw":
			if game.player.global_position.distance_to(COON_POINT) < 4.5:
				game.world.excite_raccoons()
				game._play_sound("pickup")
				for marker in markers:
					marker.complete()
				markers.clear()
				phase = "train"
				_marker("station", "BOARD THE ONE-LINE", STATION_POINT)
				_announce("THE PAYEE'S PAW PRINT", "Andrew: Beautiful. Take the One-Line from Sunset Station to Civic Station. The hall is just south of the platform. I'll have the clause ready.")
				return true
		"ledger":
			if van_parked and game.player.global_position.distance_to(van.global_position) < 6.0:
				phase = "deliver_studio"
				for marker in markers:
					marker.complete()
				markers.clear()
				_marker("studio", "DELIVER THE LEDGER", STUDIO_POINT)
				_announce("LEDGER SECURED", "Lin: Every name, every floor, every cup. Take it to Raincheck TV before Hansel invents a paper fee!")
				return true
		"deliver_studio":
			if game.player.global_position.distance_to(STUDIO_POINT) < 5.0:
				_complete_current(12)
				return true
		"hall":
			if game.player.global_position.distance_to(HALL_POINT) < 5.0:
				_complete_current(12)
				return true
		"mix_ready":
			if game.player.global_position.distance_to(STUDIO_POINT) < 6.0:
				_start_mix()
				return true
		"launch":
			if game.player.global_position.distance_to(LAUNCH_POINT) < 4.5:
				phase = "riding"
				launch_started = true
				launch_peak = game.player.global_position.y
				for marker in markers:
					marker.complete()
				markers.clear()
				_announce("THE PREMIUM ARRIVAL", "Hansel: Go on then, demonstrate! Andrew, ready the refund stamp. Theo, tell me when the pastry is in shot.")
				return true
	return false

func _physics_process(delta: float) -> void:
	if active_job == 0:
		return
	handoff_cooldown = maxf(0.0, handoff_cooldown - delta)
	if is_instance_valid(scene) and scene.active:
		return
	if active_job == 7 and phase == "photos":
		_update_bell()
	elif active_job == 8:
		if phase == "refuge" and game.player.global_position.distance_to(REFUGE_POINT) < 5.0:
			phase = "handoff"
			_announce("MARIGOLD'S ENVELOPE", "Wait for her trunk to dip, then press E. David is timing you with a stopwatch that only has a second hand.")
		elif phase == "tail":
			_update_tail(delta)
	elif active_job == 9 and phase == "riding":
		launch_peak = maxf(launch_peak, game.player.global_position.y)
		var local: Vector3 = game.world.sights.sites.steps.to_local(game.player.global_position)
		if launch_peak > 20.0 and local.y < 1.8 and local.z < -40.0:
			phase = "scene"
			_play(_demo_shots(), func(): _finish_episode("demonstration"))

func _update_bell() -> void:
	bell_clock += get_physics_process_delta_time()
	var sights = game.world.sights
	for i in range(sights._riders.size()):
		var phase_time: float = sights.rider_phase(i)
		if phase_time >= 13.0 and bell_index != i and phase_time < 13.15:
			bell_index = i
			game._play_sound("bell")
			if camera_mode.active:
				return
			_announce("DING!", "Chaitanya: Rider at the top! Frame the drop!")

func _near_vantage() -> Dictionary:
	if game.player.global_position.distance_to(VANTAGE_BOUNCE) < 3.8:
		return {"id": "bounce", "eye": VANTAGE_BOUNCE + Vector3.UP * 4.0, "aim": Vector3(-73, 14, -205)}
	if game.player.global_position.distance_to(VANTAGE_TOAST) < 3.8:
		return {"id": "toast", "eye": VANTAGE_TOAST + Vector3.UP * 2.2, "aim": Vector3(-29, 15, -188)}
	return {}

func evaluate_photo(id: String) -> Dictionary:
	var airborne: Array[Vector3] = game.world.sights.airborne_riders()
	var bounce_ready := false
	if id == "bounce" and not airborne.is_empty():
		bounce_ready = _in_frame(airborne[0], 0.34, 0.31)
	var toast_ready: bool = id == "toast" and game.world.sights.toast_strength() > 0.9 and _in_frame(game.world.sights.toast_point(), 0.36, 0.32)
	var sign_ready: bool = id == "bounce" and not airborne.is_empty() and _in_frame(fee_sign.global_position + Vector3.UP * 8.0, 0.48, 0.48)
	var status := "Frame a rider as they sail over the end" if id == "bounce" else "Wait for the beam to flare, then frame TOASTY!"
	if id == "bounce" and bounce_ready:
		status = "RIDER IN FRAME — take the photo!"
	elif id == "toast" and toast_ready:
		status = "FULL TOAST — take the photo!"
	elif id == "toast" and game.world.sights.toast_strength() > 0.05:
		status = "The beam is warming up. Hold for the bright flare."
	return {
		"bounce": {"done": photos.bounce, "ready": bounce_ready, "label": "Rider caught mid-bounce"},
		"toast": {"done": photos.toast, "ready": toast_ready, "label": "The lens toasts the tower"},
		"sign": {"done": photos.sign, "ready": sign_ready, "label": "Hansel's sign + a rider"},
		"ok": bounce_ready if id == "bounce" else toast_ready,
		"status": status
	}

func take_photo(id: String) -> Dictionary:
	var result := evaluate_photo(id)
	var good: bool = result.ok
	if id == "bounce" and good:
		photos.bounce = true
		if result.sign.ready:
			photos.sign = true
	elif id == "toast" and good:
		photos.toast = true
	if good:
		game._play_sound("pickup")
	var text := ""
	if id == "bounce" and good:
		text = "EXHIBIT A: one rider, no floor. "
		if result.sign.ready:
			text += "Hansel's sign is in the background. Perfect."
		else:
			text += "Chau wants the sign too—frame wider next time."
	elif id == "bounce":
		text = "Too early, or too much shoe. Wait for Chaitanya's bell and center the rider."
	elif id == "toast" and good:
		text = "EXHIBIT B: the lens gives the tower a golden crust. Chau is delighted."
	else:
		text = "Chau: Nice handle. Not enough toast. Wait for the bright flare."
	if photos.bounce and photos.toast and photos.sign:
		call_deferred("_photos_complete")
	return {"ok": good, "text": text}

func _in_frame(point: Vector3, width := 0.34, height := 0.31) -> bool:
	if not camera_mode.camera.is_position_in_frustum(point):
		return false
	var viewport_size := get_viewport().get_visible_rect().size
	if viewport_size.x <= 0 or viewport_size.y <= 0:
		return true
	var uv := camera_mode.camera.unproject_position(point) / viewport_size
	return absf(uv.x - 0.5) <= width and absf(uv.y - 0.5) <= height

func _photos_complete() -> void:
	if phase != "photos" and phase != "viewfinder":
		return
	if camera_mode.active:
		camera_mode.close()
	for marker in markers:
		marker.complete()
	markers.clear()
	_play(_andrew_refund_shots(), func():
		phase = "deliver"
		_announce("PHOTOS DEVELOPED", "Chau: These are better than my sketches! Bring them back to me at Caffeine Cascade and choose who should see them.")
	)

func _andrew_refund_shots() -> Array:
	return [
		{"length": 4.0, "speaker": "ANDREW", "line": "These photographs are excellent. They also prove something unfortunate. I found one refund in the ledger. It was paid to a raccoon.", "eye": Vector3(155, 3.0, 44), "aim": Vector3(160, 2.2, 36), "fov": 48, "cast": {"Andrew": [Vector3(160, 0, 36), PI, 0.7], "Hansel": [Vector3(164, 0, 35), PI, 0.0]}},
		{"length": 3.8, "speaker": "HANSEL", "line": "The raccoon is an excellent customer. It never asks for a receipt.  Andrew: It asked for 404 receipts.", "eye": Vector3(160, 2.8, 43), "aim": Vector3(164, 2.1, 35), "fov": 47, "cast": {"Hansel": [Vector3(164, 0, 35), PI, 0.8], "Andrew": [Vector3(160, 0, 36), PI, 0.5]}}
	]

func _try_handoff() -> void:
	if handoff_cooldown > 0.0:
		return
	handoff_cooldown = 0.45
	if not is_instance_valid(elephant) or elephant.trunk.rotation.x < -0.1:
		_announce("NOT YET", "Marigold lifts the envelope out of reach. David: Wait for the dip. She has a very specific envelope policy.")
		return
	if is_instance_valid(envelope):
		envelope.queue_free()
	game._play_sound("pickup")
	for marker in markers:
		marker.complete()
	markers.clear()
	if route == "studio":
		_play(_lin_shots(), _start_tail)
	else:
		_offer_approach()

func _offer_approach() -> void:
	phase = "approach"
	game.dialogue_context = {"kind": "episode", "id": "Andrew"}
	game._open_dialogue({"speaker": "ANDREW (PHONE)", "text": "The claim needs a signature, a timetable and a room full of witnesses. I can do the first two. How do you want to get the proof to Civic Hall?", "options": [
		{"text": "I'll ride the One-Line. The raccoon can countersign.", "action": "approach", "value": "train"},
		{"text": "Lin's fans can fill a bus. I'll collect the witnesses.", "action": "approach", "value": "fans"},
		{"text": "Why is there a raccoon on the refund?", "action": "chat", "response": "Hansel paid the only claimant who never reached the next floor. The raccoon has a paw print, a doughnut and a stronger legal position than the building."}
	]})

func choose_approach(kind: String) -> void:
	approach = kind
	game.dialogue.close()
	if kind == "fans":
		_loan_bus(Vector3(-160, 1.1, 30))
		phase = "fans"
		_spawn_stop(Vector3(176, 0.2, 87), "STADIUM • LIN'S FANS")
		_spawn_stop(HALL_POINT, "CIVIC HALL • WITNESSES")
		_announce("BY THE BOOK: FAN CLUB", "Lin: The fans are ready! Collect us at Overlake Overdrive, then fill the hall. Hold the brake in each gold ring.")
	else:
		phase = "paw"
		_marker("paw", "GET THE PAW PRINT", COON_POINT)
		_announce("BY THE BOOK: ONE-LINE", "First, the payee's paw print. Ask the Marymoor raccoon nicely. Then take the One-Line to Civic Station.")
	game._save_progress()

func _start_tail() -> void:
	phase = "tail"
	van = TrafficCar.new()
	van.model = "van"
	van.name = "HanselsCourier"
	van.route = van_route
	van.route_index = 1
	van.position = van_route[0]
	van.active = false
	add_child(van)
	van.set_color(Color("7252a4"))
	van_index = 1
	van_parked = false
	lost_time = 0.0
	_announce("FOLLOW THE COURIER", "Follow the purple van to Trash Summit. Stay close, but don't ram it. It will wait if it gets too far ahead.")

func _update_tail(delta: float) -> void:
	if not is_instance_valid(van) or van_parked:
		return
	var target: Vector3 = van_route[van_index]
	var difference := Vector3(target.x, van.global_position.y, target.z) - van.global_position
	if difference.length() < 3.0:
		if van_index >= van_route.size() - 1:
			van_parked = true
			van.velocity = Vector3.ZERO
			phase = "ledger"
			_marker("ledger", "GRAB THE LEDGER", van_route[-1])
			_announce("THE SHREDDER", "The courier parked by Trash Summit. Walk up to the rear of the van and take the ledger before he invents a receipt for it.")
			return
		van_index += 1
		return
	var gap: float = game.car.global_position.distance_to(van.global_position)
	var speed := 9.2
	if gap < 11.0:
		speed = 11.0
	elif gap > 52.0:
		speed = 0.0
	if gap > 95.0:
		lost_time += delta
		if lost_time > 5.0:
			_fail("The courier disappeared into the parking ecosystem. Talk to David to retry Paper Trail.")
			return
	else:
		lost_time = 0.0
	var direction := difference.normalized()
	van.rotation.y = lerp_angle(van.rotation.y, atan2(-direction.x, -direction.z), delta * 3.5)
	van.velocity.x = direction.x * speed
	van.velocity.z = direction.z * speed
	van.velocity.y -= 18.0 * delta
	van.move_and_slide()

func _spawn_stop(pos: Vector3, caption: String) -> void:
	var objective := MissionObjective.new()
	objective.mission_id = active_job
	objective.kind = "stop"
	objective.caption = caption
	objective.position = pos
	game.missions.add_child(objective)
	objective.entered.connect(game.missions._on_objective_entered, CONNECT_DEFERRED)
	game.missions.objectives.append(objective)

func on_objective(objective: MissionObjective, _body: Node3D) -> void:
	if active_job == 0 or objective.mission_id != active_job:
		return
	if active_job in [8, 9] and objective.kind == "stop":
		objective.consume()
		game.missions.objectives.erase(objective)
		if active_job == 8:
			var remaining: Array = game.missions.objectives.filter(func(item): return is_instance_valid(item) and item.kind == "stop" and not item.consumed)
			if remaining.is_empty():
				_complete_current(12)
			else:
				_announce("WITNESSES ABOARD", "Lin: The fans are aboard and humming the refund anthem. Now the other gold ring!")
		else:
			bus_stops.append("stop")
			if bus_stops.size() < 2:
				var caption := "RAINCHECK TV" if route == "studio" else "THE MISSING FLOOR"
				var pos := STUDIO_POINT if route == "studio" else Vector3(-70, 0.2, -146)
				_spawn_stop(pos, caption)
				_announce("NEXT: " + caption, "Theo: Everybody buckle up. John, that's not a seatbelt, that's a microphone cable.")
			else:
				_venue_ready()

func _venue_ready() -> void:
	if route == "studio":
		_force_on_foot(STUDIO_POINT)
		phase = "mix_ready"
		_marker("mix", "ZEKE'S MIXING DESK", STUDIO_POINT)
		_announce("ON FOOT: THE MIXING DESK", "Zeke: I need you on the desk. Open each microphone when you see its name. John's hiccups are in four-four time.")
	else:
		_force_on_foot(LAUNCH_POINT)
		phase = "launch"
		_stage("Hansel", Vector3(-64, 0, -153), PI)
		_stage("Andrew", Vector3(-61, 0, -153), PI)
		_stage("Theo", Vector3(-76, 0, -153), PI)
		_stage("John", Vector3(-79, 0, -153), PI)
		_marker("launch", "RIDE THE ESCALATOR", LAUNCH_POINT)
		_announce("THE PUBLIC DEMONSTRATION", "Andrew: Get to the top and step off. The pastry is municipal grade. Hansel has prepared a speech and no landing insurance.")

func _start_mix() -> void:
	phase = "mix"
	_stage("Zeke", Vector3(126.9, 0, -174.9), PI + 0.18)
	_stage("John", Vector3(132.4, 0, -174.9), PI - 0.18)
	_stage("Hansel", Vector3(128.6, 0, -175.1), PI)
	_stage("Andrew", Vector3(130.6, 0, -175.1), PI - 0.1)
	mixer.actors = {"Zeke": staged.Zeke.actor, "John": staged.John.actor, "Hansel": staged.Hansel.actor, "Andrew": staged.Andrew.actor}
	mixer.begin()

func _on_mix_finished() -> void:
	phase = "scene"
	_play(_broadcast_shots(), func(): _finish_episode("broadcast"))

func _on_mix_aborted() -> void:
	phase = "mix_ready"
	_announce("BACK AT THE DESK", "Zeke: Whenever you're ready. The highlighted mic is the one you want.")

func _finish_episode(kind: String) -> void:
	ending = kind
	_complete_current(20)

func _complete_current(reward: int) -> void:
	if active_job == 0:
		return
	var finished_id := active_job
	if not completed_jobs.has(finished_id):
		completed_jobs.append(finished_id)
	active_job = 0
	phase = ""
	game.missions.finish_episode(finished_id, reward)
	_cleanup_job()
	apply_aftermath()
	game._save_progress()

func _fail(message: String) -> void:
	if active_job == 0:
		return
	var title: String = MissionManager.MISSIONS[active_job].title
	active_job = 0
	phase = ""
	game.missions.clear_objectives()
	game.missions.active_id = -1
	_cleanup_job()
	_announce("TRY THAT AGAIN", title + " — " + message)
	game.missions.changed.emit()

func _marker(id: String, title: String, pos: Vector3) -> EpisodeMarker:
	var marker := EpisodeMarker.new()
	marker.id = id
	marker.title = title
	marker.position = pos
	add_child(marker)
	markers.append(marker)
	return marker

func _stage(person: String, pos: Vector3, yaw: float) -> void:
	if staged.has(person) or not game.world.npcs.has(person):
		return
	var original: CartoonCharacter = game.world.npcs[person]
	staged[person] = {"original": original, "transform": original.global_transform, "visible": original.visible}
	original.hide()
	var actor := CartoonCharacter.new()
	actor.name = person + "Story"
	add_child(actor)
	actor.configure(CastData.by_name(person), false)
	actor.global_position = pos
	actor.rotation.y = yaw
	staged[person]["actor"] = actor

func _restore_staged() -> void:
	for data in staged.values():
		if is_instance_valid(data.actor):
			data.actor.queue_free()
		if is_instance_valid(data.original):
			data.original.global_transform = data.transform
			data.original.visible = data.visible
	staged.clear()

func _loan_bus(spawn: Vector3) -> void:
	if loaned:
		return
	loaned = true
	saved_car_model = game.car.model
	saved_car_color = game.car.get_node("Coachwork").get_meta("paint").albedo_color
	game.car.apply_vehicle("bus")
	game.car.rotation = Vector3(0, -PI / 2, 0)
	game.car.reset_car(spawn)
	game.in_car = true
	game.player.set_active(false)
	game.car.controls_enabled = true
	game.chase_camera.set_target(game.car, true)
	_announce("THEO'S LOANER BUS", "Theo lent you the school bus for this job. Your own car selection will be restored afterward. Hold the brake in each gold ring.")

func _restore_vehicle() -> void:
	if not loaned:
		return
	loaned = false
	game.car.apply_vehicle(saved_car_model)
	game.car.set_color(saved_car_color)
	game.car.reset_car(game.car.global_position + Vector3.UP * 0.5)
	_force_on_foot(game.player.global_position)

func _force_on_foot(pos: Vector3) -> void:
	if game.in_car:
		game.in_car = false
		game.player.reset_to(game.car.global_position + game.car.global_basis.x * 2.8 + Vector3.UP * 0.5)
	else:
		game.player.reset_to(pos)
	game.player.set_active(true)
	game.car.controls_enabled = false
	game.chase_camera.set_target(game.player, false)
	game.chase_camera.yaw = 0.0
	game.chase_camera.pitch = -0.12

func _on_train_arrived() -> void:
	if active_job == 8 and phase == "train" and game.world.sights.station_at(game.player.global_position) == 1:
		for marker in markers:
			marker.complete()
		markers.clear()
		phase = "hall"
		_marker("hall", "FILE THE REFUND", HALL_POINT)
		_announce("CIVIC STATION", "Andrew: Civic Hall is just south of you. Bring the envelope, the timetable and the paw print to the clerk.")

func objective_text() -> String:
	match phase:
		"scene": return "Watch the scene • Enter / Space / E to skip"
		"photos": return "Exhibits: rider %d/1 • toast %d/1 • sign %d/1" % [int(photos.bounce), int(photos.toast), int(photos.sign)]
		"viewfinder": return "Camera: frame the subject • E / Space to snap • Esc to leave"
		"deliver": return "Bring the photos to Chau and choose their audience"
		"refuge", "handoff": return "Marigold's envelope • press E when her trunk dips"
		"tail": return "Follow the courier to Trash Summit • %dm" % int(game.car.global_position.distance_to(van.global_position)) if is_instance_valid(van) else "Follow the courier"
		"ledger": return "Take the ledger from the courier's van"
		"deliver_studio": return "Deliver the ledger to Raincheck TV"
		"approach": return "Choose a route with Andrew"
		"paw": return "Get the payee's paw print in Marymoor"
		"train": return "Ride the One-Line from Sunset to Civic Station"
		"hall": return "File the refund at Civic Hall"
		"fans", "hearing_bus": return "Hold the brake in each gold bus-stop ring"
		"mix_ready": return "On foot: use Zeke's mixing desk"
		"mix": return "Open the named microphone before the cue ends"
		"launch": return "Ride the escalator and step off at the top"
		"riding": return "Step off at the top and land on the pastry"
	return ""

func prompt() -> String:
	if is_instance_valid(scene) and scene.active:
		return "STORY SCENE  •  Enter / Space / E to skip"
	if camera_mode.active or mixer.active:
		return ""
	match phase:
		"photos":
			if not _near_vantage().is_empty():
				return "[E] Raise the camera"
		"handoff": return "[E] Take the envelope when Marigold dips her trunk"
		"refuge": return "Meet Marigold at the refuge fence"
		"tail": return "Follow the purple van — don't ram it"
		"ledger": return "[E] Take the ledger from the van"
		"deliver_studio": return "[E] Hand the ledger to Raincheck TV"
		"paw": return "[E] Ask the raccoon for a paw print"
		"train": return "Board the One-Line at Sunset Station"
		"hall": return "[E] File the refund at Civic Hall"
		"mix_ready": return "[E] Use Zeke's mixing desk"
		"launch": return "[E] Start the public demonstration"
		"riding": return "Step off at the top. Aim for the pastry."
	return ""

func targets() -> Array[Vector3]:
	var result: Array[Vector3] = []
	for marker in markers:
		if is_instance_valid(marker) and not marker.done:
			result.append(marker.global_position)
	if phase == "tail" and is_instance_valid(van):
		result.append(van.global_position)
	return result

func hint() -> String:
	if not ending.is_empty():
		return "The Department of Going Up is complete. Raincheck TV has the correction. Hansel is muttering about weather subscriptions—watch the Drizzle Pavilion for the next episode."
	if completed_jobs.has(8):
		return "Zeke at The Cache Bar needs a driver for the hearing: Live From Floor 404."
	if completed_jobs.has(7):
		return "David at the lake pier has the next job: Paper Trail. Bring your patience for elephants and paperwork."
	return "New episode! Talk to Chau at Caffeine Cascade: The Department of Going Up, starting with Exhibit A."

func decorate(person_name: String, content: Dictionary) -> void:
	match person_name:
		"Chau":
			if active_job == 7 and phase == "deliver":
				content.text = "Colin! These are wonderful. Who gets the evidence? Raincheck TV can run a public correction, or Andrew can invoke the refund clause in a public demonstration."
				content.options.push_front({"text": "Hand them to Andrew for a public demonstration", "action": "evidence", "value": "andrew"})
				content.options.push_front({"text": "Send them to Raincheck TV", "action": "evidence", "value": "studio"})
			elif completed_jobs.has(7):
				content.text = "The photos are perfect. Look at the rider. Look at the floor. Well, not the floor."
			else:
				content.text = "Hansel's billing Colin for a floor. My sketch club needs evidence: a rider mid-bounce, the lens toasting the tower, and his sign with a rider behind it."
			if game.missions.active_id < 0 and phase != "deliver":
				content.options.push_front({"text": "Replay Exhibit A" if completed_jobs.has(7) else "Help document the missing floor", "action": "episode_start", "value": 7})
		"David":
			if completed_jobs.has(8):
				content.text = "Marigold says hello. She's still very professional about envelopes."
			elif completed_jobs.has(7):
				content.text = "Colin! I found something at the refuge. It has Hansel's signature and more hay on it than I expected."
			if completed_jobs.has(7) and game.missions.active_id < 0:
				content.options.push_front({"text": "Replay Paper Trail" if completed_jobs.has(8) else "Trace the refund papers — Paper Trail", "action": "episode_start", "value": 8})
			else:
				content.options.append({"text": "Any good stones today?", "action": "chat", "response": "The flat ones. The paperwork is less reliable. Ask Chau at Caffeine Cascade for the first part of the story."})
		"Zeke":
			if completed_jobs.has(9):
				content.text = "The hearing was my quietest broadcast yet. John only hiccuped on two channels."
			elif completed_jobs.has(8):
				content.text = "The hearing's tonight. I need a driver, a mixer, and somebody who can tell a floor from a doughnut."
			if completed_jobs.has(8) and game.missions.active_id < 0:
				content.options.push_front({"text": "Replay Live From Floor 404" if completed_jobs.has(9) else "Get the hearing on air — Live From Floor 404", "action": "episode_start", "value": 9})
			else:
				content.options.push_front({"text": "What's this about a hearing?", "action": "chat", "response": "Hansel's billing people for floors again. Talk to Chau at Caffeine Cascade. When the paperwork's settled, I'll need you on the mixing desk."})
		"Andrew":
			if completed_jobs.has(9):
				content.text = "As an independent auditor, I approved the whole refund. Even the raccoon's." if game.missions.completed[6] else "I filed the refunds and my resignation. Hansel has hired a raccoon as a consultant. It's going well."
			elif completed_jobs.has(7) and not completed_jobs.has(8):
				content.text = "The refund clause is real, Colin. One claimant got paid: a raccoon. David is watching the envelope at Willow Refuge."
			content.options.push_front({"text": "Tell me about the refund clause", "action": "chat", "response": "Clause twelve: anybody who never reached the next floor gets a full refund. The raccoon reached a doughnut, which counts as an amenity, not a floor."})
		"Hansel":
			if completed_jobs.has(9):
				content.text = "The Department of Going Up is temporarily a Department of Refunds. My next venture is weather. Very reliable, weather."
			elif active_job >= 7 or completed_jobs.has(7):
				content.text = "Every floor is a revenue opportunity. Especially the ones we didn't build."
			content.options.append({"text": "Explain the Department of Going Up", "action": "chat", "response": "It's a premium vertical experience. The building is aspirational. The escalator is concrete. The pastry is municipal grade."})
		"Chaitanya":
			if active_job == 7:
				content.text = "I'll ring my bell when a rider reaches the top. Listen for the ding, then catch them mid-bounce!"
			elif completed_jobs.has(7):
				content.text = "I sold Hansel a bicycle bell. He wants the ringtone itemized by floor."
		"Lin":
			if completed_jobs.has(8):
				content.text = "The fans are ready to cheer for a refund. We rehearsed the wave and everything."
		"Theo":
			if completed_jobs.has(9):
				content.text = "The hearing playlist is entirely jingles now. Andrew requested a drum solo for the refund clause."
		"Jaimin":
			if completed_jobs.has(9):
				content.text = "Did you see the bulletin at the mart? The raccoon got a refund and a job. Best coffee break news all week."

func choose_evidence(kind: String) -> void:
	route = kind
	game.dialogue.close()
	_complete_current(8)

func _announce(title: String, text: String) -> void:
	game.missions.announcement.emit(title, text)

func _cleanup_job() -> void:
	if camera_mode and camera_mode.active:
		camera_mode.close()
	if mixer and mixer.active:
		mixer._restore()
	for marker in markers:
		if is_instance_valid(marker):
			marker.queue_free()
	markers.clear()
	_restore_staged()
	if is_instance_valid(envelope):
		envelope.queue_free()
		envelope = null
	if elephant:
		elephant.origin = elephant_origin
		elephant.radius = elephant_radius
		elephant = null
	if is_instance_valid(van):
		van.queue_free()
		van = null
	_restore_vehicle()
	if is_instance_valid(scene) and scene.active:
		scene.finish_scene()
	scene = null

func _build_aftermath() -> void:
	fee_sign = Node3D.new()
	fee_sign.position = Vector3(-79, 0, -205)
	add_child(fee_sign)
	Toon.box(fee_sign, Vector3(0.35, 2.9, 5.8), Vector3(0, 8.0, 0), Color("27243e"))
	Toon.cylinder(fee_sign, 0.13, 8.0, Vector3(0, 4.0, -2.2), Color("586875"))
	Toon.cylinder(fee_sign, 0.13, 8.0, Vector3(0, 4.0, 2.2), Color("586875"))
	fee_label = Toon.label(fee_sign, "", Vector3(-0.23, 8.0, 0), 39, Color("ffda64"))
	fee_label.rotation.y = -PI / 2
	fee_label.pixel_size = 0.009
	fee_sign.rotation.y = -0.35
	var board := Node3D.new()
	board.position = Vector3(-28, 0, -16)
	add_child(board)
	Toon.box(board, Vector3(2.6, 1.7, 0.22), Vector3(0, 1.9, 0), Color("315a75"))
	Toon.cylinder(board, 0.09, 1.8, Vector3(0, 0.9, 0), Color("586875"))
	bulletin = Toon.label(board, "POCKET GUIDE\nCIVIC EXPERIMENTS • PAGE 3", Vector3(0, 1.9, 0.14), 28, Color("fff0b5"))
	bulletin.pixel_size = 0.007
	headline = game.world.sights.studio_headline
	director_coon = game.world.raccoon.duplicate() as Node3D
	add_child(director_coon)
	director_coon.position = Vector3(-73, 0.0, -153)
	Toon.box(director_coon, Vector3(0.28, 0.34, 0.08), Vector3(0, 0.65, -0.48), Color("ffda64"))
	director_tag = Toon.label(director_coon, "DIRECTOR", Vector3(0, 2.25, 0), 32, Color("ffda64"))
	director_tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	director_tag.pixel_size = 0.008

func apply_aftermath() -> void:
	fee_sign.visible = active_job >= 7 or not ending.is_empty()
	if ending == "broadcast":
		fee_label.text = "DEPARTMENT OF GOING UP\nCLOSED FOR CORRECTION\nREFUNDS AT RAINCHECK TV"
		director_tag.text = "DIRECTOR OF REFUNDS"
		headline.text = "CORRECTION: NEXT FLOOR NOT FOUND"
		bulletin.text = "RAINCHECK TV\nNEXT FLOOR NOT FOUND\nREFUNDS ON AIR"
	elif ending == "demonstration":
		fee_label.text = "DEPARTMENT OF GOING UP\nFLOOR 404: STILL MISSING\nFREE BOUNCE WITH REFUND"
		director_tag.text = "DIRECTOR OF GOING UP"
		headline.text = "PUBLIC DEMO: FLOOR 404 STILL MISSING"
		bulletin.text = "PUBLIC DEMO\nFLOOR 404 CONFIRMED MISSING\nRACCOON PROMOTED"
	else:
		director_tag.text = "DIRECTOR"
		headline.text = "TODAY: 100% WEATHER"
		bulletin.text = "POCKET GUIDE\nCIVIC EXPERIMENTS • PAGE 3"
	director_coon.visible = not ending.is_empty()

func serialize() -> Dictionary:
	return {"completed": completed_jobs.duplicate(), "route": route, "approach": approach, "ending": ending}

func restore(data: Dictionary) -> void:
	completed_jobs = data.get("completed", [])
	route = data.get("route", "")
	approach = data.get("approach", "")
	ending = data.get("ending", "")
	apply_aftermath()
