extends Node2D
class_name ProtagonistVisual

@export var idle_animation: bool = true
@export var jacket_color: Color = Color("d4a86e")
@export var sprite_frames: SpriteFrames = null

var _time: float = 0.0
var _moving: bool = false
var _animated_sprite: AnimatedSprite2D

func _ready() -> void:
	_sync_sprite_frames()

func set_sprite_frames(frames: SpriteFrames) -> void:
	sprite_frames = frames
	_sync_sprite_frames()

func set_moving(moving: bool) -> void:
	if _moving == moving:
		return
	_moving = moving
	if sprite_frames != null and _animated_sprite != null:
		var target_anim := "walk" if (_moving and sprite_frames.has_animation("walk")) else ("idle" if sprite_frames.has_animation("idle") else "")
		if not target_anim.is_empty():
			_anchor_sprite_to_animation(target_anim)
			if _animated_sprite.animation != target_anim or not _animated_sprite.is_playing():
				_animated_sprite.play(target_anim)
	else:
		_sync_processing()
		queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED:
		_sync_processing()

func _sync_processing() -> void:
	set_process(sprite_frames == null and (idle_animation or _moving) and is_visible_in_tree())

func _anchor_sprite_to_animation(anim: String) -> void:
	if _animated_sprite == null or sprite_frames == null or anim.is_empty():
		return
	if sprite_frames.get_frame_count(anim) <= 0:
		return
	var frame_tex := sprite_frames.get_frame_texture(anim, 0)
	if frame_tex == null:
		return
	var fsize := frame_tex.get_size()
	_animated_sprite.offset = Vector2(-fsize.x * 0.5, -fsize.y)
	if fsize.y > 0.0:
		var fit := 190.0 / fsize.y
		_animated_sprite.scale = Vector2(fit, fit)

func _sync_sprite_frames() -> void:
	if sprite_frames != null:
		if _animated_sprite == null:
			_animated_sprite = AnimatedSprite2D.new()
			_animated_sprite.name = "IllustratedSprite"
			_animated_sprite.centered = false
			add_child(_animated_sprite)
		_animated_sprite.sprite_frames = sprite_frames
		var anim := "walk" if (_moving and sprite_frames.has_animation("walk")) else ("idle" if sprite_frames.has_animation("idle") else (sprite_frames.get_animation_names()[0] if sprite_frames.get_animation_names().size() > 0 else ""))
		_anchor_sprite_to_animation(anim)
		if not anim.is_empty():
			_animated_sprite.play(anim)
		_animated_sprite.visible = true
		set_process(false)
		queue_redraw()
	elif _animated_sprite != null:
		_animated_sprite.visible = false
		_sync_processing()
		queue_redraw()
	else:
		_sync_processing()

func _process(delta: float) -> void:
	if sprite_frames != null or not is_visible_in_tree():
		set_process(false)
		return
	if idle_animation or _moving:
		_time += delta * (3.8 if _moving else 1.0)
		queue_redraw()

func _draw() -> void:
	if sprite_frames != null:
		return
	var stride := sin(_time * 2.4) * 7.0 if _moving else 0.0
	var bob := absf(cos(_time * 2.4)) * -2.2 if _moving else (sin(_time * 2.1) * 1.2 if idle_animation else 0.0)
	draw_colored_polygon(PackedVector2Array([Vector2(-30, 2), Vector2(-19, -4), Vector2(19, -4), Vector2(30, 2), Vector2(19, 5), Vector2(-19, 5)]), Color(0.14, 0.12, 0.12, 0.28))
	draw_line(Vector2(-10, -42 + bob), Vector2(-13 + stride, -5), Color("38434a"), 12.0, true)
	draw_line(Vector2(10, -42 + bob), Vector2(13 - stride, -5), Color("38434a"), 12.0, true)
	draw_line(Vector2(-13 + stride, -5), Vector2(-24 + stride, -2), Color("ede0c9"), 8.0, true)
	draw_line(Vector2(13 - stride, -5), Vector2(24 - stride, -2), Color("ede0c9"), 8.0, true)
	draw_colored_polygon(PackedVector2Array([Vector2(-25, -116 + bob), Vector2(25, -116 + bob), Vector2(31, -50 + bob), Vector2(18, -39 + bob), Vector2(-18, -39 + bob), Vector2(-31, -50 + bob)]), jacket_color)
	draw_line(Vector2(-24, -99 + bob), Vector2(-37 - stride * 0.6, -59 + bob), jacket_color.darkened(0.08), 10.0, true)
	draw_line(Vector2(24, -99 + bob), Vector2(37 + stride * 0.6, -59 + bob), jacket_color.darkened(0.08), 10.0, true)
	draw_rect(Rect2(-9, -130 + bob, 18, 20), Color("c88f70"), true)
	draw_circle(Vector2(0, -156 + bob), 25.0, Color("c88f70"))
	draw_colored_polygon(PackedVector2Array([Vector2(-25, -155 + bob), Vector2(-20, -176 + bob), Vector2(-5, -184 + bob), Vector2(15, -179 + bob), Vector2(26, -164 + bob), Vector2(20, -153 + bob), Vector2(6, -162 + bob), Vector2(-9, -158 + bob)]), Color("342c2c"))
	draw_circle(Vector2(-8, -155 + bob), 2.0, Color("342b2a"))
	draw_circle(Vector2(8, -155 + bob), 2.0, Color("342b2a"))
	draw_line(Vector2(-4, -143 + bob), Vector2(4, -143 + bob), Color("8e574c"), 1.4)
	draw_line(Vector2(0, -108 + bob), Vector2(0, -87 + bob), Color("f2d19b"), 3.0)
