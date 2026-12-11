extends Node2D

@onready var _ambient: CanvasModulate = $AmbientLighting

func _ready() -> void:
	_ambient.add_to_group("environment_tint")
