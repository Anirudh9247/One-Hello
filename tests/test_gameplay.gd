extends SceneTree

const ResidentDataScript = preload("res://scripts/resident_data.gd")
const RelationshipGraphScript = preload("res://scripts/relationship_graph.gd")
const GameManagerScript = preload("res://scripts/game_manager.gd")
var _failures: int = 0

func _init() -> void:
	call_deferred("_run")

func _run() -> void:
	_test_resident_data()
	_test_relationship_graph()
	_test_game_manager()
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

