@abstract
class_name TableAnnouncements
extends Control

## What the shared screen says over the 3D table (the user, 2026-12-06):
## every card played, shown big, and a "check your controller" banner while a
## player has a question to answer on their phone. It never shows a question's
## options; those are only on the answering player's phone (vetting rule V22).

const NO_BANNER: int = -1

## Shows a played card big (its face, or the card back when played face down),
## who played it and which chain slot it goes to. Returns the milliseconds it
## stays up before settling into its slot.
@abstract func show_card_played(face: Texture2D, player: int, slot_number: int) -> int

## Takes the played card down at once.
@abstract func clear_card_played() -> void

## Shows "Player N, check your controller" in that player's colour.
@abstract func show_check_controller(player: int, player_colour: Color) -> void

## Clears the banner.
@abstract func clear_check_controller() -> void

## The player the banner names now, or NO_BANNER.
@abstract func banner_player() -> int

## Moves the announcements on by the milliseconds since the last call: a
## played card leaves the screen when its time is up, and the banner pulses.
## Never on Godot's own clock.
@abstract func advance(elapsed_milliseconds: int) -> void
