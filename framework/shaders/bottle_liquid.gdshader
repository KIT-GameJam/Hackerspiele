shader_type spatial;
render_mode cull_back, depth_draw_always;

uniform sampler2D screen_background : hint_screen_texture, repeat_disable, filter_linear;
uniform sampler2D background : hint_default_black, repeat_disable, filter_linear;
uniform mat4 background_view = mat4(1.0);
uniform float background_extent = 0.0;
uniform vec3 liquid_color : source_color = vec3(1.0, 0.7564532, 0.2940325);
uniform float density = 0.95;
uniform float refractive_index : hint_range(1.0, 1.6) = 1.33;
uniform float background_distance = 1.2;
uniform float background_gain = 2.4;
uniform float background_desaturation : hint_range(0.0, 1.0) = 0.8;
uniform float edge_darkening : hint_range(0.0, 1.0) = 0.55;
uniform float glow = 0.12;
uniform float caustic_strength = 1.6;
uniform float caustic_sharpness = 6.0;
uniform float radius = 0.3755;
uniform float bottom_height = -0.363;
uniform float surface_height = 1.0;
uniform float meniscus_height = 0.018;
uniform vec3 glass_color : source_color = vec3(0.8, 0.9, 1.0);
uniform float glass_highlight = 5.0;
uniform float glass_highlight_sharpness = 90.0;
uniform float glass_rim = 0.25;

varying vec3 local_position;
varying vec3 local_normal;
varying vec3 exit_direction;
varying vec3 transmission;
varying vec3 inner_direction;
varying vec3 wall_facing;

float wall_distance(vec3 origin, vec3 direction) {
	float a = max(dot(direction.xz, direction.xz), 0.0001);
	float b = dot(origin.xz, direction.xz);
	float c = dot(origin.xz, origin.xz) - radius * radius;
	return max((sqrt(max(b * b - a * c, 0.0)) - b) / a, 0.0);
}

void vertex() {
	local_position = VERTEX;
	local_normal = NORMAL;
}

void fragment() {
	mat3 local_to_view = mat3(VIEW_MATRIX) * mat3(MODEL_MATRIX);
	vec3 normal = normalize(local_normal);
	vec3 ray = refract(normalize(-VIEW * local_to_view), normal, 1.0 / refractive_index);
	vec3 position = local_position;
	float wall = wall_distance(position, ray);
	float path = wall;
	if (ray.y > 0.0001) {
		float surface = max((surface_height - position.y) / ray.y, 0.0);
		if (surface < wall) {
			position += ray * surface;
			ray.y = -ray.y;
			wall = wall_distance(position, ray);
			path = surface + wall;
		}
	}
	vec3 leaving = ray;
	float glass = 0.0;
	wall_facing = vec3(0.0);
	inner_direction = normalize(local_to_view * ray);
	if (ray.y < -0.0001 && (bottom_height - position.y) / ray.y < wall) {
		float floor_distance = max((bottom_height - position.y) / ray.y, 0.0);
		path -= wall - floor_distance;
		position += ray * floor_distance;
		float ring = length(position.xz) / radius;
		glass = smoothstep(0.7, 0.84, ring) * (1.0 - smoothstep(0.88, 0.98, ring));
	} else {
		position += ray * wall;
		vec3 wall_normal = vec3(position.x, 0.0, position.z) / radius;
		vec3 refracted = refract(ray, -wall_normal, refractive_index);
		leaving = dot(refracted, refracted) > 0.0 ? refracted : ray;
		glass = pow(1.0 - clamp(dot(leaving, wall_normal), 0.0, 1.0), 2.0);
		wall_facing = normalize(local_to_view * -wall_normal);
	}
	exit_direction = normalize(local_to_view * leaving);
	vec3 target = (VIEW_MATRIX * MODEL_MATRIX * vec4(position, 1.0)).xyz + exit_direction * background_distance;
	vec3 behind;
	if (background_extent > 0.0) {
		vec3 captured = (background_view * INV_VIEW_MATRIX * vec4(target, 1.0)).xyz;
		vec2 uv = captured.xy / (max(-captured.z, 0.05) * background_extent) * vec2(0.5, -0.5) + 0.5;
		behind = textureLod(background, clamp(uv, 0.0, 1.0), 0.0).rgb;
	} else {
		target.z = min(target.z, -0.05);
		vec4 clip = PROJECTION_MATRIX * vec4(target, 1.0);
		vec2 uv = clip.xy / clip.w * 0.5 + 0.5;
		behind = textureLod(screen_background, 1.0 - abs(1.0 - mod(uv, 2.0)), 0.0).rgb;
	}

	transmission = pow(liquid_color, vec3(density * path / radius));
	float meniscus = smoothstep(surface_height - meniscus_height, surface_height - meniscus_height * 0.5, local_position.y);

	behind = mix(behind, vec3(dot(behind, vec3(0.35, 0.45, 0.2))), background_desaturation);
	float edge = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 2.0);
	transmission *= 1.0 - edge * edge_darkening;
	vec3 seen = behind * background_gain * transmission;
	seen *= 1.0 + meniscus * 1.5;
	seen += glass_color * transmission * glass * glass_rim;

	ALBEDO = vec3(0.0);
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
	EMISSION = seen + liquid_color * liquid_color * meniscus * 0.12;
}

void light() {
	float strength = dot(LIGHT_COLOR, vec3(0.3, 0.6, 0.1));
	vec3 color = mix(LIGHT_COLOR, vec3(strength), 0.6) * ATTENUATION / PI;
	float through = clamp(dot(exit_direction, LIGHT), 0.0, 1.0);
	float caustic = pow(through, caustic_sharpness) * caustic_strength;
	float inside = (0.5 + 0.5 * dot(exit_direction, LIGHT)) * glow;
	float highlight = pow(clamp(dot(wall_facing, normalize(LIGHT - inner_direction)), 0.0, 1.0), glass_highlight_sharpness);
	SPECULAR_LIGHT += color * transmission * (caustic + inside) + LIGHT_COLOR * ATTENUATION * transmission * highlight * glass_highlight;
}
