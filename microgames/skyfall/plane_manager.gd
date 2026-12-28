extends Node

@export var plane_scene: PackedScene

var planes: Array[Node]

func _on_spawn_timer_timeout():
	var plane = plane_scene.instantiate()
	plane.position = $SpawnPosition.position
	plane.correct_tile = randi_range(0, 8)
	planes.append(plane)
	add_child(plane)


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	for plane in planes:
		plane.position.y += delta * 5
		
		if plane.position.y >= -1.0:
			plane.reveal()
