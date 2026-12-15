class_name MissionManager
extends Node

signal changed
signal announcement(title: String, detail: String)
signal completed_mission(mission_id: int, reward: int)
signal public_nuisance(amount: float)

const MISSIONS := [
	{"title": "BYTE-SIZED BREAKFAST", "giver": "Eirini", "duration": 115.0, "reward": 5, "intro": "The campus stand-up needs fuel! Collect four breakfast boxes, then deliver them to Infinite Loop before the meeting."},
	{"title": "DETENTION DASH", "giver": "Omotola", "duration": 78.0, "reward": 7, "intro": "The raccoons scattered the science project across town! Hit the glowing gates in order before the morning bell."},
	{"title": "CACHE CRASH", "giver": "Zeke", "duration": 72.0, "reward": 9, "intro": "The Cache Bar Wi-Fi has achieved sentience and left. Fetch the backup router from school and bring it here!"},
	{"title": "OVERLAKE OVERDRIVE", "giver": "STADIUM", "duration": 100.0, "reward": 12, "intro": "Seven raccoon cards unlocked the bonus race! Beat Camilo's rally rival around Overlake. Follow the gold gates and don't let the rival finish first."},
	{"title": "MALWARE MALLFUNCTION", "giver": "Andrew", "duration": 95.0, "reward": 10, "intro": "Andrew has Hansel in a budget meeting! Bump all six ad kiosks around Overlake with your car before the boss gets back."},
	{"title": "FARE GAME", "giver": "Theo", "duration": 145.0, "reward": 12, "intro": "Andrew found a loophole! Run the school bus for free before Hansel starts charging by the stop. Hold the brake inside each gold ring."},
	{"title": "MOON WITH A VIEW", "giver": "Andrew", "duration": 185.0, "reward": 15, "intro": "Hansel wants his face on the moon. Andrew slipped you the controls. Visit all three dishes in any order, then cancel the broadcast on foot at the stadium."},
	{"title": "EXHIBIT A", "giver": "Chau", "duration": 360.0, "reward": 8, "intro": "Chau needs proof of the missing floor. Photograph a rider mid-bounce, the lens toasting the tower, and Hansel's sign with a rider behind it."},
	{"title": "PAPER TRAIL", "giver": "David", "duration": 360.0, "reward": 12, "intro": "A raccoon received the only refund. Follow the paperwork from Marigold's enclosure to a public hearing."},
	{"title": "LIVE FROM FLOOR 404", "giver": "Zeke", "duration": 420.0, "reward": 20, "intro": "The hearing needs a driver and a mixer. Take Theo's loaner bus, then put the hearing on air or demonstrate the next floor in public."}
]

const BUS_STOPS := [
	["RIDGE SCHOOL", Vector3(-24,0.2,57.6)], ["CACHE BAR", Vector3(35,0.2,7.6)],
	["LAKE PIER", Vector3(87.6,0.2,26)], ["CLOUD NINE MALL", Vector3(163,0.2,42.4)]
]
const DISHES := [Vector3(130,0.2,83), Vector3(80,0.2,-44), Vector3(0,0.2,42)]

var active_id := -1
var stage := 0
var step := 0
var collected_count := 0
var time_left := 0.0
var completed: Array = []
var objectives: Array[MissionObjective] = []
var rival: TrafficCar
var moon_ad: Node3D
var episode: GoingUpEpisode
var timer_hold := false
var checkpoint_route: Array[Vector3] = [
	Vector3(-65, 0.2, 50), Vector3(-18, 0.2, 50), Vector3(0, 0.2, 28),
	Vector3(0, 0.2, 0), Vector3(-45, 0.2, 0), Vector3(-80, 0.2, 30),
	Vector3(-65, 0.2, 50)
]
var bonus_route: Array[Vector3] = [
	Vector3(136, 0.2, 50), Vector3(181, 0.2, 50), Vector3(204, 0.2, 80),
	Vector3(204, 0.2, 130), Vector3(174, 0.2, 144), Vector3(132, 0.2, 130),
	Vector3(132, 0.2, 87), Vector3(180, 0.2, 87), Vector3(204, 0.2, 50),
	Vector3(136, 0.2, 50)
]
var spam_positions: Array[Vector3] = [
	Vector3(148, 0.2, 43), Vector3(164, 0.2, 43), Vector3(182, 0.2, 43),
	Vector3(140, 0.2, 76), Vector3(196, 0.2, 97), Vector3(160, 0.2, 130)
]

