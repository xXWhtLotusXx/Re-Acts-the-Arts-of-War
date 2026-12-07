// A koi seen from above, drawn on the strip KoiLayer bends along its swim path
// each step. Vertex colour red marks the body strip (1) or a pectoral fin (0).
// On the body, U runs from the tail fin's tip (0) to the nose (1) and V
// across; on a fin, U runs from its root to its tip. Nothing reads TIME: the
// layer's clock sets every uniform.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled;

uniform vec4 koi_colour : source_color = vec4(1.0, 0.7, 0.2, 1.0);
// The pale belly-side colour the back fades into towards the flanks.
uniform vec4 belly_colour : source_color = vec4(1.0);
uniform vec4 rim_colour : source_color = vec4(1.0);
// The patches on the back, like a real koi's markings.
uniform vec4 spot_colour : source_color = vec4(1.0);
// The glowing beads along the fins, as on the Dancer's cards.
uniform vec4 bead_colour : source_color = vec4(0.25, 0.88, 0.94, 1.0);
// How much of the body strip, from the tail end, is tail fin.
uniform float tail_share = 0.32;
uniform float erosion : hint_range(0.0, 1.0) = 0.0;
uniform float opacity : hint_range(0.0, 1.0) = 1.0;
uniform float boil_frame = 0.0;
uniform float noise_seed = 0.0;
// How far the fins' pattern has flowed back, from the layer's clock.
uniform float flow_offset = 0.0;
uniform float glow = 0.35;
uniform float glow_strength = 1.5;

float hash(vec2 point) {
	point = fract(point * vec2(123.34, 456.21));
	point += dot(point, point + 45.32);
	return fract(point.x * point.y);
}

float value_noise(vec2 point) {
	vec2 cell = floor(point);
	vec2 within = fract(point);
	vec2 smoothed = within * within * (3.0 - 2.0 * within);
	return mix(mix(hash(cell), hash(cell + vec2(1.0, 0.0)), smoothed.x),
			mix(hash(cell + vec2(0.0, 1.0)), hash(cell + vec2(1.0, 1.0)), smoothed.x), smoothed.y);
}

void fragment() {
	float across = abs(UV.y * 2.0 - 1.0);
	vec2 boil = vec2(boil_frame * 3.7, boil_frame * 1.9);
	vec3 colour;
	float alpha;
	float bright = 0.0;
	if (COLOR.r > 0.5 && UV.x >= tail_share) {
		// The body: back colour down the middle, pale towards the flanks,
		// a bright rim, markings, and two dark eyes near the nose.
		float edge = 0.94 + 0.04 * (value_noise(vec2(UV.x * 30.0, UV.y * 2.0) + boil) - 0.5);
		alpha = 1.0 - smoothstep(edge - 0.06, edge, across);
		colour = mix(koi_colour.rgb, belly_colour.rgb, smoothstep(0.35, 0.95, across) * 0.75);
		float marking = value_noise(vec2(UV.x * 6.0, UV.y * 2.5) + noise_seed);
		colour = mix(colour, spot_colour.rgb, smoothstep(0.6, 0.66, marking) * (1.0 - smoothstep(0.75, 0.9, across)) * step(UV.x, 0.86));
		colour = mix(colour, rim_colour.rgb, smoothstep(0.76, 0.86, across));
		vec2 eye = vec2((UV.x - 0.9) * 4.0, across - 0.5);
		colour = mix(colour, vec3(0.03, 0.03, 0.06), 1.0 - smoothstep(0.07, 0.1, length(eye)));
		bright = smoothstep(0.78, 0.9, across) * 0.6;
	} else {
		// A fin (the forked tail, or a pectoral fin): see-through, soft and
		// flowing at its edge, with rays and glowing beads running along it.
		float along = COLOR.r > 0.5 ? 1.0 - UV.x / tail_share : UV.x;
		float flowing = value_noise(vec2(along * 9.0 - flow_offset, UV.y * 3.0 + noise_seed) + boil);
		float outer = 1.0 - smoothstep(0.82 - 0.18 * flowing, 1.0 - 0.1 * flowing, across);
		// The fork: the tail's middle is cut away towards its tip.
		float fork = COLOR.r > 0.5 ? smoothstep(along * 0.75 - 0.08, along * 0.75 + 0.02, across) : 1.0;
		alpha = outer * fork * mix(0.75, 0.4, along);
		float ray = smoothstep(0.6, 0.9, value_noise(vec2(UV.y * 16.0, along * 1.5 + noise_seed)));
		colour = mix(koi_colour.rgb, rim_colour.rgb, 0.25 + 0.45 * ray + 0.3 * along);
		float bead = (1.0 - smoothstep(0.03, 0.08, abs(across - 0.62))) * step(0.5, fract(along * 9.0 - flow_offset * 0.5));
		colour = mix(colour, bead_colour.rgb, bead);
		alpha = max(alpha, bead * outer * fork);
		bright = bead + 0.3 * along;
	}
	float survival = value_noise(UV * 7.0 + noise_seed) * 0.5 + 0.5 * (1.0 - across);
	alpha *= smoothstep(erosion * 1.05 - 0.03, erosion * 1.05 + 0.03, survival) * opacity;
	ALBEDO = colour * mix(1.0, glow_strength, bright) * alpha;
	ALPHA = alpha * (1.0 - glow * bright);
}
