class_name MicroGame
extends Node

enum Result { Loss, Win }

const INSTRUCTION_LABEL := preload("res://framework/instruction_label.tscn")

## The default time for this microgame.
@export var time := 5.0
## If this is enabled, the time gets longer instead of shorter.
@export var survival := false
## If this is set, the text blinks on the screen when the microgame starts.
@export var instruction := ""

## Local storage that is persistent per run.
var storage: Dictionary

## How often this microgame was already won in this run. Use this to make it harder over time.
## If the player selected a higher difficulty, this starts above 0.
var wins := 0

## The timer for this microgame. This can be used to pause the timer for e.g. animations.
var timer: Timer

## The signal to send when the microgame is won or lost.
## Only the first emitted signal will be considered.
@warning_ignore("unused_signal")
signal finished(result: Result)

# Microgames override _ready without calling super, but _notification is always called for the base class too.
func _notification(what: int) -> void:
	if what == NOTIFICATION_READY and instruction:
		blink_instruction()

func blink_instruction() -> void:
	var instruction_label: CanvasLayer = INSTRUCTION_LABEL.instantiate()
	instruction_label.get_node("CenterContainer/Label").text = instruction
	add_child(instruction_label)

	var tween := instruction_label.create_tween().set_loops(3)
	tween.tween_callback(instruction_label.show)
	tween.tween_interval(0.35)
	tween.tween_callback(instruction_label.hide)
	tween.tween_interval(0.15)
	tween.finished.connect(instruction_label.queue_free)

## This function is called, when the timer expires.
func on_timeout() -> Result:
	return Result.Loss
