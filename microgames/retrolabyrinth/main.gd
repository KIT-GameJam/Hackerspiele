extends MicroGame

static var room_scene: PackedScene = preload("res://microgames/retrolabyrinth/room.tscn")

var coord_to_roomid: Dictionary[Vector2i, int] = {}
var roomid_to_llcoord: Dictionary[int, Vector2i] = {}
var roomid_to_size: Dictionary[int, Vector2i] = {}
var doorlist: Array[Vector4i] = []
var running_roomid_counter := 0
var final_roomid := 0
var rng: RandomNumberGenerator

const DIRS: Array[Vector2i] = [
	Vector2i.DOWN,
	Vector2i.UP,
	Vector2i.RIGHT,
	Vector2i.LEFT,
]
const MAX_EXPANSIONS := 6
const MIN_ROOMS := 3
const MIN_GOAL_DIST := 2.5

@onready var goalpost: Node3D = $SubViewport/Goalpost

func rrng(a: int, b: int) -> int:
	var res := rng.randi_range(a, b)
	return res

static func _v4(a: Vector2i, b: Vector2i) -> Vector4i:
	return Vector4i(a.x, a.y, b.x, b.y)

func _ready() -> void:
	rng = RandomNumberGenerator.new()
	# seed can be set to a fixed value for debugging
	rng.seed = randi()
	_add_room(Vector2i(0, 0), Vector2i(2, 1))
	var nrooms := 1
	while true:
		var roomid := _add_room_random()
		if nrooms >= MIN_ROOMS and roomid_to_llcoord[roomid].length() >= MIN_GOAL_DIST:
			final_roomid = roomid
			break
		nrooms += 1

	for roomid in roomid_to_size.keys():
		var doors: Array[int] = [0, 0, 0, 0]
		var sdoors: Array[int] = [0, 0, 0, 0]
		var llcoord := roomid_to_llcoord[roomid]
		var size := roomid_to_size[roomid]
		for dir in range(4):
			var p := Vector2i.ZERO
			var d := Vector2i.ZERO
			if dir == 2:
				p.x = size.x - 1
			if dir == 0:
				p.y = size.y - 1
			var sidelen := size.y if dir >= 2 else size.x
			if dir >= 2:
				d.y = 1
			else:
				d.x = 1
			for i in range(sidelen):
				var here := llcoord + p
				var neigh := here + DIRS[dir]
				if coord_to_roomid.has(neigh) and coord_to_roomid[neigh] != roomid:
					doors[dir] |= 1 << i
					if not doorlist.has(_v4(here, neigh)) and not doorlist.has(_v4(neigh, here)):
						doorlist.append(_v4(here, neigh))
						sdoors[dir] |= 1 << i
				p += d
		var room := _add_room_mesh(llcoord, size, doors, sdoors)
		room.name = "Room" + str(roomid)
		if roomid == 1:
			$SubViewport/Player.global_position = room.global_position
		if roomid == final_roomid:
			goalpost.global_position = room.global_position
			$SubViewport/Goalpost/GoalArea.connect("body_entered", _on_goal_body_entered)
			room.name = "FinalRoom"

func _on_goal_body_entered(body: Node3D) -> void:
	if body != $SubViewport/Player: return
	finished.emit(Result.Win)

func _add_room_mesh(llcoord: Vector2i, size: Vector2i, doors: Array[int], sdoors: Array[int]) -> Room:
	var inst: Room = room_scene.instantiate()
	add_child(inst)
	inst.build(size, doors, sdoors)
	inst.position.x = (llcoord.x + size.x * .5) * Room.WALL_WIDTH
	inst.position.z = (llcoord.y + size.y * .5) * Room.WALL_WIDTH
	return inst

func _add_room(llcoord: Vector2i, size: Vector2i) -> void:
	running_roomid_counter += 1
	roomid_to_llcoord[running_roomid_counter] = llcoord
	roomid_to_size[running_roomid_counter] = size
	for y in range(size.y):
		for x in range(size.x):
			coord_to_roomid[Vector2i(x, y) + llcoord] = running_roomid_counter

func _add_room_random() -> int:
	var coords := coord_to_roomid.keys()
	while true:
		var coord: Vector2i = coords[rrng(0, coords.size() - 1)]
		var dir := rrng(0, 3)
		var neigh: Vector2i = coord + DIRS[dir]
		if coord_to_roomid.has(neigh): continue
		var size := Vector2i(1, 1)
		for _tries in range(MAX_EXPANSIONS):
			if rrng(0, 1) == 0: break
			var udirs: Array[int] = [0, 1, 2]
			var has_expanded := false
			while udirs:
				var xdir := rrng(0, len(udirs) - 1)
				var udir := udirs[xdir]
				udirs.remove_at(xdir)
				var ncoord := neigh
				var nsize := size
				var edir: int
				if udir == 2: edir = dir
				else:
					edir = dir ^ 2
					if udir == 2: edir ^= 1
				if DIRS[edir].x < 0: ncoord.x -= 1
				nsize.x += abs(DIRS[edir].x)
				if DIRS[edir].y < 0: ncoord.y -= 1
				nsize.y += abs(DIRS[edir].y)
				var isbad := false
				for y in range(nsize.y):
					for x in range(nsize.x):
						if coord_to_roomid.has(ncoord + Vector2i(x, y)):
							isbad = true
							break
					if isbad: break
				if isbad: continue

				neigh = ncoord
				size = nsize
				has_expanded = true
				break
			if not has_expanded: break
		var roomid := running_roomid_counter
		_add_room(neigh, size)
		return roomid
	return -1
