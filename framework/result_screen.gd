extends Control
class_name ResultScreen

const READY_TEXT := "Ready?"
const COUNTDOWN_START := 3

@export var win_color := Color(0.5, 1.0, 0.42)
@export var loose_color := Color(1.0, 0.36, 0.32)
@export var ready_color := Color(0.5, 1.0, 0.42)

@export_group("Timing")
@export var result_time := 1.4
@export var ready_time := 0.9
## Per number
@export var count_time := 0.5
## Included in the times above.
@export var print_time := 0.25

@onready var silhouette: ColorRect = $Silhouette
@onready var message: AsciiArt = $Message
@onready var heart_container: HBoxContainer = $Stats/HeartContainer
@onready var score_label: Label = $Stats/ScoreLabel

var tween: Tween

func get_duration() -> float:
	return result_time + ready_time + COUNTDOWN_START * count_time

func play(was_successfull: bool, text: String, lifes: int, score: int) -> void:
	stop()
	silhouette.material.set_shader_parameter("is_loose", not was_successfull)
	silhouette.show()
	show_hearts(lifes)
	score_label.text = "Score: %d" % score
	show_message(text, win_color if was_successfull else loose_color)
	message.reveal = 0.0
	show()

	tween = create_tween()
	tween.tween_property(message, "reveal", 1.0, print_time)
	tween.tween_interval(result_time - print_time)
	tween.tween_callback(show_ready)
	tween.tween_property(message, "reveal", 1.0, print_time).from(0.0)
	tween.tween_interval(ready_time - print_time)
	for number in range(COUNTDOWN_START, 0, -1):
		tween.tween_callback(show_message.bind(str(number), ready_color))
		tween.tween_interval(count_time)

func stop() -> void:
	hide()
	if tween:
		tween.kill()

func show_hearts(count: int) -> void:
	while heart_container.get_child_count() < count:
		heart_container.add_child(heart_container.get_child(0).duplicate())
	for heart: TextureRect in heart_container.get_children():
		heart.visible = heart.get_index() < count

func show_ready() -> void:
	silhouette.hide()
	show_message(READY_TEXT, ready_color)
	message.reveal = 0.0

func show_message(text: String, color: Color) -> void:
	message.text = text
	message.color = color
