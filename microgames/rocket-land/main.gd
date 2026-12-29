extends MicroGame

const GRID := Vector2i(20, 11)
const PAD_COLUMN := 2
const PAD_DISTANCE := 3
## Thinner walls between the shafts are not supported by the tile set.
const MIN_WALL_WIDTH := 2

const STAGES: Array[Dictionary] = [
	{tunnel_width = 3, shafts = 1, min_shaft_height = 3},
	{tunnel_width = 3, shafts = 2, min_shaft_height = 5},
	{tunnel_width = 2, shafts = 2, min_shaft_height = 3},
	{tunnel_width = 2, shafts = 3, min_shaft_height = 3},
]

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

var stage: Dictionary

func _ready() -> void:
	stage = STAGES[mini(wins, STAGES.size() - 1)]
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

	start_pad.global_position = get_pad_position(path.front())
	goal_pad.global_position = get_pad_position(path.back())
	rocket.global_position = start_pad.global_position + ROCKET_OFFSET

## The path consists of the top left cells of the tunnel.
func gen_path() -> Array[Vector2i]:
	var last_column: int = GRID.x - 1 - stage.tunnel_width
	var rows := range(1, GRID.y - stage.tunnel_width)
	var start_rows := rows.filter(func(row: int) -> bool: return not get_shaft_ends(rows, row).is_empty())
	var cell := Vector2i(1, start_rows.pick_random())
	var path: Array[Vector2i] = [cell]
	var shafts := gen_shafts(cell.x + PAD_DISTANCE, last_column - PAD_DISTANCE)
	while cell.x < last_column:
		if cell.x in shafts:
			var row: int = get_shaft_ends(rows, cell.y).pick_random()
			while cell.y != row:
				cell.y += signi(row - cell.y)
				path.append(cell)
		cell.x += 1
		path.append(cell)

	if randi() % 2:
		path.reverse()
	return path

func gen_shafts(first_column: int, last_column: int) -> Array[int]:
	var min_distance: int = stage.tunnel_width + MIN_WALL_WIDTH
	var free_columns: int = last_column - first_column - (stage.shafts - 1) * min_distance
	var offsets: Array[int] = []
	for i in stage.shafts:
		offsets.append(randi_range(0, free_columns))
	offsets.sort()

	var shafts: Array[int] = []
	for i in stage.shafts:
		shafts.append(first_column + i * min_distance + offsets[i])
	return shafts

func get_shaft_ends(rows: Array, start_row: int) -> Array:
	return rows.filter(func(row: int) -> bool: return absi(row - start_row) >= stage.min_shaft_height)

func carve_tunnel(path: Array[Vector2i]) -> Dictionary[Vector2i, bool]:
	var open_cells: Dictionary[Vector2i, bool] = {}
	for cell in path:
		for x in stage.tunnel_width:
			for y in stage.tunnel_width:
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

## The ends of the tunnel are slopes, so the pads are one column further inside.
func get_pad_position(tunnel_end: Vector2i) -> Vector2:
	var column := PAD_COLUMN if tunnel_end.x == 1 else GRID.x - 1 - PAD_COLUMN
	var ground_cell := Vector2i(column, tunnel_end.y + stage.tunnel_width)
	var ground_top := tile_map.map_to_local(ground_cell) + Vector2.UP * tile_map.tile_set.tile_size.y / 2.0
	return tile_map.to_global(ground_top)

func _on_goal_pad_player_landed() -> void:
	finished.emit(Result.Win)


func _on_rocket_crashed() -> void:
	finished.emit(Result.Loss)
