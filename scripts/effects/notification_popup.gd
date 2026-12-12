extends PanelContainer
class_name NotificationPopup

@onready var _label: Label = $Message
var _generation: int = 0
var _fade: Tween

func _ready() -> void:
	add_theme_stylebox_override("panel", JournalTheme.make_panel_style(JournalTheme.PARCHMENT, JournalTheme.WALNUT, 2, 10, 18.0, 10.0))
	_label.add_theme_font_size_override("font_size", 15)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	hide()

func present(message: String, positive: bool = true, seconds: float = 3.0) -> void:
	_generation += 1
	var ticket := _generation
	if _fade != null and _fade.is_running():
		_fade.kill()
	add_theme_stylebox_override(
		"panel",
		JournalTheme.make_panel_style(
			JournalTheme.PARCHMENT,
			JournalTheme.SAGE if positive else JournalTheme.CLAY_WARN,
			2,
			10,
			18.0,
			10.0
		)
	)
	_label.text = message
	_label.add_theme_color_override("font_color", JournalTheme.ESPRESSO)
	modulate.a = 0.0
	show()
	_fade = create_tween()
	_fade.tween_property(self, "modulate:a", 1.0, 0.18)
	await _fade.finished
	if ticket != _generation or not is_inside_tree():
		return
	await get_tree().create_timer(seconds).timeout
	if ticket != _generation or not is_inside_tree():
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
	modulate.a = 0.0
	hide()
