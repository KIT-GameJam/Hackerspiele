extends Node3D
class_name Room

static var wall_scene: PackedScene = preload("res://microgames/retrolabyrinth/wall.tscn")

const WALL_HEIGHT := 3.0
const WALL_WIDTH := 8.0
const DOOR_WIDTH := 1.5
const WALL_WITHOUT_DOOR := (WALL_WIDTH - DOOR_WIDTH) * .5

func build(sizei: Vector2i, doors: Array[int], sdoors: Array[int]) -> void:
	var size: Vector2 = Vector2(sizei) * WALL_WIDTH
	var floor_ := _make_wall(Wall.WallType.FLOOR, size)
	floor_.position.y = -WALL_HEIGHT * .5
	var ceil_ := _make_wall(Wall.WallType.CEILING, size)
	ceil_.position.y = WALL_HEIGHT * .5
	for dir in range(4):
		var doormask := doors[dir]
		var walln: int = sizei.y if dir >= 2 else sizei.x
		var walllen: float = walln * WALL_WIDTH
		var offlen: float = (sizei.x if dir >= 2 else sizei.y) * WALL_WIDTH
		var start := -.5 * walllen
		var lsize := 0.0
		for i in range(walln):
			# var j := (walln - 1 - i) if dir & 1 else i
			if (doormask >> i) & 1 != 0:
				lsize += WALL_WITHOUT_DOOR
				make_side_wall(offlen, lsize, start, dir, Wall.WallType.WALL)
				if (sdoors[dir] >> i) & 1 != 0:
					make_side_wall(offlen, DOOR_WIDTH, start + lsize, dir, Wall.WallType.DOOR)
				start += lsize + DOOR_WIDTH
				lsize = WALL_WITHOUT_DOOR
			else:
				lsize += WALL_WIDTH
		lsize = .5 * walllen - start
		make_side_wall(offlen, lsize, start, dir, Wall.WallType.WALL)

func make_side_wall(size: float, ofsize: float, off: float, dir: int, ty: Wall.WallType) -> Wall:
	var wall := _make_wall(ty, Vector2(ofsize, WALL_HEIGHT))
	var q := 1.0
	if dir & 1:
		q = -1.0
		wall.rotation.y += PI
	if dir >= 2:
		wall.position.x = q * size * .5
		wall.position.z = off + ofsize * .5
		wall.rotation.y += PI * .5
	else:
		wall.position.z = q * size * .5
		wall.position.x = off + ofsize * .5
	return wall

func _make_wall(ty: Wall.WallType, size: Vector2) -> Wall:
	var inst: Wall = wall_scene.instantiate()
	add_child(inst)
	inst.set_wallty(ty, size)
	return inst
