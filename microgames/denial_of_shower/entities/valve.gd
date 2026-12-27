extends CharacterBody2D

@export var SPEED := 700

@onready var sprite: Sprite2D = $Sprite2D

func _physics_process(_delta: float) -> void:
	var direction := Input.get_vector("left", "right", "up", "down")
	velocity = direction * SPEED
	move_and_slide()

	var screen := get_viewport_rect()
	var margin := sprite.get_rect().size / 2
	global_position = global_position.clamp(screen.position + margin, screen.end - margin)
