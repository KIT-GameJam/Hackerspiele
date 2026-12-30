@tool
class_name Enemy
extends Node3D

const LOWER := Vector3(deg_to_rad(-85), 0, 0)

@export var activation_distance: float = 5.0
@export var texture: Texture:
	set(value):
		$Sprite3D.texture = value
		texture = value

@onready var player := $"../../Player"

enum State { Initial, Up, Hit }
var state: int = State.Initial

var activation_squared := activation_distance * activation_distance

func _ready() -> void:
	if not Engine.is_editor_hint():
		rotation = Vector3(LOWER.x, rotation.y, rotation.z)
	if texture != null:
		$Sprite3D.texture = texture

func _process(_delta: float) -> void:
	if not Engine.is_editor_hint() and state == State.Initial and abs((self.global_position - player.global_position).length_squared()) < activation_squared:
		state = State.Up
		var tween: Tween = get_tree().create_tween()
		tween.tween_property(self, "rotation", Vector3(0, rotation.y, rotation.z), 0.5).set_trans(Tween.TRANS_ELASTIC)

func hit():
	if state == State.Up:
		state = State.Hit
		var tween: Tween = get_tree().create_tween()
		tween.tween_property(self, "rotation", Vector3(LOWER.x, rotation.y, rotation.z), 0.6).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
