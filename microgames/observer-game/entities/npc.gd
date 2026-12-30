extends CharacterBody2D

const SPEED = 100.0

@export var is_imposter := false
var target_pos := Vector2()

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	set_new_target_pos()
	if is_imposter:
		sprite.play("walking_imposter")
	else:
		sprite.play("walking")

func _physics_process(delta: float) -> void:
	if is_close_to_target(delta):
		set_new_target_pos()

	var direction = global_position.direction_to(target_pos)
	velocity = direction * SPEED
	move_and_slide()

	if get_slide_collision_count() > 0:
		set_new_target_pos()

	if velocity.x != 0:
		sprite.flip_h = velocity.x < 0

func set_new_target_pos() -> void:
	target_pos = Vector2(randf_range(50, 1200), randf_range(200, 650))

func is_close_to_target(delta: float) -> bool:
	return global_position.distance_to(target_pos) <= SPEED * delta
