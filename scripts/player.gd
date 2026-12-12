extends CharacterBody2D

signal interaction_target_changed(resident_id: String)
signal resident_interaction_requested(resident_id: String)

const RESIDENT_IDS: Array[String] = ["arjun", "kabir", "meera", "rohan", "diya", "sana"]

@export var movement_speed: float = 220.0
@export var corridor_min_x: float = 36.0
@export var corridor_max_x: float = 1244.0

var _game_manager: Node
var _phase: String = "DAY"
var _input_locked: bool = false
var _nearby_doors: Array[Area2D] = []
var _interaction_target: Area2D

func set_input_locked(locked: bool) -> void:
	_input_locked = locked

func get_interaction_target_id() -> String:
	if _phase != "DAY" or not is_instance_valid(_interaction_target):
		return ""
	return _resident_id(_interaction_target)

func _ready() -> void:
	add_to_group("player")
	_game_manager = get_node_or_null("/root/GameManager")
	if _game_manager == null:
		set_physics_process(false)
		return
	_phase = _game_manager.get_view_state()["phase"]
	_game_manager.day_changed.connect(_on_day_changed)
	_game_manager.action_completed.connect(_on_action_completed)
	_game_manager.game_finished.connect(_on_game_finished)
	$InteractionArea.area_entered.connect(_on_area_entered)
	$InteractionArea.area_exited.connect(_on_area_exited)

func _physics_process(_delta: float) -> void:
	var visual := get_node_or_null("ProtagonistVisual") as Node2D
	if _phase != "DAY" or _input_locked:
		velocity = Vector2.ZERO
		move_and_slide()
		if visual != null and visual.has_method("set_moving"):
			visual.set_moving(false)
		if _phase != "DAY":
			_set_interaction_target(null)
		return
	velocity = Vector2(Input.get_axis("move_left", "move_right") * movement_speed, 0.0)
	move_and_slide()
	global_position.x = clampf(global_position.x, corridor_min_x, corridor_max_x)
	var moving := not is_zero_approx(velocity.x)
	if visual != null:
		if moving:
			var mag_x := absf(visual.scale.x)
			if is_zero_approx(mag_x):
				mag_x = 0.72
			visual.scale.x = -mag_x if velocity.x < 0.0 else mag_x
		if visual.has_method("set_moving"):
			visual.set_moving(moving)
	_update_interaction_target()
	if Input.is_action_just_pressed("interact") and is_instance_valid(_interaction_target):
		resident_interaction_requested.emit(_resident_id(_interaction_target))

func _on_area_entered(area: Area2D) -> void:
	if area.is_in_group("resident_door") and not _resident_id(area).is_empty() and not _nearby_doors.has(area):
		_nearby_doors.append(area)
		_update_interaction_target()

func _on_area_exited(area: Area2D) -> void:
	_nearby_doors.erase(area)
	_update_interaction_target()

func _update_interaction_target() -> void:
	if _phase != "DAY":
		_set_interaction_target(null)
		return
	var nearest: Area2D
	var nearest_distance := INF
	var nearest_order := RESIDENT_IDS.size()
	for area in _nearby_doors.duplicate():
		if not is_instance_valid(area) or not area.is_in_group("resident_door"):
			_nearby_doors.erase(area)
			continue
		if _resident_id(area).is_empty():
			continue
		var distance: float = global_position.distance_squared_to(area.global_position)
		var resident_order: int = RESIDENT_IDS.find(_resident_id(area))
		if distance < nearest_distance or (is_equal_approx(distance, nearest_distance) and resident_order < nearest_order):
			nearest = area
			nearest_distance = distance
			nearest_order = resident_order
	_set_interaction_target(nearest)

func _set_interaction_target(area: Area2D) -> void:
	if _interaction_target == area:
		return
	_interaction_target = area
	interaction_target_changed.emit(_resident_id(area) if is_instance_valid(area) else "")

func _resident_id(area: Area2D) -> String:
	if not is_instance_valid(area) or not area.has_meta("resident_id"):
		return ""
	var value: String = str(area.get_meta("resident_id"))
	return value if RESIDENT_IDS.has(value) else ""

func _on_day_changed(_day: int) -> void:
	_phase = "DAY"

func _on_action_completed(result: Dictionary) -> void:
	if result["action"] == "sleep" and result["code"] == "night_started":
		_phase = "NIGHT"
		_set_interaction_target(null)

func _on_game_finished(_won: bool, _statistics: Dictionary) -> void:
	_phase = "FINISHED"
	_set_interaction_target(null)
