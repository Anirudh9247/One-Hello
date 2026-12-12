extends Node2D
class_name ResidentPortrait

@export var resident_id: String = "arjun"
@export var portrait_texture: Texture2D = null

@onready var _visual: ResidentVisual = $ResidentArt
var _sprite: Sprite2D

func _ready() -> void:
	_visual.resident_id = resident_id
	_visual.set_portrait_mode(true)
	_sprite = Sprite2D.new()
	_sprite.name = "IllustratedPortrait"
	_sprite.centered = true
	_sprite.visible = false
	add_child(_sprite)
	_apply_portrait_visual()

func show_resident(value: String) -> void:
	resident_id = value
	_visual.set_resident(value)
	_apply_portrait_visual()

func set_portrait_texture(texture: Texture2D) -> void:
	portrait_texture = texture
	_apply_portrait_visual()

func _apply_portrait_visual() -> void:
	if _sprite == null:
		return
	var tex := portrait_texture
	if tex == null:
		var path := "res://assets/portraits/%s.png" % resident_id
		if ResourceLoader.exists(path):
			tex = load(path) as Texture2D
	if tex != null:
		_sprite.texture = tex
		var size := tex.get_size()
		if size.x > 0.0 and size.y > 0.0:
			var fit := 118.0 / maxf(size.x, size.y)
			_sprite.scale = Vector2(fit, fit)
		_sprite.visible = true
		_visual.visible = false
	else:
		_sprite.visible = false
		_visual.visible = true
