@abstract
class_name CharacterPresentation
extends Node3D

## One unit on the table (an Artist or a Summon), however it is drawn: a
## standee now (StandeePresentation), an animated model later (vetting rule
## V24). The presenter reaches characters only through this interface. Each
## motion returns how many milliseconds it takes, so the presenter knows when
## to show the next event. Motions move only through advance(), never on
## Godot's own clock, so a test or a recording steps them exactly.

## Stands the unit at a point at once, with no motion.
@abstract func stand_at(point: Vector3) -> void

## Slides along the board to a point (a move or a swap).
@abstract func slide_to(point: Vector3) -> int

## Hops over the units in between to a point (a jump).
@abstract func hop_to(point: Vector3) -> int

## Vanishes and reappears at a point (a teleport: the event says
## "teleported").
@abstract func blink_to(point: Vector3) -> int

## Leans over when exhausted, straightens when refreshed.
@abstract func show_exhausted(is_exhausted: bool) -> int

## Flashes as a hit lands.
@abstract func flash_hit() -> int

## Glows while its Artist is Ascended.
@abstract func show_ascended(is_ascended: bool) -> int

## Appears where it was summoned.
@abstract func appear() -> int

## Vanishes when removed from the board; the presenter frees it afterwards.
@abstract func vanish() -> int

## The tokens attached to the unit (Ink), shown on it.
@abstract func show_tokens(tokens: Dictionary[StringName, int]) -> void

## Moves the motions on by the milliseconds since the last call.
@abstract func advance(elapsed_milliseconds: int) -> void
