extends CanvasLayer
class_name UIManager

const DIALOGUE_SCENE: PackedScene = preload("res://scenes/effects/dialogue_panel.tscn")
const ENDING_SCENE: PackedScene = preload("res://scenes/ending.tscn")
const POPUP_SCENE: PackedScene = preload("res://scenes/effects/notification_popup.tscn")
const CHAI_METER_SCRIPT = preload("res://scripts/ui/chai_energy_meter.gd")

var _manager: Node
var _ui: Control
var _day_label: Label
var _energy_meter: Control
var _energy_label: Label
var _phase_label: Label
var _status_hint_label: Label
var _notebook_button: Button
var _sleep_button: Button
var _dialogue_panel: DialoguePanel
var _ending_screen: EndingScreen
var _feedback_popup: NotificationPopup
var _night_veil: ColorRect
var _notebook_panel: PanelContainer
var _notebook_scroll: ScrollContainer
var _notebook_content: VBoxContainer
var _opening_overlay: Control
var _opening_card: PanelContainer
var _move_in_button: Button
var _sleep_confirm_overlay: Control
var _sleep_confirm_card: PanelContainer
var _sleep_confirm_label: Label
var _sleep_confirm_button: Button
var _sleep_cancel_button: Button
var _friendship_lights: StringLights
var _doors: Dictionary = {}
var _selected_resident_id: String = ""
var _current_target_id: String = ""
var _dialogue_data: Dictionary = {}
var _night_generation: int = 0
var _night_running: bool = false
var _night_veil_tween: Tween
var _night_sequence_timer: Timer
var _night_sequence_token: int = 0
var _skip_next_dialogue_refresh: bool = false

func _ready() -> void:
	_manager = get_node("/root/GameManager")
	_night_sequence_timer = Timer.new()
	_night_sequence_timer.one_shot = true
	_night_sequence_timer.timeout.connect(_on_night_sequence_timer_timeout)
	add_child(_night_sequence_timer)
	_load_dialogue()
	_build_hud()
	_bind_gameplay_signals()
	if get_viewport() != null and not get_viewport().size_changed.is_connected(_layout_responsive_modals):
		get_viewport().size_changed.connect(_layout_responsive_modals)
	call_deferred("_bind_world_components")
	_layout_responsive_modals()
	_refresh()

func _input(event: InputEvent) -> void:
	if not is_inside_tree():
		return
	if event.is_action_pressed("ui_cancel") and _has_open_modal():
		if _ending_screen != null and _ending_screen.visible:
			return
		if _sleep_confirm_overlay != null and _sleep_confirm_overlay.visible:
			_cancel_sleep_confirm()
			get_viewport().set_input_as_handled()
		elif _notebook_panel != null and _notebook_panel.visible:
			_close_notebook()
			get_viewport().set_input_as_handled()
		elif _dialogue_panel != null and _dialogue_panel.visible:
			_close_conversation()
			get_viewport().set_input_as_handled()
		elif _opening_overlay != null and _opening_overlay.visible:
			_dismiss_opening()
			get_viewport().set_input_as_handled()

