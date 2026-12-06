class_name TableControls
extends Control

## The host's controls on the table screen (step 4.6), by mouse, keyboard or
## remote: in the lobby, remove a seated player who hasn't chosen an Artist,
## and start a new lobby (new QR code), also after a finished match; while a
## match is paused, end it. The table takes no gameplay input (vetting rule
## V22), so nothing else is here. It only asks: the composition root connects
## these signals to the MatchCoordinator.

signal remove_seat_requested(seat: int)
signal new_lobby_requested
signal end_match_requested

var _remove_buttons: Array[Button] = []
var _new_lobby_button: Button
var _end_match_button: Button


func _ready() -> void:
	# Plain-English implementation:
	# 1. Build a small panel in a corner with a "Remove player N" button per
	#    seat, "New lobby" and "End the paused match", each focusable for a
	#    remote, each emitting its request signal when pressed.
	assert(false, "not implemented: step 4.6")


## Shows only the controls that apply now.
func update_for(summary: LobbySummary) -> void:
	# Plain-English implementation:
	# 1. "Remove player N": in CREATING or LOBBY, for a seated phone that
	#    hasn't chosen an Artist.
	# 2. "New lobby": in CREATING, LOBBY or FINISHED.
	# 3. "End the paused match": only while PAUSED.
	# 4. Nothing while PLAYING, or before the first phone.
	assert(false, "not implemented: step 4.6")


## The labels of the controls shown now, for tests.
func controls_shown() -> Array[String]:
	# Plain-English implementation:
	# 1. Return the text of every visible button, in order.
	assert(false, "not implemented: step 4.6")
	return []


## Presses a shown control by its label, as a host would; false when no such
## control is shown.
func press(label: String) -> bool:
	# Plain-English implementation:
	# 1. Find the visible button with that text; emit its pressed signal and
	#    return true, or return false.
	assert(false, "not implemented: step 4.6")
	return false
