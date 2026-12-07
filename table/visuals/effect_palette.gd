class_name EffectPalette
extends Resource

## One Artist's visual effect colours, by the role each plays in an effect
## (docs/vfx/artist_vfx_recipe.md, section 2), and the material they are made
## of. Layers ask for a role, never a colour, so a shared effect (a hit, a
## summon, the Ascend column) takes whichever Artist's palette it is given.

## What the Artist's effects are made of: ink is laid on and darkens the
## table; glow adds light to it.
enum Medium {
	INK,
	GLOW,
}

enum Role {
	## The darkest colour: the Calligrapher's ink, the Dancer's deep water.
	DEEP,
	## The main colour of a shape's body.
	BODY,
	## The palest of the Artist's own colours: paper, foam.
	LIGHT,
	## The impact signature's colour: seal vermilion, crimson.
	SIGNATURE,
	FIRST_ACCENT,
	SECOND_ACCENT,
	THIRD_ACCENT,
	FOURTH_ACCENT,
	## The colours every Artist shares (section 1 of the recipe).
	IVORY,
	GOLD,
	HIT_RED,
}

const IVORY: Color = Color("#FFF6E0")
const GOLD: Color = Color("#FFC94A")
const HIT_RED: Color = Color("#FF3B2F")

@export var medium: Medium = Medium.INK
@export var deep: Color = Color("#140A1E")
@export var body: Color = Color("#8A4FE0")
@export var light: Color = Color("#F4EAD6")
@export var signature: Color = Color("#C8283C")
## The Artist's accent colours, first to fourth.
@export var accents: Array[Color] = []
## The shape of the pieces the Artist's effects throw off (ink drops, scales).
@export var piece_shape: ShapeLook.Shape = ShapeLook.Shape.DROP
## The shape of the Artist's impact signature (a seal stamp, a splash ring).
@export var signature_shape: ShapeLook.Shape = ShapeLook.Shape.SEAL
## The Artist's awakening signature in gold, laid on the board around their
## standee when they Ascend: a scene whose root is an EffectLayer.
@export var ascend_signature: PackedScene


func colour(role: Role) -> Color:
	# Plain-English implementation:
	# 1. Return the colour kept for the role; the shared colours are the same
	#    for every Artist; an accent the Artist lacks falls back to the body.
	match role:
		Role.DEEP:
			return deep
		Role.BODY:
			return body
		Role.LIGHT:
			return light
		Role.SIGNATURE:
			return signature
		Role.FIRST_ACCENT, Role.SECOND_ACCENT, Role.THIRD_ACCENT, Role.FOURTH_ACCENT:
			var accent_index: int = role - Role.FIRST_ACCENT
			return accents[accent_index] if accent_index < accents.size() else body
		Role.IVORY:
			return IVORY
		Role.GOLD:
			return GOLD
	return HIT_RED