func _bind_world_components() -> void:
	_bind_doors()
	_friendship_lights = get_tree().get_first_node_in_group("friendship_lights") as StringLights
	var world_veil := get_tree().get_first_node_in_group("night_veil") as ColorRect
	if world_veil != null and world_veil != _night_veil:
		var fallback := _night_veil
		_night_veil = world_veil
		_night_veil.modulate.a = 0.0
		if fallback != null and is_instance_valid(fallback):
			fallback.queue_free()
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
	_night_veil.color = Color(JournalTheme.NIGHT_INDIGO.r, JournalTheme.NIGHT_INDIGO.g, JournalTheme.NIGHT_INDIGO.b, 0.72)
	_night_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_night_veil.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_night_veil.modulate.a = 0.0
	_ui.add_child(_night_veil)

	_build_header()
	_build_footer()

	_feedback_popup = POPUP_SCENE.instantiate() as NotificationPopup
	_feedback_popup.name = "ActionFeedback"
	_feedback_popup.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_feedback_popup.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_feedback_popup.offset_top = 78.0
	_feedback_popup.offset_bottom = 126.0
	_feedback_popup.offset_left = -260.0
	_feedback_popup.offset_right = 260.0
	_ui.add_child(_feedback_popup)

	_dialogue_panel = DIALOGUE_SCENE.instantiate() as DialoguePanel
	_dialogue_panel.name = "Conversation"
	_dialogue_panel.set_anchors_preset(Control.PRESET_CENTER)
	_dialogue_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_dialogue_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	_ui.add_child(_dialogue_panel)
	_dialogue_panel.hide()
	_dialogue_panel.listen_requested.connect(_on_listen_requested)
	_dialogue_panel.help_requested.connect(_on_help_requested)
	_dialogue_panel.introduce_requested.connect(_on_introduce_requested)
	_dialogue_panel.close_requested.connect(_close_conversation)

	_build_notebook()
	_build_sleep_confirmation()
	_build_opening_overlay()

	_ending_screen = ENDING_SCENE.instantiate() as EndingScreen
	_ending_screen.name = "Ending"
	_ui.add_child(_ending_screen)
	_ending_screen.restart_requested.connect(_on_restart_requested)

func _build_header() -> void:
	var panel := PanelContainer.new()
	panel.name = "TopBar"
	panel.set_anchors_preset(Control.PRESET_TOP_WIDE)
	panel.offset_left = 16.0
	panel.offset_top = 12.0
	panel.offset_right = -16.0
	panel.offset_bottom = 68.0
	panel.add_theme_stylebox_override("panel", JournalTheme.make_panel_style(JournalTheme.HUD_BG, JournalTheme.HONEY_OAK, 2, 10, 16.0, 8.0))
	_ui.add_child(panel)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	panel.add_child(row)

	var title := _make_label("ONE HELLO", 19, JournalTheme.AMBER)
	row.add_child(title)
	row.add_child(_make_label("|", 18, JournalTheme.HONEY_OAK))
	_day_label = _make_label("DAY 1 / 7", 17, JournalTheme.PARCHMENT)
	row.add_child(_day_label)

	_phase_label = _make_label("DAY", 13, JournalTheme.PARCHMENT)
	_phase_label.add_theme_stylebox_override("normal", JournalTheme.make_panel_style(Color("2b3a54"), JournalTheme.HONEY_OAK, 1, 6, 8.0, 2.0))
	_phase_label.custom_minimum_size.x = 68.0
	_phase_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	row.add_child(_phase_label)

	row.add_child(_make_label("|", 18, JournalTheme.HONEY_OAK))

	_energy_meter = CHAI_METER_SCRIPT.new()
	_energy_meter.name = "ChaiEnergyMeter"
	row.add_child(_energy_meter)
	_energy_label = _make_label("3 / 3 Energy", 15, JournalTheme.PARCHMENT)
	row.add_child(_energy_label)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)

	_notebook_button = _make_button("Journal", false, true)
	_notebook_button.name = "NotebookButton"
	_notebook_button.pressed.connect(_toggle_notebook)
	row.add_child(_notebook_button)

	_sleep_button = _make_button("Sleep -> Night", true, true)
	_sleep_button.name = "SleepButton"
	_sleep_button.pressed.connect(_on_sleep_pressed)
	_sleep_button.set_meta("sleep_button", true)
	row.add_child(_sleep_button)

func _build_footer() -> void:
	var panel := PanelContainer.new()
	panel.name = "HallwayStatus"
	panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	panel.offset_left = 16.0
	panel.offset_top = -54.0
	panel.offset_right = -16.0
	panel.offset_bottom = -12.0
	panel.add_theme_stylebox_override("panel", JournalTheme.make_panel_style(JournalTheme.HUD_BG, JournalTheme.HONEY_OAK, 1, 10, 16.0, 6.0))
	_ui.add_child(panel)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	panel.add_child(row)

	var controls := _make_label("A / D  or  Left / Right  Move   |   E  Talk at door   |   Esc  Close panel", 13, JournalTheme.PARCHMENT)
	row.add_child(controls)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(spacer)

	_status_hint_label = _make_label("Walking and talking are free.", 13, Color("dfd2bc"))
	row.add_child(_status_hint_label)

