extends SceneTree

const PRODUCTION_SCENE: PackedScene = preload("res://scenes/hostel.tscn")
const RESIDENT_IDS: Array[String] = ["arjun", "kabir", "meera", "rohan", "diya", "sana"]

var _failures: int = 0

func _init() -> void:
	call_deferred("_run")

func _check(condition: bool, label: String) -> void:
	if condition:
		print("PASS: ", label)
	else:
		printerr("FAIL: ", label)
		_failures += 1

func _run() -> void:
	var scene := PRODUCTION_SCENE.instantiate()
	root.add_child(scene)
	await process_frame
	await physics_frame
	var manager: Node = root.get_node("GameManager")
	var player := scene.get_node("Player") as CharacterBody2D
	var hud := scene.get_node("HUD")
	_check(scene.get_node("Corridor") != null and scene.get_node("Corridor/Background").texture != null, "production scene loads the Member B corridor background")
	_check(player != null and player.is_in_group("player"), "production player is available to the experience layer")
	_check(scene.get_node("HUD/ExperienceHUD") != null, "production HUD constructs")
	var doors := get_nodes_in_group("resident_doors")
	_check(doors.size() == RESIDENT_IDS.size(), "all six production resident doors register")
	var valid_bindings := true
	for door in doors:
		var id := str(door.get("resident_id"))
		var area := door.get_node("InteractionArea") as Area2D
		valid_bindings = valid_bindings and RESIDENT_IDS.has(id) and area.is_in_group("resident_door") and str(area.get_meta("resident_id", "")) == id and area.collision_layer == 2 and area.collision_mask == 1
	_check(valid_bindings, "each door area exposes collision layer, group, and matching resident ID metadata")
	_check(player.get_node("InteractionArea").collision_mask == 2, "player interaction sensor detects resident door layer")
	var lights := scene.get_node("Corridor/FriendshipLights")
	_check(lights.is_in_group("friendship_lights"), "corridor friendship lights register for HUD updates")
	manager.start_game()
	var interests_hidden := true
	for resident in manager.get_view_state()["residents"]:
		interests_hidden = interests_hidden and not resident.has("interests")
	_check(interests_hidden, "production UI starts with undiscovered interests hidden")
	_check(hud._opening_overlay.visible and player._input_locked, "opening title overlay is visible on launch and locks player input")
	player.global_position = Vector2(106, 566)
	await physics_frame
	await physics_frame
	Input.action_press("interact")
	await physics_frame
	Input.action_release("interact")
	await process_frame
	var conversation := hud.get_node("ExperienceHUD/Conversation")
	_check(not conversation.visible and manager.get_view_state()["energy"] == 3 and manager.get_view_state()["day"] == 1, "opening overlay blocks E interaction and preserves day and energy")
	hud._move_in_button.pressed.emit()
	await physics_frame
	await physics_frame
	_check(not hud._opening_overlay.visible and not player._input_locked, "Move In dismisses opening overlay and unlocks player")
	_check(is_instance_valid(player._interaction_target) and str(player._interaction_target.get_meta("resident_id", "")) == "arjun", "moving into resident proximity selects that door")
	var energy_before: int = manager.get_view_state()["energy"]
	Input.action_press("interact")
	await physics_frame
	Input.action_release("interact")
	await process_frame
	_check(conversation.visible and conversation.resident_id() == "arjun", "E opens the nearby resident conversation through the player signal")
	_check(manager.get_view_state()["energy"] == energy_before, "opening a conversation does not spend gameplay energy")
	_check(player._input_locked, "conversation modal locks player movement and interaction")
	_check(hud._sleep_button.disabled, "sleep cannot bypass an open conversation modal")
	conversation.listen_requested.emit("arjun")
	await process_frame
	_check(manager.get_view_state()["residents"][0].has("interests"), "conversation Listen action reveals interests through GameManager")
	_check(str(conversation._interest_label.text).begins_with("Known interests"), "conversation displays interests only after discovery")
	conversation.close_requested.emit()
	await process_frame
	_check(not conversation.visible and not player._input_locked, "closing conversation releases modal input lock")
	var notebook: Control = hud.get_node("ExperienceHUD/ResidentNotebook")
	hud._toggle_notebook()
	_check(notebook.visible and player._input_locked, "notebook modal locks player movement")
	hud._close_notebook()
	_check(not player._input_locked, "closing notebook releases player movement lock")
	_check(str(lights._connections) == str(manager.get_view_state()["friendships"]), "friendship lights reflect authoritative manager graph")
	hud._toggle_notebook()
	var resident_lines: Array = hud._notebook_content.get_children()
	_check(not resident_lines.is_empty() and not str(resident_lines[1].text).contains("Trust 0 /"), "production notebook uses qualitative trust and avoids numerical graph counts")
	hud._close_notebook()
	await process_frame

	await _test_spawn_and_six_door_prompt_sync(scene, manager, player, hud, conversation)
	await _test_modal_and_phase_prompt_suppression(manager, player, hud, conversation)
	await _test_stage_b_ui_behaviors(manager, player, hud, conversation)
	await _test_stage_c_lighting_and_door_progress(scene, manager, hud)
	await _test_stage_c_closure_and_stage_d_prep(scene, manager, player, hud, conversation)
	await _test_web_safe_glyphs_and_energy_meter(scene, manager, hud, conversation)
	await _test_ui_night_lifecycle_and_stale_callbacks(scene, manager, hud)

	manager.start_game()
	scene.queue_free()
	await process_frame
	if _failures == 0:
		print("PASS: all production integration checks")
		quit(0)
	else:
		printerr("FAIL: %d production integration check(s)" % _failures)
		quit(1)

