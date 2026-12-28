extends Node3D
class_name TitleScreen

@export var PRINT_TIMEOUT: float
@export var TERM_W: int
@export var TERM_H: int

@export var SCOREBOARD_SIZE := 5
var scoreboard := []
const SCOREBOARD_PATH := "user://scoreboard.dat"

const VOLUME_SLIDER_SIZE := 16
const VOLUME_SLIDER_FULL_CHAR := "#"
const VOLUME_SLIDER_EMPTY_CHAR := "-"
const AUDIO_CFG_PATH := "user://audio.cfg"
const VOLUME_SECTION := "volume"
const BOTTLE_SCATTER := 0.06
const BOTTLE_OFFSET := 0.2
const BOTTLE_SIDE_DISTANCE := 1.58
const BOTTLE_MIN_X := -0.79
const BOTTLE_SIDE_ROTATION := -90.0
const MICROGAME_PAGE_SIZE := 9
## The top left corner of the CRT is hard to see.
const TEXT_MARGIN := Vector2i(3, 1)
const ROOM_LIGHT_FADE := 0.5
const ZOOM_TIME := 0.3
const MATE_BOTTLE := preload("res://framework/mate_bottle.tscn")

@onready var camera: Camera3D = $Camera
@onready var intro_camera: Camera3D = $IntroCamera
@onready var intermission_camera: Camera3D = $IntermissionCamera
@onready var menu_transform: Transform3D = camera.transform
@onready var menu_size: float = camera.size
@onready var intermission_transform: Transform3D = intermission_camera.transform
@onready var intro: Intro = $Viewports/Terminal/Intro
@onready var screen_mesh: MeshInstance3D = $Desk/Monitor/Screen
@onready var screen_triangles: TriangleMesh = screen_mesh.mesh.generate_triangle_mesh()
@onready var screen_material: ShaderMaterial = screen_mesh.get_active_material(0)
@onready var reflection_viewport: SubViewport = $Viewports/ScreenReflection
@onready var reflection_camera: Camera3D = $Viewports/ScreenReflection/Camera
@onready var sub_viewport: SubViewport = $Viewports/Terminal
@onready var screen: Panel = $Viewports/Terminal/Screen
@onready var label: Label = $Viewports/Terminal/Screen/Label
@onready var cursor_rect: Panel = $Viewports/Terminal/Screen/CursorRect
@onready var logo: Control = $Viewports/Terminal/Screen/Logo
@onready var poweroff_button: MeshInstance3D = $Desk/Monitor/Cylinder
@onready var poweroff_button_ui: Button = $HUD/PoweroffButton
@onready var blink_timer: Timer = $Viewports/Terminal/Screen/BlinkTimer
@onready var game_manager: GameManager = get_tree().get_first_node_in_group("game-manager")
@onready var streaks: GPUParticles3D = $Streaks
@onready var bottle_shelf: Node3D = $Bottles
@onready var main_bottle: MateBottle = $Bottles/MateBottle
@onready var drink_viewport: SubViewport = $Viewports/DrinkBackground
@onready var drink_camera: Camera3D = $Viewports/DrinkBackground/Camera
@onready var line_edit: LineEdit = $Viewports/Terminal/Screen/LineEdit
@onready var result_screen: ResultScreen = $Viewports/Terminal/ResultScreen
var print_time := 0.0
var cursor := Vector2i(0, 0)
var text_margin := Vector2i.ZERO
var print_queue: Array[PrintEvent] = []
var is_paused := false
var bottle_offset_left := 0.0
var bottle_offset_right := 0.0
var bottles: Array[MateBottle] = []
var micro_game_page := 0
var terminal_buttons: Array[TerminalButton] = []
var gpn_button: Button
var is_mouse_on_screen := false
var is_starting := false
var zoom_tween: Tween

var input_buffer := []

enum Direction { LEFT, RIGHT, UP, DOWN }

enum PrintEventType { CHAR, BUTTON, SYNC }

class TerminalButton:
	var node: Button
	var pos: Vector2i

class PrintEvent:
	var ty: PrintEventType
	var val
	var onclick: Callable
	func _init(p_ty: PrintEventType, p_val) -> void:
		self.ty = p_ty
		self.val = p_val

