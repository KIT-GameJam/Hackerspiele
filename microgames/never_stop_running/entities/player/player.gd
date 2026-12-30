class_name Player2D
extends CharacterBody2D


signal died


const SPEED = 300.0 # Base horizontal movement speed (always sprinting, there is no action for a dash)
const ACCELERATION = 1500.0 # Base acceleration
const FRICTION = 2500.0 # Base friction

const GRAVITY = 1500.0 # Gravity when moving upwards
const FALL_GRAVITY = 1500.0 # Gravity when falling downwards
const FAST_FALL_GRAVITY = 2500.0 # Gravity while holding "fast_fall"
const WALL_GRAVITY = 100.0 # Gravity while sliding on a wall

const JUMP_VELOCITY = -400.0 # Maximum jump strength
const MULTI_JUMP_VELOCITY = -300.0
const WALL_JUMP_VELOCITY = -400.0 # Maximum wall jump strength
const WALL_JUMP_PUSHBACK = 200.0 # Horizontal push strength off walls

const INPUT_BUFFER_PATIENCE = 0.1 # Input queue patience time
const COYOTE_TIME = 0.08 # Coyote patience time


@export var max_speed := 100
@export var max_multi_jumps := 1
@export var fireballs_node: Node2D

var input_buffer : Timer # Reference to the input queue timer
var coyote_timer : Timer # Reference to the coyote timer

var coyote_jump_available := true
var used_multi_jumps := 0

var respawn_pos: Vector2 = Vector2.ZERO
var score: int:
	set(value):
		coins_progress_bar.value += value

@onready var visuals: Node2D = $Visuals
@onready var animated_sprite_2d: AnimatedSprite2D = $Visuals/AnimatedSprite2D
@onready var coins_progress_bar: ProgressBar = $PlayerUI/CoinsProgressBar
@onready var player_ui: CanvasLayer = $PlayerUI


func _ready() -> void:
	# Set up input buffer timer
	input_buffer = Timer.new()
	input_buffer.wait_time = INPUT_BUFFER_PATIENCE
	input_buffer.one_shot = true
	add_child(input_buffer)
	
	# Set up coyote timer
	coyote_timer = Timer.new()
	coyote_timer.wait_time = COYOTE_TIME
	coyote_timer.one_shot = true
	add_child(coyote_timer)
	coyote_timer.timeout.connect(_on_coyote_timer_timeout)
	
	player_ui.visible = true


func _process(delta: float) -> void:
	update_animations()


func update_animations():
	if velocity.x > 0:
		animated_sprite_2d.play("run")
		visuals.scale = Vector2(1, 1)
	elif velocity.x < 0:
		animated_sprite_2d.play("run")
		visuals.scale = Vector2(-1, 1)
	elif abs(velocity) == Vector2.ZERO:
		animated_sprite_2d.play("idle")


func _physics_process(delta) -> void:
	# Get inputs
	var horizontal_input := Input.get_axis("left", "right")
	var jump_attempted := Input.is_action_just_pressed("up")
	
	# Add the gravity and handle jumping
	if jump_attempted or input_buffer.time_left > 0:
		if coyote_jump_available: # If jumping on the ground
			velocity.y = JUMP_VELOCITY
			used_multi_jumps = 0
			coyote_jump_available = false
		elif is_on_wall() and horizontal_input != 0: # If jumping off a wall
			velocity.y = WALL_JUMP_VELOCITY
			velocity.x = WALL_JUMP_PUSHBACK * -sign(horizontal_input)
		elif !is_on_floor() and used_multi_jumps != max_multi_jumps: # If double-jumping
			velocity.y = MULTI_JUMP_VELOCITY
			used_multi_jumps += 1
		elif jump_attempted: # Queue input buffer if jump was attempted
			input_buffer.start()
	
	# Shorten jump if jump key is released
	if Input.is_action_just_released("up") and velocity.y < 0:
		velocity.y = JUMP_VELOCITY / 4
	
	# Apply gravity and reset coyote jump
	if is_on_floor():
		coyote_jump_available = true
		coyote_timer.stop()
	else:
		if coyote_jump_available:
			if coyote_timer.is_stopped():
				coyote_timer.start()
		velocity.y += _get_gravity(horizontal_input) * delta
	
	# Handle horizontal motion and friction
	var floor_damping := 1.0 if is_on_floor() else 0.2 # Set floor damping, friction is less when in air
	if horizontal_input:
		velocity.x = move_toward(velocity.x, horizontal_input * SPEED, ACCELERATION * delta)
	else:
		velocity.x = move_toward(velocity.x, 0, (FRICTION * delta) * floor_damping)
	
	# Apply velocity
	move_and_slide()


## Returns the gravity based on the state of the player
func _get_gravity(input_dir : float = 0) -> float:
	if Input.is_action_pressed("down"):
		return FAST_FALL_GRAVITY
	if is_on_wall_only() and velocity.y > 0 and input_dir != 0:
		return WALL_GRAVITY
	return GRAVITY if velocity.y < 0 else FALL_GRAVITY


## Reset coyote jump
func _on_coyote_timer_timeout() -> void:
	coyote_jump_available = false
