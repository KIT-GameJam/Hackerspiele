extends Node3D

# 6 7 8
# 3 4 5
# 0 1 2
var selection = 5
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
			selection = 7
		elif Input.is_action_pressed("down"):
			selection = 1
		else:
			selection = 4
		if Input.is_action_pressed("left"):
			selection -= 1
		elif Input.is_action_pressed("right"):
			selection += 1
	#var x = TILE_POS[selection].x o 
	self.position.x = TILE_POS[selection].x
	self.position.z = TILE_POS[selection].y
	
