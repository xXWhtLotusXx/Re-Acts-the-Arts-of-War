extends GutTest

## Requirements for what each viewer may see (step 1.1). Phones, the table and
## the computer opponent only ever read views, so these tests are what keeps
## hidden information hidden.

const PLAYER_ONE: int = 0
const PLAYER_TWO: int = 1

var examples: StateExamples = StateExamples.new()


# Requirement: a player sees their own hand and only the size of the opponent's.
func test_player_view_hides_the_opponent_hand() -> void:
	# Given a state where Player 1 holds 2 cards and Player 2 holds 3
	var state: GameState = examples.mid_game_state()
	# When Player 1's view is built
	var players_seen: Array = state.view_for(PLAYER_ONE).visible_state["players"]
	# Then it lists Player 1's card ids and shows Player 2's hand only as 3 cards
	assert_eq(players_seen[PLAYER_ONE]["hand"], [&"first_card_a", &"first_card_b"],
			"Player 1 should see their own hand.")
	assert_false(players_seen[PLAYER_TWO].has("hand"), "Player 1 should not see Player 2's cards.")
	assert_eq(players_seen[PLAYER_TWO]["hand_size"], 3, "Player 1 should see how many cards Player 2 holds.")


# Requirement: deck order is secret from everyone, including the deck's owner.
func test_views_show_deck_sizes_but_never_deck_order() -> void:
	# Given a state with 3 cards in Player 1's deck and 2 in Player 2's
	var state: GameState = examples.mid_game_state()
	# When each player's view and the table view are built
	for viewer: int in [PLAYER_ONE, PLAYER_TWO, GameView.TABLE]:
		var players_seen: Array = state.view_for(viewer).visible_state["players"]
		# Then each shows both decks only as sizes
		assert_false(players_seen[PLAYER_ONE].has("deck"), "Viewer %d should not see Player 1's deck order." % viewer)
		assert_false(players_seen[PLAYER_TWO].has("deck"), "Viewer %d should not see Player 2's deck order." % viewer)
		assert_eq(players_seen[PLAYER_ONE]["deck_size"], 3, "Viewer %d should see Player 1's deck size." % viewer)
		assert_eq(players_seen[PLAYER_TWO]["deck_size"], 2, "Viewer %d should see Player 2's deck size." % viewer)


# Requirement: the shared table screen sees no hand at all.
func test_table_view_shows_only_hand_sizes() -> void:
	# Given a state where both players hold cards
	var state: GameState = examples.mid_game_state()
	# When the table view is built
	var players_seen: Array = state.view_for(GameView.TABLE).visible_state["players"]
	# Then both hands appear only as sizes
	assert_false(players_seen[PLAYER_ONE].has("hand"), "The table should not see Player 1's cards.")
	assert_false(players_seen[PLAYER_TWO].has("hand"), "The table should not see Player 2's cards.")
	assert_eq(players_seen[PLAYER_ONE]["hand_size"], 2, "The table should see Player 1's hand size.")
	assert_eq(players_seen[PLAYER_TWO]["hand_size"], 3, "The table should see Player 2's hand size.")


# Requirement: a face-down chain card's identity is hidden from the opponent and
# the table, but its slot and owner stay visible (Fortune Teller, ruling R6).
func test_face_down_chain_card_is_hidden_from_everyone_but_its_owner() -> void:
	# Given a chain with a face-down card in slot 3 owned by Player 2
	var state: GameState = examples.mid_game_state()
	var face_down_slot: ChainSlot = ChainSlot.from_dict(state.chain.slots[0].to_dict())
	face_down_slot.index = 3
	face_down_slot.owner_player = PLAYER_TWO
	face_down_slot.source.card_id = &"second_card_b"
	face_down_slot.is_face_down = true
	state.chain.slots.append(face_down_slot)
	# When Player 1's view, the table view and Player 2's view are built
	# Then Player 1 and the table see slot 3 owned by Player 2 with no card id
	for viewer: int in [PLAYER_ONE, GameView.TABLE]:
		var slot_seen: Dictionary = state.view_for(viewer).visible_state["chain"]["slots"][1]
		assert_eq(slot_seen["index"], 3, "Viewer %d should see the face-down card's slot." % viewer)
		assert_eq(slot_seen["owner_player"], PLAYER_TWO, "Viewer %d should see who owns the face-down card." % viewer)
		assert_eq(slot_seen["source"]["card_id"], &"", "Viewer %d should not see which card is face down." % viewer)
		assert_eq(slot_seen["source"]["effect_index"], -1, "Viewer %d should not see which effect is face down." % viewer)
		assert_eq(slot_seen["source"]["unit_id"], -1, "Viewer %d should not see whose Ability card is face down." % viewer)
	# And Player 2 sees the card id
	var slot_seen_by_owner: Dictionary = state.view_for(PLAYER_TWO).visible_state["chain"]["slots"][1]
	assert_eq(slot_seen_by_owner["source"]["card_id"], &"second_card_b",
			"The owner should see their own face-down card.")


