extends PanelContainer
class_name DialoguePanel

signal listen_requested(resident_id: String)
signal help_requested(resident_id: String)
signal introduce_requested(first_id: String, second_id: String)
signal close_requested

@onready var _portrait: ResidentPortrait = $Content/ResidentHeader/PortraitFrame/ResidentPortrait
@onready var _name_label: Label = $Content/ResidentHeader/ResidentInfo/NameRow/ResidentName
@onready var _room_label: Label = $Content/ResidentHeader/ResidentInfo/NameRow/RoomLine
@onready var _trust_label: Label = $Content/ResidentHeader/ResidentInfo/TrustLine
@onready var _interest_label: Label = $Content/ResidentHeader/ResidentInfo/InterestLine
@onready var _friends_label: Label = $Content/ResidentHeader/ResidentInfo/FriendsLine
@onready var _dialogue_box: PanelContainer = $Content/DialogueBox
@onready var _dialogue_label: Label = $Content/DialogueBox/DialogueText
@onready var _introduce_hint: Label = $Content/IntroduceHint
@onready var _second_picker: OptionButton = $Content/IntroduceRow/SecondResident
@onready var _listen_button: Button = $Content/ActionRow/ListenButton
@onready var _help_button: Button = $Content/ActionRow/HelpButton
@onready var _introduce_button: Button = $Content/IntroduceRow/IntroduceButton
@onready var _close_button: Button = $Content/ActionRow/CloseButton

var _resident_id: String = ""
var _second_ids: Array[String] = []
var _last_selected_by_resident: Dictionary = {}
var _last_source_trusted: bool = false
var _last_residents: Array[Dictionary] = []
var _last_friendships: Array[Dictionary] = []
var _last_energy: int = 3

func _ready() -> void:
	add_theme_stylebox_override("panel", JournalTheme.make_panel_style(JournalTheme.PARCHMENT, JournalTheme.WALNUT, 2, 14, 22.0, 18.0))
	_dialogue_box.add_theme_stylebox_override("panel", JournalTheme.make_panel_style(JournalTheme.PAPER_INSET, JournalTheme.HONEY_OAK, 1, 10, 14.0, 10.0))
	_room_label.add_theme_stylebox_override("normal", JournalTheme.make_panel_style(JournalTheme.PAPER_INSET, JournalTheme.HONEY_OAK, 1, 6, 8.0, 2.0))
	JournalTheme.style_label(_name_label, 25, JournalTheme.ESPRESSO)
	JournalTheme.style_label(_room_label, 12, JournalTheme.HONEY_OAK)
	JournalTheme.style_label(_trust_label, 14, JournalTheme.WALNUT)
	JournalTheme.style_label(_interest_label, 14, JournalTheme.ESPRESSO)
	JournalTheme.style_label(_friends_label, 14, JournalTheme.MUTED_WALNUT)
	JournalTheme.style_label(_dialogue_label, 15, JournalTheme.ESPRESSO)
	JournalTheme.style_label(_introduce_hint, 13, JournalTheme.MUTED_WALNUT)
	JournalTheme.style_option_button(_second_picker)
	JournalTheme.style_button(_listen_button, false, false)
	JournalTheme.style_button(_help_button, false, false)
	JournalTheme.style_button(_introduce_button, true, false)
	JournalTheme.style_button(_close_button, false, false)
	_second_picker.item_selected.connect(_on_partner_selected)
	_listen_button.pressed.connect(func(): listen_requested.emit(_resident_id))
	_help_button.pressed.connect(func(): help_requested.emit(_resident_id))
	_introduce_button.pressed.connect(_on_introduce)
	_close_button.pressed.connect(func(): close_requested.emit())

func present(
	resident: Dictionary,
	residents: Array[Dictionary],
	phase: String,
	dialogue: String = "",
	friendships: Array[Dictionary] = [],
	energy: int = 3
) -> void:
	var previous_partner := selected_partner_id() if str(resident.get("id", "")) == _resident_id else str(_last_selected_by_resident.get(str(resident.get("id", "")), ""))
	_resident_id = str(resident.get("id", ""))
	_last_energy = energy
	_name_label.text = str(resident.get("name", "Resident"))
	_room_label.text = "ROOM %s" % str(resident.get("room", "—"))

	var trust := int(resident.get("trust", 0))
	var required := int(resident.get("required_trust", 0))
	var trusted := trust >= required
	if trusted:
		_trust_label.text = "Trust  ·  Comfortable With You (Ready to Meet Others)"
		_trust_label.add_theme_color_override("font_color", JournalTheme.SAGE.darkened(0.22))
	elif trust > 0:
		_trust_label.text = "Trust  ·  Warming Up"
		_trust_label.add_theme_color_override("font_color", JournalTheme.HONEY_OAK)
	else:
		_trust_label.text = "Trust  ·  Acquaintance"
		_trust_label.add_theme_color_override("font_color", JournalTheme.MUTED_WALNUT)

	var discovered := resident.has("interests")
	if discovered:
		_interest_label.text = "Known interests  ·  " + ", ".join(resident["interests"])
		_listen_button.text = "Recall Chat (Free)"
	else:
		_interest_label.text = "Interests not discovered yet (Listen to learn)"
		_listen_button.text = "Listen (1 Energy)" if energy > 0 else "Listen (Need 1 Energy)"

	if trusted:
		_help_button.text = "Spend Time (Free)"
	else:
		_help_button.text = "Help (1 Energy)" if energy > 0 else "Help (Need 1 Energy)"

	var current_friends := _friend_names_for(_resident_id, residents, friendships)
	_friends_label.text = "Friends: " + (", ".join(current_friends) if not current_friends.is_empty() else "None yet")

	_portrait.show_resident(_resident_id)
	_dialogue_label.text = dialogue if not dialogue.is_empty() else "The door opens a little. A quiet conversation begins."

	_second_picker.clear()
	_second_ids.clear()
	var restore_index := 0
	for other in residents:
		var other_id: String = str(other.get("id", ""))
		if other_id == _resident_id:
			continue
		var idx := _second_ids.size()
		_second_ids.append(other_id)
		var label := _format_partner_option(_resident_id, other, friendships)
		_second_picker.add_item(label)
		_second_picker.set_item_metadata(idx, other_id)
		if not previous_partner.is_empty() and other_id == previous_partner:
			restore_index = idx
	if _second_picker.item_count > 0:
		_second_picker.select(restore_index)
		_last_selected_by_resident[_resident_id] = _second_ids[restore_index]
	_last_source_trusted = trusted
	_last_residents = residents
	_last_friendships = friendships
	_update_introduce_guidance(trusted, residents, friendships)
	set_phase(phase)

