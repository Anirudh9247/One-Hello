extends SceneTree

const PlayerTestScene = preload("res://tests/player_test.tscn")
var _failures: int = 0

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	_test_input_map()
	await _test_movement_interaction_and_phase_locks()
	if _failures == 0:
		print("PASS: all A5.1 player checks")
		quit(0)
	else:
		printerr("FAIL: %d A5.1 player check(s)" % _failures)
		quit(1)

func _check(condition: bool, label: String) -> void:
	if condition:
		print("PASS: ", label)
	else:
		printerr("FAIL: ", label)
		_failures += 1

func _has_physical_key(action: String, keycode: Key) -> bool:
	for event in InputMap.action_get_events(action):
		if event is InputEventKey and event.physical_keycode == keycode:
			return true
	return false

func _test_input_map() -> void:
	_check(InputMap.has_action("move_left") and _has_physical_key("move_left", KEY_A) and _has_physical_key("move_left", KEY_LEFT), "A and Left Arrow map to move_left")
	_check(InputMap.has_action("move_right") and _has_physical_key("move_right", KEY_D) and _has_physical_key("move_right", KEY_RIGHT), "D and Right Arrow map to move_right")
	_check(InputMap.has_action("interact") and _has_physical_key("interact", KEY_E), "E maps to interact")

func _test_movement_interaction_and_phase_locks() -> void:
	var scene: Node2D = PlayerTestScene.instantiate()
	root.add_child(scene)
	await process_frame
	var player: CharacterBody2D = scene.get_node("Player")
	var manager: Node = root.get_node("GameManager")
	manager.start_game()
	var targets: Array[String] = []
	var requests: Array[String] = []
	player.interaction_target_changed.connect(func(resident_id: String):
		if not resident_id.is_empty():
			targets.append(resident_id)
	)
	player.resident_interaction_requested.connect(func(resident_id: String): requests.append(resident_id))
	var start_x: float = player.global_position.x
	Input.action_press("move_right")
	await create_timer(0.4).timeout
	Input.action_release("move_right")
	await physics_frame
	_check(player.global_position.x > start_x + 20.0, "player moves horizontally using configured input")
	_check(targets.has("arjun"), "overlap selects the nearest valid resident door")
	var arjun_door: Area2D = scene.get_node("Resident_arjun")
	var kabir_door: Area2D = scene.get_node("Resident_kabir")
	arjun_door.global_position = player.global_position + Vector2(20.0, 0.0)
	kabir_door.global_position = arjun_door.global_position
	var overlapping_doors: Array[Area2D] = [kabir_door, arjun_door]
	player._nearby_doors = overlapping_doors
	player._update_interaction_target()
	_check(player._resident_id(player._interaction_target) == "arjun", "equal-distance door selection follows resident order")
	Input.action_press("interact")
	await physics_frame
	Input.action_release("interact")
	await physics_frame
	_check(requests == ["arjun"], "E emits one resident ID interaction request")
	_check(manager.get_view_state()["energy"] == 3 and manager.get_view_state()["statistics"]["listen_actions"] == 0, "walking and requesting interaction do not consume gameplay energy or perform actions")
	player._nearby_doors.clear()
	player._update_interaction_target()
	Input.action_press("interact")
	await physics_frame
	Input.action_release("interact")
	_check(requests.size() == 1 and manager.get_view_state()["energy"] == 3, "E without a resident in range sends no request")
	var modal_lock_x: float = player.global_position.x
	player.set_input_locked(true)
	Input.action_press("move_right")
	Input.action_press("interact")
	await create_timer(0.1).timeout
	Input.action_release("move_right")
	Input.action_release("interact")
	_check(is_equal_approx(player.global_position.x, modal_lock_x), "dialogue input lock blocks movement")
	_check(requests.size() == 1, "dialogue input lock blocks interaction requests")
	player.set_input_locked(false)

	manager.sleep()
	var night_x: float = player.global_position.x
	var requests_before_lock: int = requests.size()
	Input.action_press("move_right")
	Input.action_press("interact")
	await create_timer(0.1).timeout
	Input.action_release("move_right")
	Input.action_release("interact")
	_check(is_equal_approx(player.global_position.x, night_x), "movement is locked during NIGHT")
	_check(requests.size() == requests_before_lock, "interaction is locked during NIGHT")
	manager.complete_night()
	for _night in range(6):
		manager.sleep()
		manager.complete_night()
	_check(manager.get_view_state()["phase"] == "FINISHED", "test reaches FINISHED phase")
	var finished_x: float = player.global_position.x
	Input.action_press("move_left")
	Input.action_press("interact")
	await create_timer(0.1).timeout
	Input.action_release("move_left")
	Input.action_release("interact")
	_check(is_equal_approx(player.global_position.x, finished_x), "movement is locked during FINISHED")
	_check(requests.size() == requests_before_lock, "interaction is locked during FINISHED")
	manager.start_game()
	scene.queue_free()
	await process_frame
