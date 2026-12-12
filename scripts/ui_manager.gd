extends CanvasLayer
class_name UIManager

const DIALOGUE_SCENE: PackedScene = preload("res://scenes/effects/dialogue_panel.tscn")
const ENDING_SCENE: PackedScene = preload("res://scenes/ending.tscn")
const POPUP_SCENE: PackedScene = preload("res://scenes/effects/notification_popup.tscn")

var _manager: Node
var _ui: Control
var _day_label: Label
var _energy_label: Label
var _phase_label: Label
var _sleep_button: Button
var _dialogue_panel: DialoguePanel
var _ending_screen: EndingScreen
var _notification: NotificationPopup
var _night_veil: ColorRect
var _notebook_panel: PanelContainer
var _notebook_content: VBoxContainer
var _friendship_lights: StringLights
var _doors: Dictionary = {}
var _selected_resident_id: String = ""
var _dialogue_data: Dictionary = {}
var _night_generation: int = 0
var _night_running: bool = false
var _night_veil_tween: Tween
var _night_sequence_timer: Timer
var _night_sequence_token: int = 0
var _current_target_id: String = ""

func _ready() -> void:
	_manager = get_node("/root/GameManager")
	_night_sequence_timer = Timer.new()
	_night_sequence_timer.one_shot = true
	_night_sequence_timer.timeout.connect(_on_night_sequence_timer_timeout)
	add_child(_night_sequence_timer)
	_load_dialogue()
	_build_hud()
	_bind_gameplay_signals()
	call_deferred("_bind_world_components")
	_refresh()

func _bind_world_components() -> void:
	_bind_doors()
	_friendship_lights = get_tree().get_first_node_in_group("friendship_lights") as StringLights
	_refresh()

func _load_dialogue() -> void:
	if not FileAccess.file_exists("res://data/dialogue.json"):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogue.json"))
	if parsed is Dictionary:
		_dialogue_data = parsed

func _build_hud() -> void:
	_ui = Control.new()
	_ui.name = "ExperienceHUD"
	_ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_ui.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(_ui)
	_night_veil = ColorRect.new()
	_night_veil.name = "NightVeil"
	_night_veil.color = Color("#0d1b2bbb")
	_night_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_night_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_night_veil.modulate.a = 0.0
	_ui.add_child(_night_veil)
	_build_header()
	_build_footer()
	_dialogue_panel = DIALOGUE_SCENE.instantiate() as DialoguePanel
	_dialogue_panel.name = "Conversation"
	_dialogue_panel.position = Vector2(330.0, 148.0)
	_ui.add_child(_dialogue_panel)
	_dialogue_panel.hide()
	_dialogue_panel.listen_requested.connect(_on_listen_requested)
	_dialogue_panel.help_requested.connect(_on_help_requested)
	_dialogue_panel.introduce_requested.connect(_on_introduce_requested)
	_dialogue_panel.close_requested.connect(_close_conversation)
	_ending_screen = ENDING_SCENE.instantiate() as EndingScreen
	_ending_screen.name = "Ending"
	_ui.add_child(_ending_screen)
	_ending_screen.restart_requested.connect(_on_restart_requested)
	_notification = POPUP_SCENE.instantiate() as NotificationPopup
	_notification.name = "ActionFeedback"
	_notification.position = Vector2(410.0, 638.0)
	_ui.add_child(_notification)
	_build_notebook()

