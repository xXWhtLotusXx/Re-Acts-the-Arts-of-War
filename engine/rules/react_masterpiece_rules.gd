class_name ReactMasterpieceRules
extends MasterpieceRules

## The Masterpiece zone per the rulebook and rulings Q2 and R10.


func progress_question(working_state: GameState, player: int) -> PendingChoice:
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
	var player_state: PlayerState = working_state.players[player]
	var completed_slots: Array[int] = working_state.masterpiece.completed_slots_for(player)
	if completed_slots.is_empty() or player_state.is_ascended:
		return
	for slot: int in completed_slots:
		player_state.masterpiece_supply.append(working_state.masterpiece.slot_card_position[slot])
		_fill(working_state.masterpiece, slot, MasterpieceZone.EMPTY, MasterpieceZone.EMPTY)
	player_state.masterpiece_supply.sort()
	player_state.is_ascended = true
	events.append(_event(GameEvent.Kind.ARTIST_ASCENDED, {"player": player}))


func _fill(zone: MasterpieceZone, slot: int, owner_player: int, card_position: int) -> void:
	zone.slot_owner[slot] = owner_player
	zone.slot_card_position[slot] = card_position


func _option(value: Dictionary, description: String) -> ChoiceOption:
	var option: ChoiceOption = ChoiceOption.new()
	option.value = value
	option.description = description
	return option


func _event(kind: GameEvent.Kind, public_details: Dictionary) -> GameEvent:
	var event: GameEvent = GameEvent.new()
	event.kind = kind
	event.public_details = public_details
	event.private_viewer = GameEvent.NO_PRIVATE_VIEWER
	return event
