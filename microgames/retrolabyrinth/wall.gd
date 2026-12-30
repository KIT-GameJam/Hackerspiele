class_name Wall
extends StaticBody3D

enum WallType {
	WALL = 0,
	FLOOR = 1,
	CEILING = 2,
	DOOR = 3,
}

const WALL_TEX: CompressedTexture2D = preload("res://microgames/retrolabyrinth/wall.png")
const FLOOR_TEX: CompressedTexture2D = preload("res://microgames/retrolabyrinth/floor.png")
const CEILING_TEX: CompressedTexture2D = preload("res://microgames/retrolabyrinth/ceiling.png")
const DOOR_TEX: CompressedTexture2D = preload("res://microgames/retrolabyrinth/door.png")
const DOOR_ANIM_DURATION := 0.4

@onready var meshinst: MeshInstance3D = $Mesh
@onready var quad_mesh: QuadMesh = meshinst.mesh
@onready var mat: ShaderMaterial = quad_mesh.material
@onready var shape: CollisionShape3D = $Shape

var gsize: Vector2
var meshes: Array[MeshInstance3D]

func set_wallty(ty: WallType, size: Vector2) -> void:
	gsize = size
	var remove_door := true
	match ty:
		WallType.WALL:
			name = "Wall"
			mat.set_shader_parameter("tex", WALL_TEX)
		WallType.DOOR:
			name = "Door"
			mat.set_shader_parameter("tex", DOOR_TEX)
			var meshdup = meshinst.duplicate()
			add_child(meshdup)
			meshdup.rotation.y += PI
			remove_door = false
			meshes = [meshinst, meshdup]
		WallType.FLOOR:
			name = "Floor"
			rotation.x = PI * .5
			mat.set_shader_parameter("tex", FLOOR_TEX)
		WallType.CEILING:
			name = "Ceiling"
			rotation.x = -PI * .5
			mat.set_shader_parameter("tex", CEILING_TEX)
	quad_mesh.size = size
	mat.set_shader_parameter("size", size)
	shape.scale.x = size.x
	shape.scale.y = size.y
	if remove_door:
		remove_child($DoorArea)
	else:
		$DoorArea/DoorAreaShape.scale.x = size.x
		$DoorArea/DoorAreaShape.scale.y = size.y


func _on_door_area_body_entered(body: Node3D) -> void:
	if not is_instance_of(body, RetroLabyrinthPlayer): return
	var tween := create_tween()
	for m in meshes:
		tween.parallel().tween_property(m, "scale:x", 0.0, DOOR_ANIM_DURATION)
		tween.parallel().tween_property(m, "position:x", -Room.DOOR_WIDTH * .5, DOOR_ANIM_DURATION)
	collision_layer = 0

func _on_door_area_body_exited(body: Node3D) -> void:
	if not is_instance_of(body, RetroLabyrinthPlayer): return
	var tween := create_tween()
	for m in meshes:
		tween.parallel().tween_property(m, "scale:x", 1.0, DOOR_ANIM_DURATION)
		tween.parallel().tween_property(m, "position:x", 0.0, DOOR_ANIM_DURATION)
	collision_layer = 1
