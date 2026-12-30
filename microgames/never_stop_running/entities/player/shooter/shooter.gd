class_name Shooter
extends Marker2D


const SHOOTING_COOLDOWN = 0.6
const FIREBALL_SCENE = preload("res://microgames/never_stop_running/entities/fireball/fireball.tscn")


@export var player: Player2D

@onready var shooting_cooldown_timer: Timer = $ShootingCooldownTimer


func _ready() -> void:
	shooting_cooldown_timer.wait_time = SHOOTING_COOLDOWN


func _physics_process(delta: float) -> void:
	if Input.is_action_pressed("submit") and shooting_cooldown_timer.is_stopped():
		shoot()


func get_direction() -> Vector2:
	if player.visuals.scale == Vector2(-1, 1):
		return Vector2.LEFT
	else:
		return Vector2.RIGHT


func shoot():
	var fireball = FIREBALL_SCENE.instantiate() as Projectile
	fireball.start(global_position, get_direction(), true)
	shooting_cooldown_timer.start()
	player.fireballs_node.add_child(fireball)
