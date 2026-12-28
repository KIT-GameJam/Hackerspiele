extends Node3D

@export var correct_tile = 0

var tiles: Array[Node]

func _ready() -> void:
	tiles = [
		$BottomLeft, $Bottom, $BottomRight,
		$Left, $Center, $Right,
		$TopLeft, $Top, $TopRight
	]

func reveal():
	tiles[correct_tile].visible = false
