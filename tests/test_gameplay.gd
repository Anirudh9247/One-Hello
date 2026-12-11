extends SceneTree

const ResidentDataScript = preload("res://scripts/resident_data.gd")
const RelationshipGraphScript = preload("res://scripts/relationship_graph.gd")
const GameManagerScript = preload("res://scripts/game_manager.gd")
const DebugScene = preload("res://tests/debug_ui.tscn")
var _failures: int = 0

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	_test_resident_data()
	_test_relationship_graph()
	_test_game_manager()
	_test_successful_full_playthrough()
	await _test_night_ack_timeout()
	await _test_stale_night_callbacks()
	await _test_debug_ui()
	await _test_debugger_interest_persistence()
	if _failures == 0:
		print("PASS: all gameplay checks")
		quit(0)
	else:
		printerr("FAIL: %d gameplay check(s)" % _failures)
		quit(1)

func _check(condition: bool, label: String) -> void:
	if condition:
		print("PASS: ", label)
	else:
		printerr("FAIL: ", label)
		_failures += 1

func _raise_trust(residents: ResidentData, resident_id: String) -> void:
	while not residents.meets_trust_threshold(resident_id):
		residents.increase_trust(resident_id)

func _test_resident_data() -> void:
	var residents = ResidentDataScript.new()
	_check(residents.get_resident_ids().size() == 6, "six locked resident IDs")
	_check(residents.get_resident("arjun")["interests"] == ["music", "gaming"], "Arjun interests and trust data")
	_check(residents.get_resident("sana")["required_trust"] == 2, "Sana trust threshold")
	_check(not residents.get_resident("arjun")["interests_discovered"], "interests start hidden")
	_check(residents.increase_trust("arjun") and residents.increase_trust("arjun"), "trust increments to threshold")
	_check(not residents.increase_trust("arjun") and residents.get_resident("arjun")["trust"] == 2, "trust caps at required threshold")
	var copy: Dictionary = residents.get_resident("arjun")
	copy["interests"].clear()
	_check(residents.are_compatible("arjun", "kabir"), "resident reads are detached")
	residents.reset()
	_check(residents.get_resident("arjun")["trust"] == 0 and not residents.get_resident("arjun")["interests_discovered"], "resident reset restores isolated state")

