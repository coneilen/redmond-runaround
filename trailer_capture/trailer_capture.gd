# Trailer Capture Script (Deterministic 60 FPS, Real Gameplay & Characters)
# Usage: godot --path . --write-movie build/raw/<shot>.avi --fixed-fps 60 --script res://trailer_capture/trailer_capture.gd -- --shot=<name>

extends SceneTree

var shot_name: String = ""
var _game: Node3D = null
var _camera: Camera3D = null
var _frame: int = 0
var _total_frames: int = 248
var _montage_stage: int = -1

const SHOT_FRAMES := {
	"01_cold_open": 248,          # 4.13s (Beats 0..12)
	"02_world_intro": 497,        # 8.28s (Beats 12..36)
	"03_character_rollcall": 745, # 12.42s (Beats 36..72)
	"04_gameplay_montage": 745,   # 12.42s (Beats 72..108)
	"05_title_and_stinger": 413,  # 6.88s (Beats 108..128) -> total 44.13s
}

func _initialize() -> void:
	call_deferred("_setup")

func _setup() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--shot="):
			shot_name = arg.split("=")[1]
	if not SHOT_FRAMES.has(shot_name):
		printerr("Unknown --shot=%s. Valid: %s" % [shot_name, str(SHOT_FRAMES.keys())])
		quit()
		return
	_total_frames = SHOT_FRAMES[shot_name]

	_game = load("res://scenes/main.tscn").instantiate()
	_game.intro_enabled = false
	_game.save_path = "user://trailer_progress.cfg"
	root.add_child(_game)

	# Keep game clean & HUD-free; mute background music so intro_theme.wav leads cleanly
	_game.started = true
	if is_instance_valid(_game.music_player):
		_game.music_player.stop()
		_game.music_player.volume_db = -80.0
	for node in _game.get_children():
		if node is CanvasLayer or node.name in ["GameHUD", "DialogueBox", "TownMinimap"]:
			if node.has_method("hide"):
				node.hide()
	if _game.hud and _game.hud.root:
		_game.hud.root.hide()

	_camera = Camera3D.new()
	_camera.name = "TrailerCamera"
	_camera.near = 0.12
	_camera.far = 500.0
	_camera.fov = 60.0
	_game.add_child(_camera)
	_camera.make_current()

	_prepare_shot()
	_update_shot(0.0)

func _release_inputs() -> void:
	for act in ["accelerate", "reverse", "steer_left", "steer_right", "handbrake", "move_forward", "move_back", "move_left", "move_right", "sprint", "jump"]:
		if Input.is_action_pressed(act):
			Input.action_release(act)

func _prepare_shot() -> void:
	_release_inputs()
	_game.chase_camera.yaw = 0.0
	match shot_name:
		"01_cold_open":
			# Red Comet peels out (-X) past Byte Size Mart while Colin sprints after it!
			_game.player.set_active(true)
			_game.player.controls_enabled = true
			_game.player.reset_to(Vector3(-36.0, 0.3, -3.5))
			_game.player.avatar.rotation.y = PI * 0.5
			_game.car.controls_enabled = true
			_game.car.reset_car(Vector3(-44.0, 0.9, -3.5))
			_game.car.rotation = Vector3(0.0, PI * 0.5, 0.0)
			Input.action_press("accelerate")
			Input.action_press("move_left")
			Input.action_press("sprint")

		"02_world_intro":
			_game.player.controls_enabled = false
			_game.car.controls_enabled = false

		"03_character_rollcall":
			_game.player.controls_enabled = false
			_game.car.controls_enabled = false
			_game.player.set_active(true)
			_game.player.reset_to(Vector3(-40.0, 0.3, -5.0))
			_game.player.avatar.rotation.y = PI
			_game.car.reset_car(Vector3(-35.0, 0.9, -6.5))
			_game.car.rotation = Vector3(0.0, PI - 0.35, 0.0)

		"04_gameplay_montage":
			_enter_montage_stage(0)

		"05_title_and_stinger":
			_game.player.controls_enabled = false
			_game.car.controls_enabled = false

