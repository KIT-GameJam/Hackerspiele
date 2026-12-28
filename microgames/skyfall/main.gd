extends MicroGame



# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$PlaneManager.generate(time, 1.0)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	$Player.is_choosing = $PlaneManager.get_current_plane_height() < -0.5
	if $PlaneManager.get_current_plane_height() > -0.01:
		#Check
		if $PlaneManager.get_current_correct_tile() != $Player.current_selection:
			finished.emit(Result.Loss)
		var is_finished = $PlaneManager.next_plane()
		if is_finished:
			finished.emit(Result.Win)
		
