shader_type spatial;

uniform sampler2D screen_texture : filter_linear, repeat_disable, hint_default_black;
uniform sampler2D reflection_texture : filter_linear, repeat_disable, hint_default_black;
uniform mat4 reflection_view = mat4(1.0);
uniform float reflection_extent = 2.0;
uniform float reflection_distance = 3.0;
uniform float reflectivity : hint_range(0.0, 1.0) = 0.3;
uniform vec2 content_size = vec2(5.9, 4.5);
uniform float brightness = 1.15;
uniform float scanline_count = 120.0;
uniform float scanline_strength : hint_range(0.0, 1.0) = 0.55;
uniform float mask_count = 300.0;
uniform float mask_strength : hint_range(0.0, 1.0) = 0.35;
uniform float halation : hint_range(0.0, 1.0) = 0.2;
uniform float convergence_error = 0.0025;
uniform float highlight_sharpness = 1500.0;
uniform float highlight_strength = 1.5;
uniform vec3 glass_color : source_color = vec3(0.12, 0.13, 0.13);
// 0: only the picture, 1: lit by the room
uniform float room_light : hint_range(0.0, 1.0) = 1.0;

varying vec2 content_uv;

vec3 phosphor(vec2 uv) {
	vec2 inside = step(vec2(0.0), uv) * step(uv, vec2(1.0));
	return texture(screen_texture, uv).rgb * inside.x * inside.y;
}

vec3 reflection(vec3 world_position, vec3 direction) {
	vec3 target = (reflection_view * vec4(world_position + direction * reflection_distance, 1.0)).xyz;
	vec2 uv = target.xy / (max(-target.z, 0.001) * reflection_extent) * vec2(0.5, -0.5) + 0.5;
	return texture(reflection_texture, clamp(uv, 0.0, 1.0)).rgb;
}

void vertex() {
	content_uv = vec2(-VERTEX.z, VERTEX.x) / content_size + 0.5;
}

void fragment() {
	vec2 centered = content_uv - 0.5;
	vec2 offset = vec2(convergence_error * (0.4 + 2.0 * dot(centered, centered)), 0.0);
	vec3 color = vec3(
		phosphor(content_uv - offset).r,
		phosphor(content_uv).g,
		phosphor(content_uv + offset).b
	);

	vec3 glow = vec3(0.0);
	for (int i = 0; i < 12; i++) {
		float angle = float(i) * 2.399963;
		float radius = 0.02 * sqrt((float(i) + 0.5) / 12.0);
		glow += phosphor(content_uv + vec2(cos(angle), sin(angle)) * radius);
	}
	color += glow / 12.0 * halation;

	float line = content_uv.y * scanline_count;
	float line_visibility = 1.0 - smoothstep(0.35, 0.9, fwidth(line));
	float beam = 0.5 + 0.5 * cos((line - 0.5) * TAU);
	color *= mix(1.0, beam, scanline_strength * line_visibility);

	float stripe = content_uv.x * mask_count;
	float stripe_visibility = 1.0 - smoothstep(0.25, 0.6, fwidth(stripe));
	vec3 mask = 0.5 + 0.5 * cos((stripe - vec3(0.0, 1.0, 2.0) / 3.0) * TAU);
	color *= mix(vec3(1.0), mask * 1.5, mask_strength * stripe_visibility);

	float sweep = fract(content_uv.y - TIME * 0.12);
	color *= 1.0 + 0.12 * smoothstep(0.85, 1.0, sweep);
	color *= 1.0 - 0.9 * dot(centered, centered);

	vec3 world_position = (INV_VIEW_MATRIX * vec4(VERTEX, 1.0)).xyz;
	vec3 world_direction = mat3(INV_VIEW_MATRIX) * reflect(-VIEW, NORMAL);
	float fresnel = reflectivity + (1.0 - reflectivity) * pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 5.0);

	ALBEDO = glass_color * room_light;
	METALLIC = 0.0;
	SPECULAR = 0.0;
	ROUGHNESS = 1.0;
	EMISSION = color * brightness + reflection(world_position, world_direction) * fresnel * room_light;
}

void light() {
	float facing = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * facing / PI;
	float highlight = pow(clamp(dot(NORMAL, normalize(LIGHT + VIEW)), 0.0, 1.0), highlight_sharpness);
	SPECULAR_LIGHT += LIGHT_COLOR * ATTENUATION * highlight * highlight_strength * room_light * step(0.0, dot(NORMAL, LIGHT));
}
