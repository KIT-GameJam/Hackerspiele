extends Area2D

signal player_landed;

func _on_body_entered(_body: Node2D) -> void:
	player_landed.emit();