func _door_map() -> Dictionary:
	var result := {}
	for door in get_nodes_in_group("resident_doors"):
		result[str(door.get("resident_id"))] = door
	return result

func _selected_doors(doors: Dictionary) -> Array[String]:
	var selected: Array[String] = []
	for id in RESIDENT_IDS:
		if doors.has(id) and doors[id]._is_selected:
			selected.append(id)
	return selected

func _prompted_doors(doors: Dictionary) -> Array[String]:
	var prompted: Array[String] = []
	for id in RESIDENT_IDS:
		if doors.has(id) and doors[id].get_node("InteractionPrompt").visible:
			prompted.append(id)
	return prompted

func _test_spawn_and_six_door_prompt_sync(_scene: Node, manager: Node, player: CharacterBody2D, hud: Node, conversation: Node) -> void:
	manager.start_game()
	player.global_position = Vector2(640, 566)
	await physics_frame
	await physics_frame
	var doors := _door_map()
	_check(player.get_interaction_target_id() == "", "spawn position between doors starts with no selected resident target")
	_check(_selected_doors(doors).is_empty() and _prompted_doors(doors).is_empty(), "spawn position shows no door highlight or E prompt")

	for id in RESIDENT_IDS:
		var door: Node2D = doors[id]
		player.global_position = Vector2(door.global_position.x, 566)
		await physics_frame
		await physics_frame
		_check(player.get_interaction_target_id() == id, "standing at door %s selects that resident" % id)
		_check(_selected_doors(doors) == [id] and _prompted_doors(doors) == [id], "highlight and E prompt agree exclusively on %s" % id)
		Input.action_press("interact")
		await physics_frame
		Input.action_release("interact")
		await process_frame
		_check(conversation.visible and conversation.resident_id() == id, "E opens conversation for %s" % id)
		conversation.close_requested.emit()
		await process_frame

	# Move from Arjun (106) into neutral gap (213) then to Kabir (320)
	player.global_position = Vector2(106, 566)
	await physics_frame
	await physics_frame
	_check(_prompted_doors(doors) == ["arjun"], "moving back to arjun shows only arjun prompt")
	player.global_position = Vector2(213, 566)
	await physics_frame
	await physics_frame
	_check(player.get_interaction_target_id() == "" and _selected_doors(doors).is_empty() and _prompted_doors(doors).is_empty(), "neutral gap between adjacent doors clears selection and prompt")
	player.global_position = Vector2(320, 566)
	await physics_frame
	await physics_frame
	_check(player.get_interaction_target_id() == "kabir" and _selected_doors(doors) == ["kabir"] and _prompted_doors(doors) == ["kabir"], "moving to adjacent door kabir updates highlight and prompt")

