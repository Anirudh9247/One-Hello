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

func _draw() -> void:
	for edge in _connections:
		var first_id: String = str(edge.get("a", ""))
		var second_id: String = str(edge.get("b", ""))
		if not _doors.has(first_id) or not _doors.has(second_id):
			continue
		var first: Node2D = _doors[first_id]
		var second: Node2D = _doors[second_id]
		var a := to_local(first.to_global(Vector2(0.0, -124.0)))
		var b := to_local(second.to_global(Vector2(0.0, -124.0)))
		var key := _edge_key(edge)
		var fresh := _new_keys.has(key)
		var strength := _reveal_progress if fresh else 1.0
		var color := Color("f5ca73") if fresh else Color("e9d5a3")
		var alpha := (0.95 if fresh else 0.55) * strength
		var mid := (a + b) * 0.5 + Vector2(0.0, 14.0 + absf(b.x - a.x) * 0.025)
		var points := PackedVector2Array([a, mid, b])
		draw_polyline(points, Color(color.r, color.g, color.b, alpha * 0.16), 15.0, true)
		draw_polyline(points, Color(color.r, color.g, color.b, alpha * 0.38), 7.0, true)
		draw_polyline(points, Color(color.r, color.g, color.b, alpha), 2.4, true)
		for i in range(1, 6):
			var t := float(i) / 6.0
			var bulb := a.lerp(mid, t * 2.0) if t <= 0.5 else mid.lerp(b, (t - 0.5) * 2.0)
			draw_circle(bulb, 6.5, Color(color.r, color.g, color.b, alpha * 0.14))
			draw_circle(bulb, 2.6, Color(color.r, color.g, color.b, alpha))
			draw_circle(bulb, 1.0, Color("fff6d8" if fresh else "f4e7c4", alpha))


