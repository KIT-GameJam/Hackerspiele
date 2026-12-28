extends Node3D

# 6 7 8
# 3 4 5
# 0 1 2
var current_selection = 5
var is_choosing = true

const TILE_POS = [Vector2(-1,1), Vector2(0,1),   Vector2(1,1),
				Vector2(-1,0),  Vector2(0, 0),  Vector2(1,0),
				Vector2(-1,-1), Vector2(0, -1), Vector2(1,-1)]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if is_choosing:
		if Input.is_action_pressed("up"):
			current_selection = 7
		elif Input.is_action_pressed("down"):
			current_selection = 1
		else:
			current_selection = 4
		if Input.is_action_pressed("left"):
			current_selection -= 1
		elif Input.is_action_pressed("right"):
			current_selection += 1
	#var x = TILE_POS[selection].x o 
	var x = TILE_POS[current_selection].x * 2.5
	var z = TILE_POS[current_selection].y * 2.5
	const weight = 0.92
	self.position.x = self.position.x * weight + x * (1.0 -weight)
	self.position.z = self.position.z * weight + z * (1.0 - weight)
