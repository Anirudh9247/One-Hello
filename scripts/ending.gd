extends Control
class_name EndingScreen

signal restart_requested

var _title: Label
var _message: Label
var _stats: Label

func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP
	var veil := ColorRect.new()
	veil.color = Color("#101c22e8")
	veil.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(veil)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(640, 420)
	var style := StyleBoxFlat.new()
	style.bg_color = Color("29383d")
	style.border_color = Color("d6b579")
	style.set_border_width_all(2)
	style.set_corner_radius_all(16)
	style.set_content_margin_all(34)
	card.add_theme_stylebox_override("panel", style)
	center.add_child(card)
	var content := VBoxContainer.new()
	content.add_theme_constant_override("separation", 18)
	card.add_child(content)
	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_font_size_override("font_size", 38)
	content.add_child(_title)
	_message = Label.new()
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_message.add_theme_font_size_override("font_size", 19)
	content.add_child(_message)
	_stats = Label.new()
	_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_stats.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	content.add_child(_stats)
	var restart := Button.new()
	restart.text = "Begin again"
	restart.custom_minimum_size.y = 48
	restart.pressed.connect(func(): restart_requested.emit())
	content.add_child(restart)
	hide()

func show_ending(won: bool, statistics: Dictionary) -> void:
	if won:
		_title.text = "The hallway feels different."
		_message.text = "A few small hellos became a community. The residents found their way to one another."
		_title.add_theme_color_override("font_color", Color("f3d18c"))
	else:
		_title.text = "The week comes to a close."
		_message.text = "The residents shared a few moments along the way. Their story can continue another time."
		_title.add_theme_color_override("font_color", Color("e9c9a5"))
	var friendships := int(statistics.get("friendships_created", 0))
	var listens := int(statistics.get("listen_actions", 0))
	var helps := int(statistics.get("help_actions", 0))
	var introductions := int(statistics.get("introduction_attempts", 0))
	var nights := int(statistics.get("nights_completed", 0))
	_stats.text = "Friendships formed  %d     ·     Conversations  %d     ·     Help offered  %d\nIntroductions  %d     ·     Nights shared  %d" % [friendships, listens, helps, introductions, nights]
	show()
