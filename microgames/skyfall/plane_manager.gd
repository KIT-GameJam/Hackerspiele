extends Node

@export var plane_scene: PackedScene

var _planes: Array[Node]
var _current_plane: int = 0
var _difficulty: int = 0;

func generate(difficulty: int) -> void:
	_difficulty = difficulty;
	for i in range(2):
		var plane = plane_scene.instantiate()
		plane.position.y = -(i + (difficulty + 2) / 2) * 15
		plane.correct_tile = randi_range(0, 8)
		_planes.append(plane)
		add_child(plane)

func generate_new_plane() -> void:
	var plane = plane_scene.instantiate()
	plane.position.y = _planes[-1].position.y - 15
	plane.correct_tile = randi_range(0, 8)
	_planes.append(plane)
	add_child(plane)

func next_plane() -> bool:
	_current_plane += 1
	generate_new_plane()
	return _current_plane >= len(_planes)

func get_current_correct_tile_texture() -> Texture2D:
	if _current_plane >= len(_planes):
		return null

	return _planes[_current_plane].get_correct_tile_texture()

func get_current_correct_tile() -> int:
	if _current_plane >= len(_planes):
		return 0

	return _planes[_current_plane].correct_tile

func get_current_correct_tile_position() -> Vector2:
	if _current_plane >= len(_planes):
		return Vector2(0, 0)

	return _planes[_current_plane].get_correct_tile_position()

func get_current_plane_height() -> float:
	if _current_plane >= len(_planes):     
		return -INF

	return _planes[_current_plane].position.y

func get_previous_plane_height() -> float:
	if _current_plane <= 0:
		return INF

	return _planes[_current_plane - 1].position.y   
 
func _process(delta: float) -> void:
	for plane in _planes:
		var speed_difficulty = _current_plane + self._difficulty;
		var speed = (1.0 - 1.0 / (2 + 2 * _difficulty * _difficulty)) * max(min(max(min(5.0 + speed_difficulty * 1,5, 10.0), 4 * sqrt(2 * speed_difficulty)), 16), 11.0 + speed_difficulty)
		if Input.is_action_pressed("submit"):
			speed *= 2.0
			
		plane.position.y += delta * speed
			
	if _current_plane < len(_planes):
		var plane = _planes[_current_plane]

		if plane.position.y >= -1.0:
			plane.reveal()
