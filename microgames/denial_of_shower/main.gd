extends MicroGame

enum Side { RIGHT = 1, DOWN = 2, LEFT = 4, UP = 8 }

const DIRECTIONS: Dictionary[int, Vector2i] = {
	Side.RIGHT: Vector2i.RIGHT,
	Side.DOWN: Vector2i.DOWN,
	Side.LEFT: Vector2i.LEFT,
	Side.UP: Vector2i.UP,
}

const PIPES := 1
const CORNERS := 2

const FLIP_H := TileSetAtlasSource.TRANSFORM_FLIP_H
const FLIP_V := TileSetAtlasSource.TRANSFORM_FLIP_V
const TRANSPOSE := TileSetAtlasSource.TRANSFORM_TRANSPOSE

const HORIZONTAL := Side.LEFT | Side.RIGHT
const VERTICAL := Side.UP | Side.DOWN

const END := Vector2i(0, 0)
const STRAIGHT := Vector2i(1, 0)
const CORNER_LEFT_DOWN := Vector2i(2, 0)
const T_UP := Vector2i(0, 1)
const T_DOWN := Vector2i(1, 1)
const CROSS := Vector2i(2, 1)
const SOCKET := Vector2i(1, 2)
# these are in the CORNERS source, because flipping a corner would put the highlight on the wrong side
const CORNER_RIGHT_DOWN := Vector2i(0, 0)
const CORNER_LEFT_UP := Vector2i(1, 0)
const CORNER_RIGHT_UP := Vector2i(2, 0)

const PIPE_TILES: Dictionary[int, Array] = {
	Side.RIGHT: [PIPES, END, 0],
	Side.LEFT: [PIPES, END, FLIP_H],
	Side.DOWN: [PIPES, END, TRANSPOSE | FLIP_H],
	Side.UP: [PIPES, END, TRANSPOSE | FLIP_H | FLIP_V],
	HORIZONTAL: [PIPES, STRAIGHT, 0],
	VERTICAL: [PIPES, STRAIGHT, TRANSPOSE | FLIP_H],
	Side.LEFT | Side.DOWN: [PIPES, CORNER_LEFT_DOWN, 0],
	Side.RIGHT | Side.DOWN: [CORNERS, CORNER_RIGHT_DOWN, 0],
	Side.LEFT | Side.UP: [CORNERS, CORNER_LEFT_UP, 0],
	Side.RIGHT | Side.UP: [CORNERS, CORNER_RIGHT_UP, 0],
	HORIZONTAL | Side.UP: [PIPES, T_UP, 0],
	HORIZONTAL | Side.DOWN: [PIPES, T_DOWN, 0],
	VERTICAL | Side.RIGHT: [PIPES, T_UP, TRANSPOSE | FLIP_H | FLIP_V],
	VERTICAL | Side.LEFT: [PIPES, T_DOWN, TRANSPOSE | FLIP_H | FLIP_V],
	HORIZONTAL | VERTICAL: [PIPES, CROSS, 0],
}

const BOUNDS := Rect2i(0, 0, 10, 6)
const SOURCE := Vector2i(0, 5)
const TARGET := Vector2i(9, 0)

const SOCKET_COUNT := 6

var correct_tile: Vector2i

@onready var tile_map: TileMapLayer = $TileMap
@onready var valve: CharacterBody2D = $Valve
@onready var label: Label = $Label

func _ready() -> void:
	generate_level()
	blink_label()

func blink_label() -> void:
	var tween := create_tween().set_loops(3)
	tween.tween_callback(label.show)
	tween.tween_interval(0.35)
	tween.tween_callback(label.hide)
	tween.tween_interval(0.15)

func generate_level() -> void:
	while not try_generate_level():
		pass

func try_generate_level() -> bool:
	var parents := grow_pipes()
	var open_sides := get_open_sides(parents)

	# the pipes form a tree, so following the parents gives the only path between source and target
	var path: Array[Vector2i] = []
	var path_cell := parents[TARGET]
	while path_cell != SOURCE:
		path.append(path_cell)
		path_cell = parents[path_cell]

	var path_candidates: Array[Vector2i] = []
	var decoy_candidates: Array[Vector2i] = []
	for cell in open_sides:
		if open_sides[cell] in [HORIZONTAL, VERTICAL] and cell.y < BOUNDS.end.y - 1:
			if cell in path:
				path_candidates.append(cell)
			else:
				decoy_candidates.append(cell)
	if path_candidates.is_empty() or decoy_candidates.size() < SOCKET_COUNT - 1:
		return false

	correct_tile = path_candidates.pick_random()
	decoy_candidates.shuffle()
	var sockets := decoy_candidates.slice(0, SOCKET_COUNT - 1)
	sockets.append(correct_tile)

	for cell in open_sides:
		var tile := PIPE_TILES[open_sides[cell]]
		var atlas_coords: Vector2i = SOCKET if cell in sockets else tile[1]
		tile_map.set_cell(cell, tile[0], atlas_coords, tile[2])
	return true

func grow_pipes() -> Dictionary[Vector2i, Vector2i]:
	var start := SOURCE + Vector2i.UP
	var parents: Dictionary[Vector2i, Vector2i] = {
		start: SOURCE,
		TARGET: TARGET + Vector2i.LEFT,
	}
	var stack: Array[Vector2i] = [start]
	while not stack.is_empty():
		var cell: Vector2i = stack.back()
		var free_cells: Array[Vector2i] = []
		for direction: Vector2i in DIRECTIONS.values():
			var new_cell := cell + direction
			if BOUNDS.has_point(new_cell) and new_cell != SOURCE and new_cell not in parents:
				free_cells.append(new_cell)
		if free_cells.is_empty():
			stack.pop_back()
			continue
		var next_cell: Vector2i = free_cells.pick_random()
		parents[next_cell] = cell
		stack.push_back(next_cell)
	return parents

func get_open_sides(parents: Dictionary[Vector2i, Vector2i]) -> Dictionary[Vector2i, int]:
	var open_sides: Dictionary[Vector2i, int] = {}
	for cell in parents:
		for side in DIRECTIONS:
			var neighbour := cell + DIRECTIONS[side]
			if parents[cell] == neighbour or parents.get(neighbour) == cell:
				open_sides[cell] = open_sides.get(cell, 0) | side
	open_sides.erase(TARGET)
	return open_sides

func check_valve_placed_correctly() -> void:
	var valve_tile := tile_map.local_to_map(tile_map.to_local(valve.global_position))
	if tile_map.get_cell_atlas_coords(valve_tile) != SOCKET:
		return
	finished.emit(Result.Win if valve_tile == correct_tile else Result.Loss)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("submit"):
		check_valve_placed_correctly()
		