func _test_relationship_graph() -> void:
	var residents = ResidentDataScript.new()
	var graph = RelationshipGraphScript.new()
	_check(graph.evaluate_introduction("arjun", "kabir", residents)["code"] == "insufficient_trust", "insufficient trust blocks introduction")
	var under_trusted_graph = RelationshipGraphScript.new()
	under_trusted_graph._adjacency["arjun"].append("kabir")
	under_trusted_graph._adjacency["kabir"].append("arjun")
	under_trusted_graph._adjacency["kabir"].append("meera")
	under_trusted_graph._adjacency["meera"].append("kabir")
	_check(under_trusted_graph.propagate_night(residents).is_empty(), "mutual friend does not bypass endpoint trust thresholds")
	_raise_trust(residents, "arjun")
	_raise_trust(residents, "kabir")
	_raise_trust(residents, "meera")
	_raise_trust(residents, "sana")
	_check(graph.propagate_night(residents).is_empty(), "compatible pair without a mutual friend does not propagate")
	_check(graph.try_introduce("arjun", "kabir", residents)["code"] == "friendship_created", "compatible introduction creates edge")
	_check(graph.has_friendship("kabir", "arjun"), "friendship edge is symmetric")
	_check(graph.try_introduce("kabir", "meera", residents)["code"] == "friendship_created", "second compatible introduction creates edge")
	_check(graph.try_introduce("meera", "sana", residents)["code"] == "friendship_created", "third compatible introduction creates edge")
	var first_round: Array[Dictionary] = graph.propagate_night(residents)
	_check(first_round == [{"a": "arjun", "b": "meera"}], "snapshot ripple returns deterministic candidate")
	_check(not graph.has_friendship("arjun", "sana"), "same-night new edge cannot cascade")
	var second_round: Array[Dictionary] = graph.propagate_night(residents)
	_check(second_round == [{"a": "arjun", "b": "sana"}], "new edge can propagate on a later night")
	_check(graph.try_introduce("arjun", "kabir", residents)["code"] == "duplicate_friendship", "duplicate introductions are rejected")
	_check(not graph.try_introduce("arjun", "arjun", residents)["ok"], "self-introduction is rejected")
	_check(not residents.are_compatible("kabir", "sana"), "incompatible interests do not overlap")
	_check(not graph.is_graph_connected() and not graph.meets_victory_conditions(), "disconnected graph fails victory")
	_check(not residents.get_resident("arjun")["interests_discovered"], "night ripple does not require player discovery")

	var multiple_mutual_data = ResidentDataScript.new()
	var multiple_mutual_graph = RelationshipGraphScript.new()
	for resident_id in ["arjun", "kabir", "meera", "sana"]:
		_raise_trust(multiple_mutual_data, resident_id)
	for pair in [["arjun", "kabir"], ["kabir", "meera"], ["arjun", "sana"], ["sana", "meera"]]:
		multiple_mutual_graph.try_introduce(pair[0], pair[1], multiple_mutual_data)
	var multiple_mutual_result: Array[Dictionary] = multiple_mutual_graph.propagate_night(multiple_mutual_data)
	_check(multiple_mutual_result == [{"a": "arjun", "b": "meera"}], "multiple mutual friends still produce one friendship edge")

	var incompatible_data = ResidentDataScript.new()
	var incompatible_graph = RelationshipGraphScript.new()
	for resident_id in ["kabir", "rohan", "sana"]:
		_raise_trust(incompatible_data, resident_id)
	incompatible_graph.try_introduce("kabir", "rohan", incompatible_data)
	incompatible_graph.try_introduce("rohan", "sana", incompatible_data)
	_check(incompatible_graph.propagate_night(incompatible_data).is_empty(), "mutual friend cannot create an incompatible friendship")

	var victory_data = ResidentDataScript.new()
	var victory_graph = RelationshipGraphScript.new()
	for resident_id in victory_data.get_resident_ids():
		_raise_trust(victory_data, resident_id)
	var cycle: Array[Array] = [["arjun", "kabir"], ["kabir", "meera"], ["meera", "diya"], ["diya", "sana"], ["sana", "rohan"], ["rohan", "arjun"]]
	for pair in cycle:
		_check(victory_graph.try_introduce(pair[0], pair[1], victory_data)["ok"], "compatible cycle edge %s-%s" % [pair[0], pair[1]])
	_check(victory_graph.is_graph_connected(), "BFS recognizes connected graph")
	_check(victory_graph.meets_victory_conditions(), "connected minimum-degree-two graph wins")

