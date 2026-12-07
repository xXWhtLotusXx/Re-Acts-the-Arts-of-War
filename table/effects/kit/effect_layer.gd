@abstract
class_name EffectLayer
extends Node3D

## One layer of a layered visual effect: a shape, a swarm of pieces, a
## ribbon, a flash of light, or a group of them. A layer's look at any moment
## is worked out from the time since its effect started alone, never from
## earlier frames, so the same time always looks the same however the clock
## was stepped.

## Builds the layer's meshes and materials in the palette's colours.
## `variation_seed` differs from play to play (and is the same for the same
## play), so a layer that varies is hand-made differently each time yet
## repeatable.
@abstract func begin(palette: EffectPalette, variation_seed: int) -> void

## Shows the layer as it is `elapsed_milliseconds` after its effect started.
@abstract func show_at(elapsed_milliseconds: int) -> void

## When the layer has finished, in milliseconds after its effect started.
@abstract func end_milliseconds() -> int