# Requirement: a paused resolution reaches views only as public metadata: never
# its starting state (a full copy of the game), its recorded answers (which can
# reveal private choices) or its event bookkeeping.
func test_views_show_only_public_metadata_of_a_paused_resolution() -> void:
	# Given a state with an open resolution waiting on a question, holding two
	#   recorded answers
	var state: GameState = examples.mid_game_state()
	# When each player's view and the table view are built
	for viewer: int in [PLAYER_ONE, PLAYER_TWO, GameView.TABLE]:
		var resolution_seen: Dictionary = state.view_for(viewer).visible_state["open_resolution"]
		# Then each shows the resolution with exactly the keys kind,
		#   controlling_player, chain_slot_index and source
		var keys_seen: Array = resolution_seen.keys()
		keys_seen.sort()
		assert_eq(keys_seen, ["chain_slot_index", "controlling_player", "kind", "source"],
				"Viewer %d should see only the resolution's public metadata." % viewer)
	# And none contains its starting_state, answers or reported_event_count
	# (covered by the exact key list above)
	# And for a face-down chain slot, only its owner's view shows the source's card_id
	state.chain.slots[0].is_face_down = true
	assert_eq(state.view_for(PLAYER_TWO).visible_state["open_resolution"]["source"]["card_id"], &"",
			"The opponent should not see the card behind a face-down slot's resolution.")
	assert_eq(state.view_for(PLAYER_ONE).visible_state["open_resolution"]["source"]["card_id"], &"first_card_a",
			"The owner should see the card behind their own face-down slot's resolution.")


# Requirement (non-interference): changing only what Player 1 must not see changes
# nothing Player 1 or the table can see. The hidden items, all varied together:
# Player 2's hand, both deck orders, the random number generator's position, the
# pending question's options (Player 2 is answering), a face-down card's
# identity, and a paused resolution's starting state and answers.
func test_views_are_identical_when_only_hidden_information_differs() -> void:
	# Given two states identical except for every hidden item listed above
	var first_state: GameState = examples.mid_game_state()
	var second_state: GameState = examples.mid_game_state()
	_add_face_down_slot(first_state, &"second_card_b", 0, 3)
	_add_face_down_slot(second_state, &"second_card_c", 1, 2)
	second_state.players[PLAYER_TWO].hand.assign([&"other_card_x", &"other_card_y", &"other_card_z"])
	second_state.players[PLAYER_ONE].deck.reverse()
	second_state.players[PLAYER_TWO].deck.reverse()
	second_state.random_number_generator.next_unsigned_32()
	second_state.pending_choice.options[0].value = {"card_id": &"other_card_x", "effect_index": 0, "unit_id": EffectReference.NO_UNIT}
	second_state.pending_choice.options[0].description = "Play other_card_x"
	second_state.open_resolution.starting_state = {"marker": "a different saved state"}
	second_state.open_resolution.answers.assign([0, 1])
	# When Player 1's view and the table view of each are built
	for viewer: int in [PLAYER_ONE, GameView.TABLE]:
		# Then the two views' fingerprints are identical
		assert_eq(second_state.view_for(viewer).fingerprint(), first_state.view_for(viewer).fingerprint(),
				"Viewer %d's view should not change when only hidden information changes." % viewer)


# Requirement: no view contains the random number generator's position (PCG32
# can be run backwards, revealing past shuffles and predicting future ones).
func test_views_never_include_the_random_number_generator() -> void:
	# Given a mid-game state
	var state: GameState = examples.mid_game_state()
	# When every view is built
	for viewer: int in [PLAYER_ONE, PLAYER_TWO, GameView.TABLE]:
		# Then none contains the generator
		assert_false(state.view_for(viewer).visible_state.has("random_number_generator"),
				"Viewer %d should not see the random number generator's position." % viewer)


