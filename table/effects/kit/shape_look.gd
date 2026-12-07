class_name ShapeLook
extends Resource

## How one stylised shape looks: which shape, its colours by palette role, its
## ragged edge, and whether it is laid on like ink or adds light like glow.
## Every layer of every effect draws through the one shared shape shader with
## a material made from a look.

## Kept in step with the shape kinds in stylised_shape.gdshader.
enum Shape {
	DISC,
	RING,
	STROKE,
	SEAL,
	SCALE,
	DROP,
	SPARK,
	SPLAT,
	## Whatever the palette throws off as pieces (ink drops, scales).
	PALETTE_PIECE,
	## The palette's impact signature (a seal stamp, a splash ring).
	PALETTE_SIGNATURE,
}

enum Blend {
	## The palette's medium: ink for the Calligrapher, glow for the Dancer.
	MEDIUM,
	INK,
	GLOW,
}

const SHADER: Shader = preload("res://table/effects/shaders/stylised_shape.gdshader")
## How much of a glowing shape's light is added rather than laid on. Purely
## added light washes out to white over the pale mats, so most of it is laid
## on and only this share adds; its colours past 1 still bloom.
const GLOW_ADDED_SHARE: float = 0.35

@export var shape: Shape = Shape.DISC
@export var body_role: EffectPalette.Role = EffectPalette.Role.BODY
@export var core_role: EffectPalette.Role = EffectPalette.Role.LIGHT
@export var rim_role: EffectPalette.Role = EffectPalette.Role.IVORY
@export var blend: Blend = Blend.MEDIUM
## How far in from the edge the rim reaches, in shape units (the shape spans
## -1 to 1).
@export var rim_width: float = 0.1
## How much of the shape, from its middle (or a stroke's centre line), shows
## the core colour; 0 shows none.
@export var core_size: float = 0.0
@export var ring_thickness: float = 0.22
@export var ragged_amount: float = 0.14
@export var ragged_scale: float = 5.0
## Multiplies a glowing shape's colours past 1, so the bloom picks them up.
@export var glow_strength: float = 1.8
## How streaky a stroke's dry end is, 0 to 1.
@export var streak_amount: float = 0.0
## The strength of a drop's wet shine, in the core colour; 0 for none.
@export var highlight: float = 0.0
## Drawn as water: crisp outline in the core colour, flowing light and dark
## bands of the body, a foam crest in the rim colour, see-through.
@export var water: bool = false
## How fast a water pattern flows along the shape, in pattern lengths a
## second.
@export var flow_speed: float = 3.0


## A new material drawing this look in the palette's colours.
func make_material(palette: EffectPalette, noise_seed: float) -> ShaderMaterial:
	# Plain-English implementation:
	# 1. Make a material on the shared shader.
	# 2. Give it the shape (the palette's own for the palette shapes), the
	#    colours of the roles, the edge settings and the noise seed.
	# 3. Glow partly adds light (GLOW_ADDED_SHARE) and is drawn brighter;
	#    ink is laid on (glow 0); MEDIUM asks the palette.
	var material: ShaderMaterial = ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("shape_kind", resolved_shape(palette))
	material.set_shader_parameter("body_colour", palette.colour(body_role))
	material.set_shader_parameter("core_colour", palette.colour(core_role))
	material.set_shader_parameter("rim_colour", palette.colour(rim_role))
	material.set_shader_parameter("rim_width", rim_width)
	material.set_shader_parameter("core_size", core_size)
	material.set_shader_parameter("ring_thickness", ring_thickness)
	material.set_shader_parameter("ragged_amount", ragged_amount)
	material.set_shader_parameter("ragged_scale", ragged_scale)
	material.set_shader_parameter("streak_amount", streak_amount)
	material.set_shader_parameter("highlight", highlight)
	material.set_shader_parameter("water", water)
	material.set_shader_parameter("noise_seed", noise_seed)
	var glows: bool = blend == Blend.GLOW or (blend == Blend.MEDIUM and palette.medium == EffectPalette.Medium.GLOW)
	material.set_shader_parameter("glow", GLOW_ADDED_SHARE if glows else 0.0)
	material.set_shader_parameter("glow_strength", glow_strength if glows else 1.0)
	return material


## How far a water pattern has flowed after `elapsed_milliseconds`.
func flow_offset_at(elapsed_milliseconds: int) -> float:
	# Plain-English implementation:
	# 1. The seconds times the flow speed.
	return maxi(elapsed_milliseconds, 0) / 1000.0 * flow_speed


## The shape actually drawn: the palette shapes resolved for this palette.
func resolved_shape(palette: EffectPalette) -> Shape:
	# Plain-English implementation:
	# 1. PALETTE_PIECE and PALETTE_SIGNATURE become the palette's shapes;
	#    every other shape is itself.
	if shape == Shape.PALETTE_PIECE:
		return palette.piece_shape
	if shape == Shape.PALETTE_SIGNATURE:
		return palette.signature_shape
	return shape
