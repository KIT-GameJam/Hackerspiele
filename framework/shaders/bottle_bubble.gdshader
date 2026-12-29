shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, shadows_disabled, skip_vertex_transform;

uniform vec3 color : source_color = vec3(1.0, 0.86, 0.55);
uniform float opacity : hint_range(0.0, 1.0) = 0.8;
uniform float shell_radius = 0.206;
uniform vec3 bottle_position = vec3(0.0);
uniform float wobble = 0.004;

void vertex() {
	float size = length(MODEL_MATRIX[0].xyz);
	vec3 center = (MODELVIEW_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float phase = float(INSTANCE_ID) * 2.4;
	center.x += sin(TIME * 2.5 + phase) * wobble;
	VERTEX = center + vec3(VERTEX.xy * size, 0.0);
	NORMAL = vec3(0.0, 0.0, 1.0);
	vec4 clip = PROJECTION_MATRIX * vec4(VERTEX, 1.0);
	vec3 origin = CAMERA_POSITION_WORLD - bottle_position;
	vec3 ray = MODEL_MATRIX[3].xyz - CAMERA_POSITION_WORLD;
	float a = dot(ray.xz, ray.xz);
	float b = dot(origin.xz, ray.xz);
	float c = dot(origin.xz, origin.xz) - shell_radius * shell_radius;
	float reach = (-b - sqrt(max(b * b - a * c, 0.0))) / a;
	vec4 biased = PROJECTION_MATRIX * VIEW_MATRIX * vec4(CAMERA_POSITION_WORLD + ray * reach, 1.0);
	POSITION = vec4(clip.xy, biased.z / biased.w * clip.w, clip.w);
}

void fragment() {
	vec2 point = UV * 2.0 - 1.0;
	float distance_to_center = length(point);
	float disc = 1.0 - smoothstep(0.85, 1.0, distance_to_center);
	float rim = smoothstep(0.45, 0.85, distance_to_center);
	float glint = 1.0 - smoothstep(0.1, 0.35, length(point - vec2(-0.3, -0.35)));
	ALBEDO = color;
	ALPHA = disc * clamp(0.12 + rim * 0.75 + glint, 0.0, 1.0) * opacity;
}