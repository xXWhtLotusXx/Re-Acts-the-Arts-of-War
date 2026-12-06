class_name TableCardRows
extends CardRowsDisplay

## The React Chain and the Masterpiece row as two rows of five 3D card slots
## beside the board, cards lying face up on them, each edged in its owner's
## colour.

const SLOT_COUNT: int = 5

var _chain_cards: Dictionary[int, MeshInstance3D] = {}
var _chain_owners: Dictionary[int, int] = {}
var _masterpiece_cards: Dictionary[int, MeshInstance3D] = {}
var _masterpiece_owners: Dictionary[int, int] = {}


func _ready() -> void:
	# Plain-English implementation:
	# 1. Build five empty chain slot outlines in a row, numbered 1 to 5, and
	#    five Masterpiece slot outlines in a second row.
	assert(false, "not implemented: step 4.2")


func show_chain_card(slot_number: int, face: Texture2D, owner_player: int, owner_colour: Color) -> void:
	# Plain-English implementation:
	# 1. Lay a card mesh showing `face` on the slot, edged in the owner's
	#    colour, replacing any card there; remember its owner.
	assert(false, "not implemented: step 4.2")


func remove_chain_card(slot_number: int) -> void:
	# Plain-English implementation:
	# 1. Free that slot's card, if any, and forget its owner.
	assert(false, "not implemented: step 4.2")


func clear_chain() -> void:
	# Plain-English implementation:
	# 1. Free every chain card and forget the owners.
	assert(false, "not implemented: step 4.2")


func show_masterpiece_card(slot: int, face: Texture2D, owner_player: int, owner_colour: Color) -> void:
	# Plain-English implementation:
	# 1. Free the slot's card; when face isn't null, lay one showing it, edged
	#    in the owner's colour, and remember the owner; otherwise forget it.
	assert(false, "not implemented: step 4.2")


func chain_cards_shown() -> Dictionary[int, int]:
	# Plain-English implementation:
	# 1. Return a copy of chain slot -> owner.
	assert(false, "not implemented: step 4.2")
	return {}


func masterpiece_cards_shown() -> Dictionary[int, int]:
	# Plain-English implementation:
	# 1. Return a copy of Masterpiece slot -> owner.
	assert(false, "not implemented: step 4.2")
	return {}


func chain_slot_position(slot_number: int) -> Vector3:
	# Plain-English implementation:
	# 1. Return the centre of that chain slot.
	assert(false, "not implemented: step 4.2")
	return Vector3.ZERO
