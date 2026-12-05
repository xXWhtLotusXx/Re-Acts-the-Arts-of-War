class_name ReactMasterpieceRules
extends MasterpieceRules

## The Masterpiece zone per the rulebook and rulings Q2 and R10.


func progress_question(working_state: GameState, player: int) -> PendingChoice:
	# Plain-English implementation:
	# 1. If the player has a card in supply and an empty slot exists: offer
	#    "place card <position> in slot <slot>" for every supply card and empty
	#    slot. Required, so there is no "do nothing" option.
	# 2. Else if the player has a card in supply and the zone is full: offer
	#    "replace slot <slot> with card <position>" for every opponent-owned slot,
	#    plus "do nothing" (optional).
	# 3. Else (all three placed): offer "swap slots <a> and <b>" for every pair
	#    (a card and a card, or a card and an empty slot), plus "do nothing".
	# 4. If no option exists at all, return null and the phase moves on.
	# 5. Options are listed in slot order, then card order, so they never vary.
	assert(false, "not implemented: step 1.5")
	return null


func apply_progress(working_state: GameState, option: ChoiceOption, player: int, events: Array[GameEvent]) -> void:
	# Plain-English implementation:
	# 1. Place: put the card in the slot; remove it from the supply.
	# 2. Replace: the opponent's card returns to the opponent's supply (ruling
	#    Q2); the player's card takes the slot. Record MASTERPIECE_CARD_RETURNED.
	# 3. Swap: exchange the two slots' contents.
	# 4. Then, if the player's three cards are adjacent and in order and the
	#    Artist is not Ascended: remove the three cards to the supply, set
	#    is_ascended, record ARTIST_ASCENDED (the Ascended passive, if any, then
	#    triggers). If already Ascended, the completed cards simply stay.
	assert(false, "not implemented: step 1.5")
