extends Node2D
class_name GameManager

enum Mode { EVENT, SINGLE, CUSTOM }

const DIFFICULTIES: Array[String] = ["Easy", "Medium", "Hard", "Extreme"]
## The time is reduced as if this many microgames were already played.
const DIFFICULTY_PLAYED_GAMES: Array[int] = [0, 5, 10, 20]

@export var max_lifes := 3
## A value >= 1.0 that is used as the base of a power that calculates the time reduction for micro games.
@export var time_falloff_base := 1.1
## The strongest time reduce factor that could be reached (in infinity)
@export var time_falloff_converge = 0.5
var current_game: MicroGame = null
var won_games: int
var played_games: int
var lifes: int
var in_game := false
var in_switch_state := false
var gpn_version: MicroGames.GpnVersion = MicroGames.GpnVersion.C3_40

var mode := Mode.EVENT
var difficulty := 0
## The event of the current run.
var run_version := gpn_version
var games: Array[PackedScene] = []
var upcoming_games: Array[PackedScene] = []
var current_scene: PackedScene
@onready var timer: Timer = $MicrogameSlot/Timer
@onready var timer_progress: TextureProgressBar = $CanvasLayer/Panel/HBoxContainer/TimerProgress
@onready var switch_game_timer: Timer = $MicrogameSlot/SwitchGameTimer

@onready var timer_label: Label = $CanvasLayer/Panel/HBoxContainer/TimerLabel
@onready var score_label: Label = $CanvasLayer/Panel/HBoxContainer/ScoreLabel

@onready var heart_container: HBoxContainer = $CanvasLayer/Panel/HBoxContainer/HeartContainer
@onready var heart_template: TextureRect = $CanvasLayer/Panel/HBoxContainer/HeartContainer/Heart
var hearts: Array[TextureRect] = []

@onready var microgame_slot: Node = $MicrogameSlot
@onready var title_screen: TitleScreen = preload("res://framework/title_screen.tscn").instantiate()
@onready var canvas_layer: CanvasLayer = $CanvasLayer
@onready var beep_sound: AudioStreamPlayer = $BeepSound

var game_storage: Dictionary[PackedScene, Dictionary] = {}
var game_wins: Dictionary[PackedScene, int] = {}

func _ready() -> void:
	show_title_screen()

func _process(_delta: float) -> void:
	if current_game:
		timer_label.text = String.num(timer.time_left, 1) + " s"
		var progress: float = timer.time_left / timer.wait_time
		timer_progress.value = 100.0 * progress
		timer_progress.modulate = Color.from_hsv(0.33 * progress * progress, 0.8, 1.0)
		score_label.text = "Score: " + str(won_games)
	if Input.is_action_just_pressed("pause"):
		if title_screen.is_paused:
			unpause()
		else:
			pause()

func show_title_screen() -> void:
	canvas_layer.hide()
	if title_screen.get_parent() != self:
		add_child(title_screen)

func hide_title_screen() -> void:
	canvas_layer.show()
	if title_screen.get_parent() == self:
		remove_child(title_screen)

func pause() -> void:
	if current_game == null and not in_switch_state:
		# pausing is only allowed in microgames and switch screen
		return
	in_game = false
	if mode == Mode.SINGLE:
		game_over(false)
		title_screen.show_micro_game_select(current_scene)
		return
	if current_game:
		microgame_slot.process_mode = Node.PROCESS_MODE_DISABLED
		microgame_slot.remove_child(current_game)
	switch_game_timer.paused = true
	show_title_screen()
	title_screen.pause()

func unpause() -> void:
	if current_game:
		microgame_slot.add_child(current_game)
		microgame_slot.process_mode = Node.PROCESS_MODE_INHERIT
	if in_switch_state:
		# if unpaused while in switch screen, directly go to next microgame
		switch_game_timer.stop()
		start_game()
	hide_title_screen()
	switch_game_timer.paused = false
	title_screen.unpause()
	in_game = true

