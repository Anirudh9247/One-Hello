extends Node2D
class_name ProtagonistVisual

@export var idle_animation: bool = true
@export var jacket_color: Color = Color("d4a86e")

var _time: float = 0.0

func _process(delta: float) -> void:
	if idle_animation:
		_time += delta
		queue_redraw()

func _draw() -> void:
	var bob := sin(_time * 2.1) * 1.2 if idle_animation else 0.0
	draw_colored_polygon(PackedVector2Array([Vector2(-30, 2), Vector2(-19, -4), Vector2(19, -4), Vector2(30, 2), Vector2(19, 5), Vector2(-19, 5)]), Color(0.14, 0.12, 0.12, 0.28))
	draw_line(Vector2(-10, -42 + bob), Vector2(-13, -5), Color("38434a"), 12.0, true)
	draw_line(Vector2(10, -42 + bob), Vector2(13, -5), Color("38434a"), 12.0, true)
	draw_line(Vector2(-13, -5), Vector2(-24, -2), Color("ede0c9"), 8.0, true)
	draw_line(Vector2(13, -5), Vector2(24, -2), Color("ede0c9"), 8.0, true)
	draw_colored_polygon(PackedVector2Array([Vector2(-25, -116 + bob), Vector2(25, -116 + bob), Vector2(31, -50 + bob), Vector2(18, -39 + bob), Vector2(-18, -39 + bob), Vector2(-31, -50 + bob)]), jacket_color)
	draw_line(Vector2(-24, -99 + bob), Vector2(-37, -59 + bob), jacket_color.darkened(0.08), 10.0, true)
	draw_line(Vector2(24, -99 + bob), Vector2(37, -59 + bob), jacket_color.darkened(0.08), 10.0, true)
	draw_rect(Rect2(-9, -130 + bob, 18, 20), Color("c88f70"), true)
	draw_circle(Vector2(0, -156 + bob), 25.0, Color("c88f70"))
	draw_colored_polygon(PackedVector2Array([Vector2(-25, -155 + bob), Vector2(-20, -176 + bob), Vector2(-5, -184 + bob), Vector2(15, -179 + bob), Vector2(26, -164 + bob), Vector2(20, -153 + bob), Vector2(6, -162 + bob), Vector2(-9, -158 + bob)]), Color("342c2c"))
	draw_circle(Vector2(-8, -155 + bob), 2.0, Color("342b2a"))
	draw_circle(Vector2(8, -155 + bob), 2.0, Color("342b2a"))
	draw_line(Vector2(-4, -143 + bob), Vector2(4, -143 + bob), Color("8e574c"), 1.4)
	draw_line(Vector2(0, -108 + bob), Vector2(0, -87 + bob), Color("f2d19b"), 3.0)
