extends Node2D
class_name ResidentPortrait

@export var resident_id: String = "arjun"

@onready var _visual: ResidentVisual = $ResidentArt

func _ready() -> void:
	_visual.resident_id = resident_id
	_visual.portrait_mode = true

func show_resident(value: String) -> void:
	resident_id = value
	_visual.set_resident(value)