func start(new_mode: Mode, new_games: Array[PackedScene], new_difficulty := 0) -> void:
	mode = new_mode
	games = new_games
	difficulty = new_difficulty
	run_version = gpn_version
	upcoming_games.clear()
	lifes = 1 if mode == Mode.SINGLE else max_lifes
	won_games = 0
	played_games = 0
	update_life_count()
	title_screen.reset_bottles()
	start_game()

func load_game() -> void:
	if current_game:
		return
	if upcoming_games.is_empty():
		upcoming_games = games.duplicate()
		upcoming_games.shuffle()
	current_scene = upcoming_games.pop_front()
	current_game = current_scene.instantiate()
	print("starting game: ", current_scene.resource_path)
	current_game.storage = game_storage.get_or_add(current_scene, {})
	current_game.wins = game_wins.get(current_scene, 0) + difficulty

func next_game(was_successfull: bool) -> void:
	if current_game:
		current_game.queue_free()
	in_switch_state = true
	show_title_screen()
	title_screen.add_bottle()
	switch_game_timer.start(title_screen.result_screen.get_duration())
	title_screen.switch_game_screen(was_successfull)
	load_game() # preload next game

func start_game() -> void:
	if not games:
		title_screen.clear_terminal()
		title_screen.push_str("There are no games yet :(\n")
		title_screen.return_to_title_screen_button()
		return
	in_switch_state = false
	hide_title_screen()
	load_game() # load next game, if there isn't one already
	current_game.finished.connect(game_finished)
	current_game.timer = timer
	var time_level := played_games + DIFFICULTY_PLAYED_GAMES[difficulty]
	var factor: float = pow(time_falloff_base, -time_level) * (1.0 - time_falloff_converge) + time_falloff_converge
	timer.wait_time = current_game.time * ((2.0 - factor) if current_game.survival else factor)
	timer.timeout.connect(handle_timeout)
	in_game = true

	timer.paused = false # make sure the timer isn't paused
	microgame_slot.add_child(current_game)
	timer.start() # start timer only after adding the microgame

func handle_timeout() -> void:
	if current_game:
		game_finished(current_game.on_timeout())

func clear_game_storage() -> void:
	game_storage.clear()
	game_wins.clear()

func game_over(use_scoreboard: bool = true) -> void:
	# some microgames still send a result while they are removed
	in_game = false
	clear_game_storage()

	if current_game != null:
		microgame_slot.remove_child.call_deferred(current_game)
		current_game.queue_free()
		current_game = null

	# disable the timer, if it isn't already (needed for return to title screen)
	timer.stop()
	if timer.timeout.is_connected(handle_timeout):
		timer.timeout.disconnect(handle_timeout)

	show_title_screen()
	if use_scoreboard:
		title_screen.show_scoreboard(won_games)

func game_finished(result: MicroGame.Result) -> void:
	if in_game:
		in_game = false
	else:
		# prevent game_finished from running if paused or after the game already finished
		return
	timer.stop()
	timer.timeout.disconnect(handle_timeout)
	if mode == Mode.SINGLE:
		game_over(false)
		title_screen.show_single_game_result(result == MicroGame.Result.Win, current_scene)
		return
	var was_successfull := false
	played_games += 1
	match result:
		MicroGame.Result.Loss:
			lifes -= 1
			update_life_count()
			if lifes <= 0:
				game_over()
				return
		MicroGame.Result.Win:
			won_games += 1
			game_wins[current_scene] = game_wins.get(current_scene, 0) + 1
			was_successfull = true
	next_game(was_successfull)

func update_life_count() -> void:
	var missing: int = lifes - hearts.size()
	if missing > 0:
		for i in range(missing):
			var heart: TextureRect = heart_template.duplicate(0)
			heart.visible = true
			hearts.append(heart)
			heart_container.add_child(heart)
	elif missing < 0:
		for i in range(-missing):
			var heart: TextureRect = hearts.pop_back()
			heart_container.remove_child(heart)
			heart.queue_free()

func _on_switch_game_timer_timeout() -> void:
	start_game()
