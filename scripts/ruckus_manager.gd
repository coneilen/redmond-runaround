class_name RuckusManager
extends Node

signal busted(fine: int)
signal chase_started
signal chase_ended(escaped: bool)

var value := 0.0
var chasing := false
var quiet_time := 0.0
var target_car: ArcadeCar
var enforcer: ParkingEnforcer

func _ready() -> void:
	enforcer = ParkingEnforcer.new()
	enforcer.name = "ParkingEnforcement"
	add_child(enforcer)
	enforcer.caught_driver.connect(_caught)
	enforcer.driver_escaped.connect(_escaped)

func _process(delta: float) -> void:
	if chasing:
		value = 100.0
		return
	quiet_time += delta
	if quiet_time > 2.0:
		value = maxf(0.0, value - delta * 8.0)

func add_ruckus(amount: float) -> void:
	if chasing:
		return
	quiet_time = 0.0
	value = clampf(value + amount, 0.0, 100.0)
	if value >= 100.0:
		start_chase()

func start_chase() -> void:
	if chasing or not is_instance_valid(target_car):
		return
	chasing = true
	enforcer.begin(target_car)
	chase_started.emit()

func _caught() -> void:
	chasing = false
	value = 0.0
	quiet_time = 0.0
	busted.emit(5)
	chase_ended.emit(false)

func _escaped() -> void:
	chasing = false
	value = 30.0
	quiet_time = 0.0
	chase_ended.emit(true)

func resolve_busted() -> void:
	# Public deterministic hook used by the gameplay smoke test.
	enforcer.pursuing = false
	enforcer.hide()
	_caught()