class Sync:
	signal sync

func _ready() -> void:
	load_scoreboard()
	load_audio_settings()
	setup_screen()
	setup_drink()

	clear_terminal()
	reset_bottles()
	line_edit.editing_toggled.connect(_on_line_edit_editing_toggled)
	intro.menu_requested.connect(show_title_screen)
	intro.play(set_zoom)

func _process(delta: float) -> void:
	while print_queue and print_time <= 0.0:
		pop_print_queue()
		var timeout := PRINT_TIMEOUT
		if Input.is_mouse_button_pressed(MouseButton.MOUSE_BUTTON_LEFT):
			timeout *= 0.15
		print_time += timeout
	if print_queue:
		print_time -= delta
	else:
		print_time = 0.0
	update_poweroff_button_rect()

func _input(event: InputEvent) -> void:
	if is_instance_valid(intro):
		get_viewport().set_input_as_handled()
		intro.handle_input(event)
		return
	if is_starting:
		get_viewport().set_input_as_handled()
		return
	forward_to_screen(event)

	# easter egg
	const KONAMI: Array[Direction] = [Direction.UP, Direction.UP, Direction.DOWN, Direction.DOWN, Direction.LEFT, Direction.RIGHT, Direction.LEFT, Direction.RIGHT]

	if event.is_action_pressed("left"):
		input_buffer.append(Direction.LEFT)
	elif event.is_action_pressed("right"):
		input_buffer.append(Direction.RIGHT)
	elif event.is_action_pressed("up"):
		input_buffer.append(Direction.UP)
	elif event.is_action_pressed("down"):
		input_buffer.append(Direction.DOWN)
	else:
		return

	var buffer_size := input_buffer.size()
	if buffer_size > KONAMI.size():
		input_buffer = input_buffer.slice(buffer_size - KONAMI.size(), buffer_size)
	if input_buffer == KONAMI:
		if camera.projection != Camera3D.PROJECTION_PERSPECTIVE:
			camera.projection = Camera3D.PROJECTION_PERSPECTIVE
		else:
			camera.projection = Camera3D.PROJECTION_ORTHOGONAL

## 0: close-up, 1: menu
func set_zoom(progress: float) -> void:
	camera.transform = intro_camera.transform.interpolate_with(menu_transform, progress)
	camera.size = lerpf(intro_camera.size, menu_size, progress)
	set_room_visibility(progress)
	poweroff_button_ui.visible = progress >= 1.0

## 0: close-up, 1: intermission
func set_intermission_zoom(progress: float) -> void:
	intermission_camera.transform = intro_camera.transform.interpolate_with(intermission_transform, progress)
	set_room_visibility(progress)

func set_room_visibility(progress: float) -> void:
	screen_material.set_shader_parameter("room_light", smoothstep(0.0, ROOM_LIGHT_FADE, progress))
	streaks.visible = progress > 0.0

func _on_blink_timer_timeout() -> void:
	# toggle cursor visibility
	cursor_rect.visible = not cursor_rect.visible

func clear_terminal(margin := TEXT_MARGIN) -> void:
	text_margin = margin
	label.text = ""
	for row in range(TERM_H):
		for _col in range(TERM_W):
			label.text += " "
		if row != TERM_H - 1:
			label.text += "\n"
	print_queue.clear()
	cursor = text_margin
	update_cursor_pos()
	logo.hide()
	while label.get_child_count() > 0:
		var child = label.get_child(0)
		label.remove_child(child)
		child.queue_free()
	terminal_buttons = []
	hide_result()

func hide_result() -> void:
	if result_screen.visible:
		result_screen.stop()
		zoom_tween.kill()
		camera.make_current()
		set_zoom(1.0)

func put_button(text: String, onclick: Callable, grab_focus: bool = false) -> void:
	var event := PrintEvent.new(PrintEventType.BUTTON, {"text": " " + text + " ", "grab_focus": grab_focus})
	event.onclick = onclick
	print_queue.append(event)

func put_settings_button(text: String, on_click: Callable) -> void:
	push_str("-> ")
	put_button(text, on_click)
	push_str("\n")