# Requirement: only the player answering a question sees its options.
func test_only_the_answering_player_sees_the_pending_question_options() -> void:
	# Given a play-or-pass question for Player 2 listing a card from their hand
	var state: GameState = examples.mid_game_state()
	# When Player 2's view, Player 1's view and the table view are built
	var question_seen_by_answerer: Dictionary = state.view_for(PLAYER_TWO).visible_state["pending_choice"]
	# Then Player 2 sees the options
	assert_eq((question_seen_by_answerer["options"] as Array).size(), 2, "The answering player should see the options.")
	# And the others see who is answering and the kind of question, but neither
	#   the options nor how many there are (a play-or-pass question's count would
	#   tell how many playable cards Player 2 holds)
	for viewer: int in [PLAYER_ONE, GameView.TABLE]:
		var question_seen: Dictionary = state.view_for(viewer).visible_state["pending_choice"]
		assert_false(question_seen.has("options"), "Viewer %d should not see Player 2's options." % viewer)
		assert_eq(question_seen["answering_player"], PLAYER_TWO, "Viewer %d should see who is answering." % viewer)
		assert_false(question_seen.has("option_count"), "Viewer %d should not see how many options there are." % viewer)


# Requirement: every view's dictionaries have their keys in sorted order at every
# depth, so a view's bytes are the same on every machine.
func test_every_view_has_sorted_keys_at_every_depth() -> void:
	# Given a mid-game state with a face-down slot
	var state: GameState = examples.mid_game_state()
	_add_face_down_slot(state, &"second_card_b", 0, 3)
	# When every view is built
	for viewer: int in [PLAYER_ONE, PLAYER_TWO, GameView.TABLE]:
		var unsorted_paths: Array[String] = []
		_collect_unsorted_dictionary_paths(state.view_for(viewer).visible_state, "view", unsorted_paths)
		# Then no dictionary in it has keys out of order
		assert_eq(unsorted_paths, [] as Array[String],
				"Viewer %d's view should have sorted keys everywhere." % viewer)


# Requirement (sensitivity control): a view does change when the viewer's own
# information changes, so the test above can't pass by hiding everything.
func test_player_view_changes_when_the_viewer_own_hand_changes() -> void:
	# Given two states identical except for Player 1's hand contents
	var first_state: GameState = examples.mid_game_state()
	var second_state: GameState = examples.mid_game_state()
	second_state.players[PLAYER_ONE].hand.assign([&"other_card_x", &"other_card_y"])
	# When Player 1's view of each is built
	# Then the two views' fingerprints differ
	assert_ne(second_state.view_for(PLAYER_ONE).fingerprint(), first_state.view_for(PLAYER_ONE).fingerprint(),
			"Player 1's view should change when Player 1's own hand changes.")


# Requirement: an event's private part reaches only its owner.
func test_draw_event_shows_the_card_only_to_the_drawing_player() -> void:
	# Given a CARD_DRAWN event for Player 1 whose private part names the card
	var draw_event: GameEvent = GameEvent.new()
	draw_event.kind = GameEvent.Kind.CARD_DRAWN
	draw_event.public_details = {"player": PLAYER_ONE}
	draw_event.private_details = {"card_id": &"first_card_c"}
	draw_event.private_viewer = PLAYER_ONE
	# When it is seen by Player 1, by Player 2 and by the table
	var seen_by_drawer: GameEvent = draw_event.as_seen_by(PLAYER_ONE)
	var seen_by_opponent: GameEvent = draw_event.as_seen_by(PLAYER_TWO)
	var seen_by_table: GameEvent = draw_event.as_seen_by(GameView.TABLE)
	# Then Player 1 sees the card id; Player 2 and the table see only that a
	#   card was drawn
	assert_eq(seen_by_drawer.public_details, {"card_id": &"first_card_c", "player": PLAYER_ONE},
			"The drawing player should see which card they drew.")
	assert_eq(seen_by_opponent.public_details, {"player": PLAYER_ONE},
			"The opponent should see only that Player 1 drew a card.")
	assert_eq(seen_by_table.public_details, {"player": PLAYER_ONE},
			"The table should see only that Player 1 drew a card.")
	# And none of the three copies keeps a private part
	for seen_event: GameEvent in [seen_by_drawer, seen_by_opponent, seen_by_table]:
		assert_eq(seen_event.private_details, {}, "A seen event should carry no private part.")
		assert_eq(seen_event.private_viewer, GameEvent.NO_PRIVATE_VIEWER, "A seen event should name no private viewer.")


