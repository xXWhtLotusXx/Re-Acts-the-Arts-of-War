@abstract
class_name TableFinder
extends RefCounted

## The phone's side of joining: lists the lobbies it can reach, and opens a
## connection to the table holding a ticket.

## Starts (or restarts) looking for lobbies to list.
@abstract func search_for_lobbies() -> void

## Stops looking for lobbies (the phone is joining, or left the join screen).
@abstract func stop_searching() -> void

## Moves the search along; call once a frame with the milliseconds since the
## last call.
@abstract func poll(elapsed_milliseconds: int) -> void

## The lobbies found so far, in the order found; each lobby once.
@abstract func lobbies_found() -> Array[LobbyListing]

## A connection that opens once the table is found and reached; it ends up
## closed if no table answers for the ticket in time.
@abstract func connect_to(ticket: JoinTicket) -> PlayerConnection
