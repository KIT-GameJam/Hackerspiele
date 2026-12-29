extends Node3D

@export var correct_tile = 0
@export var tileset_basic: Array[BaseMaterial3D]
@export var tileset_40c3: Array[BaseMaterial3D]

var tiles: Array[Node]

func _ready() -> void:
	tiles = [
		$BottomLeft, $Bottom, $BottomRight,
		$Left, $Center, $Right,
		$TopLeft, $Top, $TopRight
	]
	
	var tilesets = [tileset_basic, tileset_40c3]
	var tileset = tilesets[randi_range(0, len(tilesets) - 1)]
	
	var tileset_pool = [0, 1, 2, 3, 4, 5, 6, 7, 8]
	for i in range(len(tiles)):
		var j = randi_range(0, len(tileset_pool) - 1)
		
		tiles[i].material_override = tileset[tileset_pool[j]]
		tileset_pool.remove_at(j)

func reveal():
	tiles[correct_tile].visible = false

func get_correct_tile_texture() -> Texture2D:
	return tiles[correct_tile].material_override.albedo_texture

func get_correct_tile_position() -> Vector2:
	return Vector2(tiles[correct_tile].position.x, tiles[correct_tile].position.z)
