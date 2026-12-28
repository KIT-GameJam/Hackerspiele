extends Control
class_name AsciiArt

## Draws text in block letters, as large as fits.

const ROWS := 6
const FALLBACK_GLYPH := " "
const GLYPHS := {
	" ": ["   ", "   ", "   ", "   ", "   ", "   "],
	"!": ["██╗", "██║", "██║", "╚═╝", "██╗", "╚═╝"],
	"?": ["██████╗ ", "╚════██╗", "  ▄███╔╝", "  ▀▀══╝ ", "  ██╗   ", "  ╚═╝   "],
	"|": ["██╗", "██║", "██║", "██║", "██║", "╚═╝"],
	"_": ["        ", "        ", "        ", "        ", "███████╗", "╚══════╝"],
	"0": [" ██████╗ ", "██╔═████╗", "██║██╔██║", "████╔╝██║", "╚██████╔╝", " ╚═════╝ "],
	"1": [" ██╗", "███║", "╚██║", " ██║", " ██║", " ╚═╝"],
	"2": ["██████╗ ", "╚════██╗", " █████╔╝", "██╔═══╝ ", "███████╗", "╚══════╝"],
	"3": ["██████╗ ", "╚════██╗", " █████╔╝", " ╚═══██╗", "██████╔╝", "╚═════╝ "],
	"4": ["██╗  ██╗", "██║  ██║", "███████║", "╚════██║", "     ██║", "     ╚═╝"],
	"5": ["███████╗", "██╔════╝", "███████╗", "╚════██║", "███████║", "╚══════╝"],
	"6": [" ██████╗ ", "██╔════╝ ", "███████╗ ", "██╔═══██╗", "╚██████╔╝", " ╚═════╝ "],
	"7": ["███████╗", "╚════██║", "    ██╔╝", "   ██╔╝ ", "   ██║  ", "   ╚═╝  "],
	"8": [" █████╗ ", "██╔══██╗", "╚█████╔╝", "██╔══██╗", "╚█████╔╝", " ╚════╝ "],
	"9": [" █████╗ ", "██╔══██╗", "╚██████║", " ╚═══██║", " █████╔╝", " ╚════╝ "],
	"A": [" █████╗ ", "██╔══██╗", "███████║", "██╔══██║", "██║  ██║", "╚═╝  ╚═╝"],
	"B": ["██████╗ ", "██╔══██╗", "██████╔╝", "██╔══██╗", "██████╔╝", "╚═════╝ "],
	"C": [" ██████╗", "██╔════╝", "██║     ", "██║     ", "╚██████╗", " ╚═════╝"],
	"D": ["██████╗ ", "██╔══██╗", "██║  ██║", "██║  ██║", "██████╔╝", "╚═════╝ "],
	"E": ["███████╗", "██╔════╝", "█████╗  ", "██╔══╝  ", "███████╗", "╚══════╝"],
	"F": ["███████╗", "██╔════╝", "█████╗  ", "██╔══╝  ", "██║     ", "╚═╝     "],
	"G": [" ██████╗ ", "██╔════╝ ", "██║  ███╗", "██║   ██║", "╚██████╔╝", " ╚═════╝ "],
	"H": ["██╗  ██╗", "██║  ██║", "███████║", "██╔══██║", "██║  ██║", "╚═╝  ╚═╝"],
	"I": ["██╗", "██║", "██║", "██║", "██║", "╚═╝"],
	"J": ["     ██╗", "     ██║", "     ██║", "██   ██║", "╚█████╔╝", " ╚════╝ "],
	"K": ["██╗  ██╗", "██║ ██╔╝", "█████╔╝ ", "██╔═██╗ ", "██║  ██╗", "╚═╝  ╚═╝"],
	"L": ["██╗     ", "██║     ", "██║     ", "██║     ", "███████╗", "╚══════╝"],
	"M": ["███╗   ███╗", "████╗ ████║", "██╔████╔██║", "██║╚██╔╝██║", "██║ ╚═╝ ██║", "╚═╝     ╚═╝"],
	"N": ["███╗   ██╗", "████╗  ██║", "██╔██╗ ██║", "██║╚██╗██║", "██║ ╚████║", "╚═╝  ╚═══╝"],
	"O": [" ██████╗ ", "██╔═══██╗", "██║   ██║", "██║   ██║", "╚██████╔╝", " ╚═════╝ "],
	"P": ["██████╗ ", "██╔══██╗", "██████╔╝", "██╔═══╝ ", "██║     ", "╚═╝     "],
	"Q": [" ██████╗ ", "██╔═══██╗", "██║   ██║", "██║▄▄ ██║", "╚██████╔╝", " ╚══▀▀═╝ "],
	"R": ["██████╗ ", "██╔══██╗", "██████╔╝", "██╔══██╗", "██║  ██║", "╚═╝  ╚═╝"],
	"S": ["███████╗", "██╔════╝", "███████╗", "╚════██║", "███████║", "╚══════╝"],
	"T": ["████████╗", "╚══██╔══╝", "   ██║   ", "   ██║   ", "   ██║   ", "   ╚═╝   "],
	"U": ["██╗   ██╗", "██║   ██║", "██║   ██║", "██║   ██║", "╚██████╔╝", " ╚═════╝ "],
	"V": ["██╗   ██╗", "██║   ██║", "██║   ██║", "╚██╗ ██╔╝", " ╚████╔╝ ", "  ╚═══╝  "],
	"W": ["██╗    ██╗", "██║    ██║", "██║ █╗ ██║", "██║███╗██║", "╚███╔███╔╝", " ╚══╝╚══╝ "],
	"X": ["██╗  ██╗", "╚██╗██╔╝", " ╚███╔╝ ", " ██╔██╗ ", "██╔╝ ██╗", "╚═╝  ╚═╝"],
	"Y": ["██╗   ██╗", "╚██╗ ██╔╝", " ╚████╔╝ ", "  ╚██╔╝  ", "   ██║   ", "   ╚═╝   "],
	"Z": ["███████╗", "╚══███╔╝", "  ███╔╝ ", " ███╔╝  ", "███████╗", "╚══════╝"],
}

