extends PanelContainer
class_name NotificationPopup

@onready var _label: Label = $Message
var _generation: int = 0
var _fade: Tween

func _ready() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#29383dea")
	style.border_color = Color("d6b579")
	style.set_border_width_all(1)
	style.set_corner_radius_all(9)
	style.set_content_margin_all(14)
	add_theme_stylebox_override("panel", style)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()

func present(message: String, positive: bool = true, seconds: float = 3.0) -> void:
	_generation += 1
	var ticket := _generation
	if _fade != null and _fade.is_running():
		_fade.kill()
	_label.text = message
	_label.add_theme_color_override("font_color", Color("f4d99e") if positive else Color("f0c5b7"))
	modulate.a = 0.0
	show()
	_fade = create_tween()
	_fade.tween_property(self, "modulate:a", 1.0, 0.18)
	await _fade.finished
	await get_tree().create_timer(seconds).timeout
	if ticket != _generation:
		return
	_fade = create_tween()
	_fade.tween_property(self, "modulate:a", 0.0, 0.28)
	await _fade.finished
	if ticket == _generation:
		hide()

func cancel() -> void:
	_generation += 1
	if _fade != null and _fade.is_running():
		_fade.kill()
	hide()
