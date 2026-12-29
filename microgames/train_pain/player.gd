extends Node2D

const ACCEL := 2400.0
const SPEED := 900.0
const DAMP := 5000.0
const SKEW := 0.4;
var speed := 0.0
var gleis := 0

const STAIR_MARGIN := 155.0

func _physics_process(delta: float) -> void:
	var axis: float = Input.get_axis("left", "right")
	speed += axis * delta * ACCEL
	if abs(axis) < 0.05:
		speed = move_toward(speed, 0.0, delta * DAMP)
	speed = clampf(speed, -SPEED, SPEED)
	position.x += speed * delta
	var end := get_viewport_rect().end.x
	if position.x <= 0.0 and gleis == 0:
		gleis = 1
		position.x = end
	elif position.x >= end and gleis == 1:
		gleis = 0
		position.x = 0.0
	position.x = clamp(position.x, 0.0, end)
	position.y = 590.0 if gleis == 0 else 180.0
	if gleis == 0 and position.x < STAIR_MARGIN:
		position.y -= STAIR_MARGIN - position.x
	var target_skew := axis * SKEW
	var skew_p: float = pow(0.004, delta)
	skew = skew * skew_p + (1.0 - skew_p) * target_skew
