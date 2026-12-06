@abstract
class_name MatchPresenter
extends RefCounted

## Turns what the table may see (its GameView and the events filtered for it)
## into what the shared screen shows, one event at a time. It never reads the
## game state or the rules engine; only the table's view and events (vetting
## rules V22, V24). Time moves only through advance(), so tests can drain it.

## Shows a view at once, with no animation: the match's first view, or the
## position after a rejoin or a reload.
@abstract func show_view(view: GameView) -> void

## Queues events to animate in order; `view_after` is the table's view once
## they have all happened, which the screen settles on when the queue drains.
@abstract func present(events: Array[GameEvent], view_after: GameView) -> void

## Moves the animations on by the milliseconds since the last call.
@abstract func advance(elapsed_milliseconds: int) -> void

## Whether every queued event has been shown and the screen matches the last
## view given.
@abstract func is_idle() -> bool