func _init() -> void:
	completed.resize(MISSIONS.size())
	completed.fill(false)

func setup_episode(game: Node) -> void:
	episode = GoingUpEpisode.new()
	episode.setup(game)
	add_child(episode)

func can_start(id: int) -> bool:
	if id >= 7:
		return is_instance_valid(episode) and episode.can_start(id)
	return active_id == -1 and id >= 0 and id < MISSIONS.size() and (id < 5 or completed[id-1])

func _process(delta: float) -> void:
	if active_id < 0 or timer_hold:
		return
	time_left -= delta
	if time_left <= 0.0:
		if active_id >= 7 and is_instance_valid(episode):
			episode._fail("Time's up! Talk to the mission giver to try again.")
			return
		var title: String = MISSIONS[active_id].title
		clear_objectives()
		active_id = -1
		announcement.emit("TIME'S UP!", title + " can be retried from its conversation or start point.")
		changed.emit()
	else:
		changed.emit()

func start_mission(mission_id: int) -> void:
	if not can_start(mission_id):
		return
	clear_objectives()
	active_id = mission_id
	stage = 0
	step = 0
	collected_count = 0
	time_left = MISSIONS[mission_id].duration
	announcement.emit(MISSIONS[mission_id].title, MISSIONS[mission_id].intro)
	match mission_id:
		0:
			for pos in [Vector3(-49, 0.2, -5), Vector3(-7, 0.2, 0), Vector3(79, 0.2, -45), Vector3(-78, 0.2, 43)]:
				_spawn("collect", pos, "BREAKFAST BOX")
		1:
			_spawn("checkpoint", checkpoint_route[0], "GATE 1 / 7")
		2:
			_spawn("collect", Vector3(-35, 0.2, 66), "BACKUP ROUTER")
		3:
			_spawn("checkpoint", bonus_route[0], "RACE GATE 1 / 10")
			_start_rival()
		4:
			for pos in spam_positions:
				_spawn("spam", pos, "POP-UP KIOSK")
		5:
			_spawn("stop", BUS_STOPS[0][1], BUS_STOPS[0][0])
		6:
			_project_moon_ad()
			for pos in DISHES:
				_spawn("dish", pos, "REDIRECT DISH")
	if mission_id >= 7:
		episode.begin(mission_id)
	changed.emit()

func _project_moon_ad() -> void:
	moon_ad = Node3D.new()
	add_child(moon_ad)
	moon_ad.position = Vector3(168, 29, 119)
	var moon := Toon.sphere(moon_ad, 10, Vector3.ZERO, Color("fff0ad"))
	moon.material_override = Toon.material(Color("fff0ad"), true)
	moon.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for crater in [Vector3(6,4,-6),Vector3(7,-3,-6),Vector3(-6,-5,-5),Vector3(-5,5,-6)]:
		Toon.sphere(moon_ad, 1.8, crater, Color("eec26d"))
	# Reuse Hansel's own face, including any future profile edits.
	var billboard := CartoonCharacter.new()
	billboard.configure(CastData.by_name("Hansel"), false)
	var face := billboard.head_root
	billboard.remove_child(face)
	billboard.free()
	moon_ad.add_child(face)
	face.scale *= 7.8
	face.position = Vector3(0,-2.17*face.scale.y,-9.5)
	var slogan := Toon.label(moon_ad, "HANSEL • NOW IN ORBIT", Vector3(0,-7,-10), 122, Color("ffdd5e"))
	slogan.rotation.y = PI
	slogan.outline_size = 32

