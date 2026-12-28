shader_type canvas_item;

uniform bool is_loose = true;
uniform float strength = .7;

const vec3 LOOSE_COLOR = vec3(.8, .05, .06);

vec3 hue2rgb(float h) {
	return clamp(abs(fract(h +vec3(3.,2.,1.)/3.)-.5)*6.-1.,0.,1.);
}

void fragment() {
	vec2 p = SCREEN_UV - vec2(.5);
	float t = TIME * 10.;
	float st = sin(t * .2);
	float stp = st * .5 + .5;
	float d = length(p);
	float r = atan(p.y / p.x);
	if (p.x < 0.) r = r;
	r = mod(r + t * .02, PI * 2.);
	float a = d - stp * .1 - .2;
	if (abs(sin(r*32.)) < .6 + st * .08) a = 0.;
	vec3 base_color = is_loose ? LOOSE_COLOR : hue2rgb(r / PI * 3.);
	COLOR = vec4(base_color, clamp(a * strength, 0., 1.));
}
