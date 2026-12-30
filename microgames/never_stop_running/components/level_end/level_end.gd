class_name LevelEnd
extends Area2D


## The player reached the end with all coins.
signal reached


func _ready() -> void:
	body_entered.connect(finish_level)


func finish_level(other_body: Node2D):
	if !other_body is Player2D:
		return
	
	if other_body.coins_progress_bar.value == other_body.coins_progress_bar.max_value:
		reached.emit()