func _spawn(kind: String, pos: Vector3, caption: String) -> void:
	var objective := MissionObjective.new()
	objective.mission_id = active_id
	objective.kind = kind
	objective.order = objectives.size()
	objective.caption = caption
	objective.position = pos
	add_child(objective)
	# A completed objective may create another Area3D. Wait until the physics
	# server has finished delivering overlap callbacks before changing shapes.
	objective.entered.connect(_on_objective_entered, CONNECT_DEFERRED)
	objectives.append(objective)

func _start_rival() -> void:
	if not is_instance_valid(rival):
		rival = TrafficCar.new()
		rival.name = "OverlakeRival"
		rival.loop_route = false
		rival.cruise_speed = 10.5
		add_child(rival)
		rival.set_color(Color("8c68b5"))
		rival.finished.connect(_on_rival_finished)
	rival.route = bonus_route
	rival.position = bonus_route[0] + Vector3(3, 0, 0)
	rival.route_index = 1
	rival.active = true
	rival.collision_layer = 4
	rival.collision_mask = 1 | 2 | 4
	rival.show()

func _on_rival_finished() -> void:
	if active_id != 3:
		return
	clear_objectives()
	active_id = -1
	announcement.emit("RIVAL WINS THIS ONE", "The bonus race is ready for an instant rematch at Overlake Overdrive.")
	changed.emit()

func _on_objective_entered(objective: MissionObjective, body: Node3D) -> void:
	if active_id < 0 or not is_instance_valid(objective) or objective.consumed or not objectives.has(objective):
		return
	if active_id >= 7:
		episode.on_objective(objective, body)
		changed.emit()
		return
	match active_id:
		0:
			if stage == 0 and objective.kind == "collect":
				objective.consume()
				objectives.erase(objective)
				collected_count += 1
				if collected_count >= 4:
					stage = 1
					_spawn("deliver", Vector3(40, 0.2, -62), "INFINITE LOOP DELIVERY")
					announcement.emit("BREAKFAST SECURED", "Deliver all four boxes to Infinite Loop at the north end of town!")
			elif stage == 1 and objective.kind == "deliver":
				objective.consume()
				finish_mission()
		1, 3:
			if objective.kind == "checkpoint":
				objective.consume()
				objectives.erase(objective)
				step += 1
				var route := bonus_route if active_id == 3 else checkpoint_route
				if step >= route.size():
					finish_mission()
				else:
					_spawn("checkpoint", route[step], "GATE %d / %d" % [step + 1, route.size()])
		2:
			if stage == 0 and objective.kind == "collect":
				objective.consume()
				objectives.erase(objective)
				stage = 1
				_spawn("deliver", Vector3(40, 0.2, 9), "RETURN TO THE CACHE BAR")
				announcement.emit("ROUTER ACQUIRED", "Bring it back to The Cache Bar. Please do not turn it off and on again.")
			elif stage == 1 and objective.kind == "deliver":
				objective.consume()
				finish_mission()
		4:
			if objective.kind == "spam":
				objective.consume()
				objectives.erase(objective)
				collected_count += 1
				public_nuisance.emit(8.0)
				_play_pop()
				if collected_count >= spam_positions.size():
					finish_mission()
		5:
			if not body is ArcadeCar or body.model != "bus" or objective.dwell < MissionObjective.STOP_TIME:
				return
			objective.consume()
			objectives.erase(objective)
			step += 1
			if step == BUS_STOPS.size():
				finish_mission()
			else:
				_spawn("stop", BUS_STOPS[step][1], BUS_STOPS[step][0])
				var calls := ["", "Theo: First stop free! Next up, Zeke's root beer delivery.", "Hansel: That was a PREMIUM stop. Andrew, invoice the wheels!", "Andrew: Oops. I entered zero wheels. Meet me at Cloud Nine Mall!"]
				announcement.emit("NEXT: " + BUS_STOPS[step][0], calls[step])
		6:
			if stage == 0 and objective.kind == "dish":
				objective.consume()
				objectives.erase(objective)
				collected_count += 1
				if objectives.is_empty():
					stage = 1
					_spawn("console", Vector3(168,0.2,96), "ON FOOT • CANCEL BROADCAST")
					announcement.emit("ANDREW: NOW!", "Park by Overlake Overdrive. Step into the green ring on foot. Hansel thinks I'm fetching a longer extension cord.")
				else:
					moon_ad.rotation.z += 0.32
					announcement.emit("DISH REDIRECTED", "Hansel: Why is my left eyebrow broadcasting to a toaster?" if collected_count == 1 else "Andrew: One more. I'm done selling the sky.")
			elif stage == 1 and objective.kind == "console" and body is ToonPlayer:
				objective.consume()
				finish_mission()
	changed.emit()

