class_name Coin
extends Area2D


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(other_body: Node2D):
	if !other_body is Player2D:
		return
	
	var player = other_body as Player2D
	player.score += 1
	queue_free()
