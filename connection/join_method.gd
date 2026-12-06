@abstract
class_name JoinMethod
extends RefCounted

## How a phone joins a table: the QR text the table shows, reading that text or a
## typed code back into a ticket, and connecting with the ticket. The table's
## lobby and the phone's join screen use only this, so they don't change when
## internet play arrives (vetting rule V23).

## The text the table's QR code shows for `ticket`.
@abstract func qr_text_for(ticket: JoinTicket) -> String

## The ticket in a scanned QR text, or null when the text isn't one of ours.
@abstract func ticket_from_qr_text(text: String) -> JoinTicket

## The ticket for a typed code, or null unless it is exactly 4 digits.
@abstract func ticket_from_typed_code(typed: String) -> JoinTicket

## A connection to the table holding `ticket` (see TableFinder.connect_to).
@abstract func connect_to(ticket: JoinTicket) -> PlayerConnection
