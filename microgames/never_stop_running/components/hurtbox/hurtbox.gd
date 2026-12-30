class_name Hurtbox
extends Area2D


@export var health_component: HealthComponent


func damage(value: int):
	health_component.damage(value)