func _enter_montage_stage(stage: int) -> void:
	if _montage_stage == stage:
		return
	_montage_stage = stage
	_release_inputs()
	if stage == 0:
		# Stage 0: Arcade Driving (Red Comet)
		_game.car.apply_vehicle("comet")
		_game.car.reset_car(Vector3(-30.0, 0.9, 0.0))
		_game.car.rotation = Vector3(0.0, -PI * 0.5, 0.0)
		_game._enter_car()
		_game.car.controls_enabled = true
		Input.action_press("accelerate")
	elif stage == 1:
		# Stage 1: Ridge School Bus run
		_game.car.apply_vehicle("bus")
		_game.car.reset_car(Vector3(-58.0, 1.1, 60.5))
		_game.car.rotation = Vector3(0.0, -PI * 0.5, 0.0)
		_game.car.controls_enabled = true
		Input.action_press("accelerate")
	elif stage == 2:
		# Stage 2: 30m Escalator / The Missing Floor
		_game.car.controls_enabled = false
	elif stage == 3:
		# Stage 3: Parking Enforcement chase on foot
		if _game.in_car:
			_game._exit_car()
		_game.player.set_active(true)
		_game.player.controls_enabled = true
		_game.player.reset_to(Vector3(76.0, 0.3, -152.0))
		_game.player.avatar.rotation.y = -PI * 0.5
		_game.ruckus.value = 100.0
		_game.ruckus.start_chase()
		Input.action_press("move_right")
		Input.action_press("sprint")

func _process(_delta: float) -> bool:
	_frame += 1
	var dt := 1.0 / 60.0
	var t := float(_frame) * dt

	# Keep hero NPCs alive and expressive
	for npc_name in ["Hansel", "Andrew", "Zeke", "Eirini", "John", "Chau"]:
		if _game.world.npcs.has(npc_name):
			var npc: CartoonCharacter = _game.world.npcs[npc_name]
			npc.speech_time = 2.0
			npc.animate(dt, 0.6)

	_update_shot(t)
	if _frame >= _total_frames:
		_release_inputs()
		_game.stop_audio()
		quit()
		return true
	return false

