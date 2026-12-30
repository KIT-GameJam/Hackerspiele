extends CharacterBody3D

const SPEED := 10.0
const DECEL := 30.0
const TURN_DEGREES := 5.0

@onready var smoke := $"Glock 18/Smoke"
@onready var camera := $Camera3D

var movement: Vector3

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("submit"):
		smoke.emitting = true
		
		var from: Vector3 = camera.global_position
		var to: Vector3 = from - camera.global_transform.basis.z * 1000

		var space = get_world_3d().direct_space_state
		var query = PhysicsRayQueryParameters3D.create(from, to)
		query.exclude = [get_rid()]
		var result = space.intersect_ray(query)

		if result.is_empty():
			return

		var enemy = result.collider as Enemy

		if enemy != null:
			enemy.hit()

func _shoot(): 
	smoke.emitting = true

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity += get_gravity() * delta
		
	if Input.is_action_pressed("left"):
		rotate_object_local(Vector3(0.0, 1.0, 0.0), deg_to_rad(TURN_DEGREES))
	if Input.is_action_pressed("right"):
		rotate_object_local(Vector3(0.0, 1.0, 0.0), deg_to_rad(-TURN_DEGREES))
		
	var forward := -transform.basis.z

	if Input.is_action_pressed("up"):
		velocity.x = forward.x * SPEED
		velocity.z = forward.z * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0.0, DECEL * delta)
		velocity.z = move_toward(velocity.z, 0.0, DECEL * delta)

	move_and_slide()
