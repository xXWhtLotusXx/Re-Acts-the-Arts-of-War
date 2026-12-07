@abstract
class_name TableHost
extends RefCounted

## The table's side of joining: lets phones find the table (by its QR code's
## session token, or in their lobby list) and open connections to it. It doesn't
## read messages; the MatchCoordinator checks each new connection's JOIN.

## Starts accepting phones for the session `ticket`. OK, or why it couldn't
## start.
@abstract func open(ticket: JoinTicket) -> Error

## Answers phones for a new session from now on, without closing the open
## connections or the listening socket (the coordinator closes the old
## phones itself): the table's "New lobby" control (step 4.6).
@abstract func change_ticket(ticket: JoinTicket) -> void

## What phones' lobby lists show for this table from now on (the coordinator
## updates it as the lobby is created and seats fill).
@abstract func advertise(listing: LobbyListing) -> void

## Moves the host along (answers phones looking for tables, accepts new
## connections); call once a frame with the milliseconds since the last call.
@abstract func poll(elapsed_milliseconds: int) -> void

## The connections opened since the last call.
@abstract func take_new_connections() -> Array[PlayerConnection]

@abstract func close() -> void
