// A standee's art: cut out along the art's transparent edge, faded towards grey
// while its unit is exhausted, and tinted for a hit flash.
shader_type spatial;

uniform sampler2D art : source_color, filter_linear_mipmap;
// 0 shows the art's own colours, 1 shows it fully grey (exhausted).
uniform float greyness : hint_range(0.0, 1.0) = 0.0;
// Multiplies the colours; white leaves them as they are (a hit flashes red).
uniform vec4 tint : source_color = vec4(1.0);

void fragment() {
	vec4 colour = texture(art, UV);
	float brightness = dot(colour.rgb, vec3(0.299, 0.587, 0.114));
	// Grey, and a little darker, so an exhausted unit reads as resting.
	vec3 grey = vec3(brightness * 0.7);
	ALBEDO = mix(colour.rgb, grey, greyness) * tint.rgb;
	ALPHA = colour.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ROUGHNESS = 0.6;
}
