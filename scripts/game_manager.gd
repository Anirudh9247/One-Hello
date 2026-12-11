extends Node

signal day_changed(day: int)
signal energy_changed(energy: int)
signal action_completed(result: Dictionary)
signal night_completed(connections: Array[Dictionary])
signal game_finished(won: bool, statistics: Dictionary)

const ResidentDataScript = preload("res://scripts/resident_data.gd")
const RelationshipGraphScript = preload("res://scripts/relationship_graph.gd")
const DAYS_PER_GAME := 7
const ENERGY_PER_DAY := 3
const NIGHT_ACK_TIMEOUT_SECONDS := 30.0

var _residents = ResidentDataScript.new()
var _graph = RelationshipGraphScript.new()
var _day: int = 1
var _energy: int = ENERGY_PER_DAY
var _phase: String = "DAY"
var _won: bool = false
var _night_acknowledged: bool = false
var _night_connections: Array[Dictionary] = []
var _statistics: Dictionary = {}
var _night_timer: Timer
var _night_generation: int = 0
var _night_timeout_callback: Callable

func _init() -> void:
	_graph.friendship_created.connect(_on_friendship_created)
	start_game()

func _ready() -> void:
	_night_timer = Timer.new()
	_night_timer.one_shot = true
	_night_timer.wait_time = NIGHT_ACK_TIMEOUT_SECONDS
	add_child(_night_timer)

func start_game() -> void:
	_night_generation += 1
	_disarm_night_timer()
	_residents.reset()
	_graph.reset()
	_day = 1
	_energy = ENERGY_PER_DAY
	_phase = "DAY"
	_won = false
	_night_acknowledged = false
	_night_connections.clear()
	_statistics = {
		"listen_actions": 0,
		"help_actions": 0,
		"introduction_attempts": 0,
		"friendships_created": 0,
		"nights_completed": 0
	}
	day_changed.emit(_day)
	energy_changed.emit(_energy)

func listen(resident_id: String) -> Dictionary:
	var invalid: Dictionary = _phase_error("listen", [resident_id])
	if not invalid.is_empty():
		return _publish_result(invalid)
	if not _residents.has_resident(resident_id):
		return _publish_result(_result("listen", "invalid_resident", false, [resident_id]))
	if _residents.get_resident(resident_id)["interests_discovered"]:
		return _publish_result(_result("listen", "already_listened", true, [resident_id]))
	if _energy < 1:
		return _publish_result(_result("listen", "insufficient_energy", false, [resident_id]))
	_residents.discover_interests(resident_id)
	_consume_energy(1)
	_statistics["listen_actions"] += 1
	return _publish_result(_result("listen", "interests_revealed", true, [resident_id], 1))

func help_resident(resident_id: String) -> Dictionary:
	var invalid: Dictionary = _phase_error("help", [resident_id])
	if not invalid.is_empty():
		return _publish_result(invalid)
	if not _residents.has_resident(resident_id):
		return _publish_result(_result("help", "invalid_resident", false, [resident_id]))
	if _residents.meets_trust_threshold(resident_id):
		return _publish_result(_result("help", "trust_already_sufficient", true, [resident_id]))
	if _energy < 1:
		return _publish_result(_result("help", "insufficient_energy", false, [resident_id]))
	_residents.increase_trust(resident_id)
	_consume_energy(1)
	_statistics["help_actions"] += 1
	return _publish_result(_result("help", "trust_increased", true, [resident_id], 1))

func introduce(first_id: String, second_id: String) -> Dictionary:
	var invalid: Dictionary = _phase_error("introduce", [first_id, second_id])
	if not invalid.is_empty():
		return _publish_result(invalid)
	var evaluation: Dictionary = _graph.evaluate_introduction(first_id, second_id, _residents)
	if not bool(evaluation["ok"]):
		return _publish_result(_result("introduce", evaluation["code"], false, [first_id, second_id]))
	if _energy < int(evaluation["energy_cost"]):
		return _publish_result(_result("introduce", "insufficient_energy", false, [first_id, second_id]))
	_consume_energy(int(evaluation["energy_cost"]))
	_statistics["introduction_attempts"] += 1
	if not bool(evaluation["compatible"]):
		return _publish_result(_result("introduce", "incompatible", false, [first_id, second_id], 1))
	_graph.try_introduce(first_id, second_id, _residents)
	return _publish_result(_result("introduce", "friendship_created", true, [first_id, second_id], 1))