func push_str(s: String):
	for chr in s:
		print_queue.append(PrintEvent.new(PrintEventType.CHAR, chr))

func push_sync() -> Signal:
	var sync_obj := Sync.new()
	print_queue.append(PrintEvent.new(PrintEventType.SYNC, sync_obj))
	return sync_obj.sync

func pop_print_queue() -> void:
	var event: PrintEvent = print_queue.pop_front()
	match event.ty:
		PrintEventType.CHAR:
			putc(event.val)
		PrintEventType.BUTTON:
			var text: String = event.val.text
			var button := TerminalButton.new()
			button.pos = cursor
			for chr in text.reverse():
				print_queue.push_front(PrintEvent.new(PrintEventType.CHAR, chr))
			button.node = create_terminal_button(text, event.onclick)
			if event.val.grab_focus:
				button.node.grab_focus.call_deferred()
			terminal_buttons.append(button)
			label.add_child(button.node)
			for btn_idx in range(terminal_buttons.size()):
				var btn1 := terminal_buttons[btn_idx]
				var btn2 := terminal_buttons[(btn_idx + 1) % terminal_buttons.size()]
				btn1.node.focus_neighbor_right = btn2.node.get_path()
				btn2.node.focus_neighbor_left = btn1.node.get_path()
				btn1.node.focus_next = btn2.node.get_path()
				btn2.node.focus_previous = btn1.node.get_path()
				var best_top_button = null
				var best_btm_button = null
				for idx in range(terminal_buttons.size()):
					if idx == btn_idx: continue
					var neigh := terminal_buttons[idx]
					if neigh.pos.y < btn1.pos.y:
						if (best_top_button == null
							or best_top_button.pos.y < neigh.pos.y
							or (best_top_button.pos.y == neigh.pos.y
								and abs(best_top_button.pos.x - btn1.pos.x)
								  > abs(neigh.pos.x - btn1.pos.x))):
							best_top_button = neigh
					if neigh.pos.y > btn1.pos.y:
						if (best_btm_button == null
							or best_btm_button.pos.y > neigh.pos.y
							or (best_btm_button.pos.y == neigh.pos.y
								and abs(best_btm_button.pos.x - btn1.pos.x)
								  > abs(neigh.pos.x - btn1.pos.x))):
							best_btm_button = neigh
				btn1.node.focus_neighbor_top = (poweroff_button_ui if best_top_button == null else best_top_button.node).get_path()
				btn1.node.focus_neighbor_bottom = (poweroff_button_ui if best_btm_button == null else best_btm_button.node).get_path()
				if best_top_button == null: poweroff_button_ui.focus_neighbor_bottom = btn1.node.get_path()
				if best_btm_button == null: poweroff_button_ui.focus_neighbor_top = btn1.node.get_path()
		PrintEventType.SYNC:
			event.val.sync.emit()

func create_terminal_button(text: String, onclick: Callable) -> Button:
	var button := Button.new()
	var bounds := get_cursor_char_bounds()
	button.position = bounds.position
	button.size = bounds.size * Vector2(text.length(), 1.0)
	button.tooltip_text = text
	button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	if terminal_buttons.is_empty() and get_viewport().gui_get_focus_owner() == null and sub_viewport.gui_get_focus_owner() == null:
		button.grab_focus.call_deferred()
	button.connect("pressed", func():
		game_manager.beep_sound.play()
		# deferred, because it may remove this screen
		onclick.call_deferred()
	)
	return button

func get_char_index(row: int, col: int) -> int:
	return col + row * (TERM_W + 1)

func setc(row: int, col: int, chr: String) -> void:
	label.text[get_char_index(row, col)] = chr

func next_row() -> void:
	cursor.x = text_margin.x
	if cursor.y == TERM_H - 1:
		label.text = label.text.substr(TERM_W + 1) + "\n" + " ".repeat(TERM_W)
	else:
		cursor.y += 1

func putc(chr: String) -> void:
	if chr == "\n":
		next_row()
	else:
		setc(cursor.y, cursor.x, chr)
		if cursor.x == TERM_W - 1:
			next_row()
		else:
			cursor.x += 1
	update_cursor_pos()