func _build_header() -> void:
	var panel := PanelContainer.new()
	panel.name = "TopBar"
	panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	panel.offset_left = 24.0
	panel.offset_top = 20.0
	panel.offset_right = -24.0
	panel.offset_bottom = 94.0
	_apply_panel_style(panel, Color("#27373ce8"), Color("bca477"), 1, 11)
	_ui.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	panel.add_child(row)
	var title := _make_label("ONE HELLO", 22, Color("f0d6a2"))
	row.add_child(title)
	var divider := _make_label("·", 22, Color("8fa09b"))
	row.add_child(divider)
	_day_label = _make_label("DAY 1 / 7", 19, Color("fff0ce"))
	row.add_child(_day_label)
	_energy_label = _make_label("ENERGY  ● ● ●", 18, Color("e7c47f"))
	row.add_child(_energy_label)
	_phase_label = _make_label("DAY", 15, Color("b9d0c6"))
	phase_label_size_flags(_phase_label)
	row.add_child(_phase_label)
	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)
	var note := _make_button("Notebook")
	note.pressed.connect(_toggle_notebook)
	row.add_child(note)
	var sleep := _make_button("Sleep  →  Night")
	_sleep_button = sleep
	sleep.name = "SleepButton"
	sleep.pressed.connect(_on_sleep_pressed)
	sleep.set_meta("sleep_button", true)
	row.add_child(sleep)

func _build_footer() -> void:
	var panel := PanelContainer.new()
	panel.name = "HallwayStatus"
	panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_left = 24.0
	panel.offset_top = -76.0
	panel.offset_right = -24.0
	panel.offset_bottom = -20.0
	_apply_panel_style(panel, Color("#27373ce8"), Color("9d896b"), 1, 10)
	_ui.add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	panel.add_child(row)
	var copy := _make_label("A small hello can make room for someone else.", 15, Color("e2d6c1"))
	copy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(copy)

func _build_notebook() -> void:
	_notebook_panel = PanelContainer.new()
	_notebook_panel.name = "ResidentNotebook"
	_notebook_panel.position = Vector2(760.0, 112.0)
	_notebook_panel.custom_minimum_size = Vector2(480.0, 360.0)
	_apply_panel_style(_notebook_panel, Color("#29383def"), Color("cba879"), 1, 12)
	_ui.add_child(_notebook_panel)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	_notebook_panel.add_child(column)
	var header := HBoxContainer.new()
	var title := _make_label("RESIDENT NOTES", 19, Color("f0d6a2"))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close := _make_button("Close")
	close.pressed.connect(_close_notebook)
	header.add_child(close)
	column.add_child(header)
	var hint := _make_label("Only things you have learned are shown here.", 13, Color("b8c4bd"))
	column.add_child(hint)
	_notebook_content = VBoxContainer.new()
	_notebook_content.add_theme_constant_override("separation", 7)
	column.add_child(_notebook_content)
	_notebook_panel.hide()

func _bind_gameplay_signals() -> void:
	_manager.day_changed.connect(_on_day_changed)
	_manager.energy_changed.connect(_on_energy_changed)
	_manager.action_completed.connect(_on_action_completed)
	_manager.night_completed.connect(_on_night_completed)
	_manager.game_finished.connect(_on_game_finished)

func _bind_doors() -> void:
	for door in get_tree().get_nodes_in_group("resident_doors"):
		var id: String = str(door.get("resident_id"))
		if id.is_empty():
			continue
		_doors[id] = door
		if door.has_method("set_interaction_enabled"):
			door.set_interaction_enabled(true)
	var player := get_tree().get_first_node_in_group("player")
	if player != null:
		var request_callback := Callable(self, "_on_resident_interacted")
		var target_callback := Callable(self, "_on_interaction_target_changed")
		if player.has_signal("resident_interaction_requested") and not player.is_connected("resident_interaction_requested", request_callback):
			player.connect("resident_interaction_requested", request_callback)
		if player.has_signal("interaction_target_changed") and not player.is_connected("interaction_target_changed", target_callback):
			player.connect("interaction_target_changed", target_callback)
		if player.has_method("get_interaction_target_id"):
			_current_target_id = str(player.get_interaction_target_id())
		_sync_modal_lock()
		_sync_door_selection()

func _make_label(text: String, size: int = 16, color: Color = Color("f4ead9")) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label

func _make_button(text: String) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(112.0, 42.0)
	button.add_theme_font_size_override("font_size", 15)
	return button

func _apply_panel_style(panel: PanelContainer, background: Color, border: Color, border_width: int, radius: int) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(radius)
	style.set_content_margin_all(12.0)
	panel.add_theme_stylebox_override("panel", style)

