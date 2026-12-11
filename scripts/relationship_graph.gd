class_name RelationshipGraph
extends RefCounted

signal friendship_created(a: String, b: String)

const RESIDENT_IDS: Array[String] = ["arjun", "kabir", "meera", "rohan", "diya", "sana"]
var _adjacency: Dictionary = {}

func _init() -> void:
	reset()

func reset() -> void:
	_adjacency.clear()
	for resident_id in RESIDENT_IDS:
		_adjacency[resident_id] = []

func has_friendship(first_id: String, second_id: String) -> bool:
	return _adjacency.has(first_id) and _adjacency.has(second_id) and _adjacency[first_id].has(second_id)

func get_friends(resident_id: String) -> Array[String]:
	if not _adjacency.has(resident_id):
		return []
	var result: Array[String] = []
	for friend_id in _adjacency[resident_id]:
		result.append(friend_id)
	return result

func get_friendships() -> Array[Dictionary]:
	var pairs: Array[Dictionary] = []
	for first_index in range(RESIDENT_IDS.size()):
		var first_id: String = RESIDENT_IDS[first_index]
		for second_index in range(first_index + 1, RESIDENT_IDS.size()):
			var second_id: String = RESIDENT_IDS[second_index]
			if has_friendship(first_id, second_id):
				pairs.append({"a": first_id, "b": second_id})
	return pairs

func evaluate_introduction(first_id: String, second_id: String, residents: ResidentData) -> Dictionary:
	if not residents.has_resident(first_id) or not residents.has_resident(second_id):
		return {"ok": false, "code": "invalid_resident", "energy_cost": 0}
	if first_id == second_id:
		return {"ok": false, "code": "self_introduction", "energy_cost": 0}
	if has_friendship(first_id, second_id):
		return {"ok": false, "code": "duplicate_friendship", "energy_cost": 0}
	if not residents.meets_trust_threshold(first_id) or not residents.meets_trust_threshold(second_id):
		return {"ok": false, "code": "insufficient_trust", "energy_cost": 0}
	return {
		"ok": true,
		"code": "compatible" if residents.are_compatible(first_id, second_id) else "incompatible",
		"compatible": residents.are_compatible(first_id, second_id),
		"energy_cost": 1
	}

func try_introduce(first_id: String, second_id: String, residents: ResidentData) -> Dictionary:
	var evaluation: Dictionary = evaluate_introduction(first_id, second_id, residents)
	if not bool(evaluation["ok"]):
		return evaluation
	if not bool(evaluation["compatible"]):
		return evaluation
	_add_friendship(first_id, second_id)
	return {"ok": true, "code": "friendship_created", "energy_cost": 1}

func propagate_night(residents: ResidentData) -> Array[Dictionary]:
	# Evaluate every pair against a detached pre-night snapshot. Defer all writes
	# until candidate collection is complete, so a new edge cannot cascade.
	var snapshot: Dictionary = _adjacency.duplicate(true)
	var candidates: Array[Dictionary] = []
	for first_index in range(RESIDENT_IDS.size()):
		var first_id: String = RESIDENT_IDS[first_index]
		for second_index in range(first_index + 1, RESIDENT_IDS.size()):
			var second_id: String = RESIDENT_IDS[second_index]
			if snapshot[first_id].has(second_id):
				continue
			if not residents.are_compatible(first_id, second_id):
				continue
			if not residents.meets_trust_threshold(first_id) or not residents.meets_trust_threshold(second_id):
				continue
			var shares_mutual_friend := false
			for possible_mutual in snapshot[first_id]:
				if snapshot[second_id].has(possible_mutual):
					shares_mutual_friend = true
					break
			if shares_mutual_friend:
				candidates.append({"a": first_id, "b": second_id})
	for pair in candidates:
		_add_friendship(pair["a"], pair["b"])
	return candidates.duplicate(true)

func is_graph_connected() -> bool:
	if RESIDENT_IDS.is_empty():
		return false
	var visited: Dictionary = {RESIDENT_IDS[0]: true}
	var queue: Array[String] = [RESIDENT_IDS[0]]
	var cursor := 0
	while cursor < queue.size():
		var current: String = queue[cursor]
		cursor += 1
		for friend_id in _adjacency[current]:
			if not visited.has(friend_id):
				visited[friend_id] = true
				queue.append(friend_id)
	return visited.size() == RESIDENT_IDS.size()

func meets_victory_conditions() -> bool:
	if not is_graph_connected():
		return false
	for resident_id in RESIDENT_IDS:
		if _adjacency[resident_id].size() < 2:
			return false
	return true

func _add_friendship(first_id: String, second_id: String) -> void:
	# All callers provide valid, distinct residents and avoid duplicate edges.
	_adjacency[first_id].append(second_id)
	_adjacency[second_id].append(first_id)
	friendship_created.emit(first_id, second_id)
