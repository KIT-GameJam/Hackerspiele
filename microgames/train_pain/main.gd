extends MicroGame

const train_scene: PackedScene = preload("res://microgames/train_pain/sbahn.tscn")

func _ready() -> void:
	for i in range(2):
		spawn_train(i)

func spawn_train(gleis: int) -> void:
	var train: Node2D = train_scene.instantiate()
	add_child(train)
	var is_large := randi() & 1 != 0
	train.build_train(2 if is_large else 1)
	var xdest: float
	if is_large:
		xdest = 950.0
	else:
		xdest = 600.0 if randi() & 1 else 1200.0
	train.gleis = gleis
	train.respawner = self
	train.spawn_at(xdest, randi() & 1 != 0)

func respawn_train(gleis: int) -> void:
	var tween := create_tween()
	tween.tween_interval(randf_range(0.1, 1.2))
	tween.tween_callback(func(): spawn_train(gleis))