func _test_game_manager() -> void:
	var game = GameManagerScript.new()
	game.start_game()
	_check(game.get_view_state()["day"] == 1 and game.get_view_state()["energy"] == 3, "new game starts at day one with three energy")
	var initial_view: Dictionary = game.get_view_state()
	var arjun_view: Dictionary = initial_view["residents"][0]
	_check(arjun_view["id"] == "arjun", "view state includes stable resident IDs")
	_check(not arjun_view.has("interests"), "view state omits undiscovered interests")
	var listened: Dictionary = game.listen("arjun")
	_check(listened["code"] == "interests_revealed" and game.get_view_state()["energy"] == 2, "first listen costs one energy and reveals interests")
	_check(game.listen("arjun")["code"] == "already_listened" and game.get_view_state()["energy"] == 2, "repeated listen is free")
	_check(game.get_view_state()["residents"][0].has("interests"), "discovered interests appear in view state")
	var discovered_view: Dictionary = game.get_view_state()
	discovered_view["residents"][0]["interests"].clear()
	_check(game.get_view_state()["residents"][0]["interests"].size() == 2, "view state is detached")
	_check(game.help_resident("arjun")["code"] == "trust_increased", "help increments trust")
	_check(game.help_resident("arjun")["code"] == "trust_increased", "help reaches required trust")
	var energy_before_free_help: int = game.get_view_state()["energy"]
	_check(game.help_resident("arjun")["code"] == "trust_already_sufficient" and game.get_view_state()["energy"] == energy_before_free_help, "help at threshold is free")
	_check(game.introduce("missing", "arjun")["energy_spent"] == 0, "invalid resident costs no energy")
	_check(game.introduce("arjun", "arjun")["energy_spent"] == 0, "self-introduction costs no energy")
	_check(game.get_view_state()["energy"] == 0, "listen and help energy accounting")

	game.start_game()
	game._residents.increase_trust("arjun")
	game._residents.increase_trust("arjun")
	game._residents.increase_trust("kabir")
	var introduced: Dictionary = game.introduce("arjun", "kabir")
	_check(introduced["code"] == "friendship_created" and introduced["energy_spent"] == 1, "compatible introduction spends energy and creates friendship")
	_check(game.introduce("arjun", "kabir")["energy_spent"] == 0, "duplicate friendship costs no energy")

	game.start_game()
	for _index in range(2):
		game._residents.increase_trust("arjun")
	game._residents.increase_trust("diya")
	var incompatible: Dictionary = game.introduce("arjun", "diya")
	_check(incompatible["code"] == "incompatible" and incompatible["energy_spent"] == 1, "valid incompatible introduction consumes one energy")
	_check(game.get_view_state()["energy"] == 2 and game._residents.get_resident("arjun")["trust"] == 2, "incompatible introduction has no trust penalty")

	game.start_game()
	for resident_id in ["arjun", "kabir", "meera", "diya", "sana", "rohan"]:
		_raise_trust(game._residents, resident_id)
	var victory_pairs: Array[Array] = [["arjun", "kabir"], ["kabir", "meera"], ["meera", "diya"], ["diya", "sana"], ["sana", "rohan"], ["rohan", "arjun"]]
	for pair in victory_pairs:
		game._graph.try_introduce(pair[0], pair[1], game._residents)
	var sleep_result: Dictionary = game.sleep()
	_check(sleep_result["code"] == "night_started" and game.get_view_state()["phase"] == "NIGHT", "sleep starts the night phase")
	_check(not game.help_resident("rohan")["ok"], "actions are blocked during night")
	_check(game.complete_night(), "night acknowledgement advances once")
	_check(not game.complete_night(), "duplicate night acknowledgement cannot advance twice")
	_check(game.get_view_state()["phase"] == "FINISHED" and game.get_view_state()["won"], "victory ends the game")

	game.start_game()
	for _day in range(7):
		game.sleep()
		game.complete_night()
	_check(game.get_view_state()["day"] == 7 and game.get_view_state()["phase"] == "FINISHED" and not game.get_view_state()["won"], "seventh night ends in failure when victory is unmet")
	game.free()

func _solution_action(game, action: String, first_id: String, second_id: String = "") -> void:
	var result: Dictionary
	match action:
		"listen":
			result = game.listen(first_id)
		"help":
			result = game.help_resident(first_id)
		"introduce":
			result = game.introduce(first_id, second_id)
	_check(bool(result["ok"]), "solution %s %s %s" % [action, first_id, second_id])

func _finish_solution_day(game, expected_day: int, expected_connections: Array[Dictionary] = []) -> void:
	var night_result: Dictionary = game.sleep()
	_check(night_result["connections"] == expected_connections, "solution night %d ripple: %s" % [expected_day, str(expected_connections)])
	_check(game.complete_night(), "solution night %d acknowledgement" % expected_day)
	if expected_day >= 2 and expected_day < 7:
		_assert_interests_remain_discovered(game, "solution after night %d" % expected_day)

func _assert_interests_remain_discovered(game, context: String) -> void:
	var state: Dictionary = game.get_view_state()
	for resident in state["residents"]:
		_check(resident["interests_discovered"] and resident.has("interests"), "%s preserves discovered interests for %s" % [context, resident["id"]])

