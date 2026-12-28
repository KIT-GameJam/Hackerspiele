extends Node

@export var plane_scene: PackedScene

var _planes: Array[Node]
var _current_plane: int = 0

func _on_spawn_timer_timeout():
	var plane = plane_scene.instantiate()
	plane.position.y = -20.0
	plane.correct_tile = randi_range(0, 8)
	_planes.append(plane)
	add_child(plane)

func generate(time: float, difficulty: float):
	pass

func get_current_correct_tile() -> int:
	return _planes[_current_plane].correct_tile

func get_current_plane_height() -> float:
	return _planes[_current_plane].position.y

func _process(delta: float) -> void:
	for plane in _planes:
		plane.position.y += delta * 5
		
		if plane.position.y >= -1.0:
			plane.reveal()
			
	if _current_plane < _planes.count():
		var plane = _planes[_current_plane]

		if plane.position.y >= 1.0:
			plane.reveal()

		if plane.position.y >= 0.0:
			_current_plane++
