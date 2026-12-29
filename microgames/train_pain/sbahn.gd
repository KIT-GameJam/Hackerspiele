extends Node2D

const lok_scene: PackedScene = preload("res://microgames/train_pain/lok.tscn")
const wagon_scene: PackedScene = preload("res://microgames/train_pain/wagon.tscn")

@onready var right: Node2D = $Right;
@onready var left: Node2D = $Left;
var wagons: Array[Node2D] = []
var train_size: float
var train_padding: float
var gleis: int
var startend: float
var stopend: float
var respawner: Node

func build_train(wagon_count: int) -> void:
	wagons = [left, right]
	var offset: float = -right.calc_width()
	train_padding = -offset * 0.5
	for i in range(wagon_count):
		var wagon: Node2D = wagon_scene.instantiate()
		right.add_sibling(wagon)
		wagon.position.x = offset
		var wagon_width: float = wagon.calc_width()
		if i == wagon_count - 1:
			# remove double door and squeeze train :)
			wagon.find_child("Door").queue_free()
			wagon_width *= .64
		offset -= wagon_width
		wagons.append(wagon)
	left.position.x = offset
	train_size = -offset

func set_text(bahnnr: String, text: String) -> void:
	for wagon in wagons:
		wagon.set_text(bahnnr + text)
		for door in wagon.find_children("Door"):
			door.respawner = respawner
			door.bname = text

func spawn_at(xdst: float, is_ltr: bool) -> void:
	stopend = -train_padding
	startend = get_viewport_rect().end.x + train_size
	if is_ltr:
		stopend = startend
		startend = -train_padding
	position = Vector2(startend, 510.0 - gleis * 412.0)
	scale = Vector2(0.65, 0.65)
	var tween := create_tween()
	tween.tween_property(self, "position:x", xdst, 1.0).set_trans(Tween.TRANS_EXPO)
	tween.tween_callback(open_doors)

func for_each_door(tween, f):
	var did_await := false
	for wagon in wagons:
		for door in wagon.find_children("Door"):
			var sig: Signal = f.call(door)
			if not did_await:
				tween.tween_await(sig)
				did_await = true

func open_doors() -> void:
	var tween := create_tween()
	for_each_door(tween, func(door): return door.open_doors())
	tween.tween_interval(2.0)
	tween.tween_callback(close_doors)

func close_doors() -> void:
	var tween := create_tween()
	for_each_door(tween, func(door): return door.close_doors())
	tween.tween_callback(depart)

func depart() -> void:
	respawner.respawn_train(gleis)
	var tween := create_tween()
	tween.tween_property(self, "position:x", stopend, 1.0).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
	tween.tween_callback(func(): queue_free())
