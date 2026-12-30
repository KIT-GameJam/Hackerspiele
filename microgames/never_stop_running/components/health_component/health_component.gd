class_name HealthComponent
extends Node


@export var max_health: int

var current_health: int


func _ready() -> void:
	current_health = max_health


func damage(value: int):
	current_health -= value
	print(owner, current_health)
	
	if current_health <= 0:
		kill()


func heal(value: int):
	damage(-value)


func kill():
	owner.queue_free()
