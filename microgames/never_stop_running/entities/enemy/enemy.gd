extends CharacterBody2D


const FALL_GRAVITY = 1500.0


@export var speed = 50.0 # Base horizontal movement speed

var direction: int = 1

@onready var ray_cast_down_2d: RayCast2D = %RayCastDown2D
@onready var ray_cast_sideways_2d: RayCast2D = %RayCastSideways2D
@onready var visuals: Node2D = $Visuals


func _physics_process(delta: float) -> void:
	velocity.x = speed * direction
	velocity.y += FALL_GRAVITY * delta
	
	if !ray_cast_down_2d.is_colliding() or ray_cast_sideways_2d.is_colliding():
		flip()
	
	move_and_slide()


func flip():
	visuals.scale.x = -visuals.scale.x
	direction = -direction
