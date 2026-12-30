shader_type spatial;
render_mode unshaded, cull_front;

uniform sampler2D tex : filter_nearest;
uniform vec2 size;

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	ALBEDO = texture(tex, UV.xy * size).rgb;
	// Called for every pixel the material is visible on.
}

//void light() {
//	// Called for every pixel for every light affecting the material.
//	// Uncomment to replace the default light processing function with this one.
//}
