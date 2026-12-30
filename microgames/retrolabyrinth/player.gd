extends CharacterBody3D
class_name RetroLabyrinthPlayer

@export var ROT_SPEED := 3.8
@export var ROT_ACCEL := 3.5
@export var WALK_SPEED := 9.0

var rotspeed := 0.0

func _physics_process(delta: float) -> void:
	var dx := Input.get_axis("left", "right")
	var dy := Input.get_axis("up", "down")
	if abs(dx) < 0.02: rotspeed = 0.0
	elif sign(dx) != sign(rotspeed): rotspeed = sign(dx) * 0.3
	rotspeed += dx * delta
	rotspeed = clampf(rotspeed, -1.0, 1.0)

	rotation.y = fmod(rotation.y - rotspeed * delta * ROT_SPEED, 2.0 * PI)
	var dir := Vector2.from_angle(rotation.y) * dy * WALK_SPEED
	velocity.x = dir.y
	velocity.y = 0.0
	velocity.z = dir.x
	move_and_slide()
