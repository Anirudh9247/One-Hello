extends Node2D
class_name ResidentVisual

@export var resident_id: String = "arjun"
@export var portrait_mode: bool = false
@export var idle_motion: bool = true

const PALETTES := {
	"arjun": {"shirt": Color("55777a"), "hair": Color("292b30"), "skin": Color("c98f70"), "accent": Color("d8b474")},
	"kabir": {"shirt": Color("8b654d"), "hair": Color("29252a"), "skin": Color("bd8169"), "accent": Color("e2c58c")},
	"meera": {"shirt": Color("788d79"), "hair": Color("33292b"), "skin": Color("d49a7b"), "accent": Color("d9c897")},
	"rohan": {"shirt": Color("6a7891"), "hair": Color("342a28"), "skin": Color("c58c70"), "accent": Color("d7bd82")},
	"diya": {"shirt": Color("a36f62"), "hair": Color("30282d"), "skin": Color("dba989"), "accent": Color("e0c995")},
	"sana": {"shirt": Color("78816b"), "hair": Color("292731"), "skin": Color("bd846c"), "accent": Color("dfc08b")}
}

var _idle_time: float = 0.0

func _ready() -> void:
	_sync_processing()

func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED:
		_sync_processing()

func set_resident(value: String) -> void:
	resident_id = value
	_sync_processing()
	queue_redraw()

func set_portrait_mode(enabled: bool) -> void:
	portrait_mode = enabled
	_sync_processing()
	queue_redraw()

func _sync_processing() -> void:
	set_process(idle_motion and not portrait_mode and is_visible_in_tree())

func _process(delta: float) -> void:
	if portrait_mode or not idle_motion or not is_visible_in_tree():
		set_process(false)
		return
	_idle_time += delta
	queue_redraw()

func _draw() -> void:
	var palette: Dictionary = PALETTES.get(resident_id, PALETTES["arjun"])
	var bob := sin(_idle_time * 2.0) * 1.4 if idle_motion and not portrait_mode else 0.0
	var skin: Color = palette["skin"]
	var shirt: Color = palette["shirt"]
	var hair: Color = palette["hair"]
	var accent: Color = palette["accent"]
	if portrait_mode:
		draw_circle(Vector2.ZERO, 59.0, Color("d8c8a8"))
		draw_circle(Vector2.ZERO, 53.0, Color("496067"))
		# Cropped shoulders, neck and face.
		draw_colored_polygon(PackedVector2Array([Vector2(-48, 48), Vector2(-39, 17), Vector2(-20, 7), Vector2(20, 7), Vector2(39, 17), Vector2(48, 48)]), shirt)
		draw_rect(Rect2(-11, -5, 22, 26), skin, true)
		draw_circle(Vector2(0, -22), 30.0, skin)
		_draw_hair(hair)
		draw_circle(Vector2(-10, -20), 2.4, Color("342b2a"))
		draw_circle(Vector2(10, -20), 2.4, Color("342b2a"))
		draw_line(Vector2(-5, -6), Vector2(5, -6), Color("8e574c"), 1.5)
		draw_circle(Vector2(43, 5), 5.0, accent)
	else:
		# Feet and relaxed stance.
		draw_colored_polygon(PackedVector2Array([Vector2(-32, 2), Vector2(-21, -4), Vector2(21, -4), Vector2(32, 2), Vector2(21, 5), Vector2(-21, 5)]), Color(0.16, 0.14, 0.13, 0.3))
		draw_line(Vector2(-12, -39 + bob), Vector2(-15, -4), Color("39353a"), 11.0, true)
		draw_line(Vector2(12, -39 + bob), Vector2(16, -4), Color("39353a"), 11.0, true)
		draw_line(Vector2(-15, -4), Vector2(-25, -2), Color("e0d4c2"), 8.0, true)
		draw_line(Vector2(16, -4), Vector2(26, -2), Color("e0d4c2"), 8.0, true)
		draw_colored_polygon(PackedVector2Array([Vector2(-26, -115 + bob), Vector2(26, -115 + bob), Vector2(33, -47 + bob), Vector2(19, -37 + bob), Vector2(-20, -37 + bob), Vector2(-33, -47 + bob)]), shirt)
		draw_line(Vector2(-27, -98 + bob), Vector2(-39, -59 + bob), shirt.lightened(0.1), 10.0, true)
		draw_line(Vector2(27, -98 + bob), Vector2(39, -59 + bob), shirt.lightened(0.1), 10.0, true)
		draw_rect(Rect2(-10, -129 + bob, 20, 21), skin, true)
		draw_circle(Vector2(0, -155 + bob), 26.0, skin)
		_draw_hair(hair, bob)
		draw_circle(Vector2(-9, -154 + bob), 2.0, Color("342b2a"))
		draw_circle(Vector2(9, -154 + bob), 2.0, Color("342b2a"))
		draw_line(Vector2(-4, -142 + bob), Vector2(4, -142 + bob), Color("8e574c"), 1.4)
		draw_rect(Rect2(-3, -107 + bob, 6, 21), accent, true)

func _draw_hair(color: Color, bob: float = 0.0) -> void:
	if portrait_mode:
		draw_colored_polygon(PackedVector2Array([Vector2(-29, -25), Vector2(-29, -38), Vector2(-18, -50), Vector2(5, -53), Vector2(25, -43), Vector2(31, -26), Vector2(20, -33), Vector2(4, -37), Vector2(-11, -34)]), color)
	else:
		draw_colored_polygon(PackedVector2Array([Vector2(-27, -155 + bob), Vector2(-23, -176 + bob), Vector2(-8, -184 + bob), Vector2(13, -180 + bob), Vector2(27, -166 + bob), Vector2(25, -150 + bob), Vector2(10, -160 + bob), Vector2(-8, -157 + bob)]), color)
