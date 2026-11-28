shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
// The unexplored park, seen from the planning table: a bank of cloud lying
// over everything nobody has walked yet.
uniform sampler2D seen_tex : filter_linear, repeat_disable;
uniform sampler2D noise_tex : filter_linear_mipmap, repeat_enable;
uniform vec2 map_size = vec2(320.0, 240.0);
varying vec3 wpos;

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 uv = wpos.xz / map_size;
	float n = texture(noise_tex, wpos.xz * 0.02 + vec2(TIME * 0.004, 0.0)).r;
	float n2 = texture(noise_tex, wpos.xz * 0.07 - vec2(0.0, TIME * 0.006)).r;
	float seen = texture(seen_tex, uv).r;
	// ragged edge where the known land ends
	float cover = 1.0 - smoothstep(0.25, 0.75, seen + (n - 0.5) * 0.5 + (n2 - 0.5) * 0.2);
	vec3 col = mix(vec3(0.62, 0.66, 0.72), vec3(0.9, 0.92, 0.95), n * 0.7 + n2 * 0.3);
	ALBEDO = col;
	ALPHA = cover * 0.97;
}
