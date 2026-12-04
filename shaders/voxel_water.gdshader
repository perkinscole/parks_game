shader_type spatial;
render_mode cull_disabled, shadows_disabled;
// Block-world water: flat squares of blue that shimmer slowly.
uniform vec3 sky_col : source_color = vec3(0.6, 0.72, 0.85);
varying vec3 wpos;

float hash(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 cell = floor(wpos.xz * 16.0);
	float t = floor(TIME * 1.5);
	float a = hash(vec3(cell, t));
	float b = hash(vec3(cell, t + 1.0));
	float n = mix(a, b, fract(TIME * 1.5));
	float big = hash(vec3(floor(wpos.xz * 4.0), 3.0));
	vec3 col = mix(vec3(0.13, 0.36, 0.62), vec3(0.24, 0.52, 0.8), n * 0.5 + big * 0.5);
	col = mix(col, sky_col, 0.12);
	col += step(0.965, n) * 0.25;
	ALBEDO = col;
	ROUGHNESS = 0.35;
	SPECULAR = 0.5;
	ALPHA = 0.82;
}