func sleep() -> Dictionary:
	if _phase != "DAY":
		return _publish_result(_result("sleep", "wrong_phase", false, []))
	_phase = "NIGHT"
	_night_acknowledged = false
	_night_generation += 1
	_night_connections = _graph.propagate_night(_residents)
	_arm_night_timer()
	return _publish_result(_result("sleep", "night_started", true, [], 0, _night_connections))

func complete_night() -> bool:
	if _phase != "NIGHT" or _night_acknowledged:
		return false
	_night_acknowledged = true
	_night_generation += 1
	_disarm_night_timer()
	_statistics["nights_completed"] += 1
	var completed_connections: Array[Dictionary] = _night_connections.duplicate(true)
	night_completed.emit(completed_connections)
	if _graph.meets_victory_conditions():
		_finish_game(true)
	elif _day >= DAYS_PER_GAME:
		_finish_game(false)
	else:
		_day += 1
		_energy = ENERGY_PER_DAY
		_phase = "DAY"
		_night_connections.clear()
		day_changed.emit(_day)
		energy_changed.emit(_energy)
	return true

func get_view_state() -> Dictionary:
	var resident_views: Array[Dictionary] = []
	for resident_id in _residents.get_resident_ids():
		var resident: Dictionary = _residents.get_resident(resident_id)
		resident["id"] = resident_id
		if not bool(resident["interests_discovered"]):
			resident.erase("interests")
		resident_views.append(resident)
	return {
		"day": _day,
		"energy": _energy,
		"phase": _phase,
		"residents": resident_views,
		"friendships": _graph.get_friendships(),
		"statistics": _statistics.duplicate(true),
		"won": _won
	}

func _phase_error(action: String, resident_ids: Array) -> Dictionary:
	if _phase == "DAY":
		return {}
	return _result(action, "wrong_phase", false, resident_ids)

func _consume_energy(amount: int) -> void:
	_energy -= amount
	energy_changed.emit(_energy)

func _result(action: String, code: String, ok: bool, resident_ids: Array, energy_spent: int = 0, connections: Array[Dictionary] = []) -> Dictionary:
	return {
		"ok": ok,
		"action": action,
		"code": code,
		"resident_ids": resident_ids.duplicate(),
		"energy_spent": energy_spent,
		"connections": connections.duplicate(true)
	}

func _publish_result(result: Dictionary) -> Dictionary:
	var detached: Dictionary = result.duplicate(true)
	action_completed.emit(detached)
	return detached

func _finish_game(won: bool) -> void:
	_phase = "FINISHED"
	_won = won
	game_finished.emit(won, _statistics.duplicate(true))

func _on_friendship_created(_first_id: String, _second_id: String) -> void:
	_statistics["friendships_created"] += 1

func _arm_night_timer() -> void:
	if _night_timer == null:
		return
	_disarm_night_timer()
	_night_timeout_callback = Callable(self, "_on_night_ack_timeout").bind(_night_generation)
	_night_timer.timeout.connect(_night_timeout_callback, CONNECT_ONE_SHOT)
	_night_timer.start()

func _disarm_night_timer() -> void:
	if _night_timer == null:
		return
	_night_timer.stop()
	if _night_timeout_callback.is_valid() and _night_timer.timeout.is_connected(_night_timeout_callback):
		_night_timer.timeout.disconnect(_night_timeout_callback)
	_night_timeout_callback = Callable()

func _on_night_ack_timeout(generation: int) -> void:
	if generation != _night_generation or _phase != "NIGHT" or _night_acknowledged:
		return
	complete_night()
