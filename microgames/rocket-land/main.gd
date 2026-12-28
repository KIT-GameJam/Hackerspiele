extends MicroGame

const GRID := Vector2i(20, 11)
const RADIUS := 1
const MARGIN := RADIUS + 1
const PAD_DISTANCE := 3
## Shafts closer than this would leave walls that are too thin for the tile set.
const MIN_SHAFT_DISTANCE := 5
const MAX_SHAFT_DISTANCE := 7
const MIN_SHAFT_HEIGHT := 3

const TILE_SOURCE := 1
const CENTER_TILE := Vector2i(1, 1)
const FILL_TILES: Array[Vector2i] = [CENTER_TILE, Vector2i(3, 2), Vector2i(4, 2), Vector2i(4, 3), Vector2i(4, 4)]
const SLOPE_TILES: Dictionary[Vector2i, Vector2i] = {
	Vector2i(-1, -1): Vector2i(0, 3),
	Vector2i(1, -1): Vector2i(1, 3),
	Vector2i(-1, 1): Vector2i(2, 3),
	Vector2i(1, 1): Vector2i(3, 3),
}
const CORNER_TILES: Dictionary[Vector2i, Vector2i] = {
	Vector2i(-1, -1): Vector2i(0, 4),
	Vector2i(1, -1): Vector2i(1, 4),
	Vector2i(-1, 1): Vector2i(2, 4),
	Vector2i(1, 1): Vector2i(3, 4),
}

const ROCKET_OFFSET := Vector2(0, -36)

@export var tile_map: TileMapLayer
@export var rocket: CharacterBody2D
@export var start_pad: Area2D
@export var goal_pad: Area2D

func _ready() -> void:
	gen_world()

func gen_world() -> void:
	var path := gen_path()
	var open_cells := carve_tunnel(path)
	var slopes := find_slopes(open_cells)
	for cell in slopes:
		tile_map.set_cell(cell, TILE_SOURCE, SLOPE_TILES[slopes[cell]])
		# slopes are only open towards the tunnel, so for the walls they count as filled
		open_cells.erase(cell)
	for x in GRID.x:
		for y in GRID.y:
			var cell := Vector2i(x, y)
			if cell not in open_cells and cell not in slopes:
				tile_map.set_cell(cell, TILE_SOURCE, pick_tile(cell, open_cells))

	start_pad.global_position = get_ground_position(path.front())
	goal_pad.global_position = get_ground_position(path.back())
	rocket.global_position = start_pad.global_position + ROCKET_OFFSET

func gen_path() -> Array[Vector2i]:
	var rows := range(MARGIN, GRID.y - MARGIN)
	var last_column := GRID.x - 1 - MARGIN
	var cell := Vector2i(MARGIN, rows.pick_random())
	var path: Array[Vector2i] = [cell]
	var shaft := cell.x + PAD_DISTANCE + randi_range(0, MAX_SHAFT_DISTANCE - MIN_SHAFT_DISTANCE)
	while cell.x < last_column:
		if cell.x == shaft and shaft <= last_column - PAD_DISTANCE:
			var row: int = rows.filter(func(y: int) -> bool: return absi(y - cell.y) >= MIN_SHAFT_HEIGHT).pick_random()
			while cell.y != row:
				cell.y += signi(row - cell.y)
				path.append(cell)
			shaft += randi_range(MIN_SHAFT_DISTANCE, MAX_SHAFT_DISTANCE)
		cell.x += 1
		path.append(cell)

	if randi() % 2:
		path.reverse()
	return path

func carve_tunnel(path: Array[Vector2i]) -> Dictionary[Vector2i, bool]:
	var open_cells: Dictionary[Vector2i, bool] = {}
	for cell in path:
		for x in range(-RADIUS, RADIUS + 1):
			for y in range(-RADIUS, RADIUS + 1):
				open_cells[cell + Vector2i(x, y)] = true
	return open_cells

func find_slopes(open_cells: Dictionary[Vector2i, bool]) -> Dictionary[Vector2i, Vector2i]:
	var slopes: Dictionary[Vector2i, Vector2i] = {}
	for x in GRID.x:
		for y in GRID.y:
			var cell := Vector2i(x, y)
			var opening := get_opening(cell, open_cells)
			if opening in SLOPE_TILES:
				slopes[cell] = opening
	return slopes

func get_opening(cell: Vector2i, open_cells: Dictionary[Vector2i, bool]) -> Vector2i:
	var opening := Vector2i.ZERO
	for side: Vector2i in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
		if cell + side in open_cells:
			opening += side
	return opening

func pick_tile(cell: Vector2i, open_cells: Dictionary[Vector2i, bool]) -> Vector2i:
	var opening := get_opening(cell, open_cells)
	if opening != Vector2i.ZERO:
		return CENTER_TILE + opening
	for diagonal in CORNER_TILES:
		if cell + diagonal in open_cells:
			return CORNER_TILES[diagonal]
	return FILL_TILES.pick_random()

func get_ground_position(cell: Vector2i) -> Vector2:
	var floor_cell := cell + Vector2i.DOWN * (RADIUS + 1)
	var floor_top := tile_map.map_to_local(floor_cell) + Vector2.UP * tile_map.tile_set.tile_size.y / 2.0
	return tile_map.to_global(floor_top)

func _on_goal_pad_player_landed() -> void:
	finished.emit(Result.Win)


func _on_rocket_crashed() -> void:
	finished.emit(Result.Loss)