func _on_day_changed(_day: int) -> void:
	_cancel_night_sequence()
	_refresh()

func _on_energy_changed(_energy: int) -> void:
	_refresh()

func _on_resident_interacted(resident_id: String) -> void:
	var state: Dictionary = _manager.get_view_state()
	if state.get("phase", "") != "DAY":
		return
	_selected_resident_id = resident_id
	var resident := _resident_by_id(state, resident_id)
	if resident.is_empty():
		return
	_dialogue_panel.present(resident, state["residents"], state["phase"], _opening_line(resident))
	_dialogue_panel.show()
	_sync_modal_lock()

func _on_interaction_target_changed(resident_id: String) -> void:
	_current_target_id = resident_id
	_sync_door_selection()

func _opening_line(resident: Dictionary) -> String:
	var text: Dictionary = _dialogue_data.get("opening", {})
	return str(text.get(str(resident.get("id", "")), text.get("default", "The door opens a little. A quiet conversation begins.")))

func _on_listen_requested(resident_id: String) -> void:
	_manager.listen(resident_id)

func _on_help_requested(resident_id: String) -> void:
	_manager.help_resident(resident_id)

func _on_introduce_requested(first_id: String, second_id: String) -> void:
	_manager.introduce(first_id, second_id)

func _on_sleep_pressed() -> void:
	if _has_open_modal():
		return
	_manager.sleep()

func _on_action_completed(result: Dictionary) -> void:
	_refresh()
	var message := _result_message(result)
	var ok := bool(result.get("ok", false))
	_notification.present(message, ok)
	if not _selected_resident_id.is_empty() and _dialogue_panel.visible:
		var state: Dictionary = _manager.get_view_state()
		var resident := _resident_by_id(state, _selected_resident_id)
		if not resident.is_empty():
			_dialogue_panel.present(resident, state["residents"], state["phase"], message)
	if str(result.get("action", "")) == "sleep" and ok:
		_night_generation += 1
		_night_running = true
		var token := _night_generation
		call_deferred("_run_night_sequence", result.duplicate(true), token)

func _result_message(result: Dictionary) -> String:
	var action: String = str(result.get("action", ""))
	var code: String = str(result.get("code", ""))
	var ids: Array = result.get("resident_ids", [])
	var state: Dictionary = _manager.get_view_state()
	var first := _resident_by_id(state, str(ids[0])) if ids.size() > 0 else {}
	var second := _resident_by_id(state, str(ids[1])) if ids.size() > 1 else {}
	var values := {
		"first": str(first.get("name", "your neighbor")),
		"second": str(second.get("name", "another resident")),
		"name": str(first.get("name", "They"))
	}
	if action == "listen" and code == "interests_revealed" and first.has("interests"):
		var interests: Array = first["interests"]
		var template: String = str(_dialogue_data.get("listen", {}).get("revealed", "{name} shares a little about {interest_a} and {interest_b}."))
		values["interest_a"] = str(interests[0]) if interests.size() > 0 else "the things they enjoy"
		values["interest_b"] = str(interests[1]) if interests.size() > 1 else "everyday life"
		return template.format(values)
	if action == "help" and code == "trust_increased":
		var threshold_reached := int(first.get("trust", 0)) >= int(first.get("required_trust", 1))
		var lines: Dictionary = _dialogue_data.get("help", {})
		var template: String = str(lines.get("threshold", "{name} seems more at ease after your help.")) if threshold_reached else str(lines.get("first", "{name} appreciates that you noticed."))
		return template.format(values)
	var lines: Dictionary = _dialogue_data.get("result_lines", {})
	return str(lines.get(code, "The hallway settles around the conversation.")).format(values)

