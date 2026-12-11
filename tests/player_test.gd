extends Node2D

var _status: Label

func _ready() -> void:
	var player: CharacterBody2D = $Player
	player.interaction_target_changed.connect(_on_target_changed)
	player.resident_interaction_requested.connect(_on_interaction_requested)
	var overlay := CanvasLayer.new()
	add_child(overlay)
	_status = Label.new()
	_status.position = Vector2(16, 16)
	_status.text = "A5.1 test corridor — A/D or arrows to move; E near a door requests that resident."
	_status.add_theme_color_override("font_color", Color.WHITE)
	_status.add_theme_color_override("font_shadow_color", Color.BLACK)
	_status.add_theme_constant_override("shadow_offset_x", 1)
	_status.add_theme_constant_override("shadow_offset_y", 1)
	overlay.add_child(_status)

func _on_target_changed(resident_id: String) -> void:
	_status.text = "A/D or arrows move; E requests an interaction. Nearby resident: %s" % (resident_id if not resident_id.is_empty() else "none")

func _on_interaction_requested(resident_id: String) -> void:
	_status.text = "Interaction requested for %s. The gameplay/UI layer decides which action to offer." % resident_id