func _build_notebook() -> void:
	_notebook_panel = PanelContainer.new()
	_notebook_panel.name = "ResidentNotebook"
	_notebook_panel.set_anchors_preset(Control.PRESET_CENTER)
	_notebook_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_notebook_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	_notebook_panel.custom_minimum_size = Vector2(580.0, 0.0)
	_notebook_panel.add_theme_stylebox_override("panel", JournalTheme.make_panel_style(JournalTheme.PARCHMENT, JournalTheme.WALNUT, 2, 14, 22.0, 18.0))
	_ui.add_child(_notebook_panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	_notebook_panel.add_child(column)

	var header := HBoxContainer.new()
	header.add_theme_constant_override("separation", 12)
	var title := _make_label("HOSTEL JOURNAL", 22, JournalTheme.WALNUT)
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	var close := _make_button("Close (Esc)", false, false)
	close.custom_minimum_size = Vector2(116.0, 36.0)
	close.pressed.connect(_close_notebook)
	header.add_child(close)
	column.add_child(header)

	var hint := _make_label("Notes you have gathered from conversations and friendships along the corridor.", 13, JournalTheme.MUTED_WALNUT)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	column.add_child(hint)

	_notebook_scroll = ScrollContainer.new()
	_notebook_scroll.custom_minimum_size = Vector2(530.0, 360.0)
	_notebook_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	column.add_child(_notebook_scroll)

	_notebook_content = VBoxContainer.new()
	_notebook_content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_notebook_content.add_theme_constant_override("separation", 6)
	_notebook_scroll.add_child(_notebook_content)

	_notebook_panel.hide()

func _build_opening_overlay() -> void:
	_opening_overlay = Control.new()
	_opening_overlay.name = "OpeningOverlay"
	_opening_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_opening_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_ui.add_child(_opening_overlay)

	var scrim := ColorRect.new()
	scrim.color = Color(JournalTheme.NIGHT_INDIGO.r, JournalTheme.NIGHT_INDIGO.g, JournalTheme.NIGHT_INDIGO.b, 0.64)
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_opening_overlay.add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_opening_overlay.add_child(center)

	_opening_card = PanelContainer.new()
	_opening_card.custom_minimum_size = Vector2(640.0, 0.0)
	_opening_card.add_theme_stylebox_override("panel", JournalTheme.make_panel_style(JournalTheme.PARCHMENT, JournalTheme.WALNUT, 2, 16, 28.0, 22.0))
	center.add_child(_opening_card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 10)
	_opening_card.add_child(col)

	var eyebrow := _make_label("GAME JAM 2026  |  SMALL BEGINNINGS", 12, JournalTheme.HONEY_OAK)
	eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(eyebrow)

	var title := _make_label("ONE HELLO", 34, JournalTheme.WALNUT)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(title)

	var opening_line := _make_label("Six rooms. Six strangers. One quiet corridor.", 17, JournalTheme.ESPRESSO)
	opening_line.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	opening_line.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(opening_line)

	var narrative := _make_label("Perhaps making this place feel like home begins with something as small as saying hello.", 14, JournalTheme.MUTED_WALNUT)
	narrative.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	narrative.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(narrative)

	var guide_box := PanelContainer.new()
	guide_box.add_theme_stylebox_override("panel", JournalTheme.make_panel_style(JournalTheme.PAPER_INSET, JournalTheme.HONEY_OAK, 1, 10, 16.0, 12.0))
	col.add_child(guide_box)

	var guide_col := VBoxContainer.new()
	guide_col.add_theme_constant_override("separation", 5)
	guide_box.add_child(guide_col)

	var rules := [
		"- Walk with A / D or Left / Right and press E at a door to talk (walking & talking are free).",
		"- You have 7 days and 3 energy per day (unused energy does not carry over).",
		"- Listen (1 Energy) reveals a resident's interests; Recall Chat afterward is Free.",
		"- Help (1 Energy) earns trust until they are Ready to Meet Others.",
		"- Introduce (1 Energy) connects two trusted residents who share an interest (mismatches still spend 1 Energy).",
		"- Sleep advances to Night, when trusted neighbors with a mutual friend may bond on their own.",
		"- Victory: all 6 residents form one connected community, and everyone has at least 2 friends."
	]
	for line_text in rules:
		var item := _make_label(line_text, 13, JournalTheme.ESPRESSO)
		item.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		guide_col.add_child(item)

	var btn_row := HBoxContainer.new()
	btn_row.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(btn_row)

	_move_in_button = _make_button("Move In", true, false)
	_move_in_button.name = "MoveInButton"
	_move_in_button.custom_minimum_size = Vector2(200.0, 44.0)
	_move_in_button.pressed.connect(_dismiss_opening)
	btn_row.add_child(_move_in_button)

func _build_sleep_confirmation() -> void:
	_sleep_confirm_overlay = Control.new()
	_sleep_confirm_overlay.name = "SleepConfirmOverlay"
	_sleep_confirm_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sleep_confirm_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_ui.add_child(_sleep_confirm_overlay)

	var scrim := ColorRect.new()
	scrim.color = Color(JournalTheme.NIGHT_INDIGO.r, JournalTheme.NIGHT_INDIGO.g, JournalTheme.NIGHT_INDIGO.b, 0.58)
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sleep_confirm_overlay.add_child(scrim)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_sleep_confirm_overlay.add_child(center)

	_sleep_confirm_card = PanelContainer.new()
	_sleep_confirm_card.custom_minimum_size = Vector2(460.0, 0.0)
	_sleep_confirm_card.add_theme_stylebox_override("panel", JournalTheme.make_panel_style(JournalTheme.PARCHMENT, JournalTheme.WALNUT, 2, 14, 24.0, 20.0))
	center.add_child(_sleep_confirm_card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	_sleep_confirm_card.add_child(col)

	var title := _make_label("Turn in for the night?", 22, JournalTheme.WALNUT)
	col.add_child(title)

	_sleep_confirm_label = _make_label("You still have energy left today. Unused energy does not carry over.", 15, JournalTheme.ESPRESSO)
	_sleep_confirm_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(_sleep_confirm_label)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	col.add_child(row)

	_sleep_cancel_button = _make_button("Keep Exploring", false, false)
	_sleep_cancel_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sleep_cancel_button.pressed.connect(_cancel_sleep_confirm)
	row.add_child(_sleep_cancel_button)

	_sleep_confirm_button = _make_button("Sleep -> Night", true, false)
	_sleep_confirm_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_sleep_confirm_button.pressed.connect(_confirm_sleep)
	row.add_child(_sleep_confirm_button)

	_sleep_confirm_overlay.hide()

func _layout_responsive_modals() -> void:
	if not is_inside_tree() or get_viewport() == null:
		return
	var vp := get_viewport().get_visible_rect().size
	if vp.x <= 0.0 or vp.y <= 0.0:
		return
	var modal_max_w := maxf(320.0, vp.x - 40.0)
	if _dialogue_panel != null:
		_dialogue_panel.custom_minimum_size.x = minf(640.0, modal_max_w)
	if _notebook_panel != null and _notebook_scroll != null:
		var nb_w := minf(580.0, modal_max_w)
		_notebook_panel.custom_minimum_size.x = nb_w
		_notebook_scroll.custom_minimum_size = Vector2(nb_w - 48.0, clampf(vp.y - 230.0, 200.0, 380.0))
	if _opening_card != null:
		_opening_card.custom_minimum_size.x = minf(640.0, modal_max_w)
	if _sleep_confirm_card != null:
		_sleep_confirm_card.custom_minimum_size.x = minf(460.0, modal_max_w)
	if _feedback_popup != null:
		var notif_half := minf(260.0, (vp.x - 40.0) * 0.5)
		_feedback_popup.offset_left = -notif_half
		_feedback_popup.offset_right = notif_half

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

func _make_label(text: String, size: int = 16, color: Color = JournalTheme.ESPRESSO) -> Label:
	var label := Label.new()
	label.text = text
	JournalTheme.style_label(label, size, color)
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	return label

func _make_button(text: String, primary: bool = false, dark_surface: bool = false) -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(110.0, 38.0)
	button.add_theme_font_size_override("font_size", 14)
	JournalTheme.style_button(button, primary, dark_surface)
	return button

func _on_day_changed(_day: int) -> void:
	_cancel_night_sequence()
	_refresh()

func _on_energy_changed(_energy: int) -> void:
	_refresh()

func _on_resident_interacted(resident_id: String) -> void:
	if _has_open_modal():
		return
	var state: Dictionary = _manager.get_view_state()
	if state.get("phase", "") != "DAY":
		return
	_selected_resident_id = resident_id
	var resident := _resident_by_id(state, resident_id)
	if resident.is_empty():
		return
	if _feedback_popup != null:
		_feedback_popup.cancel()
	_dialogue_panel.present(resident, state["residents"], state["phase"], _opening_line(resident), state.get("friendships", []), int(state.get("energy", 3)))
	_dialogue_panel.show()
	_sync_modal_lock()

func _on_interaction_target_changed(resident_id: String) -> void:
	_current_target_id = resident_id
	_sync_door_selection()

func _opening_line(resident: Dictionary) -> String:
	var text: Dictionary = _dialogue_data.get("opening", {})
	return str(text.get(str(resident.get("id", "")), text.get("default", "The door opens a little. A quiet conversation begins.")))

func _on_listen_requested(resident_id: String) -> void:
	_skip_next_dialogue_refresh = true
	_manager.listen(resident_id)

func _on_help_requested(resident_id: String) -> void:
	_skip_next_dialogue_refresh = true
	_manager.help_resident(resident_id)

func _on_introduce_requested(first_id: String, second_id: String) -> void:
	_skip_next_dialogue_refresh = true
	_manager.introduce(first_id, second_id)

func _on_sleep_pressed() -> void:
	if _has_open_modal() or _night_running:
		return
	var state: Dictionary = _manager.get_view_state()
	if str(state.get("phase", "")) != "DAY":
		return
	var remaining := int(state.get("energy", 0))
	if remaining > 0:
		if _feedback_popup != null:
			_feedback_popup.cancel()
		var plural := "point" if remaining == 1 else "points"
		_sleep_confirm_label.text = "You still have %d energy %s left today. Unused energy does not carry over to tomorrow." % [remaining, plural]
		_sleep_confirm_overlay.show()
		_sync_modal_lock()
		return
	_execute_sleep()

func _confirm_sleep() -> void:
	if _sleep_confirm_overlay != null:
		_sleep_confirm_overlay.hide()
	_sync_modal_lock()
	_execute_sleep()

func _cancel_sleep_confirm() -> void:
	if _sleep_confirm_overlay != null:
		_sleep_confirm_overlay.hide()
	_sync_modal_lock()

func _execute_sleep() -> void:
	if _has_open_modal() or _night_running:
		return
	var state: Dictionary = _manager.get_view_state()
	if str(state.get("phase", "")) != "DAY":
		return
	_manager.sleep()

func _dismiss_opening() -> void:
	if _opening_overlay != null:
		_opening_overlay.hide()
	_sync_modal_lock()

func _on_action_completed(result: Dictionary) -> void:
	_skip_next_dialogue_refresh = false
	_refresh()
	var action: String = str(result.get("action", ""))
	var message := _result_message(result)
	var ok := bool(result.get("ok", false))
	if not _dialogue_panel.visible or action == "sleep":
		_feedback_popup.present(message, ok)
	if not _selected_resident_id.is_empty() and _dialogue_panel.visible:
		var state: Dictionary = _manager.get_view_state()
		var resident := _resident_by_id(state, _selected_resident_id)
		if not resident.is_empty():
			_dialogue_panel.present(resident, state["residents"], state["phase"], message, state.get("friendships", []), int(state.get("energy", 3)))
	if action == "sleep" and ok:
		_night_generation += 1
		_night_running = true
		var token := _night_generation
		call_deferred("_run_night_sequence", result.duplicate(true), token)

func _result_message(result: Dictionary) -> String:
	var action: String = str(result.get("action", ""))
	var code: String = str(result.get("code", ""))
	var ids: Array = result.get("resident_ids", [])
	var state: Dictionary = _manager.get_view_state()
	if action == "sleep" and code == "night_started":
		var connections: Array = result.get("connections", [])
		if connections.is_empty():
			return "The hallway dims quietly. No new friendships sparked overnight."
		var pair_texts: Array[String] = []
		for edge in connections:
			var a := _resident_by_id(state, str(edge.get("a", "")))
			var b := _resident_by_id(state, str(edge.get("b", "")))
			pair_texts.append("%s and %s" % [str(a.get("name", "Neighbors")), str(b.get("name", "neighbors"))])
		return "Tonight's quiet ripple: %s became friends." % "; ".join(pair_texts)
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
	_night_veil_tween.tween_property(_night_veil, "modulate:a", 1.0, 0.65).set_trans(Tween.TRANS_SINE)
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
	if _feedback_popup != null:
		_feedback_popup.cancel()
	if _dialogue_panel != null:
		_dialogue_panel.hide()
	if _notebook_panel != null:
		_notebook_panel.hide()
	if _sleep_confirm_overlay != null:
		_sleep_confirm_overlay.hide()
	if _opening_overlay != null:
		_opening_overlay.hide()
	_ending_screen.show_ending(won, statistics)
	_sync_modal_lock()
	_refresh()

func _on_restart_requested() -> void:
	_selected_resident_id = ""
	if _feedback_popup != null:
		_feedback_popup.cancel()
	_dialogue_panel.hide()
	_notebook_panel.hide()
	if _sleep_confirm_overlay != null:
		_sleep_confirm_overlay.hide()
	if _opening_overlay != null:
		_opening_overlay.hide()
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
	if (_opening_overlay != null and _opening_overlay.visible) or (_ending_screen != null and _ending_screen.visible):
		return
	if _dialogue_panel != null and _dialogue_panel.visible:
		_dialogue_panel.hide()
		_selected_resident_id = ""
	if _sleep_confirm_overlay != null and _sleep_confirm_overlay.visible:
		_sleep_confirm_overlay.hide()
	if _feedback_popup != null:
		_feedback_popup.cancel()
	_refresh_notebook(_manager.get_view_state())
	_notebook_panel.show()
	_sync_modal_lock()

func _refresh() -> void:
	if not is_inside_tree() or _manager == null or not is_instance_valid(_manager):
		return
	var state: Dictionary = _manager.get_view_state()
	var day := int(state.get("day", 1))
	var energy := int(state.get("energy", 3))
	var phase := str(state.get("phase", "DAY"))
	_day_label.text = "DAY %d / 7" % day
	if _energy_meter != null and _energy_meter.has_method("set_energy"):
		_energy_meter.set_energy(energy, 3)
	_energy_label.text = "%d / 3 Energy" % energy
	_phase_label.text = phase
	if _status_hint_label != null:
		if phase == "NIGHT":
			_status_hint_label.text = "Night settles over the corridor..."
		elif phase == "FINISHED":
			_status_hint_label.text = "Week complete."
		elif energy == 0:
			_status_hint_label.text = "Today's energy is spent - free chats remain, or Sleep."
		else:
			_status_hint_label.text = "Walking and chatting are free."

	var edges: Array[Dictionary] = state.get("friendships", [])
	if _friendship_lights == null:
		_friendship_lights = get_tree().get_first_node_in_group("friendship_lights") as StringLights
	if _friendship_lights != null and not _night_running:
		_friendship_lights.show_connections(edges)
	var active: bool = phase == "DAY"
	_set_doors_enabled(active)
	for resident in state.get("residents", []):
		var res_id := str(resident.get("id", ""))
		if _doors.has(res_id) and is_instance_valid(_doors[res_id]) and _doors[res_id].has_method("set_progress_state"):
			_doors[res_id].set_progress_state(
				bool(resident.get("interests_discovered", false)),
				int(resident.get("trust", 0)),
				int(resident.get("required_trust", 1))
			)
	if not _skip_next_dialogue_refresh and _dialogue_panel.visible:
		var resident := _resident_by_id(state, _selected_resident_id)
		if not resident.is_empty():
			_dialogue_panel.present(resident, state["residents"], phase, "", edges, energy)
	if _notebook_panel.visible:
		_refresh_notebook(state)
	if phase != "FINISHED":
		_ending_screen.hide()
	if phase == "DAY":
		_night_veil.modulate.a = 0.0
	_sync_modal_lock()

func _refresh_notebook(state: Dictionary) -> void:
	for child in _notebook_content.get_children():
		_notebook_content.remove_child(child)
		child.queue_free()
	var residents: Array = state.get("residents", [])
	var friendships: Array = state.get("friendships", [])
	var names_by_id := {}
	for res in residents:
		names_by_id[str(res.get("id", ""))] = str(res.get("name", "Resident"))
	for resident in residents:
		var res_id := str(resident.get("id", ""))
		var trust := _trust_description(int(resident.get("trust", 0)), int(resident.get("required_trust", 0)))
		var header := _make_label("Room %s - %s  (%s)" % [str(resident.get("room", "")), str(resident.get("name", "Resident")), trust], 15, JournalTheme.WALNUT)
		header.add_theme_stylebox_override("normal", JournalTheme.make_panel_style(JournalTheme.PAPER_INSET, JournalTheme.HONEY_OAK, 1, 6, 10.0, 4.0))

		var known := "Known interests: " + ", ".join(resident["interests"]) if resident.has("interests") else "Interests: Not yet discovered"
		var friend_names: Array[String] = []
		for edge in friendships:
			var a := str(edge.get("a", ""))
			var b := str(edge.get("b", ""))
			if a == res_id and names_by_id.has(b):
				friend_names.append(str(names_by_id[b]))
			elif b == res_id and names_by_id.has(a):
				friend_names.append(str(names_by_id[a]))
		var friends_text := "Friends: " + (", ".join(friend_names) if not friend_names.is_empty() else "None yet")
		var details := _make_label("%s\n%s" % [known, friends_text], 13, JournalTheme.ESPRESSO)
		details.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		details.add_theme_stylebox_override("normal", JournalTheme.make_panel_style(Color("f7efe0"), Color("d9c7ad"), 1, 6, 10.0, 6.0))

		_notebook_content.add_child(header)
		_notebook_content.add_child(details)

func _trust_description(trust: int, required: int) -> String:
	if trust <= 0:
		return "Acquaintance"
	if trust < required:
		return "Warming Up"
	return "Comfortable With You (Ready)"

func _sync_modal_lock() -> void:
	if not is_inside_tree() or _manager == null or not is_instance_valid(_manager):
		return
	var locked := _has_open_modal()
	var state: Dictionary = _manager.get_view_state()
	var active_day := str(state.get("phase", "")) == "DAY"
	var player := get_tree().get_first_node_in_group("player")
	if player != null and player.has_method("set_input_locked"):
		player.set_input_locked(locked)
	if _sleep_button != null:
		_sleep_button.disabled = (not active_day) or locked
	if _notebook_button != null:
		var block_notebook := (not active_day) or (_opening_overlay != null and _opening_overlay.visible) or (_ending_screen != null and _ending_screen.visible) or (_sleep_confirm_overlay != null and _sleep_confirm_overlay.visible)
		_notebook_button.disabled = block_notebook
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
	return (
		(_opening_overlay != null and _opening_overlay.visible)
		or (_dialogue_panel != null and _dialogue_panel.visible)
		or (_notebook_panel != null and _notebook_panel.visible)
		or (_sleep_confirm_overlay != null and _sleep_confirm_overlay.visible)
		or (_ending_screen != null and _ending_screen.visible)
	)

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
