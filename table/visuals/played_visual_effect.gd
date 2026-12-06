@abstract
class_name PlayedVisualEffect
extends Node3D

## The root of every visual effect scene (particles, shaders, decals). The
## effect player places it, starts it, steps it with advance() (particles
## through their own process, stepped by hand), and frees it when it has
## finished.

## Starts the effect at the node's position for `owner_player` (whose colour
## or side it may use). Returns how many milliseconds it takes.
@abstract func start(owner_player: int) -> int

## Moves the effect on by the milliseconds since the last call.
@abstract func advance(elapsed_milliseconds: int) -> void
