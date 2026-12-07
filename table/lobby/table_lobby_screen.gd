class_name TableLobbyScreen
extends LobbyDisplay

## The lobby on the TV: the QR code large on the left, and on the right either
## "Scan to create a lobby" (before the first phone), "Creating the lobby…",
## or the lobby's name with "Private" or "Public" and a line per seat: "Player
## 1 — Calligrapher", "Player 2 — waiting for a phone". Drawn with the Kenyoni
## QR code add-on (MIT, approved 2026-12-06).

const BACKGROUND_COLOUR: Color = Color(0.07, 0.07, 0.1)
const TITLE_FONT_SIZE: int = 44
const LINE_FONT_SIZE: int = 28

## Artist id -> the name the lobby shows.
var _artist_names: Dictionary[StringName, String] = {}
var _qr_code: QRCodeRect
var _title: Label
var _visibility_line: Label
var _seat_lines: VBoxContainer
var _failure: Label
var _qr_text: String = ""
## Once the table couldn't open, the failure stays on screen: the lobby is
## redrawn every frame, and the host must see why phones can't join.
var _has_open_failure: bool = false


## `artist_names` maps each Artist id to the name the lobby shows.
func _init(artist_names: Dictionary[StringName, String]) -> void:
	# Plain-English implementation:
	# 1. Keep a copy of the Artists' names.
	_artist_names = artist_names.duplicate()


func _ready() -> void:
	# Plain-English implementation:
	# 1. Fill the screen with a dark background.
	# 2. Build the QR code on the left (large, with a quiet zone), and the
	#    title, the visibility line, the seat lines and a hidden failure line on
	#    the right.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background: ColorRect = ColorRect.new()
	background.color = BACKGROUND_COLOUR
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(background)

	var columns: HBoxContainer = HBoxContainer.new()
	columns.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	columns.alignment = BoxContainer.ALIGNMENT_CENTER
	columns.add_theme_constant_override("separation", 56)
	add_child(columns)

	_qr_code = QRCodeRect.new()
	_qr_code.mode = QRCodeRect.QRCode.Mode.BYTE
	_qr_code.error_correction = QRCodeRect.QRCode.ErrorCorrection.MEDIUM
	_qr_code.quiet_zone_size = 4
	_qr_code.custom_minimum_size = Vector2(440, 440)
	_qr_code.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_qr_code.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_qr_code.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_qr_code.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	columns.add_child(_qr_code)

	var text_column: VBoxContainer = VBoxContainer.new()
	text_column.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	text_column.add_theme_constant_override("separation", 24)
	columns.add_child(text_column)
	_title = _new_label(TITLE_FONT_SIZE)
	text_column.add_child(_title)
	_visibility_line = _new_label(LINE_FONT_SIZE)
	text_column.add_child(_visibility_line)
	_seat_lines = VBoxContainer.new()
	text_column.add_child(_seat_lines)
	for seat: int in range(MatchCoordinator.SEAT_COUNT):
		_seat_lines.add_child(_new_label(LINE_FONT_SIZE))
	_failure = _new_label(LINE_FONT_SIZE)
	_failure.add_theme_color_override("font_color", Color(1.0, 0.45, 0.4))
	_failure.visible = false
	text_column.add_child(_failure)


func show_lobby(summary: LobbySummary, qr_text: String) -> void:
	# Plain-English implementation:
	# 1. Draw qr_text as the QR code (only when it changed) and remember it.
	# 2. Title by stage: WAITING_FOR_CREATOR -> "Scan to create a lobby";
	#    CREATING -> "Creating the lobby…"; otherwise the lobby's name, with
	#    "Private" or "Public" below it.
	# 3. One line per seat: "Player N — <Artist name or 'choosing an Artist'>"
	#    when seated, "Player N — waiting for a phone" otherwise.
	# 4. Hide the failure line, unless the table couldn't open.
	if qr_text != _qr_text:
		_qr_text = qr_text
		_qr_code.data = qr_text.to_utf8_buffer()
		# The add-on (2.0.0) returns from set_data before redrawing when given
		# bytes, leaving the previous, empty code on screen.
		_qr_code.update()

	_visibility_line.visible = false
	match summary.stage:
		MatchCoordinator.Stage.WAITING_FOR_CREATOR:
			_title.text = "Scan to create a lobby"
		MatchCoordinator.Stage.CREATING:
			_title.text = "Creating the lobby…"
		_:
			_title.text = summary.lobby_name
			_visibility_line.visible = true
			_visibility_line.text = "Private" if summary.visibility == LobbyListing.Visibility.PRIVATE else "Public"

	for seat: int in range(MatchCoordinator.SEAT_COUNT):
		var line: Label = _seat_lines.get_child(seat) as Label
		var status: String = "waiting for a phone"
		if summary.seated_players.has(seat):
			status = "choosing an Artist"
			if summary.artist_choices.has(seat):
				status = _artist_names.get(summary.artist_choices[seat], String(summary.artist_choices[seat]))
		line.text = "Player %d — %s" % [seat + 1, status]
	_failure.visible = _has_open_failure


func show_open_failure(reason: String) -> void:
	# Plain-English implementation:
	# 1. Show "The table couldn't open for phones: <reason>" in the failure line.
	_failure.text = "The table couldn't open for phones: %s" % reason
	_failure.visible = true
	_has_open_failure = true


func qr_text_shown() -> String:
	# Plain-English implementation:
	# 1. Return the remembered QR text.
	return _qr_text


## The QR code's size as drawn, in modules across (21 for version 1, 4 more
## per version), for tests to check the drawing holds the whole text.
func qr_modules_across() -> int:
	# Plain-English implementation:
	# 1. Return the drawn texture's width less the quiet zone on both sides,
	#    or 0 before anything is drawn.
	if _qr_code.texture == null:
		return 0
	return int(_qr_code.texture.get_width() / max(_qr_code.module_size, 1)) - 2 * _qr_code.quiet_zone_size


## Every line of text the screen shows now, for tests.
func text_shown() -> String:
	# Plain-English implementation:
	# 1. Return the visible title, visibility line, seat lines and failure
	#    line, joined by new lines.
	var lines: PackedStringArray = [_title.text]
	if _visibility_line.visible:
		lines.append(_visibility_line.text)
	for line: Node in _seat_lines.get_children():
		lines.append((line as Label).text)
	if _failure.visible:
		lines.append(_failure.text)
	return "\n".join(lines)


func _new_label(font_size: int) -> Label:
	# Plain-English implementation:
	# 1. Return a white label in the given font size.
	var label: Label = Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color.WHITE)
	return label
