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
	player.global_position = Vector2(106, 566)
	await physics_frame
	await physics_frame
	_check(is_instance_valid(player._interaction_target) and str(player._interaction_target.get_meta("resident_id", "")) == "arjun", "moving into resident proximity selects that door")
	var energy_before: int = manager.get_view_state()["energy"]
	Input.action_press("interact")
	await physics_frame
	Input.action_release("interact")
	await process_frame
	var conversation := hud.get_node("ExperienceHUD/Conversation")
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
	manager.start_game()
	scene.queue_free()
	await process_frame
	if _failures == 0:
		print("PASS: all production integration checks")
		quit(0)
	else:
		printerr("FAIL: %d production integration check(s)" % _failures)
		quit(1)
