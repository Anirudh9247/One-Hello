class_name ResidentData
extends RefCounted

const RESIDENT_IDS: Array[String] = ["arjun", "kabir", "meera", "rohan", "diya", "sana"]
const DEFINITIONS: Dictionary = {
	"arjun": {"name": "Arjun", "room": "101", "interests": ["music", "gaming"], "required_trust": 2},
	"kabir": {"name": "Kabir", "room": "102", "interests": ["music", "cricket"], "required_trust": 1},
	"meera": {"name": "Meera", "room": "103", "interests": ["music", "art"], "required_trust": 2},
	"rohan": {"name": "Rohan", "room": "104", "interests": ["cricket", "gaming"], "required_trust": 1},
	"diya": {"name": "Diya", "room": "105", "interests": ["reading", "art"], "required_trust": 1},
	"sana": {"name": "Sana", "room": "106", "interests": ["art", "gaming"], "required_trust": 2}
}

var _residents: Dictionary = {}

func _init() -> void:
	reset()

func reset() -> void:
	_residents.clear()
	for resident_id in RESIDENT_IDS:
		var state: Dictionary = DEFINITIONS[resident_id].duplicate(true)
		state["trust"] = 0
		state["interests_discovered"] = false
		_residents[resident_id] = state

func has_resident(resident_id: String) -> bool:
	return _residents.has(resident_id)

func get_resident(resident_id: String) -> Dictionary:
	if not has_resident(resident_id):
		return {}
	return _residents[resident_id].duplicate(true)

func get_resident_ids() -> Array[String]:
	return RESIDENT_IDS.duplicate()

func discover_interests(resident_id: String) -> bool:
	if not has_resident(resident_id):
		return false
	var state: Dictionary = _residents[resident_id]
	if bool(state["interests_discovered"]):
		return false
	state["interests_discovered"] = true
	return true

func increase_trust(resident_id: String) -> bool:
	if not has_resident(resident_id):
		return false
	var state: Dictionary = _residents[resident_id]
	var trust: int = int(state["trust"])
	var threshold: int = int(state["required_trust"])
	if trust >= threshold:
		return false
	state["trust"] = trust + 1
	return true

func meets_trust_threshold(resident_id: String) -> bool:
	if not has_resident(resident_id):
		return false
	var state: Dictionary = _residents[resident_id]
	return int(state["trust"]) >= int(state["required_trust"])

func are_compatible(first_id: String, second_id: String) -> bool:
	if not has_resident(first_id) or not has_resident(second_id):
		return false
	var first_interests: Array = _residents[first_id]["interests"]
	var second_interests: Array = _residents[second_id]["interests"]
	for interest in first_interests:
		if second_interests.has(interest):
			return true
	return false