func backspace() -> void:
	if cursor.x > text_margin.x:
		cursor.x -= 1
	elif cursor.y > 0:
		cursor.x = TERM_W - 1
		cursor.y -= 1
	setc(cursor.y, cursor.x, " ")
	update_cursor_pos()

func get_cursor_char_bounds() -> Rect2:
	return label.get_character_bounds(get_char_index(cursor.y, cursor.x))

func update_cursor_pos() -> void:
	var bounds := get_cursor_char_bounds()
	cursor_rect.position = label.position + bounds.position
	cursor_rect.position.y += bounds.size.y - cursor_rect.size.y

func setup_screen() -> void:
	var reflection_environment: Environment = camera.environment.duplicate()
	reflection_environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	reflection_camera.environment = reflection_environment
	var surface := screen_mesh.global_transform
	reflection_camera.global_position = surface * Vector3(0.0, screen_mesh.get_aabb().end.y, 0.0)
	reflection_camera.look_at(reflection_camera.global_position + surface.basis.y, -surface.basis.x)
	screen_material.set_shader_parameter("screen_texture", sub_viewport.get_texture())
	screen_material.set_shader_parameter("reflection_texture", reflection_viewport.get_texture())
	screen_material.set_shader_parameter("reflection_view", reflection_camera.global_transform.affine_inverse())
	screen_material.set_shader_parameter("reflection_extent", tan(deg_to_rad(reflection_camera.fov * 0.5)))

func setup_drink() -> void:
	drink_camera.environment = reflection_camera.environment
	drink_camera.look_at_from_position(camera.global_position, main_bottle.drink.global_position)
	var drink_material: ShaderMaterial = main_bottle.drink.get_active_material(0)
	drink_material.set_shader_parameter("background", drink_viewport.get_texture())
	drink_material.set_shader_parameter("background_view", drink_camera.global_transform.affine_inverse())
	drink_material.set_shader_parameter("background_extent", tan(deg_to_rad(drink_camera.fov * 0.5)))

func update_captures() -> void:
	drink_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	reflection_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE

func forward_to_screen(event: InputEvent) -> void:
	if event is InputEventKey and event.echo and line_edit.visible and event.keycode != KEY_BACKSPACE:
		# a key that is still held from the microgame would fill the name
		return
	if event is not InputEventMouse:
		sub_viewport.push_input(event)
		return
	var hit := get_screen_hit(event.position)
	var is_hit := hit.is_finite()
	if is_hit != is_mouse_on_screen:
		is_mouse_on_screen = is_hit
		if is_hit:
			sub_viewport.notify_mouse_entered()
		else:
			sub_viewport.notify_mouse_exited()
	if is_hit:
		var screen_event: InputEventMouse = event.duplicate()
		screen_event.position = hit
		screen_event.global_position = hit
		sub_viewport.push_input(screen_event, true)

func get_screen_hit(mouse_position: Vector2) -> Vector2:
	var to_mesh := screen_mesh.global_transform.affine_inverse()
	var origin := to_mesh * camera.project_ray_origin(mouse_position)
	var direction := (to_mesh.basis * camera.project_ray_normal(mouse_position)).normalized()
	var hit := screen_triangles.intersect_ray(origin, direction)
	if hit.is_empty():
		return Vector2.INF
	var content_size: Vector2 = screen_material.get_shader_parameter("content_size")
	var uv := Vector2(-hit.position.z, hit.position.x) / content_size + Vector2(0.5, 0.5)
	if not Rect2(0.0, 0.0, 1.0, 1.0).has_point(uv):
		return Vector2.INF
	return uv * screen.size

func update_poweroff_button_rect() -> void:
	var bounds := poweroff_button.get_aabb()
	var rect := Rect2(camera.unproject_position(poweroff_button.to_global(bounds.position)), Vector2.ZERO)
	for i in range(1, 8):
		rect = rect.expand(camera.unproject_position(poweroff_button.to_global(bounds.get_endpoint(i))))
	poweroff_button_ui.position = rect.position
	poweroff_button_ui.size = rect.size

func _on_poweroff_button_pressed() -> void:
	get_tree().quit()

