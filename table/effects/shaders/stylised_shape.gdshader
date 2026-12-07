// Every effect shape on the table: discs, rings, brush strokes, seal stamps,
// fish scales, ink drops, sparks and splats, with a ragged hand-drawn edge that
// changes on twos (boil_frame steps 12 times a second, set from GDScript) and
// erodes away from that edge. Nothing here reads TIME: the effect's own clock
// drives every uniform, so recordings and tests are exact.
//
// Premultiplied alpha lets one shader both lay ink on (glow 0: alpha over the
// table) and add light (glow 1: alpha 0, so the colour is purely added), or
// anything between.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, blend_premul_alpha, fog_disabled;

// Kept in step with ShapeLook.Shape.
const int DISC = 0;
const int RING = 1;
const int STROKE = 2;
const int SEAL = 3;
const int SCALE = 4;
const int DROP = 5;
const int SPARK = 6;
const int SPLAT = 7;

uniform int shape_kind = 0;
uniform vec4 body_colour : source_color = vec4(1.0);
uniform vec4 core_colour : source_color = vec4(1.0);
uniform vec4 rim_colour : source_color = vec4(1.0);
uniform float rim_width = 0.1;
uniform float core_size = 0.0;
uniform float ring_thickness = 0.22;
uniform float ragged_amount = 0.14;
uniform float ragged_scale = 5.0;
uniform float erosion : hint_range(0.0, 1.0) = 0.0;
uniform float opacity : hint_range(0.0, 1.0) = 1.0;
uniform float glow : hint_range(0.0, 1.0) = 0.0;
uniform float glow_strength = 1.0;
uniform float boil_frame = 0.0;
uniform float noise_seed = 0.0;
uniform float streak_amount = 0.0;
// Water drawn like a moving woodblock print: a crisp dark outline (core
// colour), layered light and dark bands of the body colour flowing along the
// shape, a white foam crest (rim colour) breaking into claw-like curls, thin
// light streaks and glints sliding along, and a see-through body.
uniform bool water = false;
// How far the water's pattern has flowed along the shape, set from the
// effect's clock (never TIME).
uniform float flow_offset = 0.0;
// A glossy highlight's strength (an ink drop's wet shine), 0 for none.
uniform float highlight = 0.0;
// A swarm's pieces carry their own erosion (x), noise seed (y), and whether
// they have landed (z: a landed drop is drawn as a flat splat).
uniform bool use_instance_custom = false;

varying vec4 piece_data;

void vertex() {
	piece_data = use_instance_custom ? INSTANCE_CUSTOM : vec4(0.0);
}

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

float layered_noise(vec2 point) {
	return 0.6 * value_noise(point) + 0.3 * value_noise(point * 2.1 + 7.3) + 0.1 * value_noise(point * 4.3 + 1.7);
}

float rounded_box(vec2 point, vec2 half_size, float radius) {
	vec2 outside = abs(point) - half_size + radius;
	return length(max(outside, 0.0)) + min(max(outside.x, outside.y), 0.0) - radius;
}

float smooth_union(float first, float second, float softness) {
	float blend = clamp(0.5 + 0.5 * (second - first) / softness, 0.0, 1.0);
	return mix(second, first, blend) - softness * blend * (1.0 - blend);
}

float segment(vec2 point, vec2 from, vec2 to, float half_width) {
	vec2 along = to - from;
	float fraction = clamp(dot(point - from, along) / dot(along, along), 0.0, 1.0);
	return length(point - from - along * fraction) - half_width;
}

// The seal's carved glyph: a frame and a few bold strokes, cut in rim colour.
float seal_glyph(vec2 point) {
	float frame = abs(rounded_box(point, vec2(0.5), 0.06)) - 0.045;
	float glyph = segment(point, vec2(-0.3, 0.22), vec2(0.3, 0.22), 0.06);
	glyph = min(glyph, segment(point, vec2(0.0, 0.36), vec2(0.0, -0.36), 0.06));
	glyph = min(glyph, segment(point, vec2(-0.28, -0.05), vec2(-0.12, -0.32), 0.055));
	glyph = min(glyph, segment(point, vec2(0.28, -0.05), vec2(0.12, -0.32), 0.055));
	return min(frame, glyph);
}

