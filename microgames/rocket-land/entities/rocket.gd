extends CharacterBody2D

const TURN_SPEED = deg_to_rad(300.0)
const THRUST = -1000.0

signal crashed

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D

func _physics_process(delta: float) -> void:
	var direction := 0.0
	if is_on_floor():
		velocity.x = 0.0
	else:
		velocity += (get_gravity() / 2.5) * delta
		direction = Input.get_axis("left", "right")

	var is_thrusting := Input.is_action_pressed("submit")
	if direction:
		rotate(direction * TURN_SPEED * delta)
	if is_thrusting:
		velocity += transform.y * THRUST * delta
	
	if is_thrusting or direction:
		sprite.play("trust")
	else:
		sprite.play("idle")
	
	move_and_slide()


func _on_crash_box_body_entered(body: Node2D) -> void:
	if body is TileMapLayer:
		crashed.emit()
