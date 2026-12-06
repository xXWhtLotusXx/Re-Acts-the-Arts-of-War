class_name TableLobbyScreen
extends LobbyDisplay

## The lobby on the TV: the QR code large on the left, and on the right either
## "Scan to create a lobby" (before the first phone), "Creating the lobby…",
## or the lobby's name with a lock when private and a line per seat: "Player 1
## — Calligrapher", "Player 2 — waiting for a phone". Drawn with the Kenyoni
## QR code add-on (MIT, approved 2026-12-06).

var _qr_code: QRCodeRect
var _title: Label
var _seat_lines: VBoxContainer
var _failure: Label
var _qr_text: String = ""


func _ready() -> void:
	# Plain-English implementation:
	# 1. Fill the screen with a dark background.
	# 2. Build the QR code on the left (large, with a quiet zone), and the
	#    title, the seat lines and a hidden failure line on the right.
	assert(false, "not implemented: step 4.1")


func show_lobby(summary: LobbySummary, qr_text: String) -> void:
	# Plain-English implementation:
	# 1. Draw qr_text as the QR code (only when it changed) and remember it.
	# 2. Title by stage: WAITING_FOR_CREATOR -> "Scan to create a lobby";
	#    CREATING -> "Creating the lobby…"; otherwise the lobby's name, with
	#    "🔒 Private" or "Public" below it.
	# 3. One line per seat: "Player N — <Artist name or 'choosing an Artist'>"
	#    when seated, "Player N — waiting for a phone" otherwise.
	# 4. Hide the failure line.
	assert(false, "not implemented: step 4.1")


func show_open_failure(reason: String) -> void:
	# Plain-English implementation:
	# 1. Show "The table couldn't open for phones: <reason>" in the failure line.
	assert(false, "not implemented: step 4.1")


func qr_text_shown() -> String:
	# Plain-English implementation:
	# 1. Return the remembered QR text.
	assert(false, "not implemented: step 4.1")
	return ""


## Every line of text the screen shows now, for tests.
func text_shown() -> String:
	# Plain-English implementation:
	# 1. Return the visible title, seat lines and failure line, joined by new
	#    lines.
	assert(false, "not implemented: step 4.1")
	return ""
