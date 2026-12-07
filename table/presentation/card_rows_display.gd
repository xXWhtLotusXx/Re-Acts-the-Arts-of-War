@abstract
class_name CardRowsDisplay
extends Node3D

## The two rows of 3D card slots beside the board: the React Chain (5 slots,
## shown with each card's face, or its back when played face down) and the
## shared Masterpiece row (5 slots, each holding one player's Masterpiece card
## or nothing).

## Shows a card in a React Chain slot (slot numbers start at 1). `face` is the
## card's face, or the card back for a face-down play; the card is edged in
## its owner's colour.
@abstract func show_chain_card(slot_number: int, face: Texture2D, owner_player: int, owner_colour: Color) -> void

## Takes the card off one React Chain slot, once it has resolved.
@abstract func remove_chain_card(slot_number: int) -> void

## Empties every React Chain slot.
@abstract func clear_chain() -> void

## Shows a Masterpiece card in a slot (0 to 4), or empties it when `face` is null.
@abstract func show_masterpiece_card(slot: int, face: Texture2D, owner_player: int, owner_colour: Color) -> void

## The chain slots showing a card now (slot number -> owner), for tests and for
## settling on a view.
@abstract func chain_cards_shown() -> Dictionary[int, int]

## The Masterpiece slots holding a card now (slot -> owner).
@abstract func masterpiece_cards_shown() -> Dictionary[int, int]

## Where a chain slot sits, in the rows' own space, so effects and the camera
## can point at it.
@abstract func chain_slot_position(slot_number: int) -> Vector3

## Where a Masterpiece slot (0 to 4) sits, in the rows' own space.
@abstract func masterpiece_slot_position(slot: int) -> Vector3
