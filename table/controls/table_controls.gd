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

const NEW_LOBBY_LABEL: String = "New lobby"
const END_MATCH_LABEL: String = "End the paused match"
const REMOVE_LABEL: String = "Remove player %d"

var _column: VBoxContainer
var _remove_buttons: Array[Button] = []
var _new_lobby_button: Button
var _end_match_button: Button


func _ready() -> void:
	# Plain-English implementation:
	# 1. Fill the screen, letting clicks through to what is underneath.
	# 2. Build a column anchored to the bottom-left corner, growing upwards,
	#    with a "Remove player N" button per seat, "New lobby" and "End the
	#    paused match", each focusable for a remote, each emitting its request
	#    signal when pressed, all hidden until update_for() shows them.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var column: VBoxContainer = VBoxContainer.new()
	column.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
	column.grow_vertical = Control.GROW_DIRECTION_BEGIN
	column.offset_left = 20.0
	column.offset_bottom = -20.0
	column.add_theme_constant_override("separation", 8)
	add_child(column)
	_column = column
	for seat: int in range(MatchCoordinator.SEAT_COUNT):
		var remove_button: Button = _button(REMOVE_LABEL % [seat + 1])
		remove_button.pressed.connect(_request_removal.bind(seat))
		column.add_child(remove_button)
		_remove_buttons.append(remove_button)
	_new_lobby_button = _button(NEW_LOBBY_LABEL)
	_new_lobby_button.pressed.connect(_request_new_lobby)
	column.add_child(_new_lobby_button)
	_end_match_button = _button(END_MATCH_LABEL)
	_end_match_button.pressed.connect(_request_end_of_match)
	column.add_child(_end_match_button)


## Shows only the controls that apply now.
func update_for(summary: LobbySummary) -> void:
	# Plain-English implementation:
	# 1. "Remove player N": in CREATING or LOBBY, for a seated phone that
	#    hasn't chosen an Artist.
	# 2. "New lobby": in CREATING, LOBBY or FINISHED.
	# 3. "End the paused match": only while PAUSED.
	# 4. Nothing while PLAYING, or before the first phone.
	# 5. When the shown controls change, give the first one the focus, so a
	#    keyboard or remote has somewhere to start.
	var shown_before: Array[String] = controls_shown()
	var is_lobby: bool = summary.stage in [MatchCoordinator.Stage.CREATING, MatchCoordinator.Stage.LOBBY]
	for seat: int in range(MatchCoordinator.SEAT_COUNT):
		_remove_buttons[seat].visible = is_lobby and summary.seated_players.has(seat) and not summary.artist_choices.has(seat)
	_new_lobby_button.visible = is_lobby or summary.stage == MatchCoordinator.Stage.FINISHED
	_end_match_button.visible = summary.stage == MatchCoordinator.Stage.PAUSED
	if controls_shown() != shown_before:
		for button: Button in _all_buttons():
			if button.visible:
				button.grab_focus.call_deferred()
				break


## The labels of the controls shown now, for tests.
func controls_shown() -> Array[String]:
	# Plain-English implementation:
	# 1. Return the text of every visible button, in order.
	var shown: Array[String] = []
	for button: Button in _all_buttons():
		if button.visible:
			shown.append(button.text)
	return shown


## Where each shown control is on screen, for tests.
func control_rectangles() -> Array[Rect2]:
	# Plain-English implementation:
	# 1. Return the on-screen rectangle of every visible button, in order.
	var rectangles: Array[Rect2] = []
	for button: Button in _all_buttons():
		if button.visible:
			rectangles.append(button.get_global_rect())
	return rectangles


## Presses a shown control by its label, as a host would; false when no such
## control is shown.
func press(label: String) -> bool:
	# Plain-English implementation:
	# 1. Find the visible button with that text; emit its pressed signal and
	#    return true, or return false.
	for button: Button in _all_buttons():
		if button.visible and button.text == label:
			button.pressed.emit()
			return true
	return false


func _all_buttons() -> Array[Button]:
	# Plain-English implementation:
	# 1. Return the remove buttons, then "New lobby", then "End the paused
	#    match".
	var buttons: Array[Button] = _remove_buttons.duplicate()
	buttons.append(_new_lobby_button)
	buttons.append(_end_match_button)
	return buttons


func _request_removal(seat: int) -> void:
	# Plain-English implementation:
	# 1. Ask for that seat to be freed.
	remove_seat_requested.emit(seat)


func _request_new_lobby() -> void:
	# Plain-English implementation:
	# 1. Ask for a new lobby.
	new_lobby_requested.emit()


func _request_end_of_match() -> void:
	# Plain-English implementation:
	# 1. Ask for the paused match to end.
	end_match_requested.emit()


func _button(label: String) -> Button:
	# Plain-English implementation:
	# 1. Return a hidden, focusable button with the label, large enough to
	#    read from a sofa.
	var button: Button = Button.new()
	button.text = label
	button.focus_mode = Control.FOCUS_ALL
	button.add_theme_font_size_override("font_size", 22)
	button.visible = false
	return button
