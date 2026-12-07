@abstract
class_name LobbyDisplay
extends Control

## The table's lobby screen: the QR code phones scan, then the lobby's name,
## whether it is private, and who is seated with which Artist.

## Shows the lobby as it stands. `qr_text` comes from the JoinMethod; the
## screen draws it and never builds it (vetting rule V23).
@abstract func show_lobby(summary: LobbySummary, qr_text: String) -> void

## Says the table could not open for phones, and why.
@abstract func show_open_failure(reason: String) -> void

## The text the QR code shows now, for tests.
@abstract func qr_text_shown() -> String
