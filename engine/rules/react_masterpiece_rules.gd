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
	var zone: MasterpieceZone = working_state.masterpiece
	var supply: Array[int] = working_state.players[player].masterpiece_supply
	var options: Array[ChoiceOption] = []
	var empty_slots: Array[int] = zone.empty_slots()
	if not supply.is_empty() and not empty_slots.is_empty():
		# Placing is required, so there is no "do nothing" (ruling R10).
		for slot: int in empty_slots:
			for card_position: int in supply:
				options.append(_option({"progress": Progress.PLACE, "slot": slot, "card_position": card_position},
						"Place card %d in slot %d" % [card_position, slot]))
	elif not supply.is_empty():
		for slot: int in range(MasterpieceZone.SLOT_COUNT):
			if zone.slot_owner[slot] != player:
				for card_position: int in supply:
					options.append(_option({"progress": Progress.REPLACE, "slot": slot, "card_position": card_position},
							"Replace slot %d with card %d" % [slot, card_position]))
	else:
		for first_slot: int in range(MasterpieceZone.SLOT_COUNT):
			for second_slot: int in range(first_slot + 1, MasterpieceZone.SLOT_COUNT):
				if zone.slot_owner[first_slot] != MasterpieceZone.EMPTY or zone.slot_owner[second_slot] != MasterpieceZone.EMPTY:
					options.append(_option({"progress": Progress.SWAP, "slot": first_slot, "other_slot": second_slot},
							"Swap slots %d and %d" % [first_slot, second_slot]))
	if options.is_empty():
		return null
	var is_required: bool = options[0].value["progress"] == Progress.PLACE
	if not is_required:
		options.append(_option({"progress": Progress.DO_NOTHING}, "Do nothing"))
	var question: PendingChoice = PendingChoice.new()
	question.choice_id = working_state.choices_asked + 1
	question.answering_player = player
	question.kind = PendingChoice.Kind.PROGRESS_MASTERPIECE
	question.prompt = "Progress your Masterpiece"
	question.options = options
	return question


func apply_progress(working_state: GameState, option: ChoiceOption, player: int, events: Array[GameEvent]) -> void:
	# Plain-English implementation:
	# 1. Place: remove the card from the supply, put it in the slot, and record
	#    MASTERPIECE_CARD_PLACED.
	# 2. Replace: the replaced card returns to its owner's supply (ruling Q2),
	#    recording MASTERPIECE_CARD_RETURNED; the player's card takes the slot,
	#    recording MASTERPIECE_CARD_PLACED.
	# 3. Swap: exchange the two slots' contents and record
	#    MASTERPIECE_SLOTS_SWAPPED. Do nothing changes nothing.
	# 4. Then, for the progressing player first and then the other player (even
	#    after "do nothing", ruling R21): if that player has a completed mural and
	#    is not Ascended, return its cards to their supply, set is_ascended and
	#    record ARTIST_ASCENDED. If already Ascended, the completed cards stay.
	var zone: MasterpieceZone = working_state.masterpiece
	var supply: Array[int] = working_state.players[player].masterpiece_supply
	match option.value["progress"]:
		Progress.PLACE:
			var slot: int = option.value["slot"]
			var card_position: int = option.value["card_position"]
			supply.erase(card_position)
			_fill(zone, slot, player, card_position)
			events.append(_event(GameEvent.Kind.MASTERPIECE_CARD_PLACED, {"player": player, "slot": slot, "card_position": card_position}))
		Progress.REPLACE:
			var slot: int = option.value["slot"]
			var card_position: int = option.value["card_position"]
			var replaced_owner: int = zone.slot_owner[slot]
			var replaced_position: int = zone.slot_card_position[slot]
			# The replaced card goes back to its owner (ruling Q2).
			var replaced_supply: Array[int] = working_state.players[replaced_owner].masterpiece_supply
			replaced_supply.append(replaced_position)
			replaced_supply.sort()
			events.append(_event(GameEvent.Kind.MASTERPIECE_CARD_RETURNED, {"player": replaced_owner, "slot": slot, "card_position": replaced_position}))
			supply.erase(card_position)
			_fill(zone, slot, player, card_position)
			events.append(_event(GameEvent.Kind.MASTERPIECE_CARD_PLACED, {"player": player, "slot": slot, "card_position": card_position}))
		Progress.SWAP:
			var first_slot: int = option.value["slot"]
			var second_slot: int = option.value["other_slot"]
			var first_owner: int = zone.slot_owner[first_slot]
			var first_position: int = zone.slot_card_position[first_slot]
			_fill(zone, first_slot, zone.slot_owner[second_slot], zone.slot_card_position[second_slot])
			_fill(zone, second_slot, first_owner, first_position)
			events.append(_event(GameEvent.Kind.MASTERPIECE_SLOTS_SWAPPED, {"player": player, "first_slot": first_slot, "second_slot": second_slot}))
		Progress.DO_NOTHING:
			pass
	# Any mural complete now Ascends its owner, whoever's progress completed it,
	# and even after "do nothing" (a Descended player's mural may still be in
	# the zone); the progressing player's first (ruling R21).
	_ascend_if_complete(working_state, player, events)
	_ascend_if_complete(working_state, 1 - player, events)


## A completed mural leaves the zone and Ascends its Artist. While already
## Ascended it simply stays, ready for a later Ascension (rulebook).
func _ascend_if_complete(working_state: GameState, player: int, events: Array[GameEvent]) -> void:
	# Plain-English implementation:
	# 1. Find the player's completed slots; stop if there are none or the Artist is
	#    already Ascended.
	# 2. Return each completed card to the player's supply and empty its slot.
	# 3. Sort the supply, mark the Artist Ascended and record ARTIST_ASCENDED
	#    with the slots the mural left ("completed_slots"), so the table can
	#    show the mural completing there.
	var player_state: PlayerState = working_state.players[player]
	var completed_slots: Array[int] = working_state.masterpiece.completed_slots_for(player)
	if completed_slots.is_empty() or player_state.is_ascended:
		return
	for slot: int in completed_slots:
		player_state.masterpiece_supply.append(working_state.masterpiece.slot_card_position[slot])
		_fill(working_state.masterpiece, slot, MasterpieceZone.EMPTY, MasterpieceZone.EMPTY)
	player_state.masterpiece_supply.sort()
	player_state.is_ascended = true
	events.append(_event(GameEvent.Kind.ARTIST_ASCENDED, {"player": player, "completed_slots": completed_slots}))


func _fill(zone: MasterpieceZone, slot: int, owner_player: int, card_position: int) -> void:
	# Plain-English implementation:
	# 1. Set the slot's owner and card position.
	zone.slot_owner[slot] = owner_player
	zone.slot_card_position[slot] = card_position


func _option(value: Dictionary, description: String) -> ChoiceOption:
	# Plain-English implementation:
	# 1. Make a choice option with the value and description, and return it.
	var option: ChoiceOption = ChoiceOption.new()
	option.value = value
	option.description = description
	return option


func _event(kind: GameEvent.Kind, public_details: Dictionary) -> GameEvent:
	# Plain-English implementation:
	# 1. Make a public event of the given kind with the given details and no
	#    private viewer, and return it.
	var event: GameEvent = GameEvent.new()
	event.kind = kind
	event.public_details = public_details
	event.private_viewer = GameEvent.NO_PRIVATE_VIEWER
	return event