# Requirement: a passive waiting to resolve shows the event that fired it only
# as each viewer may see that event, so a draw's card id stays private.
func test_a_queued_trigger_shows_its_event_only_as_each_viewer_may_see_it() -> void:
	# Given the mid-game state, whose queued passive was fired by Player 2
	#   drawing a card, the card id private to Player 2
	var state: GameState = examples.mid_game_state()
	# When each viewer's view is built
	var seen_by_drawer: Dictionary = state.view_for(PLAYER_TWO).visible_state["queued_triggers"][0]["event"]
	var seen_by_opponent: Dictionary = state.view_for(PLAYER_ONE).visible_state["queued_triggers"][0]["event"]
	var seen_by_table: Dictionary = state.view_for(GameView.TABLE).visible_state["queued_triggers"][0]["event"]
	# Then Player 2 sees which card it was
	assert_eq(seen_by_drawer["public_details"], {"card_id": &"second_card", "player": PLAYER_TWO}, "The drawing player should see the card.")
	# And Player 1 and the table see only that Player 2 drew, with no private part
	for seen: Dictionary in [seen_by_opponent, seen_by_table]:
		assert_eq(seen["public_details"], {"player": PLAYER_TWO}, "Others should see only that a card was drawn.")
		assert_eq(seen["private_details"], {}, "A viewed event should carry no private part.")


# Requirement: a paused passive keeps the event that fired it, which no view
# shows, and a copy of the state keeps its own copy of that event.
func test_a_paused_trigger_keeps_its_event_out_of_every_view() -> void:
	# Given the mid-game state whose open resolution is Player 2's passive,
	#   fired by Player 2 drawing "secret_drawn_card" (private to Player 2)
	var state: GameState = examples.mid_game_state()
	state.open_resolution.kind = ResolutionRecord.Kind.RESOLVING_TRIGGER
	state.open_resolution.triggering_event = GameEvent.new()
	state.open_resolution.triggering_event.kind = GameEvent.Kind.CARD_DRAWN
	state.open_resolution.triggering_event.public_details = {"player": PLAYER_TWO}
	state.open_resolution.triggering_event.private_details = {"card_id": &"secret_drawn_card"}
	state.open_resolution.triggering_event.private_viewer = PLAYER_TWO
	# When every viewer's view is built
	for viewer: int in [PLAYER_ONE, PLAYER_TWO, GameView.TABLE]:
		var visible_state: Dictionary = state.view_for(viewer).visible_state
		# Then the open resolution shows no triggering event, and the card id
		#   appears nowhere in the view
		assert_false(visible_state["open_resolution"].has("triggering_event"), "No view should show a paused trigger's event.")
		assert_false(var_to_str(visible_state).contains("secret_drawn_card"), "No view should reveal the drawn card.")
	# And a copy of the state is unchanged when the original's event is changed
	var copied: GameState = state.copy()
	state.open_resolution.triggering_event.public_details["scribble"] = true
	assert_false(copied.open_resolution.triggering_event.public_details.has("scribble"), "A copy should keep its own triggering event.")


func _add_face_down_slot(state: GameState, card_id: StringName, effect_index: int, unit_id: int) -> void:
	# Plain-English implementation:
	# 1. Copy the first chain slot through its saved form.
	# 2. Make the copy slot index 2, owned by Player 2, from the given card, effect and unit.
	# 3. Turn it face down and append it to the chain.
	var face_down_slot: ChainSlot = ChainSlot.from_dict(state.chain.slots[0].to_dict())
	face_down_slot.index = 2
	face_down_slot.owner_player = PLAYER_TWO
	face_down_slot.source.card_id = card_id
	face_down_slot.source.effect_index = effect_index
	face_down_slot.source.unit_id = unit_id
	face_down_slot.is_face_down = true
	state.chain.slots.append(face_down_slot)


func _collect_unsorted_dictionary_paths(value: Variant, path: String, unsorted_paths: Array[String]) -> void:
	# Plain-English implementation:
	# 1. If the value is a dictionary:
	#    write each key as text, padding integer keys with zeros so they sort by number;
	#    unless its keys are zones, record `path` when that text is not already sorted;
	#    then check each value inside, under a path extended by its key.
	# 2. If the value is an array, check each element under a path extended by its index.
	if value is Dictionary:
		var keys_as_found: Array = (value as Dictionary).keys()
		var texts_as_found: Array[String] = []
		for key: Variant in keys_as_found:
			texts_as_found.append(str(key) if not key is int else "%020d" % key)
		var texts_sorted: Array[String] = texts_as_found.duplicate()
		texts_sorted.sort()
		var keys_are_zones: bool = not keys_as_found.is_empty() and keys_as_found[0] is Vector2i
		if not keys_are_zones and texts_as_found != texts_sorted:
			unsorted_paths.append(path)
		for key: Variant in keys_as_found:
			_collect_unsorted_dictionary_paths(value[key], "%s.%s" % [path, key], unsorted_paths)
	elif value is Array:
		for index: int in range((value as Array).size()):
			_collect_unsorted_dictionary_paths(value[index], "%s[%d]" % [path, index], unsorted_paths)
