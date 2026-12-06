@abstract
class_name PlayerController
extends RefCounted

## Whoever answers the questions for one seat while a match is played: a phone
## (PhonePlayerController, through its PlayerConnection), and later the
## computer opponent. The table shows it what its seat may see after every step
## and takes its answers; it never learns how the answers are made (vetting rule
## V22). Lobby, pause and rejoin are the MatchCoordinator's business, not this.

## Moves the controller along; call once a frame with the milliseconds since
## the last call (a phone reads its connection; a computer would think).
@abstract func poll(elapsed_milliseconds: int) -> void

## Shows this seat its view after a step, and the step's events as this seat may
## see them (each already passed through GameEvent.as_seen_by).
@abstract func show_step(view: GameView, seen_events: Array[GameEvent]) -> void

## The next answer this seat has given, as (choice id, option index) with no
## player: the table adds the seat's player itself. Null when there is none yet.
@abstract func take_answer() -> SeatAnswer

## Whether this seat can answer right now (a phone that dropped or went silent
## can't).
@abstract func is_present() -> bool
