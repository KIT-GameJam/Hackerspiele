class_name MainMenu
extends Control


const SELECT_LEVEL_MENU = preload("uid://c8ch072q1etj7")


@onready var select_level_button: Button = %SelectLevelButton
@onready var quit_button: Button = %QuitButton


func _ready() -> void:
	select_level_button.pressed.connect(_on_select_level_button_pressed)
	quit_button.pressed.connect(_on_quit_button_pressed)


func _on_select_level_button_pressed():
	add_child(SELECT_LEVEL_MENU.instantiate())


func _on_quit_button_pressed():
	get_tree().quit()
