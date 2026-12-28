extends MicroGame
const ice_floe = preload("res://microgames/penguin-game/entities/ice_floe.tscn")
const total_levels = 3
const offset = 33.0
var time_to_see = 2.0
@onready var ice_floes : Array[Array]
@onready var ice_floes_coord := [[Vector2i(0,2), Vector2i(1,2), Vector2i(2,2)],[Vector2i(0,1), Vector2i(1,1), Vector2i(2,1)],[Vector2i(0,0), Vector2i(1,0), Vector2i(2,0)]]
@onready var path: Array[Vector2i]
@onready var penguin = $Penguin
@onready var ice_container = $IceContainer

func _ready() -> void:
	set_process(false)
	timer.paused = true
	generate_path()
	create_ice()
	# do function hide_ice after timeout (signal)
	get_tree().create_timer(time_to_see).timeout.connect(hide_ice)

func _process(_delta):
	start_walking()

func generate_path() -> void:
	var rng = RandomNumberGenerator.new()
	var random_start_pos = rng.randi_range(0,2)
	var chosen_pos = random_start_pos
	var level = 0
	while level < total_levels:
		path.append(ice_floes_coord[level][chosen_pos])
		match chosen_pos:
			0: #all left
				var next = rng.randi_range(0,1)
				if next == 0: # go right, stay at level
					chosen_pos = 1
				else:
					level = level + 1 #walk straight, pos stays
			1:
				var next = rng.randi_range(0,2)
				if next == 0: # go left, stay level
					chosen_pos = 0
				elif next == 1: # go right, stay level
					chosen_pos = 2
				else: # next == 2 -> go level up, stay pos
					level = level + 1
			2: # all right
				var next = rng.randi_range(0,1)
				if next == 0: # go left, stay at level
					chosen_pos = 1
				else:
					level = level + 1 #walk straight, pos stays	

func create_ice() -> void:
	for idx in range(0, ice_floes_coord.size()):
		var row: Array = []
		for idy in range(0, ice_floes_coord[idx].size()):
			var new_ice_floe = ice_floe.instantiate()
			var curr_coord = ice_floes_coord[idx][idy]
			ice_container.add_child(new_ice_floe)
			if curr_coord in path:
				new_ice_floe.setThickTexture()
				new_ice_floe.isBroken = false
			else:
				new_ice_floe.setBrokenTexture()
				new_ice_floe.isBroken = true
			new_ice_floe.position = curr_coord * offset
			row.append(new_ice_floe)
		ice_floes.append(row)

func hide_ice() -> void:
	for i in ice_floes.size():
		for j in ice_floes[i].size():
			ice_floes[i][j].setThickTexture()
	set_process(true)
	timer.paused = false
	
func start_walking() -> void:
	penguin.walk(ice_floes)

func _on_penguin_finished():
	finished.emit(Result.Win)

func _on_penguin_lost():
	finished.emit(Result.Loss)
