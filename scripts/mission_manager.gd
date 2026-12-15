class_name MissionManager
extends Node

signal changed
signal announcement(title: String, detail: String)
signal completed_mission(mission_id: int, reward: int)

const MISSIONS := [
	{"title": "BYTE-SIZED BREAKFAST", "giver": "Eirini", "duration": 115.0, "reward": 5, "intro": "The campus stand-up needs fuel! Collect four breakfast boxes, then deliver them to Infinite Loop before the meeting."},
	{"title": "DETENTION DASH", "giver": "Omotola", "duration": 78.0, "reward": 7, "intro": "The raccoons scattered the science project across town! Hit the glowing gates in order before the morning bell."},
	{"title": "CACHE CRASH", "giver": "Zeke", "duration": 72.0, "reward": 9, "intro": "The Cache Bar Wi-Fi has achieved sentience and left. Fetch the backup router from school and bring it here!"}
]

var active_id := -1
var stage := 0
var step := 0
var collected_count := 0
var time_left := 0.0
var completed: Array = [false, false, false]
var objectives: Array[MissionObjective] = []
var checkpoint_route := [
	Vector3(-65, 0.2, 50), Vector3(-18, 0.2, 50), Vector3(0, 0.2, 28),
	Vector3(0, 0.2, 0), Vector3(-45, 0.2, 0), Vector3(-80, 0.2, 30),
	Vector3(-65, 0.2, 50)
]

func _process(delta: float) -> void:
	if active_id < 0:
		return
	time_left -= delta
	if time_left <= 0.0:
		var title: String = MISSIONS[active_id].title
		clear_objectives()
		active_id = -1
		announcement.emit("TIME'S UP!", title + " can be retried by talking to the mission giver.")
		changed.emit()
	else:
		changed.emit()

func interact(person_name: String) -> void:
	if active_id >= 0:
		announcement.emit("MISSION IN PROGRESS", current_objective())
		return
	for i in range(MISSIONS.size()):
		if MISSIONS[i].giver == person_name:
			start_mission(i)
			return
	var lines := {
		"Adhiraj": "The Infinite Loop is a very efficient route. Eventually.",
		"Adrien": "Marymoor Meadows: excellent views, suspiciously athletic raccoons.",
		"Andrew": "I tested your car. The horn works. Extensively.",
		"Axel": "Byte Size Mart sells burritos in three states: cold, hot, and regret.",
		"Camilo": "Try the campus shortcut. Legal? Probably. Fun? Definitely.",
		"Elsy": "School project rule one: never trust a raccoon with glitter.",
		"Eric": "The Cache Bar's password is still 'password'. Don't tell the router.",
		"Jaimin": "Coffee cups are collectibles. Hydration is a side effect.",
		"Tola": "Redmond drivers indicate with remarkable confidence. Accuracy varies."
	}
	announcement.emit(person_name.to_upper(), lines.get(person_name, "Beautiful day in Redmond!"))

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
		1:
			if objective.kind == "checkpoint":
				objective.consume()
				objectives.erase(objective)
				step += 1
				if step >= checkpoint_route.size():
					finish_mission()
				else:
					_spawn("checkpoint", checkpoint_route[step], "GATE %d / 7" % (step + 1))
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
	changed.emit()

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

func current_objective() -> String:
	if active_id < 0:
		return "Explore Redmond • Talk to Eirini, Omotola or Zeke"
	match active_id:
		0:
			return "Collect breakfast boxes (%d / 4)" % collected_count if stage == 0 else "Deliver breakfast to Infinite Loop"
		1:
			return "Drive through gate %d of %d" % [step + 1, checkpoint_route.size()]
		2:
			return "Collect the router at Redmond Ridge School" if stage == 0 else "Return the router to The Cache Bar"
	return ""

func target_positions() -> Array[Vector3]:
	var result: Array[Vector3] = []
	for objective in objectives:
		if is_instance_valid(objective) and not objective.consumed:
			result.append(objective.global_position)
	return result