// Signed distance to the shape (negative inside), in units where the quad
// spans -1 to 1; `depth` is how far in from the edge to the shape's middle.
float shape_distance(int kind, vec2 point, vec2 uv, float seed, out float depth) {
	depth = 0.8;
	if (kind == DISC) {
		return length(point) - 0.8;
	}
	if (kind == RING) {
		float half_thickness = ring_thickness * 0.5;
		depth = half_thickness;
		return abs(length(point) - (0.86 - half_thickness)) - half_thickness;
	}
	if (kind == STROKE) {
		depth = 0.85;
		return abs(uv.y * 2.0 - 1.0) - 0.85;
	}
	if (kind == SEAL) {
		depth = 0.7;
		return rounded_box(point, vec2(0.7), 0.12);
	}
	if (kind == SCALE) {
		float outer = length(point - vec2(0.0, 0.1)) - 0.72;
		float bite = length(point - vec2(0.0, 0.95)) - 0.62;
		depth = 0.35;
		return max(outer, -bite);
	}
	if (kind == DROP) {
		// A liquid drop: a round body leading (up the quad) with a soft,
		// rounded tail trailing behind it, never a point.
		float body = length(point - vec2(0.0, 0.22)) - 0.52;
		float tail = length(point - vec2(0.0, -0.58)) - 0.16;
		depth = 0.5;
		return smooth_union(body, tail, 0.45);
	}
	if (kind == SPARK) {
		vec2 folded = abs(point);
		depth = 0.3;
		return (sqrt(folded.x) + sqrt(folded.y) - 0.92) * 0.6;
	}
	// SPLAT: a lobed blot with a few satellite drops.
	float angle = atan(point.y, point.x);
	float lobes = value_noise(vec2(angle * 1.7 + seed * 13.0, seed * 3.1));
	float blot = length(point) - (0.4 + 0.3 * lobes);
	for (int drop = 0; drop < 5; drop++) {
		float drop_angle = hash(vec2(float(drop), seed)) * 6.2832;
		float drop_reach = 0.66 + 0.2 * hash(vec2(seed, float(drop) + 3.0));
		vec2 centre = vec2(cos(drop_angle), sin(drop_angle)) * drop_reach;
		blot = min(blot, length(point - centre) - (0.05 + 0.05 * hash(vec2(float(drop) + 9.0, seed))));
	}
	depth = 0.55;
	return blot;
}

