class_name Projectile
extends Area2D


const SPEED = 72.0 # Pixels per second


@export var animated_sprite_2d: AnimatedSprite2D
@export var animatable_body_2d: AnimatableBody2D
@export var life_time_timer: Timer

var can_destroy := false
var direction: Vector2


func _ready() -> void:
	life_time_timer.timeout.connect(_on_life_time_timer_timeout)
	body_entered.connect(_on_body_entered)


func start(spawn_pos: Vector2, projectile_direction: Vector2, destructive: bool = false):
	global_position = spawn_pos
	direction = projectile_direction
	can_destroy = destructive
	if projectile_direction == Vector2.LEFT:
		rotation_degrees = -90
	else:
		rotation_degrees = 90
	
	animated_sprite_2d.play("fly")
	set_physics_process(true)


func _physics_process(delta: float) -> void:
	global_position += direction * SPEED * delta
	animatable_body_2d.global_position = global_position


func destroy():
	set_physics_process(false)
	
	var tween = create_tween()
	tween.tween_property(self, "scale", Vector2.ZERO, 0.6)
	
	await tween.finished
	
	queue_free()


func _on_life_time_timer_timeout():
	destroy()


func _on_body_entered(other_body: Node2D):
	if other_body is TileMapLayer:
		destroy()
