extends Camera3D

@export var target_position: Vector2
@export var momentum: float

func _process(delta: float) -> void:
	var weight = 1 - exp(-momentum * delta)
	var target = Vector3(target_position.x, position.y, target_position.y)
	position = position.lerp(target, weight)