func _test_successful_full_playthrough() -> void:
	var game = GameManagerScript.new()
	game.start_game()
	print("SOLUTION DAY 1: Listen to Arjun, Kabir, and Meera.")
	_solution_action(game, "listen", "arjun")
	_solution_action(game, "listen", "kabir")
	_solution_action(game, "listen", "meera")
	_check(game.get_view_state()["energy"] == 0, "solution day 1 spends exactly three energy")
	_finish_solution_day(game, 1)
	_check(game.get_view_state()["energy"] == 3, "day 2 energy resets to three without carryover")

	print("SOLUTION DAY 2: Listen to Rohan, Diya, and Sana.")
	_solution_action(game, "listen", "rohan")
	_solution_action(game, "listen", "diya")
	_solution_action(game, "listen", "sana")
	_check(game.get_view_state()["energy"] == 0, "solution day 2 spends exactly three energy")
	_finish_solution_day(game, 2)

	print("SOLUTION DAY 3: Help Arjun twice and Kabir once.")
	_solution_action(game, "help", "arjun")
	_solution_action(game, "help", "arjun")
	_solution_action(game, "help", "kabir")
	_check(game.get_view_state()["energy"] == 0, "solution day 3 spends exactly three energy")
	_finish_solution_day(game, 3)

	print("SOLUTION DAY 4: Help Meera twice and Rohan once.")
	_solution_action(game, "help", "meera")
	_solution_action(game, "help", "meera")
	_solution_action(game, "help", "rohan")
	_check(game.get_view_state()["energy"] == 0, "solution day 4 spends exactly three energy")
	_finish_solution_day(game, 4)

	print("SOLUTION DAY 5: Help Diya once and Sana twice.")
	_solution_action(game, "help", "diya")
	_solution_action(game, "help", "sana")
	_solution_action(game, "help", "sana")
	_check(game.get_view_state()["energy"] == 0, "solution day 5 spends exactly three energy")
	_finish_solution_day(game, 5)

	print("SOLUTION DAY 6: Introduce Arjun-Kabir, Kabir-Meera, and Meera-Diya; night ripple adds Arjun-Meera.")
	_solution_action(game, "introduce", "arjun", "kabir")
	_solution_action(game, "introduce", "kabir", "meera")
	_solution_action(game, "introduce", "meera", "diya")
	_check(game.get_view_state()["energy"] == 0, "solution day 6 spends exactly three energy")
	_finish_solution_day(game, 6, [{"a": "arjun", "b": "meera"}])
	_check(game.get_view_state()["day"] == 7 and game.get_view_state()["energy"] == 3, "day 7 starts with three energy")

	print("SOLUTION DAY 7: Introduce Diya-Sana, Sana-Rohan, and Rohan-Arjun; acknowledge night 7 to win.")
	_solution_action(game, "introduce", "diya", "sana")
	_solution_action(game, "introduce", "sana", "rohan")
	_solution_action(game, "introduce", "rohan", "arjun")
	_check(game.get_view_state()["energy"] == 0, "solution day 7 spends exactly three energy")
	var final_night: Dictionary = game.sleep()
	_check(final_night["code"] == "night_started", "solution begins final night")
	_check(game.complete_night(), "solution acknowledges final night")
	var final_state: Dictionary = game.get_view_state()
	_check(final_state["phase"] == "FINISHED" and final_state["won"], "full resource-constrained seven-day playthrough wins")
	_check(final_state["friendships"].size() >= 6, "successful playthrough ends with required graph edges")
	_assert_interests_remain_discovered(game, "successful day-seven ending")
	game.free()

func _test_night_ack_timeout() -> void:
	var game = GameManagerScript.new()
	root.add_child(game)
	game.sleep()
	var expired_generation: int = game._night_generation
	game._night_timer.start(0.01)
	await create_timer(0.1).timeout
	_check(game.get_view_state()["day"] == 2 and game.get_view_state()["phase"] == "DAY", "night timer fallback advances when animation is not acknowledged")
	game._on_night_ack_timeout(expired_generation)
	_check(game.get_view_state()["day"] == 2 and game.get_view_state()["phase"] == "DAY", "duplicate timeout callback after fallback is ignored")
	_check(not game.complete_night(), "late acknowledgement after fallback cannot advance twice")
	game.queue_free()
	await process_frame

func _test_stale_night_callbacks() -> void:
	var game = GameManagerScript.new()
	root.add_child(game)
	game.sleep()
	var before_restart: int = game._night_generation
	game.start_game()
	game._on_night_ack_timeout(before_restart)
	_check(game.get_view_state()["phase"] == "DAY" and game.get_view_state()["day"] == 1, "timeout callback from before restart cannot advance the restarted game")
	game.sleep()
	var restarted_night: int = game._night_generation
	game._on_night_ack_timeout(before_restart)
	_check(game.get_view_state()["phase"] == "NIGHT" and game.get_view_state()["day"] == 1, "pre-restart callback is ignored during the restarted night")
	game.complete_night()
	game.sleep()
	var following_night: int = game._night_generation
	game._on_night_ack_timeout(restarted_night)
	_check(game.get_view_state()["phase"] == "NIGHT" and game.get_view_state()["day"] == 2, "previous-night callback cannot complete a subsequent night")
	game._on_night_ack_timeout(following_night)
	_check(game.get_view_state()["phase"] == "DAY" and game.get_view_state()["day"] == 3, "current night timeout still advances normally")
	game.queue_free()
	await process_frame

