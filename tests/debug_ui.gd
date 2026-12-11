extends Control

const RESIDENT_IDS: Array[String] = ["arjun", "kabir", "meera", "rohan", "diya", "sana"]

var _manager: Node
var _status: Label
var _feedback: Label
var _resident_panel: VBoxContainer
var _relationships: Label
var _ending_status: Label
var _ripple_result: Label
var _first_resident: OptionButton
var _second_resident: OptionButton
var _introduce_button: Button
var _sleep_button: Button
var _complete_night_button: Button
var _resident_rows: Dictionary = {}

func _ready() -> void:
	_build_ui()
	_manager = get_node("/root/GameManager")
	_manager.day_changed.connect(_refresh)
	_manager.energy_changed.connect(_refresh)
	_manager.action_completed.connect(_on_action_completed)
	_manager.night_completed.connect(_on_night_completed)
	_manager.game_finished.connect(_on_game_finished)
	_refresh()

func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_right", 16)
	margin.add_theme_constant_override("margin_bottom", 12)
	add_child(margin)

	var page := VBoxContainer.new()
	page.add_theme_constant_override("separation", 8)
	margin.add_child(page)

	var header := HBoxContainer.new()
	page.add_child(header)
	var title := Label.new()
	title.text = "ONE HELLO — A4 Gameplay Debugger"
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var restart := Button.new()
	restart.name = "RestartButton"
	restart.text = "Restart game"
	restart.pressed.connect(_on_restart)
	header.add_child(restart)

	_status = Label.new()
	_status.name = "RunStatus"
	page.add_child(_status)
	_feedback = Label.new()
	_feedback.name = "ActionFeedback"
	_feedback.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(_feedback)

	var columns := HBoxContainer.new()
	columns.size_flags_vertical = Control.SIZE_EXPAND_FILL
	columns.add_theme_constant_override("separation", 16)
	page.add_child(columns)

	var residents_column := VBoxContainer.new()
	residents_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	residents_column.size_flags_stretch_ratio = 1.15
	columns.add_child(residents_column)
	var residents_title := Label.new()
	residents_title.text = "Residents — trust, discovery, Listen, Help"
	residents_column.add_child(residents_title)
	var resident_scroll := ScrollContainer.new()
	resident_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	residents_column.add_child(resident_scroll)
	_resident_panel = VBoxContainer.new()
	_resident_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	resident_scroll.add_child(_resident_panel)
	for resident_id in RESIDENT_IDS:
		var row := HBoxContainer.new()
		_resident_panel.add_child(row)
		var details := Label.new()
		details.name = "Details_%s" % resident_id
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(details)
		var listen_button := Button.new()
		listen_button.name = "Listen_%s" % resident_id
		listen_button.text = "Listen"
		listen_button.pressed.connect(_on_listen.bind(resident_id))
		row.add_child(listen_button)
		var help_button := Button.new()
		help_button.name = "Help_%s" % resident_id
		help_button.text = "Help"
		help_button.pressed.connect(_on_help.bind(resident_id))
		row.add_child(help_button)
		_resident_rows[resident_id] = {"details": details, "listen": listen_button, "help": help_button}

	var actions := VBoxContainer.new()
	actions.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	actions.size_flags_stretch_ratio = 0.85
	columns.add_child(actions)
	var introduction_title := Label.new()
	introduction_title.text = "Introduce residents (cost: 1 energy if trust-qualified)"
	actions.add_child(introduction_title)
	_first_resident = _make_resident_picker()
	_second_resident = _make_resident_picker()
	_first_resident.select(0)
	_second_resident.select(1)
	actions.add_child(_first_resident)
	actions.add_child(_second_resident)
	_introduce_button = Button.new()
	_introduce_button.name = "IntroduceButton"
	_introduce_button.text = "Introduce"
	_introduce_button.pressed.connect(_on_introduce)
	actions.add_child(_introduce_button)

	_sleep_button = Button.new()
	_sleep_button.name = "SleepButton"
	_sleep_button.text = "Sleep — resolve one night ripple"
	_sleep_button.pressed.connect(_on_sleep)
	actions.add_child(_sleep_button)
	_complete_night_button = Button.new()
	_complete_night_button.name = "CompleteNightButton"
	_complete_night_button.text = "Finish night animation / acknowledge"
	_complete_night_button.pressed.connect(_on_complete_night)
	actions.add_child(_complete_night_button)
	var timeout_note := Label.new()
	timeout_note.name = "NightTimeoutNote"
	timeout_note.text = "If no acknowledgement arrives, the manager advances after 30 seconds."
	timeout_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	actions.add_child(timeout_note)

	var graph_title := Label.new()
	graph_title.text = "Friendships and victory conditions"
	page.add_child(graph_title)
	_relationships = Label.new()
	_relationships.name = "Friendships"
	_relationships.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(_relationships)
	_ending_status = Label.new()
	_ending_status.name = "VictoryConditions"
	_ending_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(_ending_status)
	_ripple_result = Label.new()
	_ripple_result.name = "RippleResults"
	_ripple_result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	page.add_child(_ripple_result)

