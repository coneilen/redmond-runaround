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
	{"title": "MALWARE MALLFUNCTION", "giver": "Andrew", "duration": 95.0, "reward": 10, "intro": "Rogue pop-up kiosks are flooding Cloud Nine Mall with ads! Bump all six with your car before the mall's bandwidth gives up."}
]

var active_id := -1
var stage := 0
var step := 0
var collected_count := 0
var time_left := 0.0
var completed: Array = [false, false, false, false, false]
var objectives: Array[MissionObjective] = []
var rival: TrafficCar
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

func _process(delta: float) -> void:
	if active_id < 0:
		return
	time_left -= delta
	if time_left <= 0.0:
		var title: String = MISSIONS[active_id].title
		clear_objectives()
		active_id = -1
		announcement.emit("TIME'S UP!", title + " can be retried from its conversation or start point.")
		changed.emit()
	else:
		changed.emit()

func start_mission(mission_id: int) -> void:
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
	changed.emit()

func _spawn(kind: String, pos: Vector3, caption: String) -> void:
	var objective := MissionObjective.new()
	objective.mission_id = active_id
	objective.kind = kind
	objective.order = objectives.size()
	objective.caption = caption
	objective.position = pos
	add_child(objective)
	objective.entered.connect(_on_objective_entered)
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
	rival.show()

func _on_rival_finished() -> void:
	if active_id != 3:
		return
	clear_objectives()
	active_id = -1
	announcement.emit("RIVAL WINS THIS ONE", "The bonus race is ready for an instant rematch at Overlake Overdrive.")
	changed.emit()

func _on_objective_entered(objective: MissionObjective, _body: Node3D) -> void:
	if active_id < 0 or objective.mission_id != active_id or not is_instance_valid(objective):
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
	changed.emit()

func _play_pop() -> void:
	announcement.emit("POP-UP CLOSED", "%d of %d rogue kiosks cleared" % [collected_count, spam_positions.size()])

func finish_mission() -> void:
	var finished_id := active_id
	var reward: int = MISSIONS[active_id].reward
	completed[active_id] = true
	clear_objectives()
	active_id = -1
	announcement.emit("MISSION COMPLETE!", MISSIONS[finished_id].title + "  •  +%d coffee cups" % reward)
	completed_mission.emit(finished_id, reward)
	changed.emit()

func clear_objectives() -> void:
	for objective in objectives:
		if is_instance_valid(objective):
			objective.queue_free()
	objectives.clear()
	if is_instance_valid(rival):
		rival.active = false
		rival.hide()

func current_objective() -> String:
	if active_id < 0:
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
	return ""

func target_positions() -> Array[Vector3]:
	var result: Array[Vector3] = []
	for objective in objectives:
		if is_instance_valid(objective) and not objective.consumed:
			result.append(objective.global_position)
	return result