func _test_modal_and_phase_prompt_suppression(manager: Node, player: CharacterBody2D, hud: Node, conversation: Node) -> void:
	var doors := _door_map()
	player.global_position = Vector2(106, 566)
	await physics_frame
	await physics_frame
	_check(_prompted_doors(doors) == ["arjun"], "prompt is visible at door before opening modal")
	Input.action_press("interact")
	await physics_frame
	Input.action_release("interact")
	await process_frame
	_check(conversation.visible and _selected_doors(doors).is_empty() and _prompted_doors(doors).is_empty(), "open conversation suppresses door highlight and prompt")
	conversation.close_requested.emit()
	await process_frame
	_check(not conversation.visible and _selected_doors(doors) == ["arjun"] and _prompted_doors(doors) == ["arjun"], "closing conversation restores nearby door highlight and prompt")

	hud._toggle_notebook()
	await process_frame
	_check(_selected_doors(doors).is_empty() and _prompted_doors(doors).is_empty(), "open notebook suppresses door highlight and prompt")
	hud._close_notebook()
	await process_frame
	_check(_selected_doors(doors) == ["arjun"] and _prompted_doors(doors) == ["arjun"], "closing notebook restores nearby door highlight and prompt")

	manager.sleep()
	await process_frame
	await physics_frame
	_check(_selected_doors(doors).is_empty() and _prompted_doors(doors).is_empty(), "NIGHT phase suppresses door highlight and prompt")
	manager.complete_night()
	for _i in range(6):
		manager.sleep()
		manager.complete_night()
	await process_frame
	await physics_frame
	_check(manager.get_view_state()["phase"] == "FINISHED" and _selected_doors(doors).is_empty() and _prompted_doors(doors).is_empty(), "FINISHED phase suppresses door highlight and prompt")

func _test_ui_night_lifecycle_and_stale_callbacks(_scene: Node, manager: Node, hud: Node) -> void:
	# 1. Night without ripple through UI sleep execution
	manager.start_game()
	await process_frame
	var start_ms := Time.get_ticks_msec()
	hud._execute_sleep()
	var day_advanced := await _wait_for_day_or_finish(manager, 5.0)
	var elapsed_no_ripple := float(Time.get_ticks_msec() - start_ms) / 1000.0
	var state: Dictionary = manager.get_view_state()
	_check(day_advanced and state["day"] == 2 and state["phase"] == "DAY", "night without ripple completes through UI lifecycle")
	_check(elapsed_no_ripple >= 1.5 and elapsed_no_ripple < 5.0, "night without ripple completes in normal duration (%.2fs) without 30s timeout" % elapsed_no_ripple)
	_check(not manager.complete_night(), "duplicate complete_night after UI completion is rejected")

	# 2. Night with ripple through UI sleep button (energy == 0 skips confirmation)
	manager.help_resident("arjun")
	manager.help_resident("arjun")
	manager.help_resident("kabir")
	hud._on_sleep_pressed()
	await _wait_for_day_or_finish(manager, 5.0)
	manager.help_resident("meera")
	manager.help_resident("meera")
	manager.introduce("arjun", "kabir")
	hud._on_sleep_pressed()
	await _wait_for_day_or_finish(manager, 5.0)
	manager.introduce("kabir", "meera")
	start_ms = Time.get_ticks_msec()
	hud._execute_sleep()
	var ripple_completed := await _wait_for_day_or_finish(manager, 5.0)
	var elapsed_ripple := float(Time.get_ticks_msec() - start_ms) / 1000.0
	state = manager.get_view_state()
	var has_arjun_meera := false
	for edge in state["friendships"]:
		if edge["a"] == "arjun" and edge["b"] == "meera":
			has_arjun_meera = true
	_check(ripple_completed and state["day"] == 5 and has_arjun_meera, "night with ripple completes through UI lifecycle and applies arjun-meera ripple")
	_check(elapsed_ripple >= 1.5 and elapsed_ripple < 5.0, "night with ripple completes in normal duration (%.2fs) without 30s timeout" % elapsed_ripple)

	# 3. Restart invalidation while night animation is pending
	hud._execute_sleep()
	await process_frame
	var pending_token: int = hud._night_generation
	manager.start_game()
	await process_frame
	hud._finish_night_sequence(pending_token)
	hud._execute_sleep()
	await process_frame
	hud._finish_night_sequence(pending_token)
	state = manager.get_view_state()
	_check(state["phase"] == "NIGHT" and state["day"] == 1, "stale callback from restarted game cannot advance subsequent night")
	var second_ok := await _wait_for_day_or_finish(manager, 5.0)
	_check(second_ok and manager.get_view_state()["day"] == 2, "current night after restart still completes normally through UI")

	# 4. Timeout followed by delayed visual callback cannot advance a later night
	hud._execute_sleep()
	await process_frame
	var timed_out_token: int = hud._night_generation
	_check(manager.complete_night(), "simulated timeout completes active night")
	await process_frame
	hud._finish_night_sequence(timed_out_token)
	_check(manager.get_view_state()["day"] == 3 and manager.get_view_state()["phase"] == "DAY", "delayed callback after timeout does not double-advance day")
	hud._execute_sleep()
	await process_frame
	hud._finish_night_sequence(timed_out_token)
	_check(manager.get_view_state()["phase"] == "NIGHT" and manager.get_view_state()["day"] == 3, "delayed callback after timeout cannot advance a subsequent night")
	await _wait_for_day_or_finish(manager, 5.0)

