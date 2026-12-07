// A standee's art: cut out along the art's transparent edge, faded towards grey
// while its unit is exhausted, tinted for a hit flash, and outlined with a
// glowing rim light along its silhouette (the Ascended gold rim).
shader_type spatial;

uniform sampler2D art : source_color, filter_linear_mipmap;
// 0 shows the art's own colours, 1 shows it fully grey (exhausted).
uniform float greyness : hint_range(0.0, 1.0) = 0.0;
// Multiplies the colours; white leaves them as they are (a hit flashes red).
uniform vec4 tint : source_color = vec4(1.0);
uniform vec4 rim_colour : source_color = vec4(1.0, 0.79, 0.29, 1.0);
// 0 draws no rim; past 1 the rim glows (and blooms).
uniform float rim_strength = 0.0;
// How far in from the silhouette the rim reaches, in texels of the art.
const float RIM_TEXELS = 10.0;

void fragment() {
	vec4 colour = texture(art, UV);
	float brightness = dot(colour.rgb, vec3(0.299, 0.587, 0.114));
	// Grey, and a little darker, so an exhausted unit reads as resting.
	vec3 grey = vec3(brightness * 0.7);
	ALBEDO = mix(colour.rgb, grey, greyness) * tint.rgb;
	if (rim_strength > 0.0) {
		// The rim is where the art is solid but a step away it is not.
		vec2 step_size = RIM_TEXELS / vec2(textureSize(art, 0));
		float around = min(min(texture(art, UV + vec2(step_size.x, 0.0)).a, texture(art, UV - vec2(step_size.x, 0.0)).a),
				min(texture(art, UV + vec2(0.0, step_size.y)).a, texture(art, UV - vec2(0.0, step_size.y)).a));
		float edge = clamp(colour.a - around, 0.0, 1.0);
		ALBEDO = mix(ALBEDO, rim_colour.rgb, edge * min(rim_strength, 1.0));
		EMISSION = rim_colour.rgb * edge * rim_strength;
	}
	ALPHA = colour.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ROUGHNESS = 0.6;
}
