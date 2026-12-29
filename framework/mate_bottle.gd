@tool
class_name MateBottle
extends Node3D

@export var has_drink := true:
	set(value):
		has_drink = value
		update_contents()
@export var has_cap := true:
	set(value):
		has_cap = value
		update_contents()

@onready var glass: MeshInstance3D = $Glass
@onready var cap: MeshInstance3D = $Glass/Cap
@onready var drink: MeshInstance3D = $Glass/Drink
@onready var bubbles: GPUParticles3D = $Glass/Drink/Bubbles

func _ready() -> void:
	set_notify_transform(true)
	update_contents()
	update_bubble_position()

func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSFORM_CHANGED and is_node_ready():
		update_bubble_position()

func update_bubble_position() -> void:
	var bubble_material: ShaderMaterial = bubbles.draw_pass_1.surface_get_material(0)
	bubble_material.set_shader_parameter("bottle_position", global_position)

func update_contents() -> void:
	if not is_node_ready():
		return
	drink.visible = has_drink
	bubbles.emitting = has_drink
	cap.visible = has_cap
	glass.set_layer_mask_value(1, not has_drink)
	cap.set_layer_mask_value(1, not has_drink)
