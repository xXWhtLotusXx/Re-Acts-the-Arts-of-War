@abstract
class_name TableHost
extends RefCounted

## The table's side of joining: lets phones that know the join ticket find the
## table and open connections to it. It doesn't read messages; the
## MatchCoordinator checks each new connection's JOIN.

## Starts accepting phones for `ticket`. OK, or why it couldn't start.
@abstract func open(ticket: JoinTicket) -> Error

## Moves the host along (answers phones looking for the table, accepts new
## connections); call once a frame with the milliseconds since the last call.
@abstract func poll(elapsed_milliseconds: int) -> void

## The connections opened since the last call.
@abstract func take_new_connections() -> Array[PlayerConnection]

@abstract func close() -> void