func _test_debug_ui() -> void:
	var manager: Node = root.get_node("GameManager")
	manager.start_game()
	var debug_ui: Control = DebugScene.instantiate()
	root.add_child(debug_ui)
	await process_frame
	var listen_button := debug_ui.find_child("Listen_arjun", true, false) as Button
	var help_button := debug_ui.find_child("Help_arjun", true, false) as Button
	var sleep_button := debug_ui.find_child("SleepButton", true, false) as Button
	var complete_button := debug_ui.find_child("CompleteNightButton", true, false) as Button
	var run_status := debug_ui.find_child("RunStatus", true, false) as Label
	var condition_status := debug_ui.find_child("VictoryConditions", true, false) as Label
	_check(listen_button != null and help_button != null and sleep_button != null and complete_button != null, "debug scene exposes Listen, Help, Sleep, and night acknowledgement")
	_check(run_status != null and run_status.text.contains("Day 1 / 7") and condition_status.text.contains("connected"), "debug scene exposes progression and ending conditions")
	if listen_button != null and help_button != null:
		listen_button.emit_signal("pressed")
		help_button.emit_signal("pressed")
		help_button.emit_signal("pressed")
		var details := debug_ui.find_child("Details_arjun", true, false) as Label
		_check(details != null and details.text.contains("music, gaming") and details.text.contains("trust 2/2"), "debug UI refreshes discovered interests and trust")
	if sleep_button != null and complete_button != null:
		sleep_button.emit_signal("pressed")
		_check(manager.get_view_state()["phase"] == "NIGHT" and not complete_button.disabled, "debug UI exposes pending ripple animation acknowledgement")
		complete_button.emit_signal("pressed")
		_check(manager.get_view_state()["day"] == 2 and manager.get_view_state()["energy"] == 3, "debug UI acknowledgement advances and refreshes the day")
	var restart_button := debug_ui.find_child("RestartButton", true, false) as Button
	if restart_button != null:
		restart_button.emit_signal("pressed")
		_check(manager.get_view_state()["day"] == 1 and manager.get_view_state()["energy"] == 3, "debug UI restart resets the game")
	debug_ui.queue_free()
	await process_frame

func _test_debugger_interest_persistence() -> void:
	var manager: Node = root.get_node("GameManager")
	manager.start_game()
	var debug_ui: Control = DebugScene.instantiate()
	root.add_child(debug_ui)
	await process_frame
	for resident_id in ["arjun", "kabir", "meera", "rohan", "diya", "sana"]:
		manager.listen(resident_id)
		if manager.get_view_state()["energy"] == 0:
			manager.sleep()
			manager.complete_night()
	var schedule: Array[Array] = [
		[["help", "arjun"], ["help", "arjun"], ["help", "kabir"]],
		[["help", "meera"], ["help", "meera"], ["help", "rohan"]],
		[["help", "diya"], ["help", "sana"], ["help", "sana"]],
		[["introduce", "arjun", "kabir"], ["introduce", "kabir", "meera"], ["introduce", "meera", "diya"]],
		[["introduce", "diya", "sana"], ["introduce", "sana", "rohan"], ["introduce", "rohan", "arjun"]]
	]
	for day_actions in schedule:
		for action in day_actions:
			if action[0] == "help":
				manager.help_resident(action[1])
			else:
				manager.introduce(action[1], action[2])
		manager.sleep()
		manager.complete_night()
		_assert_interests_remain_discovered(manager, "debug UI refresh on day %d" % manager.get_view_state()["day"])
		for resident_id in ["rohan", "diya", "sana"]:
			var details := debug_ui.find_child("Details_%s" % resident_id, true, false) as Label
			var resident_state: Dictionary = manager.get_view_state()["residents"][ ["arjun", "kabir", "meera", "rohan", "diya", "sana"].find(resident_id) ]
			var interests_text := ", ".join(resident_state["interests"])
			_check(details != null and details.text.contains("interests: %s" % interests_text), "debugger refresh keeps %s interests visible after day transition" % resident_id)
	debug_ui.queue_free()
	await process_frame

