class_name Checkpoint
extends Area2D


@onready var animation_player: AnimationPlayer = $AnimationPlayer


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _on_body_entered(other_body: Node2D):
	if !other_body is Player2D:
		return
	
	var player = other_body as Player2D
	player.respawn_pos = global_position
	animation_player.play("activate")
	await animation_player.animation_finished
	animation_player.play("idle")
