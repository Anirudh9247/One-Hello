class_name ChaiEnergyMeter
extends Control

var _energy: int = 3
var _max_energy: int = 3

func _ready() -> void:
	custom_minimum_size = Vector2(92.0, 28.0)

func set_energy(value: int, max_value: int = 3) -> void:
	_energy = clampi(value, 0, max_value)
	_max_energy = maxi(1, max_value)
	queue_redraw()

func _draw() -> void:
	for i in range(_max_energy):
		var cx := 15.0 + float(i) * 30.0
		var cy := 17.0
		var filled := i < _energy
		var cup_col := Color("e59a3c") if filled else Color("3a475e")
		var rim_col := Color("faf3e6") if filled else Color("6e7c94")
		var tea_col := Color("8c4d27") if filled else Color("273247")
		# Cup handle
		draw_arc(Vector2(cx + 8.0, cy), 4.0, -PI * 0.5, PI * 0.5, 8, rim_col, 1.8, true)
		# Cup body (rounded trapezoid)
		var pts := PackedVector2Array([
			Vector2(cx - 8.0, cy - 6.0),
			Vector2(cx + 8.0, cy - 6.0),
			Vector2(cx + 6.0, cy + 7.0),
			Vector2(cx - 6.0, cy + 7.0)
		])
		draw_colored_polygon(pts, cup_col)
		draw_polyline(PackedVector2Array([pts[0], pts[1], pts[2], pts[3], pts[0]]), rim_col, 1.5, true)
		# Tea surface
		draw_line(Vector2(cx - 6.5, cy - 4.0), Vector2(cx + 6.5, cy - 4.0), tea_col, 2.2, true)
		# Saucer
		draw_line(Vector2(cx - 9.5, cy + 8.5), Vector2(cx + 9.5, cy + 8.5), rim_col, 1.8, true)
		# Gentle steam wisps when full
		if filled:
			draw_line(Vector2(cx - 2.5, cy - 8.5), Vector2(cx - 1.0, cy - 13.0), Color(0.98, 0.95, 0.90, 0.72), 1.4, true)
			draw_line(Vector2(cx + 2.5, cy - 8.5), Vector2(cx + 4.0, cy - 13.0), Color(0.98, 0.95, 0.90, 0.72), 1.4, true)
