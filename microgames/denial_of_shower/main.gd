extends MicroGame

enum Side { RIGHT = 1, DOWN = 2, LEFT = 4, UP = 8 }

const DIRECTIONS: Dictionary[int, Vector2i] = {
	Side.RIGHT: Vector2i.RIGHT,
	Side.DOWN: Vector2i.DOWN,
	Side.LEFT: Vector2i.LEFT,
	Side.UP: Vector2i.UP,
}
const OPPOSITE_SIDES: Dictionary[int, int] = {
	Side.RIGHT: Side.LEFT,
	Side.DOWN: Side.UP,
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

const WINS_KEY := "denial_of_shower_wins"
const STAGES: Array[Dictionary] = [
	{branching = 0.0, junctions = 0, path_length = 0, detours = 0, detour_sockets = 0, tricky_sockets = false},
	{branching = 0.2, junctions = 6, path_length = 20, detours = 0, detour_sockets = 0, tricky_sockets = true},
	{branching = 0.2, junctions = 6, path_length = 18, detours = 3, detour_sockets = 1, tricky_sockets = true},
	{branching = 0.1, junctions = 6, path_length = 18, detours = 4, detour_sockets = 2, tricky_sockets = true},
]

var stage: Dictionary
var correct_tile: Vector2i

@onready var tile_map: TileMapLayer = $TileMap
@onready var valve: CharacterBody2D = $Valve

func _ready() -> void:
	var wins: int = storage.get(WINS_KEY, 0)
	stage = STAGES[mini(wins, STAGES.size() - 1)]
	generate_level()

func generate_level() -> void:
	while not try_generate_level():
		pass

func try_generate_level() -> bool:
	var parents := grow_pipes()
	var open_sides := get_open_sides(parents)
	add_detours(open_sides)

	var path: Array[Vector2i] = []
	var path_cell := parents[TARGET]
	while path_cell != SOURCE:
		path.append(path_cell)
		path_cell = parents[path_cell]

	var junctions := path.filter(func(cell: Vector2i) -> bool:
		return PIPE_TILES[open_sides[cell]][1] in [T_UP, T_DOWN, CROSS]
	)
	if path.size() < stage.path_length or junctions.size() < stage.junctions:
		return false

	var correct_area := path.slice(3, -3) if stage.tricky_sockets else path
	var correct_candidates: Array[Vector2i] = []
	var detour_candidates: Array[Vector2i] = []
	var other_candidates: Array[Vector2i] = []
	for cell in open_sides:
		if open_sides[cell] not in [HORIZONTAL, VERTICAL] or cell.y == BOUNDS.end.y - 1:
			continue
		if cell not in path:
			if not stage.tricky_sockets or not is_next_to_end(open_sides, cell):
				other_candidates.append(cell)
		elif water_reaches_target(open_sides, cell):
			detour_candidates.append(cell)
		elif cell in correct_area:
			correct_candidates.append(cell)
	if correct_candidates.is_empty() or detour_candidates.size() < stage.detour_sockets:
		return false

	correct_tile = correct_candidates.pick_random()
	detour_candidates.shuffle()
	var sockets := detour_candidates.slice(0, stage.detour_sockets)
	other_candidates.append_array(detour_candidates.slice(stage.detour_sockets))
	other_candidates.shuffle()
	sockets.append_array(other_candidates.slice(0, SOCKET_COUNT - 1 - sockets.size()))
	sockets.append(correct_tile)
	if sockets.size() < SOCKET_COUNT:
		return false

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
		var index := stack.size() - 1
		if randf() < stage.branching:
			index = randi_range(0, index)
		var cell := stack[index]
		var free_cells: Array[Vector2i] = []
		for direction: Vector2i in DIRECTIONS.values():
			var new_cell := cell + direction
			if BOUNDS.has_point(new_cell) and new_cell != SOURCE and new_cell not in parents:
				free_cells.append(new_cell)
		if free_cells.is_empty():
			stack.remove_at(index)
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

func add_detours(open_sides: Dictionary[Vector2i, int]) -> void:
	var closed_connections: Array[Array] = []
	for cell in open_sides:
		for side in OPPOSITE_SIDES:
			if cell + DIRECTIONS[side] in open_sides and not open_sides[cell] & side:
				closed_connections.append([cell, side])
	closed_connections.shuffle()
	for connection in closed_connections.slice(0, stage.detours):
		var cell: Vector2i = connection[0]
		var side: int = connection[1]
		open_sides[cell] |= side
		open_sides[cell + DIRECTIONS[side]] |= OPPOSITE_SIDES[side]

func is_next_to_end(open_sides: Dictionary[Vector2i, int], cell: Vector2i) -> bool:
	for side in DIRECTIONS:
		if open_sides[cell] & side and open_sides[cell + DIRECTIONS[side]] in DIRECTIONS:
			return true
	return false

func water_reaches_target(open_sides: Dictionary[Vector2i, int], closed_cell: Vector2i) -> bool:
	var visited: Dictionary[Vector2i, bool] = {SOURCE: true, closed_cell: true}
	var stack: Array[Vector2i] = [SOURCE + Vector2i.UP]
	while not stack.is_empty():
		var cell: Vector2i = stack.pop_back()
		if cell == TARGET:
			return true
		if cell in visited:
			continue
		visited[cell] = true
		for side in DIRECTIONS:
			if open_sides[cell] & side:
				stack.push_back(cell + DIRECTIONS[side])
	return false

func check_valve_placed_correctly() -> void:
	var valve_tile := tile_map.local_to_map(tile_map.to_local(valve.global_position))
	if tile_map.get_cell_atlas_coords(valve_tile) != SOCKET:
		return
	if valve_tile != correct_tile:
		finished.emit(Result.Loss)
		return
	storage[WINS_KEY] = storage.get(WINS_KEY, 0) + 1
	finished.emit(Result.Win)

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("submit"):
		check_valve_placed_correctly()
		