func _play_pop() -> void:
	announcement.emit("POP-UP CLOSED", "%d of %d rogue kiosks cleared" % [collected_count, spam_positions.size()])

func finish_mission() -> void:
	var finished_id := active_id
	var reward: int = MISSIONS[active_id].reward
	completed[active_id] = true
	clear_objectives()
	active_id = -1
	var epilogues := {
		4: "Andrew: Hansel's charging for the school bus next! Find Theo outside Ridge School.",
		5: "The free bus is yours! Andrew needs you at Cloud Nine Mall. Bring a telescope.",
		6: "Andrew: The moon is ad-free! I handed in my notice. Hansel sent me a survey."
	}
	announcement.emit("MISSION COMPLETE!  +%d CUPS" % reward, epilogues.get(finished_id, MISSIONS[finished_id].title))
	completed_mission.emit(finished_id, reward)
	changed.emit()

func finish_episode(id: int, reward: int) -> void:
	if id < 7:
		return
	completed[id] = true
	clear_objectives()
	active_id = -1
	var epilogues := {
		7: "Chau has the evidence. David at the lake pier knows where the only refund went.",
		8: "The paperwork is ready. Zeke at The Cache Bar needs a driver for the public hearing.",
		9: "The Department of Going Up is complete. Read the mart bulletin and watch the raccoon's new appointment. Hansel's next scheme involves the weather."
	}
	announcement.emit("EPISODE JOB COMPLETE  +%d CUPS" % reward, epilogues.get(id, MissionManager.MISSIONS[id].title))
	completed_mission.emit(id, reward)
	changed.emit()

func clear_objectives() -> void:
	if is_instance_valid(moon_ad):
		moon_ad.hide()
		moon_ad.queue_free()
		moon_ad = null
	for objective in objectives:
		if is_instance_valid(objective):
			objective.queue_free()
	objectives.clear()
	if is_instance_valid(rival):
		rival.active = false
		rival.collision_layer = 0
		rival.collision_mask = 0
		rival.hide()

func current_objective() -> String:
	if active_id >= 7:
		return episode.objective_text()
	if active_id < 0:
		if is_instance_valid(episode) and episode.completed_jobs.size() > 0:
			return episode.hint()
		if completed[5] and not completed[6]:
			return "Moon With a View • Andrew at Cloud Nine Mall"
		if completed[4] and not completed[5]:
			return "Fare Game • Theo at Ridge School"
		return "Explore Redmond & Overlake • Talk to the team"
	match active_id:
		0:
			return "Collect breakfast boxes (%d / 4)" % collected_count if stage == 0 else "Deliver breakfast to Infinite Loop"
		1:
			return "Drive through gate %d of %d" % [step + 1, checkpoint_route.size()]
		2:
			return "Collect the router at Redmond Ridge School" if stage == 0 else "Return the router to The Cache Bar"
		3:
			return "Beat the rival • Gate %d of %d" % [step + 1, bonus_route.size()]
		4:
			return "Bump rogue kiosks (%d / %d)" % [collected_count, spam_positions.size()]
		5:
			return "Bus stop %d/4 • %s • Brake to stop" % [step+1, BUS_STOPS[step][0]]
		6:
			return "Redirect dishes (%d / 3)" % collected_count if stage == 0 else "On foot: cancel at Overlake stadium"
	return ""

func target_positions() -> Array[Vector3]:
	var result: Array[Vector3] = []
	for objective in objectives:
		if is_instance_valid(objective) and not objective.consumed:
			result.append(objective.global_position)
	if is_instance_valid(episode):
		result.append_array(episode.targets())
	return result