func _run_night_sequence(result: Dictionary, token: int) -> void:
	if token != _night_generation or not _night_running:
		return
	var state: Dictionary = _manager.get_view_state()
	if str(state.get("phase", "")) != "NIGHT":
		_cancel_night_sequence()
		return
	_set_doors_enabled(false)
	_sync_door_selection()
	if _night_sequence_timer != null:
		_night_sequence_timer.stop()
	if _night_veil_tween != null and _night_veil_tween.is_running():
		_night_veil_tween.kill()
	_night_veil.modulate.a = 0.0
	_night_veil_tween = create_tween()
	_night_veil_tween.tween_property(_night_veil, "modulate:a", 0.48, 0.65).set_trans(Tween.TRANS_SINE)
	var connections: Array[Dictionary] = result.get("connections", [])
	var light_tween: Tween
	if _friendship_lights != null:
		light_tween = _friendship_lights.animate_connections(state.get("friendships", []), connections, 1.55)
	_night_sequence_token = token
	if light_tween != null and light_tween.is_valid():
		light_tween.finished.connect(_on_night_lights_finished.bind(token), CONNECT_ONE_SHOT)
	elif _night_sequence_timer != null:
		_night_sequence_timer.start(2.05)

func _on_night_lights_finished(token: int) -> void:
	if token != _night_generation or not _night_running:
		return
	if _night_veil_tween != null and _night_veil_tween.is_valid() and _night_veil_tween.is_running():
		_night_veil_tween.finished.connect(_on_night_veil_finished.bind(token), CONNECT_ONE_SHOT)
		return
	_start_night_settle_timer(token)

func _on_night_veil_finished(token: int) -> void:
	if token != _night_generation or not _night_running:
		return
	_start_night_settle_timer(token)

func _start_night_settle_timer(token: int) -> void:
	if token != _night_generation or not _night_running:
		return
	_night_sequence_token = token
	if _night_sequence_timer != null:
		_night_sequence_timer.start(0.4)

func _on_night_sequence_timer_timeout() -> void:
	_finish_night_sequence(_night_sequence_token)

func _finish_night_sequence(token: int) -> void:
	if token != _night_generation or not _night_running:
		return
	var state: Dictionary = _manager.get_view_state()
	if str(state.get("phase", "")) != "NIGHT":
		_cancel_night_sequence()
		return
	_night_running = false
	_manager.complete_night()

func _on_night_completed(_connections: Array[Dictionary]) -> void:
	_refresh()

func _on_game_finished(won: bool, statistics: Dictionary) -> void:
	_cancel_night_sequence()
	_ending_screen.show_ending(won, statistics)
	_sync_modal_lock()
	_refresh()

func _on_restart_requested() -> void:
	_selected_resident_id = ""
	_dialogue_panel.hide()
	_notebook_panel.hide()
	_manager.start_game()
	_sync_modal_lock()

func _close_conversation() -> void:
	_dialogue_panel.hide()
	_selected_resident_id = ""
	_sync_modal_lock()

func _close_notebook() -> void:
	_notebook_panel.hide()
	_sync_modal_lock()

func _toggle_notebook() -> void:
	if _notebook_panel.visible:
		_notebook_panel.hide()
		_sync_modal_lock()
		return
	_refresh_notebook(_manager.get_view_state())
	_notebook_panel.show()
	_sync_modal_lock()

func _refresh() -> void:
	if _manager == null or not is_instance_valid(_manager):
		return
	var state: Dictionary = _manager.get_view_state()
	_day_label.text = "DAY %d / 7" % int(state.get("day", 1))
	_energy_label.text = "ENERGY  %s" % _energy_pips(int(state.get("energy", 3)))
	_phase_label.text = str(state.get("phase", "DAY"))
	var edges: Array[Dictionary] = state.get("friendships", [])
	if _friendship_lights == null:
		_friendship_lights = get_tree().get_first_node_in_group("friendship_lights") as StringLights
	if _friendship_lights != null and not _night_running:
		_friendship_lights.show_connections(edges)
	var active: bool = str(state.get("phase", "")) == "DAY"
	_set_doors_enabled(active)
	if _sleep_button != null:
		_sleep_button.disabled = not active or _has_open_modal()
	if _dialogue_panel.visible:
		var resident := _resident_by_id(state, _selected_resident_id)
		if not resident.is_empty():
			_dialogue_panel.present(resident, state["residents"], state["phase"])
	if _notebook_panel.visible:
		_refresh_notebook(state)
	if state.get("phase", "") != "FINISHED":
		_ending_screen.hide()
	if state.get("phase", "") == "DAY":
		_night_veil.modulate.a = 0.0
	_sync_modal_lock()

