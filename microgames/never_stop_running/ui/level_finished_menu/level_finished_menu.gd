class_name LevelFinishedMenu
extends Control


const SELECT_LEVEL_MENU = preload("uid://c8ch072q1etj7")


@onready var quit_to_main_menu_button: Button = %QuitToMainMenuButton
@onready var select_new_level_button: Button = %SelectNewLevelButton


func _ready() -> void:
	quit_to_main_menu_button.pressed.connect(_on_quit_to_main_menu_button_pressed)
	select_new_level_button.pressed.connect(_on_select_new_level_button_pressed)


func _on_select_new_level_button_pressed():
	add_child(SELECT_LEVEL_MENU.instantiate())


func _on_quit_to_main_menu_button_pressed():
	var main_menu_path = "uid://dinlt4hqwnrns"
	ScreenTransition.transition(main_menu_path, true)
