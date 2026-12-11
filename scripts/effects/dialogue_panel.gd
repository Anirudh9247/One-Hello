extends PanelContainer
class_name DialoguePanel

signal listen_requested(resident_id: String)
signal help_requested(resident_id: String)
signal introduce_requested(first_id: String, second_id: String)
signal close_requested

@onready var _portrait: ResidentPortrait = $Content/ResidentHeader/PortraitFrame/ResidentPortrait
@onready var _name_label: Label = $Content/ResidentHeader/ResidentInfo/ResidentName
@onready var _room_label: Label = $Content/ResidentHeader/ResidentInfo/RoomLine
@onready var _trust_label: Label = $Content/ResidentHeader/ResidentInfo/TrustLine
@onready var _interest_label: Label = $Content/ResidentHeader/ResidentInfo/InterestLine
@onready var _dialogue_label: Label = $Content/DialogueText
@onready var _second_picker: OptionButton = $Content/IntroduceRow/SecondResident
@onready var _listen_button: Button = $Content/ActionRow/ListenButton
@onready var _help_button: Button = $Content/ActionRow/HelpButton
@onready var _introduce_button: Button = $Content/IntroduceRow/IntroduceButton
@onready var _close_button: Button = $Content/ActionRow/CloseButton

var _resident_id: String = ""
var _second_ids: Array[String] = []

func _ready() -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = Color("29383deF")
	box.border_color = Color("cba879")
	box.set_border_width_all(2)
	box.set_corner_radius_all(12)
	box.set_content_margin_all(18)
	add_theme_stylebox_override("panel", box)
	_listen_button.pressed.connect(func(): listen_requested.emit(_resident_id))
	_help_button.pressed.connect(func(): help_requested.emit(_resident_id))
	_introduce_button.pressed.connect(_on_introduce)
	_close_button.pressed.connect(func(): close_requested.emit())

func present(resident: Dictionary, residents: Array[Dictionary], phase: String, dialogue: String = "") -> void:
	_resident_id = str(resident.get("id", ""))
	_name_label.text = str(resident.get("name", "Resident"))
	_room_label.text = "ROOM %s" % str(resident.get("room", "—"))
	var trust := int(resident.get("trust", 0))
	var required := int(resident.get("required_trust", 0))
	var trust_state := "Acquaintance" if trust <= 0 else ("Warming up" if trust < required else "Comfortable with you")
	_trust_label.text = "Trust  ·  " + trust_state
	if resident.has("interests"):
		_interest_label.text = "Known interests  ·  " + ", ".join(resident["interests"])
	else:
		_interest_label.text = "Interests not discovered yet"
	_portrait.show_resident(_resident_id)
	_dialogue_label.text = dialogue if not dialogue.is_empty() else "The door opens a little. A quiet conversation begins."
	_second_picker.clear()
	_second_ids.clear()
	for other in residents:
		var other_id: String = str(other.get("id", ""))
		if other_id == _resident_id:
			continue
		_second_ids.append(other_id)
		_second_picker.add_item("%s  ·  %s" % [str(other.get("room", "")), str(other.get("name", "Resident"))])
		_second_picker.set_item_metadata(_second_picker.item_count - 1, other_id)
	if _second_picker.item_count > 0:
		_second_picker.select(0)
	set_phase(phase)

func set_dialogue(text: String) -> void:
	_dialogue_label.text = text

func set_phase(phase: String) -> void:
	var active := phase == "DAY"
	_listen_button.disabled = not active
	_help_button.disabled = not active
	_introduce_button.disabled = not active or _second_picker.item_count == 0

func resident_id() -> String:
	return _resident_id

func _on_introduce() -> void:
	if _second_picker.selected < 0 or _second_picker.selected >= _second_picker.item_count:
		return
	var second_id: String = str(_second_picker.get_item_metadata(_second_picker.selected))
	introduce_requested.emit(_resident_id, second_id)
