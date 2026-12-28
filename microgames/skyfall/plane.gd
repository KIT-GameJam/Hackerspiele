extends Node3D

@export var correct_tile = 0

var tiles = [
	$TopLeft, $Top, $TopRight,
	$Left, $Center, $Right,
	$BottomLeft, $Bottom, $BottomRight
]

func reveal():
	tiles[correct_tile].visible = false
