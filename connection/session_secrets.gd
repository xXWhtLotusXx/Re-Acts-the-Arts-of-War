@abstract
class_name SessionSecrets
extends RefCounted

## The random values a table session needs that no one may predict: the join
## ticket, each seat's rejoin token, and the match's seed. Tests pass a fixed
## one, so a networked match can be compared with the same match run directly.

## A new ticket: a 4-digit code and a session token.
@abstract func new_ticket() -> JoinTicket

## A new, unguessable token for one seat, used to rejoin after a drop. Every
## token (seat and session) is lowercase hexadecimal, so it is safe in a QR
## text and a message as it is.
@abstract func new_seat_token() -> String

## The seed for a new match's MatchSetup.
@abstract func new_match_seed() -> int
