extends MicroGame

const NPCS_BASE_TOTAL = 10;
const NPCS_ADDITIONS_PER_WIN = 2
const LIGHT_RADIUS_HARD = 72.0
const LIGHT_RADIUS_HARD_WINS = 2
const LIGHT_SHRINK_PER_WIN = 0.8
const LIGHT_RADIUS_MIN = 46.0
const npc_node := preload("res://microgames/observer-game/entities/npc.tscn")

@onready var npc_container: Node2D = $NPCContainer
@onready var observer: Node2D = $Observer
@onready var npc_count := NPCS_BASE_TOTAL + wins * NPCS_ADDITIONS_PER_WIN

func _ready() -> void:
	observer.set_light_radius(light_radius())
	spawn_npcs()

func light_radius() -> float:
	var radius := LIGHT_RADIUS_HARD * pow(LIGHT_SHRINK_PER_WIN, wins - LIGHT_RADIUS_HARD_WINS)
	return maxf(radius, LIGHT_RADIUS_MIN)

func spawn_npcs() -> void:
	for i in range(npc_count):
		if i == 0:
			spawn_npc_on_random_location(true)
		else:
			spawn_npc_on_random_location();

func spawn_npc_on_random_location(is_imposter := false) -> void:
	var npc := npc_node.instantiate()
	npc.is_imposter = is_imposter
	npc_container.add_child(npc)
	npc.global_position = Vector2(randf_range(0, 1280), randf_range(130, 720))


func _on_observer_imposter_killed() -> void:
	finished.emit(Result.Win)


func _on_observer_npc_killed() -> void:
	finished.emit(Result.Loss)
