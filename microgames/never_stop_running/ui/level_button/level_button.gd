class_name LevelButton
extends Button


@export var level: String


func _ready() -> void:
	pressed.connect(_on_level_button_pressed)


func _on_level_button_pressed():
	ScreenTransition.transition(level, true, 0.2, 0.3)
