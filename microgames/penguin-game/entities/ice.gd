extends Node2D
@onready var broken = $Broken
@onready var thick = $Thick
@export var isBroken: bool

func setBrokenTexture() -> void:
	broken.visible = true
	thick.visible = false

func setThickTexture() -> void:
	thick.visible = true
	broken.visible = false

func lift_penguin() -> bool: #can it lift the penguin, isBroken -> return false
	return !isBroken
