extends Node2D

@onready var anim: AnimationPlayer = $Animation

var is_opened := false
var is_highlighted := false
var respawner: Node = null
var bname: String

func _ready() -> void:
	update_highlight(false)

func open_doors() -> Signal:
	is_opened = true
	anim.play("open")
	return anim.animation_finished

func close_doors() -> Signal:
	anim.play_backwards("open")
	$GraceTimer.start()
	return anim.animation_finished

func _on_door_area_area_entered(area: Area2D) -> void:
	if area.name == "PlayerArea":
		update_highlight(true)

func _on_door_area_area_exited(area: Area2D) -> void:
	if area.name == "PlayerArea":
		update_highlight(false)

func update_highlight(enable: bool) -> void:
	if not is_opened:
		enable = false
	$Background.color = Color(0.4, 0.3, 0.4) if enable else Color.BLACK
	$Arrow.visible = enable
	is_highlighted = enable

func _input(event: InputEvent) -> void:
	if not is_highlighted or respawner == null: return
	if event.is_action("up") or event.is_action("submit"):
		respawner.board(bname)

func _on_grace_timer_timeout() -> void:
	update_highlight(false)
	is_opened = false
