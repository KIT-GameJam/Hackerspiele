extends Node2D

## Speed of the light in pixels per second.
const SPEED = 400.0
## How far the pupil moves away from the middle of the eye, in pixels.
const PUPIL_RANGE = 10.0
const CROSSHAIR_COLOR = Color("e9edeb")
## The crosshair has this color while it is on a target.
const CROSSHAIR_LOCKED_COLOR = Color(1, 0.2, 0.2)

signal imposter_killed
signal npc_killed

@onready var light: CharacterBody2D = $Light
@onready var point_light: PointLight2D = $Light/PointLight2D
@onready var light_shape: CircleShape2D = $Light/CollisionShape2D.shape
## Distance between the eye and the upper edge of the light.
@onready var light_gap := light.position.y - light_shape.radius
@onready var npc_target: Area2D = $Light/NPCTarget
@onready var crosshair: Sprite2D = $Light/Crosshair
@onready var crosshair_glow: Sprite2D = $Light/CrosshairGlow
@onready var pupil: Sprite2D = $Pupil
@onready var pupil_center := pupil.position

var current_target: Node2D

func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("submit"):
		kill_npc()
	
	var direction = Input.get_vector("left", "right", "up", "down")
	if direction:
		light.velocity = direction * SPEED
		light.move_and_slide()

	update_target()
	look_at_light()

func update_target() -> void:
	current_target = null
	for body in npc_target.get_overlapping_bodies():
		if not current_target or distance_to_crosshair(body) < distance_to_crosshair(current_target):
			current_target = body

	var locked := current_target != null
	crosshair.modulate = CROSSHAIR_LOCKED_COLOR if locked else CROSSHAIR_COLOR
	crosshair_glow.visible = locked

func distance_to_crosshair(body: Node2D) -> float:
	return body.global_position.distance_squared_to(npc_target.global_position)

func set_light_radius(radius: float) -> void:
	point_light.texture_scale = radius / (point_light.texture.get_width() / 2.0)
	light_shape.radius = radius
	light.position.y = light_gap + radius

func look_at_light() -> void:
	var direction := pupil_center.direction_to(light.position)
	pupil.position = (pupil_center + direction * PUPIL_RANGE).round()

func kill_npc():
	if not current_target:
		return
	
	if current_target.is_imposter:
		imposter_killed.emit()
	else:
		npc_killed.emit()
