shader_type canvas_item;

// Matrix rain on a floor and a ceiling plane

// created in intro.gd
uniform sampler2D glyphs : filter_linear, repeat_disable, hint_default_black;
uniform int glyph_columns = 16;
uniform int glyph_rows = 4;
uniform int glyph_count = 64;
uniform vec2 screen_size = vec2(512.0, 512.0);
// the pixels on the CRT are not square
uniform float aspect = 1.311;

uniform float time = 0.0;
// 0: covers everything, 1: transparent
uniform float reveal : hint_range(0.0, 1.0) = 0.0;
uniform float text_dim : hint_range(0.0, 1.0) = 0.0;
uniform vec2 text_extent = vec2(0.95, 0.08);

uniform vec3 rain_color : source_color = vec3(0.0, 1.0, 0.25);
uniform vec3 head_color : source_color = vec3(0.1, 1.0, 0.85);
// width, depth
uniform vec2 cell_size = vec2(0.13, 0.15);
uniform vec2 speed_range = vec2(7.0, 20.0);
uniform vec2 trail_range = vec2(8.0, 26.0);
uniform vec2 gap_range = vec2(6.0, 34.0);
uniform float start_time = 1.5;
uniform float horizon_fade = 0.55;
uniform float reveal_stagger = 0.5;

varying vec2 pixel;

float hash(vec2 p) {
	vec3 q = fract(vec3(p.xyx) * 0.1031);
	q += dot(q, q.yzx + 33.33);
	return fract((q.x + q.y) * q.z);
}

// x: trail brightness, y: 1 for leading glyphs
vec2 drop(float behind, float trail) {
	if (behind < 0.0 || behind >= trail) {
		return vec2(0.0);
	}
	return vec2(pow(1.0 - behind / trail, 1.3), 1.0 - smoothstep(0.5, 3.5, behind));
}

float glyph(vec2 cell, vec2 inner, float footprint) {
	float seed = hash(cell + 71.0);
	float change = floor(time * mix(0.3, 4.0, seed * seed) + seed * 10.0);
	int index = int(hash(cell + change * 17.0) * float(glyph_count)) % glyph_count;
	if (seed > 0.5) {
		inner.x = 1.0 - inner.x;
	}
	vec2 sheet_cell = vec2(float(index % glyph_columns), float(index / glyph_columns));
	vec2 sheet_size = vec2(float(glyph_columns), float(glyph_rows));
	// average over the pixel depth to avoid flickering
	float shape = 0.0;
	for (int i = 0; i < 4; i++) {
		vec2 tap = vec2(inner.x, clamp(inner.y + (float(i) - 1.5) * 0.25 * footprint, 0.01, 0.99));
		shape += textureLod(glyphs, (sheet_cell + tap) / sheet_size, 0.0).a * 0.25;
	}
	return mix(shape, 0.3, smoothstep(0.5, 1.5, footprint));
}

void vertex() {
	pixel = VERTEX;
}

void fragment() {
	float half_height = screen_size.y * 0.5;
	vec2 centered = (pixel / screen_size * 2.0 - 1.0) * vec2(aspect, 1.0);
	float height = max(abs(centered.y), 0.5 / half_height);
	float depth = 1.0 / height;
	bool is_ceiling = centered.y < 0.0;

	vec2 plane = vec2(centered.x * depth, depth) / cell_size;
	vec2 cell = floor(plane);
	vec2 inner = fract(plane);
	inner.y = is_ceiling ? inner.y : 1.0 - inner.y;
	float row = cell.y;
	float footprint = depth * depth / (half_height * cell_size.y);
	vec2 lane = vec2(cell.x, is_ceiling ? 517.0 : 7.0);

	float speed = mix(speed_range.x, speed_range.y, hash(lane));
	float trail = mix(trail_range.x, trail_range.y, hash(lane + 13.0));
	float period = floor(trail + mix(gap_range.x, gap_range.y, hash(lane + 29.0)));
	float behind = mod(row + floor(time * speed + hash(lane + 43.0) * period), period);
	vec2 rain = drop(behind, trail);

	float start = time / start_time * 1.6 - hash(lane + 59.0) * 0.5;
	float row_height = 1.0 / ((row + 0.5) * cell_size.y);
	rain *= step(row_height, start * start * sign(start));

	rain *= smoothstep(0.02, horizon_fade, height);
	vec2 distance_to_text = max(abs(centered) - text_extent, 0.0);
	rain *= 1.0 - text_dim * (1.0 - smoothstep(0.0, 0.25, length(distance_to_text)));

	// the last drop of each lane wipes the background
	float front = reveal * (1.6 + reveal_stagger) - hash(lane + 83.0) * reveal_stagger;
	bool is_covered = true;
	if (front > 0.0) {
		float behind_front = row - floor(1.0 / (front * cell_size.y));
		is_covered = behind_front < 0.0;
		if (!is_covered) {
			rain = drop(behind_front, trail_range.y) * (1.0 - smoothstep(0.65, 1.0, reveal));
		}
	}

	float shape = glyph(cell + vec2(0.0, lane.y), inner, footprint);
	vec3 color = mix(rain_color, head_color, rain.y);
	COLOR = is_covered ? vec4(color * rain.x * shape, 1.0) : vec4(color, rain.x * shape);
}
