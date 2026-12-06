@abstract
class_name TableFinder
extends RefCounted

## The phone's side of joining: finds the table holding a join ticket and opens
## a connection to it.

## A connection that opens once the table is found and reached; it ends up
## closed if no table answers for the ticket in time.
@abstract func connect_to(ticket: JoinTicket) -> PlayerConnection
