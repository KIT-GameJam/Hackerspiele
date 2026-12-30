extends CanvasLayer
class_name Intro

signal menu_requested

const GLYPHS := "0123456789ABCDEFGHIJKLMNOPQRSTUVWXYZ:.=*+-<>|/\"ΔΩμπ∂∑∏√∞∫≈≠≤≥◊§"
const GLYPH_COLUMNS := 16
const GLYPH_CELL := Vector2i(32, 48)
const GLYPH_OFFSET := Vector2(3.0, 42.0)
const GLYPH_FONT_SIZE := 64
## Avoids jumps while loading.
const MAX_DELTA := 0.05

@export_group("Timing")
@export var rain_time := 1.4
@export var text_fade_in_time := 1.0
@export var text_hold_time := 1.8
@export var text_fade_out_time := 0.8
@export var zoom_time := 3.5
## After the start of the zoom.
@export var reveal_delay := 1.8
@export var reveal_time := 1.6
## After the start of the zoom.
@export var menu_delay := 2.8

@onready var rain: ColorRect = $Rain
@onready var rain_material: ShaderMaterial = rain.material
@onready var text: Label = $Text
@onready var glyph_viewport: SubViewport = $GlyphSheet
@onready var glyph_canvas: Control = $GlyphSheet/Canvas

var tween: Tween
var set_zoom: Callable
var time := 0.0
var is_menu_requested := false

func _ready() -> void:
	setup_glyphs()
	set_text_alpha(0.0)
	rain.resized.connect(update_size)
	update_size()

func _process(delta: float) -> void:
	time += minf(delta, MAX_DELTA)
	rain_material.set_shader_parameter("time", time)

## Returns whether the event skipped the intro.
func handle_input(event: InputEvent) -> bool:
	var is_button := event is InputEventKey or event is InputEventMouseButton \
		or event is InputEventJoypadButton or event is InputEventScreenTouch
	if is_button and event.is_pressed() and not event.is_echo():
		finish()
		return true
	return false

## set_rumble is called with the linear progress of the zoom.
func play(p_set_zoom: Callable, set_rumble: Callable) -> void:
	set_zoom = p_set_zoom
	set_zoom.call(0.0)

	var text_end := rain_time + text_fade_in_time + text_hold_time + text_fade_out_time

	tween = create_tween().set_parallel()
	tween.tween_method(set_text_alpha, 0.0, 1.0, text_fade_in_time).set_delay(rain_time)
	tween.tween_method(set_text_alpha, 1.0, 0.0, text_fade_out_time).set_delay(text_end - text_fade_out_time)
	tween.tween_method(set_reveal, 0.0, 1.0, reveal_time).set_delay(text_end + reveal_delay)
	tween.tween_method(set_zoom, 0.0, 1.0, zoom_time).set_delay(text_end) \
		.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN_OUT)
	tween.tween_method(set_rumble, 0.0, 1.0, zoom_time).set_delay(text_end)
	tween.tween_callback(request_menu).set_delay(text_end + menu_delay)
	tween.finished.connect(finish)

func finish() -> void:
	if not set_zoom.is_valid() or is_queued_for_deletion():
		return
	tween.kill()
	set_zoom.call(1.0)
	request_menu()
	hide()
	queue_free()

func request_menu() -> void:
	if not is_menu_requested:
		is_menu_requested = true
		menu_requested.emit()

func set_text_alpha(alpha: float) -> void:
	text.modulate.a = alpha
	rain_material.set_shader_parameter("text_dim", alpha * 0.9)

func set_reveal(reveal: float) -> void:
	rain_material.set_shader_parameter("reveal", reveal)

func update_size() -> void:
	rain_material.set_shader_parameter("screen_size", rain.size)

func setup_glyphs() -> void:
	var rows := ceili(float(GLYPHS.length()) / GLYPH_COLUMNS)
	glyph_viewport.size = GLYPH_CELL * Vector2i(GLYPH_COLUMNS, rows)
	glyph_canvas.draw.connect(draw_glyphs)
	rain_material.set_shader_parameter("glyphs", glyph_viewport.get_texture())
	rain_material.set_shader_parameter("glyph_columns", GLYPH_COLUMNS)
	rain_material.set_shader_parameter("glyph_rows", rows)
	rain_material.set_shader_parameter("glyph_count", GLYPHS.length())

func draw_glyphs() -> void:
	var font: Font = text.label_settings.font
	for i in range(GLYPHS.length()):
		var cell := Vector2(i % GLYPH_COLUMNS, i / GLYPH_COLUMNS)
		glyph_canvas.draw_char(font, cell * Vector2(GLYPH_CELL) + GLYPH_OFFSET, GLYPHS[i], GLYPH_FONT_SIZE)
