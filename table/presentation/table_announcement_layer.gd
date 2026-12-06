class_name TableAnnouncementLayer
extends TableAnnouncements

## The announcements drawn over the 3D view: a large card in the middle of the
## screen with "Player N plays" and its chain slot, and a banner along the top
## edge, "Player N, check your controller", in that player's colour.

const CARD_SHOWN_MILLISECONDS: int = 1400

var _card: TextureRect
var _card_caption: Label
var _banner: PanelContainer
var _banner_text: Label
var _banner_player: int = NO_BANNER


func _ready() -> void:
	# Plain-English implementation:
	# 1. Fill the screen, letting clicks through.
	# 2. Build the card picture with its caption below, hidden.
	# 3. Build the banner across the top, hidden.
	assert(false, "not implemented: step 4.5")


func show_card_played(face: Texture2D, player: int, slot_number: int) -> int:
	# Plain-English implementation:
	# 1. Show the face large with "Player <player + 1> plays — chain slot
	#    <slot_number>", then shrink and fade it out after
	#    CARD_SHOWN_MILLISECONDS. Return CARD_SHOWN_MILLISECONDS.
	assert(false, "not implemented: step 4.5")
	return 0


func show_check_controller(player: int, player_colour: Color) -> void:
	# Plain-English implementation:
	# 1. Set the banner's text to "Player <player + 1>, check your controller"
	#    on that colour, show it with a gentle pulse, and remember the player.
	assert(false, "not implemented: step 4.5")


func clear_check_controller() -> void:
	# Plain-English implementation:
	# 1. Hide the banner and forget the player.
	assert(false, "not implemented: step 4.5")


func banner_player() -> int:
	# Plain-English implementation:
	# 1. Return the remembered player, or NO_BANNER.
	assert(false, "not implemented: step 4.5")
	return NO_BANNER


## The text the screen shows now (caption and banner), for tests to check that
## no option is ever shown.
func text_shown() -> String:
	# Plain-English implementation:
	# 1. Return the visible caption's and banner's text, joined by a new line.
	assert(false, "not implemented: step 4.5")
	return ""
