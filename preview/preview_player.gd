extends CharacterBody2D

@export var walk_speed: float = 245.0

func _ready() -> void:
	add_to_group("player")
	collision_layer = 1
	collision_mask = 0

func _physics_process(delta: float) -> void:
	var direction := 0.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		direction -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		direction += 1.0
	position.x = clampf(position.x + direction * walk_speed * delta, 38.0, 1242.0)
