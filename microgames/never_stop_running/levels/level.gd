class_name Level
extends MicroGame


@export var player: Player2D
@export var coins: Node2D
@export var level_end: LevelEnd


func _ready() -> void:
	player.coins_progress_bar.min_value = 0
	player.coins_progress_bar.max_value = coins.get_child_count()
	player.died.connect(finished.emit.bind(Result.Loss))
	level_end.reached.connect(finished.emit.bind(Result.Win))
