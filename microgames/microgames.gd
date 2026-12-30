class_name MicroGames

const scenes: Dictionary[GpnVersion, Array] = {
	GpnVersion.C3_40: [
		preload("res://microgames/denial_of_shower/main.tscn"),
		preload("res://microgames/dust/main.tscn"),
		preload("res://microgames/never_stop_running/levels/level1.tscn")
		preload("res://microgames/observer-game/main.tscn"),
		preload("res://microgames/penguin-game/main.tscn"),
		preload("res://microgames/retrolabyrinth/main.tscn"),
		preload("res://microgames/rocket-land/main.tscn"),
		preload("res://microgames/skyfall/main.tscn"),
		preload("res://microgames/train_pain/main.tscn"),
	],
	GpnVersion.Gpn24: [
		preload("res://microgames/everest/everest.tscn"),
		preload("res://microgames/flopper/main.tscn"),
		preload("res://microgames/music-memory/music_memory_main.tscn"),
		preload("res://microgames/fluid_fun/main.tscn"),
	],
	GpnVersion.Gpn23: [
		preload("res://microgames/2048/main.tscn"),
		preload("res://microgames/alien_attack/main.tscn"),
		preload("res://microgames/ballon_popper/main.tscn"),
		preload("res://microgames/bugfix/bugfix.tscn"),
		preload("res://microgames/calc/calc.tscn"),
		preload("res://microgames/combing-cats/main.tscn"),
		preload("res://microgames/coin_collector/main.tscn"),
		preload("res://microgames/crabfight/crabfight.tscn"),
		preload("res://microgames/cups/main.tscn"),
		preload("res://microgames/etch_a_sketch/main.tscn"),
		preload("res://microgames/flyswatter/fly_swatter.tscn"),
		preload("res://microgames/gardening/main.tscn"),
		preload("res://microgames/hello/hello.tscn"),
		preload("res://microgames/jeff_encounter/main.tscn"),
		preload("res://microgames/kaputtmachen/main.tscn"),
		preload("res://microgames/labyrinth/main.tscn"),
		preload("res://microgames/martian_mike/main.tscn"),
		preload("res://microgames/nox_box/main.tscn"),
		preload("res://microgames/pic_slide/main.tscn"),
		preload("res://microgames/questions/Main.tscn"),
		preload("res://microgames/responsibility/responsibility.tscn"),
		preload("res://microgames/skiing/main.tscn"),
		preload("res://microgames/skys/main.tscn"),
		preload("res://microgames/speedy_saucer/main.tscn"),
		preload("res://microgames/speed_golf/main.tscn"),
		preload("res://microgames/sweep_miner/main.tscn"),
		preload("res://microgames/tilt/main.tscn"),
		preload("res://microgames/toast/main.tscn"),
	]
}

enum GpnVersion {
	# Gulaschprogrammiernacht 23 (it was in 2025)
	Gpn23,
	# Gulaschprogrammiernacht 24 (it was in 2026)
	Gpn24,
	# Chaos Communication Congress 40C3
	C3_40,
	# Not an event: the microgames of all events together
	All
}

static func gpn_version_name(ver: GpnVersion) -> String:
	match ver:
		GpnVersion.Gpn23: return "GPN23"
		GpnVersion.Gpn24: return "GPN24"
		GpnVersion.C3_40: return "40C3"
		GpnVersion.All: return "All"
		_: return "Unknown"

static func get_id(scene: PackedScene) -> String:
	return scene.resource_path.split("/")[3]

static func get_display_name(scene: PackedScene) -> String:
	return get_id(scene).capitalize()

static func get_version(scene: PackedScene) -> GpnVersion:
	return scenes.keys()[scenes.values().find_custom(func(list: Array) -> bool: return scene in list)]

static func get_sorted_scenes(version: GpnVersion) -> Array[PackedScene]:
	if version == GpnVersion.All:
		return sort_by_name(get_all_scenes())
	return sort_by_name(scenes[version])

## The events from new to old, without GpnVersion.All.
static func get_versions() -> Array:
	var versions := GpnVersion.values()
	versions.erase(GpnVersion.All)
	versions.reverse()
	return versions

## The events from new to old, followed by GpnVersion.All.
static func get_selectable_versions() -> Array:
	return get_versions() + [GpnVersion.All]

## Sorted by event (from new to old) and then by name.
static func get_all_scenes() -> Array[PackedScene]:
	var all_scenes: Array[PackedScene] = []
	for version: GpnVersion in get_versions():
		all_scenes.append_array(get_sorted_scenes(version))
	return all_scenes

static func sort_by_name(list: Array) -> Array[PackedScene]:
	var sorted: Array[PackedScene] = []
	sorted.assign(list)
	sorted.sort_custom(func(a: PackedScene, b: PackedScene) -> bool:
		return get_display_name(a).naturalnocasecmp_to(get_display_name(b)) < 0
	)
	return sorted
