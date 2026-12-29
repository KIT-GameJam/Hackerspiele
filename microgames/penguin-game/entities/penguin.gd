extends CharacterBody2D
const starting_pos = 1
const offset = 33.0
var level = -1
var penguin_position = starting_pos
signal finished
signal lost
@onready var animation = $AnimatedSprite

func walk(ice_floes) -> void:
	var lifted : bool = true
	var curr_ice_floe = ice_floes[level][penguin_position]
	if Input.is_action_just_pressed("left"):
		if penguin_position == 0:
			return
		if level == -1:
			level = 0
		penguin_position = penguin_position - 1
		curr_ice_floe = ice_floes[level][penguin_position]
		global_position = curr_ice_floe.global_position
		lifted = curr_ice_floe.lift_penguin()
		if !lifted:
			lost.emit()
		return
	elif Input.is_action_just_pressed("right"):
		if penguin_position == 2:
			return
		if level == -1:
			level = 0
		penguin_position = penguin_position + 1
		curr_ice_floe = ice_floes[level][penguin_position]
		self.global_position = curr_ice_floe.global_position
		lifted = curr_ice_floe.lift_penguin()
		if !lifted:
			lost.emit()
		return
	elif Input.is_action_just_pressed("up"):
		if level == 2: #TODO: anpassen
			self.global_position = self.global_position - Vector2(0,offset)
			return
		level = level + 1
		curr_ice_floe = ice_floes[level][penguin_position]
		self.global_position = curr_ice_floe.global_position
		lifted = curr_ice_floe.lift_penguin()
		if !lifted:
			animation.play("die")
			set_process(false)
			get_parent().timer.paused = true
			await get_tree().create_timer(1.0).timeout
			lost.emit()
		return
	return	

func _on_goal_container_body_entered(_body):
	animation.play("win")
	set_process(false)
	get_parent().timer.paused = true
	await get_tree().create_timer(1.0).timeout
	finished.emit()
