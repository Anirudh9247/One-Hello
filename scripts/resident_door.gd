extends Node2D
class_name ResidentDoor

signal resident_interacted(resident_id: String)
signal proximity_changed(resident_id: String, nearby: bool)

@export var resident_id: String = "arjun"
@export var room_number: String = "101"
@export var resident_name: String = "Arjun"
@export var door_color: Color = Color("80583f")
@export var door_texture: Texture2D = null
@export_flags_2d_physics var interaction_collision_mask: int = 1

@onready var _area: Area2D = $InteractionArea
@onready var _room_label: Label = $RoomNumber
@onready var _name_label: Label = $ResidentName
@onready var _prompt: Label = $InteractionPrompt

var _nearby_player: Node2D
var _is_selected: bool = false
var _interaction_enabled: bool = true
var _interests_discovered: bool = false
var _trust_level: int = 0
var _required_trust: int = 1

func _ready() -> void:
	_area.collision_mask = interaction_collision_mask
	_area.collision_layer = 2
	_area.set_meta("resident_id", resident_id)
	_area.add_to_group("resident_door")
	add_to_group("resident_doors")
	_area.body_entered.connect(_on_body_entered)
	_area.body_exited.connect(_on_body_exited)
	_room_label.text = "ROOM %s" % room_number
	_name_label.text = resident_name
	_prompt.text = "[E]  Talk"
	var prompt_style := StyleBoxFlat.new()
	prompt_style.bg_color = Color("1b263bf0")
	prompt_style.border_color = Color("e59a3c")
	prompt_style.set_border_width_all(2)
	prompt_style.set_corner_radius_all(8)
	prompt_style.set_content_margin_all(4.0)
	_prompt.add_theme_stylebox_override("normal", prompt_style)
	_prompt.visible = false
	queue_redraw()

func interact() -> bool:
	if not is_instance_valid(_nearby_player):
		return false
	resident_interacted.emit(resident_id)
	return true

func set_interaction_enabled(enabled: bool) -> void:
	_interaction_enabled = enabled
	_area.monitoring = enabled
	if not enabled:
		_nearby_player = null
		_is_selected = false
	_prompt.visible = _is_selected and _interaction_enabled
	queue_redraw()

func set_selected(value: bool) -> void:
	var prompt_visible := value and _interaction_enabled
	if _is_selected == value and _prompt.visible == prompt_visible:
		return
	_is_selected = value
	_prompt.visible = prompt_visible
	queue_redraw()

func set_progress_state(interests_discovered: bool, trust: int, required_trust: int) -> void:
	var req := maxi(1, required_trust)
	if _interests_discovered == interests_discovered and _trust_level == trust and _required_trust == req:
		return
	_interests_discovered = interests_discovered
	_trust_level = trust
	_required_trust = req
	queue_redraw()

func is_player_nearby() -> bool:
	return is_instance_valid(_nearby_player)

func _on_body_entered(body: Node2D) -> void:
	if not (body.is_in_group("player") or body is CharacterBody2D):
		return
	_nearby_player = body
	proximity_changed.emit(resident_id, true)

func _on_body_exited(body: Node2D) -> void:
	if body != _nearby_player:
		return
	_nearby_player = null
	proximity_changed.emit(resident_id, false)

func _draw() -> void:
	var body := Rect2(Vector2(-71.0, -121.0), Vector2(142.0, 242.0))
	var timber := door_color
	if _is_selected:
		timber = timber.lightened(0.22)
	draw_rect(body.grow(7.0), Color("2d2524"), true)
	if door_texture != null:
		draw_texture_rect(door_texture, body, false, Color.WHITE if not _is_selected else Color(1.1, 1.07, 1.0))
	else:
		draw_rect(body, timber, true)
		draw_rect(body.grow(-8.0), timber.lightened(0.09), false, 2.0)
		draw_rect(Rect2(-49.0, -44.0, 98.0, 3.0), timber.darkened(0.25), true)
		draw_rect(Rect2(-49.0, 26.0, 98.0, 3.0), timber.darkened(0.25), true)
	draw_rect(Rect2(-54.0, -106.0, 108.0, 52.0), Color("faf3e6"), true)
	draw_rect(Rect2(-51.0, -103.0, 102.0, 46.0), Color("8c6239"), false, 1.5)
	if _interests_discovered:
		# Subtle pinned note slip showing interests were learned (without revealing them).
		var note := Rect2(-46.0, -35.0, 22.0, 26.0)
		draw_rect(note, Color("faf3e6"), true)
		draw_rect(note, Color("8c6239"), false, 1.3)
		draw_line(Vector2(-42.0, -24.0), Vector2(-28.0, -24.0), Color("6a5243"), 1.3)
		draw_line(Vector2(-42.0, -18.0), Vector2(-31.0, -18.0), Color("6a5243"), 1.3)
		draw_circle(Vector2(-35.0, -32.0), 2.2, Color("e59a3c"))
	if _trust_level >= _required_trust:
		# Sufficient trust: warm sage welcome badge and golden threshold glow.
		var badge := Rect2(26.0, -35.0, 20.0, 22.0)
		draw_rect(badge, Color("7ba05b"), true)
		draw_rect(badge, Color("faf3e6"), false, 1.3)
		draw_line(Vector2(31.0, -24.0), Vector2(35.0, -20.0), Color("faf3e6"), 1.8)
		draw_line(Vector2(35.0, -20.0), Vector2(42.0, -29.0), Color("faf3e6"), 1.8)
		draw_circle(Vector2(48.0, 5.0), 11.0, Color(0.90, 0.60, 0.24, 0.28))
		draw_rect(Rect2(-56.0, 114.0, 112.0, 5.0), Color("e59a3c"), true)
	elif _trust_level > 0:
		# Warming up: gentle threshold glint without numeric counts.
		draw_rect(Rect2(-40.0, 115.0, 80.0, 3.0), Color(0.90, 0.60, 0.24, 0.62), true)
	draw_circle(Vector2(48.0, 5.0), 6.0, Color("e59a3c"))
	draw_circle(Vector2(48.0, 5.0), 2.4, Color("fff0bd"))
	if _is_selected:
		draw_rect(body.grow(11.0), Color("e59a3c"), false, 3.0)
