class_name StandeePresentation
extends CharacterPresentation

## A unit as an upright standee: its front and back art back to back on a
## translucent base, like the mod's standees and the Deluxe acrylics, moved in
## code: slide, hop for jumps, tilt, hit flash, exhaust lean, Ascend glow
## (vetting rule V24).

const SLIDE_MILLISECONDS: int = 450
const HOP_MILLISECONDS: int = 550
const LEAN_MILLISECONDS: int = 250
const FLASH_MILLISECONDS: int = 300
const APPEAR_MILLISECONDS: int = 400
const VANISH_MILLISECONDS: int = 400
const BLINK_MILLISECONDS: int = 500
## How far an exhausted standee leans back, in degrees.
const EXHAUSTED_LEAN_DEGREES: float = 30.0

var _art: StandeeArt
var _owner_colour: Color
var _front: MeshInstance3D
var _back: MeshInstance3D
var _base: MeshInstance3D
var _token_pieces: Node3D
var _is_exhausted: bool = false
var _is_ascended: bool = false


func _init(art: StandeeArt, owner_colour: Color) -> void:
	# Plain-English implementation:
	# 1. Keep the art and the owner's colour.
	assert(false, "not implemented: step 4.3")


func _ready() -> void:
	# Plain-English implementation:
	# 1. Build the front and back quads, sized to the art's shape and standing
	#    upright facing the camera side, with alpha cut-out.
	# 2. Build a translucent base tinted with the owner's colour under them.
	assert(false, "not implemented: step 4.3")


func stand_at(point: Vector3) -> void:
	# Plain-English implementation:
	# 1. Move there at once.
	assert(false, "not implemented: step 4.3")


func slide_to(point: Vector3) -> int:
	# Plain-English implementation:
	# 1. Start a motion of the position to the point over SLIDE_MILLISECONDS, tilting
	#    slightly into the motion and back. Return SLIDE_MILLISECONDS.
	assert(false, "not implemented: step 4.3")
	return 0


func blink_to(point: Vector3) -> int:
	# Plain-English implementation:
	# 1. Shrink away, move to the point at the halfway mark, and grow back,
	#    over BLINK_MILLISECONDS. Return it.
	assert(false, "not implemented: step 4.3")
	return 0


func hop_to(point: Vector3) -> int:
	# Plain-English implementation:
	# 1. Start a motion along an arc to the point over HOP_MILLISECONDS. Return it.
	assert(false, "not implemented: step 4.3")
	return 0


func show_exhausted(is_exhausted: bool) -> int:
	# Plain-English implementation:
	# 1. Do nothing (return 0) if already so.
	# 2. Start the lean to EXHAUSTED_LEAN_DEGREES back, or upright, over
	#    LEAN_MILLISECONDS; remember it; return LEAN_MILLISECONDS.
	assert(false, "not implemented: step 4.3")
	return 0


func flash_hit() -> int:
	# Plain-English implementation:
	# 1. Flash the art white and back, with a small shake, over
	#    FLASH_MILLISECONDS. Return it.
	assert(false, "not implemented: step 4.3")
	return 0


func show_ascended(is_ascended: bool) -> int:
	# Plain-English implementation:
	# 1. Do nothing (return 0) if already so.
	# 2. Turn a soft glow in the owner's colour on or off around the standee;
	#    remember it; return LEAN_MILLISECONDS.
	assert(false, "not implemented: step 4.3")
	return 0


func appear() -> int:
	# Plain-English implementation:
	# 1. Grow from nothing to full size over APPEAR_MILLISECONDS. Return it.
	assert(false, "not implemented: step 4.3")
	return 0


func vanish() -> int:
	# Plain-English implementation:
	# 1. Shrink and fade to nothing over VANISH_MILLISECONDS. Return it.
	assert(false, "not implemented: step 4.3")
	return 0


func advance(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Move each running motion (position, lean, flash, glow, scale) on by
	#    the elapsed time along its easing curve; drop the finished ones.
	# (Motions are kept as start, end and duration rather than Godot tweens,
	# so only advance() moves them.)
	assert(false, "not implemented: step 4.3")


func show_tokens(tokens: Dictionary[StringName, int]) -> void:
	# Plain-English implementation:
	# 1. Replace the small token pieces ringed around the base with one per
	#    token counted.
	assert(false, "not implemented: step 4.3")


## Whether the standee is leaning as exhausted, for tests.
func is_shown_exhausted() -> bool:
	# Plain-English implementation:
	# 1. Return the remembered exhausted state.
	assert(false, "not implemented: step 4.3")
	return false
