extends Node2D

@onready var _ambient: CanvasModulate = $AmbientLighting
@onready var _night_veil: ColorRect = $NightVeil

func _ready() -> void:
	_ambient.add_to_group("environment_tint")
	if _night_veil != null:
		_night_veil.add_to_group("night_veil")
		_night_veil.modulate.a = 0.0