func selected_partner_id() -> String:
	if _second_picker == null or _second_picker.selected < 0 or _second_picker.selected >= _second_picker.item_count:
		return ""
	return str(_second_picker.get_item_metadata(_second_picker.selected))

func set_dialogue(text: String) -> void:
	_dialogue_label.text = text

func set_phase(phase: String) -> void:
	var active := phase == "DAY"
	_listen_button.disabled = not active
	_help_button.disabled = not active
	_second_picker.disabled = not active or _second_picker.item_count == 0
	_introduce_button.disabled = not active or _second_picker.item_count == 0

func resident_id() -> String:
	return _resident_id

func _on_partner_selected(index: int) -> void:
	if index >= 0 and index < _second_picker.item_count and not _resident_id.is_empty():
		_last_selected_by_resident[_resident_id] = str(_second_picker.get_item_metadata(index))
		_update_introduce_guidance(_last_source_trusted, _last_residents, _last_friendships)

func _on_introduce() -> void:
	if _second_picker.selected < 0 or _second_picker.selected >= _second_picker.item_count:
		return
	var second_id: String = str(_second_picker.get_item_metadata(_second_picker.selected))
	if not _resident_id.is_empty():
		_last_selected_by_resident[_resident_id] = second_id
	introduce_requested.emit(_resident_id, second_id)

func _format_partner_option(source_id: String, other: Dictionary, friendships: Array[Dictionary]) -> String:
	var other_id: String = str(other.get("id", ""))
	var trust := int(other.get("trust", 0))
	var required := int(other.get("required_trust", 0))
	var trust_cue := "Ready" if trust >= required else ("Warming (needs trust)" if trust > 0 else "Needs trust")
	var interests_cue := ", ".join(other["interests"]) if other.has("interests") else "Interests unknown"
	var friends_cue := " · Friends" if _are_friends(source_id, other_id, friendships) else ""
	return "%s · %s · %s · %s%s" % [str(other.get("room", "")), str(other.get("name", "Resident")), trust_cue, interests_cue, friends_cue]

func _update_introduce_guidance(source_trusted: bool, residents: Array[Dictionary], friendships: Array[Dictionary]) -> void:
	var partner_id := selected_partner_id()
	if not source_trusted:
		_introduce_hint.text = "Build %s's trust first before introducing them (0 Energy if attempted early)." % _name_label.text
		_introduce_button.text = "Introduce (0 Energy)"
		return
	if not partner_id.is_empty() and _are_friends(_resident_id, partner_id, friendships):
		_introduce_hint.text = "They are already friends (0 Energy if attempted again)."
		_introduce_button.text = "Already Friends (0)"
		return
	for other in residents:
		if str(other.get("id", "")) == partner_id and int(other.get("trust", 0)) < int(other.get("required_trust", 0)):
			_introduce_hint.text = "%s also needs more trust first (0 Energy if attempted early)." % str(other.get("name", "They"))
			_introduce_button.text = "Introduce (0 Energy)"
			return
	_introduce_hint.text = "Introduce (1 Energy) — works if they share an interest; mismatches still spend 1 Energy."
	_introduce_button.text = "Introduce (1 Energy)" if _last_energy > 0 else "Need 1 Energy"

func _are_friends(first_id: String, second_id: String, friendships: Array[Dictionary]) -> bool:
	for edge in friendships:
		var a := str(edge.get("a", ""))
		var b := str(edge.get("b", ""))
		if (a == first_id and b == second_id) or (a == second_id and b == first_id):
			return true
	return false

func _friend_names_for(target_id: String, residents: Array[Dictionary], friendships: Array[Dictionary]) -> Array[String]:
	var names_by_id := {}
	for res in residents:
		names_by_id[str(res.get("id", ""))] = str(res.get("name", ""))
	var result: Array[String] = []
	for edge in friendships:
		var a := str(edge.get("a", ""))
		var b := str(edge.get("b", ""))
		if a == target_id and names_by_id.has(b):
			result.append(str(names_by_id[b]))
		elif b == target_id and names_by_id.has(a):
			result.append(str(names_by_id[a]))
	return result
