shader_type spatial;
render_mode cull_disabled;

uniform sampler2D label_texture : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float label_angle = 135.0;
uniform float label_width = 128.0;
uniform float label_center = 0.87;
uniform float label_height = 0.6;
uniform float offset = 0.008;
uniform float self_light : hint_range(0.0, 1.0) = 0.18;
uniform vec3 back_color : source_color = vec3(1.0);
// light shining through the paper
uniform float back_light : hint_range(0.0, 1.0) = 0.85;

varying vec3 local_position;
varying vec3 local_normal;

void vertex() {
	local_position = VERTEX;
	local_normal = NORMAL;
	VERTEX.xz += normalize(NORMAL.xz + vec2(0.00001)) * offset;
}

void fragment() {
	vec2 facing = vec2(sin(radians(label_angle)), cos(radians(label_angle)));
	vec2 side = vec2(facing.y, -facing.x);
	float angle = degrees(atan(dot(local_position.xz, side), dot(local_position.xz, facing)));
	vec2 uv = vec2(angle / label_width, (label_center - local_position.y) / label_height) + 0.5;
	vec4 label = texture(label_texture, uv);
	float inside = step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.0);
	float outer = step(0.0, dot(local_normal.xz, local_position.xz));
	ALBEDO = FRONT_FACING ? label.rgb : back_color;
	EMISSION = ALBEDO * (FRONT_FACING ? self_light : back_light);
	ROUGHNESS = 0.55;
	SPECULAR = 0.3;
	ALPHA = label.a * inside * outer;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
}
