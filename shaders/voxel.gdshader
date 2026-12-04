shader_type spatial;
render_mode cull_disabled;
// Block-world ground. Every face is flat-coloured from its vertex colour and
// broken into small square "pixels" of slightly different brightness, eight
// to a block edge, so it reads as hand-pixelled texture without any images.
uniform sampler2D tile_tex : source_color, filter_nearest, repeat_disable;
uniform vec2 map_size = vec2(640.0, 480.0);
uniform float snowline = 24.0;
uniform float snow_all = 0.0;
uniform float autumn = 0.0;
uniform float px = 32.0; // pixels per world unit (a block is a quarter unit)
varying vec3 wpos;
varying vec3 wnrm;

float hash(vec3 p) {
	p = fract(p * vec3(0.1031, 0.1030, 0.0973));
	p += dot(p, p.yxz + 33.33);
	return fract((p.x + p.y) * p.z);
}

void vertex() {
	wpos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	wnrm = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec3 base = COLOR.rgb;
	bool sheet = COLOR.a > 0.9; // the far-distance sheet has no colours of its own
	if (sheet) {
		base = texture(tile_tex, clamp(wpos.xz / map_size, vec2(0.0), vec2(1.0))).rgb;
	}
	// the palette was mixed for the realistic look: blocks want cleaner, stronger colour
	float luma = dot(base, vec3(0.3, 0.59, 0.11));
	base = clamp(mix(vec3(luma), base, 1.7) * 1.08, vec3(0.0), vec3(1.0));
	// which little square of the face is this?
	vec3 cell = floor((wpos - wnrm * 0.01) * (sheet ? px * 0.25 : px));
	float n = hash(cell);
	float n2 = hash(floor(cell / 4.0) + vec3(7.0));
	vec3 col = base * (0.86 + 0.2 * n) * (0.94 + 0.12 * n2);
	// darker joints between blocks on the sides
	if (!sheet && abs(wnrm.y) < 0.5) {
		float row = fract(wpos.y * 4.0);
		col *= mix(0.78, 1.0, smoothstep(0.0, 0.08, row));
	}
	// snow lies on anything flat and high enough
	float cover = step(snowline + (n2 - 0.5) * 3.0, wpos.y);
	cover = max(cover, snow_all * step(0.3, n * 0.6 + 0.5));
	if (wnrm.y > 0.5 && cover > 0.5 && wpos.y > 0.05) {
		col = vec3(0.9, 0.93, 0.97) * (0.92 + 0.1 * n);
	}
	ALBEDO = col;
	ROUGHNESS = 1.0;
	SPECULAR = 0.0;
}