func _update_shot(t: float) -> void:
	if _camera == null:
		return
	match shot_name:
		"01_cold_open":
			if _frame == 70:
				Input.action_press("jump")
			elif _frame == 85:
				Input.action_release("jump")
			# Track Colin chasing his runaway Red Comet past Byte Size Mart
			var mid: Vector3 = _game.player.global_position.lerp(_game.car.global_position, 0.4) + Vector3(0.0, 1.4, 0.0)
			_camera.fov = 62.0
			_camera.global_position = _game.player.global_position + Vector3(4.5, 2.4, 7.0)
			_camera.look_at(mid, Vector3.UP)

		"02_world_intro":
			if t < 4.14:
				var p := t / 4.14
				_camera.fov = 68.0
				_camera.global_position = Vector3(-18.0, 14.0, 16.0).lerp(Vector3(-68.0, 11.0, 10.0), p)
				_camera.look_at(Vector3(-48.0, 3.0, -12.0), Vector3.UP)
			else:
				var p := clampf((t - 4.14) / 4.14, 0.0, 1.0)
				_camera.fov = 64.0
				_camera.global_position = Vector3(-42.0, 12.0, -132.0).lerp(Vector3(-96.0, 22.0, -184.0), p)
				_camera.look_at(Vector3(-68.0, 9.0, -162.0), Vector3.UP)

		"03_character_rollcall":
			var seg_dur := 12.4167 / 4.0
			var seg := mini(int(t / seg_dur), 3)
			var p := clampf(fmod(t, seg_dur) / seg_dur, 0.0, 1.0)
			var target_node: Node3D = _game.player
			var forward := Vector3(0, 0, 1)
			if seg == 0:
				target_node = _game.player
				_game.player.avatar.speech_time = 2.0
				_game.player.avatar.animate(1.0 / 60.0, 2.5)
				forward = -_game.player.avatar.global_transform.basis.z
			elif seg == 1:
				target_node = _game.world.npcs["Hansel"]
				forward = -target_node.global_transform.basis.z
			elif seg == 2:
				target_node = _game.world.npcs["Andrew"]
				forward = -target_node.global_transform.basis.z
			else:
				target_node = _game.world.npcs["Zeke"]
				forward = -target_node.global_transform.basis.z

			var center := target_node.global_position + Vector3(0.0, 1.35, 0.0)
			var angle := lerpf(-0.45, 0.45, p)
			var offset := forward.rotated(Vector3.UP, angle) * lerpf(4.9, 4.1, p) + Vector3(0.0, 0.7, 0.0)
			_camera.fov = 48.0
			_camera.global_position = center + offset
			_camera.look_at(center, Vector3.UP)

		"04_gameplay_montage":
			var seg_dur := 12.4167 / 4.0
			var seg := mini(int(t / seg_dur), 3)
			var p := clampf(fmod(t, seg_dur) / seg_dur, 0.0, 1.0)
			_enter_montage_stage(seg)
			if seg == 0:
				if _frame > 100 and _frame < 135:
					Input.action_press("steer_left")
				else:
					Input.action_release("steer_left")
				var car_xf: Transform3D = _game.car.global_transform
				var fwd: Vector3 = -car_xf.basis.z
				var right: Vector3 = car_xf.basis.x
				_camera.fov = 68.0
				_camera.global_position = car_xf.origin - fwd * 6.8 + right * 2.2 + Vector3(0, 2.3, 0)
				_camera.look_at(car_xf.origin + fwd * 3.0 + Vector3(0, 1.0, 0), Vector3.UP)
			elif seg == 1:
				var car_xf: Transform3D = _game.car.global_transform
				var fwd: Vector3 = -car_xf.basis.z
				var right: Vector3 = car_xf.basis.x
				_camera.fov = 64.0
				_camera.global_position = car_xf.origin + fwd * 8.5 + right * 4.5 + Vector3(0, 2.8, 0)
				_camera.look_at(car_xf.origin + Vector3(0, 1.5, 0), Vector3.UP)
			elif seg == 2:
				_camera.fov = 58.0
				_camera.global_position = Vector3(-92.0, 4.0, -192.0).lerp(Vector3(-82.0, 14.0, -165.0), p)
				_camera.look_at(Vector3(-73.0, 9.0, -153.0), Vector3.UP)
			else:
				if _frame % 75 == 20:
					Input.action_press("jump")
				elif _frame % 75 == 32:
					Input.action_release("jump")
				_camera.fov = 65.0
				_camera.global_position = _game.player.global_position + Vector3(-5.5, 2.6, 5.5)
				_camera.look_at(_game.player.global_position + Vector3(0, 1.3, 0), Vector3.UP)

		"05_title_and_stinger":
			if t < 3.78:
				var p := t / 3.78
				_camera.fov = 58.0
				_camera.global_position = Vector3(-48.0, 5.5, 4.0).lerp(Vector3(-48.0, 15.0, 28.0), p)
				_camera.look_at(Vector3(-48.0, 3.5, -12.0), Vector3.UP)
			else:
				# Stinger: Hansel gets buzzed outside Cloud Nine Mall as the Red Comet rockets past!
				if _frame == 227:
					_game.car.apply_vehicle("comet")
					_game.car.reset_car(Vector3(148.0, 0.9, 39.5))
					_game.car.rotation = Vector3(0.0, -PI * 0.5, 0.0)
					_game.car.controls_enabled = true
					Input.action_press("accelerate")
				var hansel: CartoonCharacter = _game.world.npcs["Hansel"]
				var center := hansel.global_position + Vector3(0.0, 1.5, 0.0)
				_camera.fov = 48.0
				_camera.global_position = center + Vector3(-3.2, 0.8, 5.2)
				_camera.look_at(center + Vector3(-0.6, 0.0, 0.0), Vector3.UP)
