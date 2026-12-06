class_name TableAnnouncementLayer
extends TableAnnouncements

## The announcements drawn over the 3D view: a large card at the screen's right
## edge, beside the React Chain, with "Player N plays" and its chain slot, and a
## banner along the top edge, "Player N, check your controller", in that
## player's colour. Both stay off the board, so the play itself stays in view.

const CARD_SHOWN_MILLISECONDS: int = 1400
## The card grows in over this time and fades out over the same at the end.
const CARD_FADE_MILLISECONDS: int = 200
const CARD_SIZE: Vector2 = Vector2(230.0, 321.0)
const CARD_MARGIN: float = 24.0
## One gentle pulse of the banner takes this long.
const PULSE_MILLISECONDS: int = 1600

var _card: TextureRect
var _card_caption: Label
var _card_group: VBoxContainer
var _banner: PanelContainer
var _banner_style: StyleBoxFlat
var _banner_text: Label
var _banner_player: int = NO_BANNER
var _card_milliseconds_left: int = 0
var _pulse_milliseconds: int = 0


func _ready() -> void:
	# Plain-English implementation:
	# 1. Fill the screen, letting clicks through.
	# 2. Build the card picture with its caption below, at the right edge
	#    halfway down, hidden.
	# 3. Build the banner across the top, hidden.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	_card_group = VBoxContainer.new()
	_card_group.set_anchors_and_offsets_preset(Control.PRESET_CENTER_RIGHT)
	_card_group.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_card_group.offset_right = -CARD_MARGIN
	_card_group.grow_vertical = Control.GROW_DIRECTION_BOTH
	_card_group.alignment = BoxContainer.ALIGNMENT_CENTER
	_card_group.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_card_group.visible = false
	add_child(_card_group)
	_card = TextureRect.new()
	_card.custom_minimum_size = CARD_SIZE
	_card.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_card.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_card_group.add_child(_card)
	_card_caption = _label(20)
	_card_caption.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_card_caption.custom_minimum_size.x = CARD_SIZE.x
	_card_caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card_group.add_child(_card_caption)

	_banner = PanelContainer.new()
	_banner.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_banner.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_banner.position.y = 18.0
	_banner_style = StyleBoxFlat.new()
	_banner_style.set_corner_radius_all(14)
	_banner_style.content_margin_left = 28.0
	_banner_style.content_margin_right = 28.0
	_banner_style.content_margin_top = 10.0
	_banner_style.content_margin_bottom = 10.0
	_banner.add_theme_stylebox_override("panel", _banner_style)
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner.visible = false
	add_child(_banner)
	_banner_text = _label(30)
	_banner.add_child(_banner_text)


func show_card_played(face: Texture2D, player: int, slot_number: int) -> int:
	# Plain-English implementation:
	# 1. Show the face large with "Player <player + 1> plays", "chain slot
	#    <slot_number>" for CARD_SHOWN_MILLISECONDS (advance() fades it out).
	#    Return CARD_SHOWN_MILLISECONDS.
	_card.texture = face
	_card_caption.text = "Player %d plays
chain slot %d" % [player + 1, slot_number]
	_card_group.visible = true
	_card_group.modulate.a = 0.0
	_card_milliseconds_left = CARD_SHOWN_MILLISECONDS
	return CARD_SHOWN_MILLISECONDS


func clear_card_played() -> void:
	# Plain-English implementation:
	# 1. Hide the card and stop its time.
	_card_group.visible = false
	_card_milliseconds_left = 0


func show_check_controller(player: int, player_colour: Color) -> void:
	# Plain-English implementation:
	# 1. Set the banner's text to "Player <player + 1>, check your controller"
	#    on that colour, show it, and remember the player; advance() pulses it.
	_banner_text.text = "Player %d, check your controller" % [player + 1]
	_banner_style.bg_color = player_colour.darkened(0.35)
	_banner.visible = true
	_banner_player = player
	_pulse_milliseconds = 0
	# A centre-top preset keeps the old width until the next layout pass.
	_banner.reset_size()
	_banner.position.x = (size.x - _banner.size.x) * 0.5


func clear_check_controller() -> void:
	# Plain-English implementation:
	# 1. Hide the banner and forget the player.
	_banner.visible = false
	_banner_player = NO_BANNER


func banner_player() -> int:
	# Plain-English implementation:
	# 1. Return the remembered player, or NO_BANNER.
	return _banner_player


func advance(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. While a played card is shown, count its time down: fade it in over
	#    the first CARD_FADE_MILLISECONDS and out over the last, then hide it.
	# 2. While the banner shows, pulse its brightness gently.
	if _card_milliseconds_left > 0:
		_card_milliseconds_left -= elapsed_milliseconds
		var shown_for: int = CARD_SHOWN_MILLISECONDS - _card_milliseconds_left
		var fade_in: float = clampf(float(shown_for) / CARD_FADE_MILLISECONDS, 0.0, 1.0)
		var fade_out: float = clampf(float(_card_milliseconds_left) / CARD_FADE_MILLISECONDS, 0.0, 1.0)
		_card_group.modulate.a = min(fade_in, fade_out)
		if _card_milliseconds_left <= 0:
			_card_group.visible = false
	if _banner.visible:
		_pulse_milliseconds = (_pulse_milliseconds + elapsed_milliseconds) % PULSE_MILLISECONDS
		_banner.modulate.a = 0.8 + 0.2 * cos(TAU * _pulse_milliseconds / PULSE_MILLISECONDS)


## The text the screen shows now (caption and banner), for tests to check that
## no option is ever shown.
func text_shown() -> String:
	# Plain-English implementation:
	# 1. Return the visible caption's and banner's text, joined by a new line.
	var lines: PackedStringArray = []
	if _card_group.visible:
		lines.append(_card_caption.text)
	if _banner.visible:
		lines.append(_banner_text.text)
	return "\n".join(lines)


## The card face shown now, or null when none is, for tests.
func card_shown() -> Texture2D:
	# Plain-English implementation:
	# 1. Return the card's texture while the card is visible, otherwise null.
	return _card.texture if _card_group.visible else null


func _label(font_size: int) -> Label:
	# Plain-English implementation:
	# 1. Return a white label with a dark outline, in the given size.
	var label: Label = Label.new()
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.8))
	label.add_theme_constant_override("outline_size", 6)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label
