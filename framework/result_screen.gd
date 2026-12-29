extends Control
class_name ResultScreen

const COUNTDOWN := ["Ready", "Set", "Go!"]

@export var win_color := Color(0.5, 1.0, 0.42)
@export var loose_color := Color(1.0, 0.36, 0.32)
@export var countdown_color := Color(0.5, 1.0, 0.42)

@export_group("Timing")
@export var result_time := 1.4
## Per word
@export var count_time := 0.5
## Included in the result time.
@export var print_time := 0.25

@onready var silhouette: ColorRect = $Silhouette
@onready var message: AsciiArt = $Message
@onready var stats: Control = $Stats
@onready var heart_container: HBoxContainer = $Stats/HeartContainer
@onready var score_label: Label = $Stats/ScoreLabel

var tween: Tween

func get_duration(with_countdown := true) -> float:
	if not with_countdown:
		return result_time
	return result_time + COUNTDOWN.size() * count_time

func play(was_successfull: bool, text: String, lifes: int, score: int, with_countdown := true) -> void:
	stop()
	stats.visible = with_countdown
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
	if not with_countdown:
		return
	tween.tween_callback(silhouette.hide)
	for word in COUNTDOWN:
		tween.tween_callback(show_message.bind(word, countdown_color))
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

func show_message(text: String, color: Color) -> void:
	message.text = text
	message.color = color