func _test_stage_b_ui_behaviors(manager: Node, player: CharacterBody2D, hud: Node, conversation: Node) -> void:
	manager.start_game()
	hud._dismiss_opening()
	player.global_position = Vector2(106, 566)
	await physics_frame
	await physics_frame
	Input.action_press("interact")
	await physics_frame
	Input.action_release("interact")
	await process_frame

	# Cost labels before Listen & Help
	_check(conversation._listen_button.text.contains("1 Energy") and conversation._help_button.text.contains("1 Energy"), "unvisited dialogue shows 1 Energy cost on Listen and Help")
	# Hidden interests remain absent in partner selector and notebook
	var hidden_leaked := false
	for i in range(conversation._second_picker.item_count):
		var opt_text: String = str(conversation._second_picker.get_item_text(i)).to_lower()
		if opt_text.contains("cricket") or opt_text.contains("reading") or opt_text.contains("music"):
			hidden_leaked = true
	_check(not hidden_leaked, "partner selector never exposes undiscovered interests")

	# Select Sana (index 4), Listen + Help, verify selection persists and free/ready labels appear
	conversation._second_picker.select(4)
	conversation._on_partner_selected(4)
	conversation.listen_requested.emit("arjun")
	await process_frame
	_check(conversation.selected_partner_id() == "sana", "partner selection persists after Listen action")
	_check(not hud._feedback_popup.visible, "redundant notification toast is suppressed while dialogue is open")
	_check(conversation._listen_button.text.contains("Recall Chat") and conversation._listen_button.text.contains("Free"), "discovered resident shows Recall Chat (Free)")
	conversation.help_requested.emit("arjun")
	await process_frame
	conversation.help_requested.emit("arjun")
	await process_frame
	_check(conversation._help_button.text.contains("Free") and conversation._trust_label.text.contains("Ready to Meet Others"), "threshold trust shows Free Help and Ready to Meet Others cue")
	_check(conversation.selected_partner_id() == "sana", "partner selection persists after Help actions")

	# Modal exclusivity: opening Notebook closes Conversation; Esc closes Notebook
	hud._toggle_notebook()
	await process_frame
	_check(hud._notebook_panel.visible and not conversation.visible and player._input_locked, "opening notebook closes dialogue cleanly and maintains input lock")
	var esc_press := InputEventAction.new()
	esc_press.action = "ui_cancel"
	esc_press.pressed = true
	Input.parse_input_event(esc_press)
	await process_frame
	var esc_release := InputEventAction.new()
	esc_release.action = "ui_cancel"
	esc_release.pressed = false
	Input.parse_input_event(esc_release)
	await process_frame
	_check(not hud._notebook_panel.visible and not player._input_locked, "Escape closes open notebook and releases player input lock")

	# Sleep confirmation when energy > 0 (on new day with 3 energy), cancel, then confirm
	manager.start_game()
	await process_frame
	hud._on_sleep_pressed()
	await process_frame
	_check(hud._sleep_confirm_overlay.visible and player._input_locked and manager.get_view_state()["phase"] == "DAY", "sleeping with remaining energy opens confirmation overlay without advancing phase")
	hud._cancel_sleep_confirm()
	await process_frame
	_check(not hud._sleep_confirm_overlay.visible and not player._input_locked and manager.get_view_state()["phase"] == "DAY", "cancelling sleep confirmation keeps day active")
	hud._on_sleep_pressed()
	await process_frame
	hud._confirm_sleep()
	_check(manager.get_view_state()["phase"] == "NIGHT", "confirming sleep transitions to NIGHT")
	await _wait_for_day_or_finish(manager, 5.0)

	# Energy == 0 skips sleep confirmation and builds Notebook friendship accuracy check
	manager.help_resident("arjun")
	manager.help_resident("arjun")
	manager.help_resident("kabir")
	hud._on_sleep_pressed()
	_check(not hud._sleep_confirm_overlay.visible and manager.get_view_state()["phase"] == "NIGHT", "sleeping with 0 energy skips confirmation directly")
	await _wait_for_day_or_finish(manager, 5.0)
	manager.introduce("arjun", "kabir")
	hud._toggle_notebook()
	await process_frame
	var nb_children: Array = hud._notebook_content.get_children()
	var arjun_details := str(nb_children[1].text)
	var kabir_details := str(nb_children[3].text)
	_check(arjun_details.contains("Friends: Kabir") and kabir_details.contains("Friends: Arjun"), "notebook lists accurate existing friend names")
	_check(not arjun_details.contains("cricket") and not kabir_details.contains("music"), "notebook keeps undiscovered interests hidden even after friendship")
	hud._close_notebook()

	# Notification cancelled on game finish
	hud._feedback_popup.present("Test toast", true, 5.0)
	await process_frame
	for _i in range(5):
		manager.sleep()
		manager.complete_night()
	await process_frame
	_check(hud._ending_screen.visible and not hud._feedback_popup.visible, "ending screen cancels lingering notifications")
	hud._on_restart_requested()
	await process_frame
	_check(not hud._ending_screen.visible and not hud._opening_overlay.visible and manager.get_view_state()["day"] == 1, "restart resets to Day 1 without re-showing title overlay")

