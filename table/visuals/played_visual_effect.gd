@abstract
class_name PlayedVisualEffect
extends Node3D

## The root of every visual effect scene. The effect player places it, starts
## it in an Artist's palette, steps it with advance() and frees it when it has
## finished. Nothing in it moves on Godot's own clock.

## Starts the effect at the node's position in the palette's colours (the
## card's Artist's for a card effect, the acting Artist's for a shared one).
## `variation_seed` makes this play look hand-made differently from the
## last, repeatably. Returns how many milliseconds it takes.
@abstract func start(palette: EffectPalette, variation_seed: int) -> int

## Moves the effect on by the milliseconds since the last call.
@abstract func advance(elapsed_milliseconds: int) -> void