func _refresh_notebook(state: Dictionary) -> void:
	for child in _notebook_content.get_children():
		child.queue_free()
	for resident in state.get("residents", []):
		var line := _make_label("%s  ·  %s" % [str(resident.get("room", "")), str(resident.get("name", "Resident"))], 16, Color("f1e1c5"))
		var known := "Known interests: " + ", ".join(resident["interests"]) if resident.has("interests") else "Interests: unknown"
		var trust := _trust_description(int(resident.get("trust", 0)), int(resident.get("required_trust", 0)))
		var details := _make_label("%s     ·     %s" % [trust, known], 13, Color("c2c7ba"))
		_notebook_content.add_child(line)
		_notebook_content.add_child(details)

func _trust_description(trust: int, required: int) -> String:
	if trust <= 0:
		return "Trust: Acquaintance"
	if trust < required:
		return "Trust: Warming up"
	return "Trust: Comfortable with you"

func _sync_modal_lock() -> void:
	if not is_inside_tree() or _manager == null or not is_instance_valid(_manager):
		return
	var locked := _has_open_modal()
	var player := get_tree().get_first_node_in_group("player")
	if player != null and player.has_method("set_input_locked"):
		player.set_input_locked(locked)
	if _sleep_button != null:
		var state: Dictionary = _manager.get_view_state()
		_sleep_button.disabled = str(state.get("phase", "")) != "DAY" or locked
	_sync_door_selection()

func _sync_door_selection() -> void:
	if not is_inside_tree() or _manager == null or not is_instance_valid(_manager):
		return
	var state: Dictionary = _manager.get_view_state()
	var active_day := str(state.get("phase", "")) == "DAY"
	var show_target := ""
	if active_day and not _has_open_modal():
		var player := get_tree().get_first_node_in_group("player")
		if player != null and player.has_method("get_interaction_target_id"):
			_current_target_id = str(player.get_interaction_target_id())
		show_target = _current_target_id
	for id in _doors:
		var door: Node = _doors[id]
		if is_instance_valid(door) and door.has_method("set_selected"):
			door.set_selected(not show_target.is_empty() and id == show_target)

func _has_open_modal() -> bool:
	return (_dialogue_panel != null and _dialogue_panel.visible) or (_notebook_panel != null and _notebook_panel.visible) or (_ending_screen != null and _ending_screen.visible)

func _resident_by_id(state: Dictionary, resident_id: String) -> Dictionary:
	for resident in state.get("residents", []):
		if str(resident.get("id", "")) == resident_id:
			return resident
	return {}

func _set_doors_enabled(enabled: bool) -> void:
	for door in _doors.values():
		if is_instance_valid(door) and door.has_method("set_interaction_enabled"):
			door.set_interaction_enabled(enabled)

func _cancel_night_sequence() -> void:
	_night_generation += 1
	_night_running = false
	_night_sequence_token = _night_generation
	if _night_sequence_timer != null:
		_night_sequence_timer.stop()
	if _friendship_lights != null:
		_friendship_lights.cancel_animation()
	if _night_veil_tween != null and _night_veil_tween.is_running():
		_night_veil_tween.kill()
	if _night_veil != null:
		_night_veil.modulate.a = 0.0
	if _manager != null and is_instance_valid(_manager):
		var state: Dictionary = _manager.get_view_state()
		_set_doors_enabled(state.get("phase", "") == "DAY")
		_sync_door_selection()

func phase_label_size_flags(label: Label) -> void:
	label.custom_minimum_size.x = 84.0
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER




func _energy_pips(energy: int) -> String:
	var pips := PackedStringArray()
	for i in range(3):
		pips.append("●" if i < energy else "○")
	return " ".join(pips)