func _test_stage_c_lighting_and_door_progress(scene: Node, manager: Node, hud: Node) -> void:
	manager.start_game()
	await process_frame
	var lights := scene.get_node("Corridor/FriendshipLights") as Node2D
	var world_veil := scene.get_node("Corridor/NightVeil") as ColorRect
	_check(world_veil != null and world_veil.is_in_group("night_veil") and world_veil.z_index < lights.z_index, "night veil renders behind corridor friendship lights")
	_check(hud._night_veil == world_veil and is_zero_approx(world_veil.modulate.a), "UIManager binds world NightVeil and starts clear in DAY")

	var doors := _door_map()
	var arjun_door: Node = doors["arjun"]
	var kabir_door: Node = doors["kabir"]
	_check(not arjun_door._interests_discovered and arjun_door._trust_level == 0, "doors start with no discovered-interest or trust progress cues")
	manager.listen("arjun")
	await process_frame
	_check(arjun_door._interests_discovered and not kabir_door._interests_discovered, "listen updates discovered-interest indicator exclusively on target door")
	manager.help_resident("arjun")
	await process_frame
	_check(arjun_door._trust_level == 1 and arjun_door._trust_level < arjun_door._required_trust, "partial help sets intermediate trust indicator state")
	manager.help_resident("arjun")
	await process_frame
	_check(arjun_door._trust_level >= arjun_door._required_trust and kabir_door._trust_level == 0, "reaching trust threshold sets ready trust indicator on target door only")

	hud._on_sleep_pressed()
	await create_timer(0.75).timeout
	_check(world_veil.modulate.a > 0.5 and lights.z_index > world_veil.z_index, "night phase dims corridor behind undimmed friendship lights")
	await _wait_for_day_or_finish(manager, 5.0)
	_check(is_zero_approx(world_veil.modulate.a), "returning to DAY clears world NightVeil alpha")

