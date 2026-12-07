@abstract
class_name VisualEffectPlayer
extends Node3D

## Plays the visual effects on the table: one Artist-specific effect per card
## effect (ink splashes and brush strokes for the Calligrapher, water ripples,
## Scales and fish for the Dancer), and the general ones every Artist shares
## (vetting rule V24). The presenter never names an effect scene. Each call
## returns how many milliseconds the effect takes.

## Plays the effect of effect box `effect_index` of card `card_id`, at a point
## (its target zone, or its unit), in its own Artist's palette.
@abstract func play_card_effect(card_id: StringName, effect_index: int, point: Vector3) -> int

## Plays a general effect at a point, in the palette of the Artist acting
## (the one hitting, summoning, completing their Masterpiece or Ascending).
@abstract func play_general_effect(kind: GeneralVisualEffect.Kind, point: Vector3, acting_palette: EffectPalette) -> int

## Moves the playing effects on by the milliseconds since the last call, and
## frees each one whose time is up. Effects never run on Godot's own clock.
@abstract func advance(elapsed_milliseconds: int) -> void

## Whether a card effect has its own visual effect (for the V24 coverage test).
@abstract func has_card_effect(card_id: StringName, effect_index: int) -> bool
