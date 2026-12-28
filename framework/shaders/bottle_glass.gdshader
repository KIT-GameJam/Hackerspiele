shader_type spatial;
render_mode cull_back;

uniform vec3 tint : source_color = vec3(0.55, 0.72, 0.62);
uniform float center_opacity : hint_range(0.0, 1.0) = 0.03;
uniform float edge_opacity : hint_range(0.0, 1.0) = 0.6;
uniform float edge_power = 2.5;
uniform float edge_glow = 1.7;
uniform float highlight_sharpness = 220.0;
uniform float highlight_strength = 80.0;

void fragment() {
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), edge_power);
	ALBEDO = tint;
	METALLIC = 0.0;
	ROUGHNESS = 0.06;
	SPECULAR = 0.6;
	ALPHA = mix(center_opacity, edge_opacity, edge);
}

void light() {
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), edge_power);
	float behind = clamp(dot(-VIEW, LIGHT), 0.0, 1.0);
	float facing = clamp(dot(NORMAL, LIGHT), 0.0, 1.0);
	DIFFUSE_LIGHT += LIGHT_COLOR * ATTENUATION * (facing * 0.25 + edge * edge_glow * (0.15 + behind)) / PI;
	float highlight = pow(clamp(dot(NORMAL, normalize(LIGHT + VIEW)), 0.0, 1.0), highlight_sharpness);
	SPECULAR_LIGHT += LIGHT_COLOR * ATTENUATION * SPECULAR_AMOUNT * highlight * highlight_strength;
}
