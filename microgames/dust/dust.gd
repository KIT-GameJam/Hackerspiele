extends MicroGame

func _ready() -> void:
	$"World/Site A".body_entered.connect(_on_site_a_entered)
	$"World/Site B".body_entered.connect(_on_site_b_entered)

func _on_site_a_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		print("A")
		finished.emit(Result.Loss)

func _on_site_b_entered(body: Node3D) -> void:
	if body is CharacterBody3D:
		print("B")
		finished.emit(Result.Win)

func _on_button_pressed() -> void:
	finished.emit(Result.Win)

func on_timeout() -> Result:
	return Result.Loss