func reset_bottles() -> void:
	bottle_offset_left = 0.0
	bottle_offset_right = 0.0
	for bottle in bottles:
		bottle_shelf.remove_child(bottle)
		bottle.queue_free()
	bottles = []
	update_captures()

func add_bottle() -> void:
	var bottle_position := main_bottle.position
	var bottle_rotation := randf_range(-15.0, 15.0)
	var scatter := randf_range(-BOTTLE_SCATTER, BOTTLE_SCATTER)
	if randi_range(0, 1):
		bottle_offset_left -= BOTTLE_OFFSET
		bottle_position.x += bottle_offset_left
		bottle_position.z += scatter
	else:
		bottle_position.x += bottle_offset_right
		bottle_offset_right -= BOTTLE_OFFSET
		bottle_position.z -= scatter + BOTTLE_SIDE_DISTANCE
		bottle_rotation += BOTTLE_SIDE_ROTATION
	if bottle_position.x < BOTTLE_MIN_X:
		return
	var new_bottle: MateBottle = MATE_BOTTLE.instantiate()
	new_bottle.has_drink = false
	new_bottle.has_cap = false
	new_bottle.position = bottle_position
	new_bottle.rotation_degrees.y += bottle_rotation
	bottle_shelf.add_child(new_bottle)
	bottles.append(new_bottle)
	update_captures()

# scoreboard

func _on_start_button_pressed() -> void:
	start_game()