void fragment() {
	float seed = noise_seed + piece_data.y;
	vec2 point = UV * 2.0 - 1.0;
	// A quad's V runs downwards; flip it so shapes point up the quad.
	point.y = -point.y;
	float depth;
	int kind = use_instance_custom && piece_data.z > 0.5 ? SPLAT : shape_kind;
	float distance = shape_distance(kind, point, UV, seed, depth);

	vec2 noise_point = (kind == STROKE ? vec2(UV.x * 6.0, UV.y) : point) * ragged_scale;
	vec2 boil_offset = vec2(boil_frame * 17.13, boil_frame * 9.71) + seed * 31.0;
	distance += (layered_noise(noise_point + boil_offset) - 0.5) * ragged_amount;

	// A brush stroke runs dry towards its end as the ink runs out: thin
	// parallel streaks of bristle open up with paper between them, more and
	// wider towards the very end, so it feathers out instead of tapering to
	// a point.
	if (kind == STROKE && streak_amount > 0.0) {
		float dryness = smoothstep(0.55, 1.0, UV.x) * streak_amount;
		float bristle = value_noise(vec2(UV.y * 22.0 + seed * 5.0, UV.x * 0.8));
		float feathering = 0.25 + 0.75 * smoothstep(0.8, 1.0, UV.x);
		distance = max(distance, (dryness * feathering * 1.3 - bristle) * 0.5);
	}

	float edge_softness = max(fwidth(distance), 0.002);
	float coverage = 1.0 - smoothstep(-edge_softness, edge_softness, distance);

	// Erosion eats in from the ragged edge: the deeper inside, the longer a
	// part survives; the eaten front burns in the rim colour.
	float erosion_total = clamp(erosion + piece_data.x, 0.0, 1.0);
	float inside = clamp(-distance / max(depth, 0.001), 0.0, 1.0);
	float survival = inside * 0.85 + layered_noise(noise_point * 0.8 + seed * 7.0) * 0.55;
	float threshold = erosion_total * 1.45;
	coverage *= smoothstep(threshold - 0.02, threshold + 0.02, survival);
	float eroding_rim = erosion_total > 0.0 ? 1.0 - smoothstep(threshold, threshold + 0.09, survival) : 0.0;

	vec3 colour = body_colour.rgb * COLOR.rgb;
	if (core_size > 0.0) {
		colour = mix(colour, core_colour.rgb, smoothstep(1.0 - core_size, 1.0, inside));
	}
	if (water) {
		// Across: 0 on the shape's middle line, 1 at its edge. Flow: along the
		// direction the water runs. The crest side carries the foam.
		float across;
		float flow;
		bool crest_side;
		if (kind == STROKE) {
			across = abs(UV.y * 2.0 - 1.0);
			flow = UV.x * 9.0;
			crest_side = UV.y < 0.5;
		} else if (kind == RING) {
			float half_thickness = ring_thickness * 0.5;
			float middle = 0.86 - half_thickness;
			across = clamp(abs(length(point) - middle) / half_thickness, 0.0, 1.0);
			flow = atan(point.y, point.x) * 3.0;
			crest_side = length(point) > middle;
		} else {
			across = 1.0 - inside;
			flow = point.y * 3.0 + point.x;
			crest_side = point.x + point.y > 0.0;
		}
		float moving = flow - flow_offset;
		float band = 0.42 + 0.16 * sin(moving * 1.7 + seed);
		vec3 water_body = mix(body_colour.rgb * COLOR.rgb, core_colour.rgb, 0.22);
		vec3 dark_band = mix(body_colour.rgb, core_colour.rgb, 0.62);
		colour = mix(water_body, dark_band, smoothstep(band - 0.03, band + 0.03, across) * (crest_side ? 0.0 : 1.0));
		float claw = pow(fract(moving * 0.9 + seed), 3.0) * 0.3;
		float foam_edge = 0.66 - 0.12 * value_noise(vec2(moving * 2.2, seed)) - claw;
		float foam = crest_side ? smoothstep(foam_edge - 0.03, foam_edge + 0.03, across) : 0.0;
		float streak_line = smoothstep(0.78, 0.84, value_noise(vec2(moving * 1.3, across * 7.0 + seed))) * (1.0 - foam);
		float glint = step(0.975, hash(floor(vec2(moving * 5.0, across * 8.0 + seed))));
		colour = mix(colour, rim_colour.rgb, max(max(foam, streak_line * 0.8), glint));
		float outline = smoothstep(0.8, 0.85, across) * (1.0 - foam * 0.5);
		colour = mix(colour, core_colour.rgb, outline);
		coverage *= mix(0.72, 1.0, max(max(foam, outline), glint));
	}
	if (highlight > 0.0 && kind == DROP) {
		float shine = 1.0 - smoothstep(0.08, 0.16, length(point - vec2(-0.16, 0.38)));
		colour = mix(colour, core_colour.rgb, shine * highlight);
	}
	if (kind == SEAL) {
		colour = mix(colour, rim_colour.rgb, 1.0 - smoothstep(-0.01, 0.01, seal_glyph(point)));
	}
	float rim = water ? 0.0 : 1.0 - smoothstep(rim_width - edge_softness, rim_width + edge_softness, -distance);
	colour = mix(colour, rim_colour.rgb, max(rim, eroding_rim));

	float alpha = coverage * opacity * body_colour.a * COLOR.a;
	ALBEDO = colour * (glow > 0.0 ? glow_strength : 1.0) * alpha;
	ALPHA = alpha * (1.0 - glow);
}
