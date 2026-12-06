@abstract
class_name JoinMethod
extends RefCounted

## How a phone joins a table: by scanning the QR code the table shows, or by
## picking a lobby from a list. The table's lobby screen and the phone's join
## screen use only this, so they don't change when internet play arrives
## (vetting rule V23).

## The text the table's QR code shows for its session.
@abstract func qr_text_for(ticket: JoinTicket) -> String

## The ticket in a scanned QR text, or null when the text isn't one of ours.
@abstract func ticket_from_qr_text(text: String) -> JoinTicket

## The ticket for a lobby picked from the list.
@abstract func ticket_for(listing: LobbyListing) -> JoinTicket

## Starts (or restarts) looking for lobbies to list.
@abstract func search_for_lobbies() -> void

## Stops looking for lobbies (the phone is joining, or left the join screen).
@abstract func stop_searching() -> void

## Moves the search along; call once a frame with the milliseconds since the
## last call.
@abstract func poll(elapsed_milliseconds: int) -> void

## The lobbies found so far, in the order found; each lobby once.
@abstract func lobbies_found() -> Array[LobbyListing]

## A connection to the table holding `ticket` (see TableFinder.connect_to).
@abstract func connect_to(ticket: JoinTicket) -> PlayerConnection
