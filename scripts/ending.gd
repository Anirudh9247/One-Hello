extends Control
class_name EndingScreen

signal restart_requested

var _veil: ColorRect
var _card_margin: MarginContainer
var _card: PanelContainer
var _eyebrow: Label
var _title: Label
var _message: Label
var _stats: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	_veil = ColorRect.new()
	_veil.color = Color(JournalTheme.NIGHT_INDIGO.r, JournalTheme.NIGHT_INDIGO.g, JournalTheme.NIGHT_INDIGO.b, 0.80)
	_veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_veil)
	_card_margin = MarginContainer.new()
	_card_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_card_margin)
	var center := CenterContainer.new()
	center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	center.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_card_margin.add_child(center)
	_card = PanelContainer.new()
	_card.custom_minimum_size = Vector2(580, 0)
	_card.add_theme_stylebox_override("panel", JournalTheme.make_panel_style(JournalTheme.PARCHMENT, JournalTheme.WALNUT, 2, 16, 36.0, 28.0))
	center.add_child(_card)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 14)
	_card.add_child(content)
	_eyebrow = Label.new()
	_eyebrow.text = "SMALL BEGINNINGS"
	_eyebrow.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	JournalTheme.style_label(_eyebrow, 12, JournalTheme.HONEY_OAK)
	content.add_child(_eyebrow)
	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	JournalTheme.style_label(_title, 34, JournalTheme.ESPRESSO)
	content.add_child(_title)
	_message = Label.new()
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	JournalTheme.style_label(_message, 17, JournalTheme.ESPRESSO)
	content.add_child(_message)
	var stats_box := PanelContainer.new()
	stats_box.add_theme_stylebox_override("panel", JournalTheme.make_panel_style(JournalTheme.PAPER_INSET, JournalTheme.HONEY_OAK, 1, 10, 16.0, 12.0))
	content.add_child(stats_box)
	_stats = Label.new()
	_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	JournalTheme.style_label(_stats, 15, JournalTheme.WALNUT)
	stats_box.add_child(_stats)
	var restart := Button.new()
	restart.text = "Begin again"
	restart.custom_minimum_size.y = 46
	JournalTheme.style_button(restart, true, false)
	restart.pressed.connect(func(): restart_requested.emit())
	content.add_child(restart)
	hide()

func show_ending(won: bool, statistics: Dictionary) -> void:
	if won:
		_veil.color = Color(0.14, 0.12, 0.10, 0.42)
		_card_margin.add_theme_constant_override("margin_top", 128)
		_card.add_theme_stylebox_override("panel", JournalTheme.make_panel_style(JournalTheme.PARCHMENT, JournalTheme.AMBER, 3, 16, 36.0, 26.0))
		_eyebrow.text = "SMALL BEGINNINGS  |  A CONNECTED CORRIDOR"
		_title.text = "The hallway feels different."
		_message.text = "A few small hellos became a community. Everyone in the corridor now has friends of their own."
		_title.add_theme_color_override("font_color", JournalTheme.WALNUT)
	else:
		_veil.color = Color(JournalTheme.NIGHT_INDIGO.r, JournalTheme.NIGHT_INDIGO.g, JournalTheme.NIGHT_INDIGO.b, 0.80)
		_card_margin.add_theme_constant_override("margin_top", 0)
		_card.add_theme_stylebox_override("panel", JournalTheme.make_panel_style(JournalTheme.PARCHMENT, JournalTheme.WALNUT, 2, 16, 36.0, 28.0))
		_eyebrow.text = "SMALL BEGINNINGS"
		_title.text = "The week comes to a close."
		_message.text = "A few warm moments took root, though the whole hallway has not quite come together yet. Small beginnings are always waiting for tomorrow."
		_title.add_theme_color_override("font_color", JournalTheme.ESPRESSO)
	var listens := int(statistics.get("listen_actions", 0))
	var helps := int(statistics.get("help_actions", 0))
	var introductions := int(statistics.get("introduction_attempts", 0))
	var nights := int(statistics.get("nights_completed", 0))
	_stats.text = "Conversations  %d     |     Help offered  %d\nIntroductions  %d     |     Nights shared  %d" % [listens, helps, introductions, nights]
	show()
