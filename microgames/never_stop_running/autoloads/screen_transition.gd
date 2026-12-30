extends Node


signal fade_in_finished
signal fade_out_finished
signal finished_transitioning


var is_transitioning := false

@onready var color_rect: ColorRect = $ColorRect


func _ready() -> void:
	color_rect.color.a = 0.0


func fade_in(duration: float, extra_wait_time: float = 0.0):
	color_rect.color.a = 0.0
	
	var tween := create_tween()
	tween.tween_property(color_rect, "color:a", 1.0, duration)
	await tween.finished
	
	await get_tree().create_timer(extra_wait_time).timeout
	fade_in_finished.emit()


func fade_out(duration: float, extra_wait_time: float = 0.0):
	color_rect.color.a = 1.0
	
	var tween := create_tween()
	tween.tween_property(color_rect, "color:a", 0.0, duration)
	await tween.finished
	
	await get_tree().create_timer(extra_wait_time).timeout
	fade_out_finished.emit()


func transition(file: String, with_fader: bool, duration: float = .25, extra_wait_time: float = 0.0):
	# check if transitioning
	if is_transitioning:
		return
	
	# pause
	get_tree().paused = true
	is_transitioning = true
	
	# fade in
	if with_fader:
		fade_in(duration, extra_wait_time)
		await fade_in_finished
	
	# change scene
	get_tree().change_scene_to_file.call_deferred(file)
	await get_tree().scene_changed
	
	# pause new tree
	get_tree().paused = true
	
	# fade out
	if with_fader:
		fade_out(duration, extra_wait_time)
		await fade_out_finished
	
	
	# unpause
	is_transitioning = false
	finished_transitioning.emit()
	get_tree().paused = false
