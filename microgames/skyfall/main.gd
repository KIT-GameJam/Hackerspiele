extends MicroGame

@export var correct_tile_indicator: TextureRect
var in_camera_movement: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$PlaneManager.generate(self.wins)
	correct_tile_indicator.texture = $PlaneManager.get_current_correct_tile_texture()
	
func on_timeout() -> Result:
	return Result.Win

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	$Player.is_choosing = $PlaneManager.get_current_plane_height() < -0.5
	
	# Plane has moved past camera
	if in_camera_movement && $PlaneManager.get_previous_plane_height() > 5.0:
		$Camera3D.target_position = Vector2(0, 0)
		$Camera3D.momentum = 3.0
		in_camera_movement = false

	if $PlaneManager.get_current_plane_height() > -0.01:
		#Check
		$Camera3D.target_position = $PlaneManager.get_current_correct_tile_position()
		$Camera3D.momentum = 6.0
		in_camera_movement = true
		if $PlaneManager.get_current_correct_tile() != $Player.current_selection:
			finished.emit(Result.Loss)
		var is_finished = $PlaneManager.next_plane()
		if is_finished:
			finished.emit(Result.Win)
		var current_correct_tile_texture = $PlaneManager.get_current_correct_tile_texture()
		if current_correct_tile_texture != null:
			correct_tile_indicator.texture = current_correct_tile_texture
		$PlanePassedSfxPlayer.play()