func _test_stage_c_closure_and_stage_d_prep(scene: Node, manager: Node, player: CharacterBody2D, hud: Node, conversation: Node) -> void:
	# 1. Dynamic Introduce cost labels & energy-0 cues
	manager.start_game()
	hud._dismiss_opening()
	player.global_position = Vector2(106, 566)
	await physics_frame
	await physics_frame
	Input.action_press("interact")
	await physics_frame
	Input.action_release("interact")
	await process_frame
	_check(conversation._introduce_button.text == "Introduce (0 Energy)", "untrusted dialogue shows Introduce (0 Energy)")
	conversation.help_requested.emit("arjun")
	await process_frame
	conversation.help_requested.emit("arjun")
	await process_frame
	# Select Meera (untrusted -> 0 Energy)
	conversation._second_picker.select(1)
	conversation._on_partner_selected(1)
	_check(conversation._introduce_button.text == "Introduce (0 Energy)", "untrusted partner shows Introduce (0 Energy)")
	# Listen Arjun -> 0 energy left, partner Kabir untrusted still 0 Energy, Listen/Help on untrusted show Need 1 Energy
	conversation.listen_requested.emit("arjun")
	await process_frame
	_check(conversation._listen_button.text.contains("Free") and conversation._help_button.text.contains("Free"), "free repeat buttons remain Free even at 0 energy")
	conversation.close_requested.emit()
	await process_frame
	# Next day: build Kabir trust -> both trusted with energy > 0 shows Introduce (1 Energy); spend remaining energy -> Need 1 Energy
	hud._execute_sleep()
	await _wait_for_day_or_finish(manager, 5.0)
	manager.help_resident("kabir")
	player.global_position = Vector2(106, 566)
	await physics_frame
	await physics_frame
	Input.action_press("interact")
	await physics_frame
	Input.action_release("interact")
	await process_frame
	conversation._second_picker.select(0)
	conversation._on_partner_selected(0)
	_check(conversation._introduce_button.text == "Introduce (1 Energy)", "trusted unbefriended pair with energy shows Introduce (1 Energy)")
	# Introduce Arjun-Kabir -> becomes friends -> Already Friends (0)
	conversation.introduce_requested.emit("arjun", "kabir")
	await process_frame
	_check(conversation._introduce_button.text == "Already Friends (0)", "existing friendship shows Already Friends (0)")
	# Switch to Meera after building Meera trust on next day with 0 energy left -> Need 1 Energy
	conversation.close_requested.emit()
	await process_frame
	manager.listen("kabir")
	hud._execute_sleep()
	await _wait_for_day_or_finish(manager, 5.0)
	manager.help_resident("meera")
	manager.help_resident("meera")
	manager.listen("rohan")
	player.global_position = Vector2(106, 566)
	await physics_frame
	await physics_frame
	Input.action_press("interact")
	await physics_frame
	Input.action_release("interact")
	await process_frame
	conversation._second_picker.select(1)
	conversation._on_partner_selected(1)
	_check(conversation._introduce_button.text == "Need 1 Energy", "trusted eligible pair at 0 energy shows Need 1 Energy")
	conversation.close_requested.emit()
	await process_frame

	# 2. Static portrait does not run per-frame _process redraws
	var portrait_art: Node = conversation.get_node("Content/ResidentHeader/PortraitFrame/ResidentPortrait/ResidentArt")
	_check(not portrait_art.is_processing(), "static portrait disables per-frame _process redraws")

	# 3. Protagonist scale preserved when facing left/right & SpriteFrames idle/walk + ground anchor
	var p_visual := player.get_node("ProtagonistVisual") as Node2D
	var initial_scale_y: float = absf(p_visual.scale.y)
	Input.action_press("move_left")
	await physics_frame
	await physics_frame
	Input.action_release("move_left")
	_check(is_equal_approx(absf(p_visual.scale.x), initial_scale_y) and p_visual.scale.x < 0.0, "moving left preserves uniform sprite scale magnitude")
	var frames := SpriteFrames.new()
	var img := Image.create(80, 190, false, Image.FORMAT_RGBA8)
	var tex := ImageTexture.create_from_image(img)
	frames.add_animation("idle")
	frames.add_frame("idle", tex)
	frames.add_animation("walk")
	frames.add_frame("walk", tex)
	p_visual.set_sprite_frames(frames)
	var anim_sprite := p_visual.get_node_or_null("IllustratedSprite") as AnimatedSprite2D
	_check(anim_sprite != null and not anim_sprite.centered and is_equal_approx(anim_sprite.offset.x, -40.0) and is_equal_approx(anim_sprite.offset.y, -190.0), "SpriteFrames uses bottom-center ground anchor")
	Input.action_press("move_right")
	await physics_frame
	_check(anim_sprite.animation == "walk", "walking switches SpriteFrames to walk animation")
	Input.action_release("move_right")
	await physics_frame
	_check(anim_sprite.animation == "idle", "stopping returns SpriteFrames to idle animation")
	p_visual.set_sprite_frames(null)

	# 4. Warmer victory veil & preserved lights visibility
	hud._ending_screen.show_ending(true, {"listen_actions": 6, "help_actions": 9, "introduction_attempts": 6, "nights_completed": 6})
	_check(hud._ending_screen._veil.color.a < 0.55 and hud._ending_screen._card_margin.get_theme_constant("margin_top") > 0, "victory ending uses lighter warm veil and leaves top lights visible")
	hud._ending_screen.hide()
	manager.start_game()
	await process_frame

