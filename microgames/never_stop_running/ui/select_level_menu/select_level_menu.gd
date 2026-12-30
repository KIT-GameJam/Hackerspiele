extends Control


const LEVEL_BUTTON = preload("uid://igt2wmqh5axw")


@export_file("*.tscn") var available_levels: Array[String]

@onready var back_button: Button = %BackButton
@onready var levels_grid_container: GridContainer = %LevelsGridContainer


func _ready() -> void:
	for child in levels_grid_container.get_children():
		child.queue_free()
	
	var level_count: int = 1
	for level in available_levels:
		var level_button = LEVEL_BUTTON.instantiate() as LevelButton
		level_button.level = level
		level_button.text = str(level_count)
		levels_grid_container.add_child(level_button)
		
		level_count += 1
	
	back_button.pressed.connect(_on_back_button_pressed)


func _on_back_button_pressed():
	queue_free()
