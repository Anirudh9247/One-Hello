extends Node2D
class_name StringLights

var _connections: Array[Dictionary] = []
var _new_keys: Dictionary = {}
var _reveal_progress: float = 1.0
var _tween: Tween
var _doors: Dictionary = {}

func _ready() -> void:
	add_to_group("friendship_lights")
	refresh_doors()

func refresh_doors() -> void:
	_doors.clear()
	for node in get_tree().get_nodes_in_group("resident_doors"):
		if node is Node2D and node.has_method("interact"):
			var id: String = str(node.get("resident_id"))
			if not id.is_empty():
				_doors[id] = node
	queue_redraw()

func clear_connections() -> void:
	cancel_animation()
	_connections.clear()
	_new_keys.clear()
	_reveal_progress = 1.0
	queue_redraw()

func show_connections(friendships: Array[Dictionary]) -> void:
	cancel_animation()
	_connections = friendships.duplicate(true)
	_new_keys.clear()
	_reveal_progress = 1.0
	queue_redraw()

func animate_connections(friendships: Array[Dictionary], new_connections: Array[Dictionary], duration: float = 1.4) -> Tween:
	cancel_animation()
	refresh_doors()
	_connections = friendships.duplicate(true)
	_new_keys.clear()
	for edge in new_connections:
		_new_keys[_edge_key(edge)] = true
	_reveal_progress = 0.0 if not new_connections.is_empty() else 1.0
	queue_redraw()
	if new_connections.is_empty():
		return null
	_tween = create_tween()
	_tween.tween_method(_set_reveal_progress, 0.0, 1.0, duration).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
	return _tween

func cancel_animation() -> void:
	if _tween != null and _tween.is_running():
		_tween.kill()
	_tween = null

func _set_reveal_progress(value: float) -> void:
	_reveal_progress = value
	queue_redraw()

func _edge_key(edge: Dictionary) -> String:
	var ids := [str(edge.get("a", "")), str(edge.get("b", ""))]
	ids.sort()
	return "%s|%s" % [ids[0], ids[1]]

const RESIDENT_ORDER: Array[String] = ["arjun", "kabir", "meera", "rohan", "diya", "sana"]

func _draw() -> void:
	var connected_doors: Dictionary = {}
	for edge in _connections:
		var first_id: String = str(edge.get("a", ""))
		var second_id: String = str(edge.get("b", ""))
		if not _doors.has(first_id) or not _doors.has(second_id):
			continue
		var first: Node2D = _doors[first_id]
		var second: Node2D = _doors[second_id]
		var idx_a := RESIDENT_ORDER.find(first_id)
		var idx_b := RESIDENT_ORDER.find(second_id)
		if idx_a > idx_b:
			var tmp_node := first
			first = second
			second = tmp_node
			var tmp_idx := idx_a
			idx_a = idx_b
			idx_b = tmp_idx
		var span := absi(idx_b - idx_a)
		var inset := 20.0 if span == 1 else maxf(2.0, 12.0 - float(span) * 2.0)
		var a_offset := Vector2(inset, -124.0 if span == 1 else -128.0)
		var b_offset := Vector2(-inset, -124.0 if span == 1 else -128.0)
		var a := to_local(first.to_global(a_offset))
		var b := to_local(second.to_global(b_offset))
		connected_doors[first_id] = to_local(first.to_global(Vector2(0.0, -127.0)))
		connected_doors[second_id] = to_local(second.to_global(Vector2(0.0, -127.0)))
		var key := _edge_key(edge)
		var fresh := _new_keys.has(key)
		var strength := _reveal_progress if fresh else 1.0
		var color := Color("f6c366") if fresh else Color("e59a3c")
		var alpha := (0.98 if fresh else 0.72) * strength
		# Adjacent connections drape lightly downward; span 2 and longer spans occupy staggered overhead tiers.
		var control_y := 20.0
		if span == 2:
			control_y = -28.0 - float(idx_a % 2) * 14.0
		elif span >= 3:
			control_y = -(56.0 + float(span - 3) * 20.0 + float(idx_a % 2) * 8.0)
		var control := (a + b) * 0.5 + Vector2(0.0, control_y)
		var points := PackedVector2Array()
		var segments := 16
		for s in range(segments + 1):
			var t := float(s) / float(segments)
			var p := a.lerp(control, t).lerp(control.lerp(b, t), t)
			points.append(p)
		draw_polyline(points, Color(color.r, color.g, color.b, alpha * 0.16), 12.0, true)
		draw_polyline(points, Color(color.r, color.g, color.b, alpha * 0.40), 5.5, true)
		draw_polyline(points, Color(color.r, color.g, color.b, alpha), 2.2, true)
		var bulb_count := 4 if span == 1 else 6 + span
		for i in range(1, bulb_count):
			var bt := float(i) / float(bulb_count)
			var bulb := a.lerp(control, bt).lerp(control.lerp(b, bt), bt)
			draw_circle(bulb, 6.0, Color(color.r, color.g, color.b, alpha * 0.16))
			draw_circle(bulb, 2.5, Color(color.r, color.g, color.b, alpha))
			draw_circle(bulb, 1.1, Color("fff6d8" if fresh else "fae7c0", alpha))
	# Clear anchor bulbs at connected door endpoints only (unrelated intermediate doors get no endpoint marker).
	for door_id in connected_doors:
		var anchor: Vector2 = connected_doors[door_id]
		draw_circle(anchor, 8.5, Color(0.90, 0.60, 0.24, 0.25))
		draw_circle(anchor, 4.2, Color("e59a3c"))
		draw_circle(anchor, 1.8, Color("fff6d8"))