func _is_ascii_only(text: String) -> bool:
	for i in range(text.length()):
		if text.unicode_at(i) > 127:
			return false
	return true

func _collect_ui_ascii_ok(node: Node) -> bool:
	if node is Label:
		if not _is_ascii_only((node as Label).text):
			return false
	elif node is Button:
		if not _is_ascii_only((node as Button).text):
			return false
	if node is OptionButton:
		var opt := node as OptionButton
		for idx in range(opt.item_count):
			if not _is_ascii_only(opt.get_item_text(idx)):
				return false
	for child in node.get_children():
		if not _collect_ui_ascii_ok(child):
			return false
	return true

func _test_web_safe_glyphs_and_energy_meter(scene: Node, manager: Node, hud: Node, conversation: Node) -> void:
	manager.start_game()
	await process_frame
	_check(hud._energy_meter != null and hud._energy_meter._energy == 3 and hud._energy_label.text == "3 / 3 Energy", "ChaiEnergyMeter and numeric energy indicator initialize at 3")
	manager.listen("arjun")
	await process_frame
	_check(hud._energy_meter._energy == 2 and hud._energy_label.text == "2 / 3 Energy", "ChaiEnergyMeter and numeric label update together when spending energy")
	manager.listen("kabir")
	manager.listen("meera")
	await process_frame
	_check(hud._energy_meter._energy == 0 and hud._energy_label.text == "0 / 3 Energy", "ChaiEnergyMeter reflects 0 remaining energy")

	var state: Dictionary = manager.get_view_state()
	conversation.present(state["residents"][0], state["residents"], "DAY", "", state["friendships"], 0)
	hud._refresh_notebook(state)
	hud._ending_screen.show_ending(true, state["statistics"])
	_check(_collect_ui_ascii_ok(scene), "all production HUD, door, dialogue, notebook, and ending strings use Web-safe ASCII characters")
	hud._ending_screen.hide()
	manager.start_game()
	await process_frame

func _wait_for_day_or_finish(manager: Node, max_seconds: float) -> bool:
	var deadline := Time.get_ticks_msec() + int(max_seconds * 1000.0)
	while Time.get_ticks_msec() < deadline:
		var phase := str(manager.get_view_state()["phase"])
		if phase != "NIGHT":
			return true
		await process_frame
	return false
