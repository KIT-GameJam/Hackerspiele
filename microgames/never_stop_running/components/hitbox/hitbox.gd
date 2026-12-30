class_name Hitbox
extends Area2D


@export var damage: int = 1


func _ready() -> void:
	area_entered.connect(_on_area_entered)


func _on_area_entered(other_area: Area2D):
	print(other_area)
	var hurtbox = other_area as Hurtbox
	hurtbox.damage(damage)
