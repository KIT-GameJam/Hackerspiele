class_name DeathMenu
extends Control


@onready var quit_to_main_menu_button: Button = %QuitToMainMenuButton
@onready var restart_level_button: Button = %RestartLevelButton


func _ready() -> void:
	quit_to_main_menu_button.pressed.connect(_on_quit_to_main_menu_button_pressed)
	restart_level_button.pressed.connect(_on_restart_level_button_pressed)


func _on_restart_level_button_pressed():
	get_tree().reload_current_scene()


func _on_quit_to_main_menu_button_pressed():
	var main_menu_path = "uid://dinlt4hqwnrns"
	ScreenTransition.transition(main_menu_path, true)