func _make_resident_picker() -> OptionButton:
	var picker := OptionButton.new()
	for resident_id in RESIDENT_IDS:
		picker.add_item(resident_id)
	return picker

func _on_listen(resident_id: String) -> void:
	_manager.listen(resident_id)

func _on_help(resident_id: String) -> void:
	_manager.help_resident(resident_id)

func _on_introduce() -> void:
	_manager.introduce(RESIDENT_IDS[_first_resident.selected], RESIDENT_IDS[_second_resident.selected])

func _on_sleep() -> void:
	_manager.sleep()

func _on_complete_night() -> void:
	var accepted: bool = _manager.complete_night()
	_feedback.text = "Night acknowledgement accepted." if accepted else "Night acknowledgement rejected (wrong phase or duplicate)."
	_refresh()

func _on_restart() -> void:
	_manager.start_game()
	_feedback.text = "Game restarted."
	_ripple_result.text = "Night ripple results will appear here."
	_refresh()

func _on_action_completed(result: Dictionary) -> void:
	_feedback.text = "%s — %s (energy spent: %d)" % [result["action"], result["code"], result["energy_spent"]]
	if result["action"] == "sleep":
		_ripple_result.text = "Night ripple: %s" % [_format_edges(result["connections"])]
	_refresh()

func _on_night_completed(connections: Array[Dictionary]) -> void:
	_feedback.text = "Night acknowledgement completed: %s" % _format_edges(connections)
	_refresh()

func _on_game_finished(won: bool, _statistics: Dictionary) -> void:
	_feedback.text = "GAME WON — all residents connected, each with at least two friends." if won else "GAME OVER — seven nights completed without meeting the victory conditions."
	_refresh()

func _refresh(_value: Variant = null) -> void:
	var state: Dictionary = _manager.get_view_state()
	var is_day: bool = state["phase"] == "DAY"
	_status.text = "Day %d / 7     Phase: %s     Energy: %d / 3" % [state["day"], state["phase"], state["energy"]]
	for resident in state["residents"]:
		var resident_id: String = resident["id"]
		var row: Dictionary = _resident_rows[resident_id]
		var interest_text := ", ".join(resident["interests"]) if resident["interests_discovered"] else "hidden"
		var friends: Array[String] = _friends_for(resident_id, state["friendships"])
		row["details"].text = "%s  trust %d/%d  interests: %s  friends: %d" % [resident["name"], resident["trust"], resident["required_trust"], interest_text, friends.size()]
		row["listen"].disabled = not is_day or (state["energy"] < 1 and not resident["interests_discovered"])
		row["help"].disabled = not is_day or (state["energy"] < 1 and resident["trust"] < resident["required_trust"])
	_introduce_button.disabled = not is_day or state["energy"] < 1
	_sleep_button.disabled = not is_day
	_complete_night_button.disabled = state["phase"] != "NIGHT"
	var edge_texts: PackedStringArray = []
	for edge in state["friendships"]:
		edge_texts.append("%s ↔ %s" % [edge["a"], edge["b"]])
	_relationships.text = "Edges: %s" % (", ".join(edge_texts) if not edge_texts.is_empty() else "none")
	_ending_status.text = "Victory requires one connected graph and at least 2 friends for every resident. Current: %s; degrees: %s" % [_connectivity_summary(state["friendships"]), _degree_summary(state["residents"], state["friendships"])]
	if state["phase"] == "FINISHED":
		_ending_status.text += "  Result: %s" % ("WON" if state["won"] else "FAILED")

func _friends_for(resident_id: String, edges: Array) -> Array[String]:
	var friends: Array[String] = []
	for edge in edges:
		if edge["a"] == resident_id:
			friends.append(edge["b"])
		elif edge["b"] == resident_id:
			friends.append(edge["a"])
	return friends

func _degree_summary(residents: Array, edges: Array) -> String:
	var values: PackedStringArray = []
	for resident in residents:
		values.append("%s:%d" % [resident["id"], _friends_for(resident["id"], edges).size()])
	return ", ".join(values)

func _connectivity_summary(edges: Array) -> String:
	var adjacency: Dictionary = {}
	for resident_id in RESIDENT_IDS:
		adjacency[resident_id] = []
	for edge in edges:
		adjacency[edge["a"]].append(edge["b"])
		adjacency[edge["b"]].append(edge["a"])
	var visited: Dictionary = {RESIDENT_IDS[0]: true}
	var queue: Array[String] = [RESIDENT_IDS[0]]
	var cursor := 0
	while cursor < queue.size():
		for friend_id in adjacency[queue[cursor]]:
			if not visited.has(friend_id):
				visited[friend_id] = true
				queue.append(friend_id)
		cursor += 1
	return "connected" if visited.size() == RESIDENT_IDS.size() else "disconnected"

func _format_edges(edges: Array) -> String:
	if edges.is_empty():
		return "no new friendships"
	var values: PackedStringArray = []
	for edge in edges:
		values.append("%s ↔ %s" % [edge["a"], edge["b"]])
	return ", ".join(values)