const BLOCKS := {
	"█": Rect2(0.0, 0.0, 1.0, 1.0),
	"▄": Rect2(0.0, 0.5, 1.0, 0.5),
	"▀": Rect2(0.0, 0.0, 1.0, 0.5),
}

const L := 0.3
const R := 0.7
const T := 0.4
const B := 0.6
const LINES := {
	"║": [[L, 0.0, L, 1.0], [R, 0.0, R, 1.0]],
	"═": [[0.0, T, 1.0, T], [0.0, B, 1.0, B]],
	"╔": [[L, T, 1.0, T], [L, T, L, 1.0], [R, B, 1.0, B], [R, B, R, 1.0]],
	"╗": [[0.0, T, R, T], [R, T, R, 1.0], [0.0, B, L, B], [L, B, L, 1.0]],
	"╚": [[L, 0.0, L, B], [L, B, 1.0, B], [R, 0.0, R, T], [R, T, 1.0, T]],
	"╝": [[R, 0.0, R, B], [0.0, B, R, B], [L, 0.0, L, T], [0.0, T, L, T]],
}

@export_multiline var text := "GREAT!":
	set(value):
		text = value
		queue_redraw()
@export var color := Color.WHITE:
	set(value):
		color = value
		queue_redraw()
@export var backdrop_color := Color.BLACK
## Visible part, from left to right.
@export_range(0.0, 1.0) var reveal := 1.0:
	set(value):
		reveal = value
		queue_redraw()
## Height / width
@export var cell_ratio := 2.0
@export var max_cell_width := 15.0
@export_range(0.0, 1.0) var seam_brightness := 0.75

func _draw() -> void:
	var lines := layout_lines()
	var cell_width := get_cell_width(lines)
	var cell := Vector2(cell_width, cell_width * cell_ratio)
	var block_width := get_columns(lines) * cell.x
	var keeps_layout := text.contains("\n")
	var origin := (size - Vector2(block_width, lines.size() * ROWS * cell.y)) * 0.5
	var reveal_x := origin.x + block_width * reveal

	for line in lines:
		var x := origin.x if keeps_layout else (size.x - get_line_columns(line) * cell.x) * 0.5
		for chr in line:
			var glyph := get_glyph(chr)
			for row in range(ROWS):
				for column in range(glyph[row].length()):
					var cell_position := Vector2(x + column * cell.x, origin.y + row * cell.y)
					if cell_position.x < reveal_x:
						draw_cell(glyph[row][column], cell_position, cell)
			x += glyph[0].length() * cell.x
		origin.y += ROWS * cell.y

func draw_cell(chr: String, cell_position: Vector2, cell: Vector2) -> void:
	if chr != " ":
		var backdrop_start := cell_position.round()
		draw_rect(Rect2(backdrop_start, (cell_position + cell).round() - backdrop_start), backdrop_color)
	if chr in BLOCKS:
		var block: Rect2 = BLOCKS[chr]
		# snapped to avoid gaps
		var start := (cell_position + block.position * cell).round()
		var end := (cell_position + block.end * cell).round()
		draw_rect(Rect2(start, end - start), color)
		var seam := Color(color * seam_brightness, color.a)
		draw_rect(Rect2(end.x - 1.0, start.y, 1.0, end.y - start.y), seam)
	elif chr in LINES:
		var thickness := maxf(1.0, roundf(cell.x * 0.12))
		for line in LINES[chr]:
			var start := (cell_position + Vector2(line[0], line[1]) * cell).round()
			var end := (cell_position + Vector2(line[2], line[3]) * cell).round()
			var is_vertical: bool = line[0] == line[2]
			var extent := end - start + (Vector2(thickness, 0.0) if is_vertical else Vector2(0.0, thickness))
			draw_rect(Rect2(start, extent), color)

func layout_lines() -> PackedStringArray:
	var upper := text.to_upper()
	if upper.contains("\n"):
		return upper.split("\n")
	var words := upper.split(" ", false)
	var best := PackedStringArray([upper])
	# each bit is a line break after a word
	for breaks in range(1 << maxi(words.size() - 1, 0)):
		var candidate := PackedStringArray([""])
		for i in range(words.size()):
			candidate[-1] += words[i]
			if i < words.size() - 1:
				if breaks & (1 << i):
					candidate.append("")
				else:
					candidate[-1] += " "
		if get_cell_width(candidate) > get_cell_width(best):
			best = candidate
	return best

func get_cell_width(lines: PackedStringArray) -> float:
	var fit_width := size.x / maxi(get_columns(lines), 1)
	var fit_height := size.y / (lines.size() * ROWS * cell_ratio)
	return minf(minf(fit_width, fit_height), max_cell_width)

func get_columns(lines: PackedStringArray) -> int:
	var columns := 0
	for line in lines:
		columns = maxi(columns, get_line_columns(line))
	return columns

func get_line_columns(line: String) -> int:
	var columns := 0
	for chr in line:
		columns += get_glyph(chr)[0].length()
	return columns

func get_glyph(chr: String) -> Array:
	return GLYPHS.get(chr, GLYPHS[FALLBACK_GLYPH])