func start_game(game_idx: int = -1) -> void:
	if is_starting:
		return
	if game_manager.get_scene_list():
		is_starting = true
		zoom_tween = create_tween()
		zoom_tween.tween_method(set_zoom, 1.0, 0.0, ZOOM_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		await zoom_tween.finished
		is_starting = false
	game_manager.start(game_idx)
	set_zoom(1.0)

func scoreboard_position(score: int) -> int:
	var size := scoreboard.size()
	for i in range(size):
		var entry = scoreboard[i]
		if score > entry[1]:
			return i
	return size

func show_pause_screen() -> void:
	clear_terminal()
	push_str("Game Paused\n")
	push_str("-----------\n\n")
	put_settings_button("Settings", show_settings)
	push_str("\n")
	put_settings_button("Return to title screen", func():
		game_manager.unpause()
		game_manager.game_over(false)
		show_title_screen()
	)
	push_str("\n")
	put_settings_button("Resume", unpause_game_manager)

func unpause_game_manager() -> void:
	game_manager.unpause()

func pause() -> void:
	is_paused = true
	show_pause_screen()

func unpause() -> void:
	is_paused = false

func show_scoreboard(score: int) -> void:
	clear_terminal()
	var pos := scoreboard_position(score)
	print()
	if pos < SCOREBOARD_SIZE:
		push_str("Enter your name:\n")
		await push_sync()
		line_edit.clear()
		print('showing line edit')
		(func():
			line_edit.show()
			line_edit.grab_focus()
			# a LineEdit ignores the focus while a direction is pressed, which is likely after a microgame
			line_edit.edit()
		).call_deferred()
		line_edit.position = label.position + get_cursor_char_bounds().position
		var scoreboard_name := ""
		# enter is also used in the microgames, so it may be pressed by accident
		while not scoreboard_name:
			scoreboard_name = (await line_edit.text_submitted).strip_edges()
		line_edit.hide()
		scoreboard.insert(pos, [scoreboard_name, score])
		scoreboard.resize(min(scoreboard.size(), SCOREBOARD_SIZE))
		save_scoreboard()
	print_scoreboard(pos)
	push_str("Your score: " + str(score) + "\n\n")
	put_settings_button("play again", _on_start_button_pressed)
	return_to_title_screen_button()

func print_scoreboard(highlight_position := -1) -> void:
	clear_terminal()
	push_str("Scoreboard\n")
	push_str("==========\n")
	for i in range(scoreboard.size()):
		var entry = scoreboard[i]
		var score_text := str(entry[1]).rpad(6)
		var prefix := ">" if i == highlight_position else " "
		push_str(prefix + str(i + 1) + ".  " + score_text + entry[0] + "\n")
	push_str("\n")

func load_scoreboard() -> void:
	if FileAccess.file_exists(SCOREBOARD_PATH):
		print("loading scoreboard")
		var file = FileAccess.open(SCOREBOARD_PATH, FileAccess.READ)
		scoreboard = file.get_var()

func save_scoreboard() -> void:
	var file := FileAccess.open(SCOREBOARD_PATH, FileAccess.WRITE)
	file.store_var(scoreboard)


# audio

func change_volume(bus_idx: int, volume_cursor: Vector2i, delta: int):
	var val := clampi(linear_to_slider_volume(AudioServer.get_bus_volume_linear(bus_idx)) + delta, 0, VOLUME_SLIDER_SIZE)
	AudioServer.set_bus_volume_linear(bus_idx, slider_volume_to_linear(val))
	update_volume_graphics(volume_cursor, val)
	save_audio_settings()

func load_audio_settings() -> void:
	var config := ConfigFile.new()
	var err := config.load(AUDIO_CFG_PATH)
	if err != OK:
		return
	print("loading audio settings")
	for bus_name in config.get_section_keys(VOLUME_SECTION):
		var value = config.get_value(VOLUME_SECTION, bus_name)
		if value != null:
			var bus_idx := AudioServer.get_bus_index(bus_name)
			AudioServer.set_bus_volume_linear(bus_idx, value)

func save_audio_settings() -> void:
	var config := ConfigFile.new()
	for bus_idx in range(AudioServer.bus_count):
		var bus_name := AudioServer.get_bus_name(bus_idx)
		config.set_value(VOLUME_SECTION, bus_name, AudioServer.get_bus_volume_linear(bus_idx))
	config.save(AUDIO_CFG_PATH)


# menu

func print_game_title() -> void:
	game_manager.single_game = -1
	push_str("\n\n\n")
	push_str("     +>+>+>+ Häckerspiele +<+<+<+\n")
	push_str(" >>>>>>>>>>>>============<<<<<<<<<<<<\n\n\n")
	push_str("        -> ")
	put_button("Start", _on_start_button_pressed)
	push_str("\n\n        -> ")
	put_button("Microgame Select", show_micro_game_select)
	push_str("\n\n        -> ")
	put_button("Settings", show_settings)
	push_str("\n\n")
	var gpn_name: String = MicroGames.gpn_version_name(game_manager.gpn_version)
	put_button(gpn_name.to_upper().remove_chars(" "), next_gpn_version)

func next_gpn_version() -> void:
	var values := MicroGames.GpnVersion.values()
	game_manager.gpn_version = values[(values.find(game_manager.gpn_version) + 1) % len(values)]
	show_title_screen()

func show_micro_game_select(game_idx: int = -1) -> void:
	clear_terminal()
	push_str("Select a microgame:\n")
	if game_idx != -1:
		micro_game_page = game_idx /  MICROGAME_PAGE_SIZE
	var game_offset := micro_game_page * MICROGAME_PAGE_SIZE
	var scenes := game_manager.get_scene_list()
	for paged_game_idx in range(MICROGAME_PAGE_SIZE):
		var current_game_idx: int = paged_game_idx + game_offset
		if current_game_idx >= scenes.size():
			break
		var game := scenes[current_game_idx]
		var game_name := game.resource_path.split("/")[3].capitalize()
		put_button(game_name, start_game.bind(current_game_idx), current_game_idx == game_idx)
		push_str("\n")
	if micro_game_page == 0:
		push_str("      ")
	else:
		put_button("Prev", func():
			micro_game_page -= 1
			show_micro_game_select()
		)
	push_str(" Page: {0} ".format([micro_game_page + 1]))
	if game_offset + MICROGAME_PAGE_SIZE < scenes.size():
		put_button("Next", func():
			micro_game_page += 1
			show_micro_game_select()
		)
	push_str("\n")
	return_to_title_screen_button()

func show_title_screen() -> void:
	clear_terminal(Vector2i.ZERO)
	print_game_title()
	logo.show()

func return_to_title_screen_button() -> void:
	put_settings_button("return to title screen", show_title_screen)

func return_to_settings_button() -> void:
	put_settings_button("return to settings", show_settings)

func update_volume_graphics(volume_cursor: Vector2i, val: int):
	for i in range(VOLUME_SLIDER_SIZE):
		var chr := VOLUME_SLIDER_FULL_CHAR if i < val else VOLUME_SLIDER_EMPTY_CHAR
		setc(volume_cursor.y, volume_cursor.x + i, chr)

func slider_volume_to_linear(val: int) -> float:
	return float(val) / VOLUME_SLIDER_SIZE

func linear_to_slider_volume(linear: float) -> int:
	return int(roundf(linear * float(VOLUME_SLIDER_SIZE)))

func put_volume_slider(slider_name: String, bus_name: String) -> void:
	var bus_idx := AudioServer.get_bus_index(bus_name)
	push_str((slider_name + ":").rpad(8))
	await push_sync()
	var volume_cursor := cursor + Vector2i(3, 0) # the "-" button is 3 chars long
	put_button("-", func():
		change_volume(bus_idx, volume_cursor, -1)
	)
	var volume_bars := linear_to_slider_volume(AudioServer.get_bus_volume_linear(bus_idx))
	await push_sync()
	update_volume_graphics(volume_cursor, volume_bars)
	cursor.x += VOLUME_SLIDER_SIZE
	put_button("+", func():
		change_volume(bus_idx, volume_cursor, 1)
	)
	push_str("\n")

func show_volume_settings() -> void:
	clear_terminal()
	push_str("Volume Settings\n")
	push_str("===============\n\n")
	await put_volume_slider("Master", "Master")
	await put_volume_slider("UI", "Ui")
	await put_volume_slider("Music", "Music")
	await put_volume_slider("Sfx", "Sfx")
	return_to_settings_button()

func show_settings() -> void:
	clear_terminal()
	push_str("Settings\n")
	push_str("========\n\n")
	put_settings_button("volume settings", show_volume_settings)
	put_settings_button("show scoreboard", func():
		print_scoreboard()
		return_to_settings_button()
	)
	put_settings_button("reset scoreboard", func():
		clear_terminal()
		push_str("Do you really want to\nreset the scoreboard?\n\n  ")
		put_button("yes", func():
			scoreboard = []
			save_scoreboard()
			show_settings()
		)
		push_str("    ")
		put_button("no", show_settings)
		push_str("\n")
	)
	if is_paused:
		put_settings_button("return", show_pause_screen)
	else:
		return_to_title_screen_button()

const POSITIVE_MESSAGES := [
	"Keep it up!",
	"GO GO GO!",
	"Nice!",
	"Never Stop!",
	"Oh yeah!",
	"Very good!",
	"You are a superhero!",
]
const NEGATIVE_MESSAGES := [
	"What a bummer",
	"What was that?",
	"Oops",
	"Oh no!",
	"Maybe next time",
	"|  ||\n|| |_",  # this is an important meme, don't remove!
]

func switch_game_screen(was_successfull: bool) -> void:
	clear_terminal()
	var msg: String = (POSITIVE_MESSAGES if was_successfull else NEGATIVE_MESSAGES).pick_random()
	result_screen.play(was_successfull, msg, game_manager.lifes, game_manager.won_games)
	intermission_camera.make_current()
	poweroff_button_ui.hide()
	set_intermission_zoom(0.0)
	zoom_tween = create_tween().set_trans(Tween.TRANS_QUAD)
	zoom_tween.tween_method(set_intermission_zoom, 0.0, 1.0, ZOOM_TIME).set_ease(Tween.EASE_OUT)
	zoom_tween.tween_interval(result_screen.get_duration() - 2.0 * ZOOM_TIME)
	zoom_tween.tween_method(set_intermission_zoom, 1.0, 0.0, ZOOM_TIME).set_ease(Tween.EASE_IN)

func _on_line_edit_editing_toggled(is_editing: bool) -> void:
	if not is_editing and line_edit.visible:
		(func():
			if line_edit.visible:
				line_edit.edit()
		).call_deferred()

func _on_line_edit_text_changed(new_text: String) -> void:
	cursor.x = text_margin.x + new_text.length()
	update_cursor_pos()
