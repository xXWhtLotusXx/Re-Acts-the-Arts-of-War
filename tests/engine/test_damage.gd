extends GutTest

## Requirements for damage and the end of the game (step 1.5). Each test asserts
## the literal resulting board. Damage is dealt through the real effect context,
## wired to the real damage rules with the Block token modifier.

var _examples: StateExamples = StateExamples.new()
var _composition: EngineTestComposition = EngineTestComposition.new()


## An Intention whose cost targets (2, 4) and which hits that zone once.
class StrikeEffect extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Report that the cost can always be paid.
		return true

	func pay_cost(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Store zone (2, 4) as the chain slot's target zone.
		context.set_chain_target_zone(Vector2i(2, 4))

	func resolve(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Put the stored target zone in a list.
		# 2. Deal damage to that zone.
		var zones: Array[Vector2i] = [context.chain_target_zone()]
		context.damage_zones(zones)


## Hits both Artists' zones in one effect.
class HitBothArtists extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Report that the cost can always be paid.
		return true

	func pay_cost(_context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Do nothing; this effect has no cost.
		pass

	func resolve(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. List both Artists' zones, (2, 1) and (2, 4).
		# 2. Deal damage to both zones in one hit.
		var zones: Array[Vector2i] = [Vector2i(2, 1), Vector2i(2, 4)]
		context.damage_zones(zones)


## Fires when its owner's Artist is damaged; its owner then answers yes or no.
class AsksWhenDamaged extends TriggerCondition:
	func fires_on(event: GameEvent, _state: GameState, owner_player: int) -> bool:
		# Plain-English implementation:
		# 1. Fire only on an Artist-damaged event whose damaged player is this passive's owner.
		return event.kind == GameEvent.Kind.ARTIST_DAMAGED and event.public_details["player"] == owner_player

	func triggered_behaviour() -> CardEffect:
		# Plain-English implementation:
		# 1. Return a new effect that asks yes or no.
		return AskYesOrNo.new()


class AskYesOrNo extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Report that the cost can always be paid.
		return true

	func pay_cost(_context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Do nothing; this effect has no cost.
		pass

	func resolve(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Ask the controlling player yes or no whether to respond to the damage.
		context.choose_yes_or_no(context.controlling_player(), "Respond to the damage?")


## An Intention that asks yes or no as it resolves, then hits (2, 4).
class PonderThenStrike extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Report that the cost can always be paid.
		return true

	func pay_cost(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Store zone (2, 4) as the chain slot's target zone.
		context.set_chain_target_zone(Vector2i(2, 4))

	func resolve(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Ask the controlling player yes or no whether to strike now.
		# 2. Deal damage to the stored target zone, whatever the answer.
		context.choose_yes_or_no(context.controlling_player(), "Strike now?")
		var zones: Array[Vector2i] = [context.chain_target_zone()]
		context.damage_zones(zones)


# Requirement: damage hits a zone, so a player can hurt their own units (ruling R2).
func test_damage_to_a_zone_hits_the_attacker_own_unit() -> void:
	# Given Player 1's own summon stands in (1, 1)
	var state: GameState = _artists_state()
	_examples.place_unit(state, 0, &"spirit", Vector2i(1, 1))
	var context: EffectRunContext = _context_over(state, _catalog(), 0)

	# When Player 1's effect damages (1, 1)
	var zones: Array[Vector2i] = [Vector2i(1, 1)]
	context.damage_zones(zones)

	# Then the summon is removed
	assert_null(context.unit(3), "Player 1's own summon should be removed by Player 1's hit.")
	assert_eq(_described(context.produced_events()), [
		["UNIT_REMOVED", {"unit_id": 3, "owner_player": 0, "definition_id": &"spirit", "zone": Vector2i(1, 1)}],
	], "Only the removal should be reported.")


# Requirement: a Block token prevents one hit and is removed (rulebook, ruling R7).
func test_block_token_prevents_one_hit_and_is_removed() -> void:
	# Given Player 2's Artist in (2, 4) with one Block token in that zone
	var state: GameState = _artists_state()
	state.board.zone_tokens[Vector2i(2, 4)] = {&"block": 1}
	var context: EffectRunContext = _context_over(state, _catalog(), 0)

	# When (2, 4) is hit once
	var zones: Array[Vector2i] = [Vector2i(2, 4)]
	context.damage_zones(zones)

	# Then Player 2 has 0 damage and the zone has no Block token
	assert_eq(_damage_of(state), [0, 0], "The Block token should stop the hit.")
	assert_eq(context.zone_token_count(Vector2i(2, 4), &"block"), 0, "The Block token should be used up.")
	# And a HIT_PREVENTED event names (2, 4)
	assert_eq(_described(context.produced_events()), [
		["HIT_PREVENTED", {"zone": Vector2i(2, 4), "token": &"block"}],
	], "Only the prevented hit should be reported.")


# Requirement: two hits on one zone from one effect are two hits; one Block stops
# only the first (ruling R7).
func test_two_hits_on_one_block_deal_one_damage() -> void:
	# Given Player 2's Artist in (2, 4) with one Block token there
	var state: GameState = _artists_state()
	state.board.zone_tokens[Vector2i(2, 4)] = {&"block": 1}
	var context: EffectRunContext = _context_over(state, _catalog(), 0)

	# When one effect hits (2, 4) twice
	var zones: Array[Vector2i] = [Vector2i(2, 4), Vector2i(2, 4)]
	context.damage_zones(zones)

	# Then Player 2 has exactly 1 damage and no Block token remains
	assert_eq(_damage_of(state), [0, 1], "The second hit should land.")
	assert_eq(context.zone_token_count(Vector2i(2, 4), &"block"), 0, "The Block token should be used up.")
	assert_eq(_described(context.produced_events()), [
		["HIT_PREVENTED", {"zone": Vector2i(2, 4), "token": &"block"}],
		["ARTIST_DAMAGED", {"player": 1, "damage": 1, "zone": Vector2i(2, 4)}],
	], "The first hit should be prevented and the second should land.")


# Requirement: any hit removes a summon; its tokens return to their owners and
# the summon returns to its owner's pool (rulebook).
func test_hit_removes_a_summon_and_returns_its_tokens() -> void:
	# Given Player 1's only spirit in (3, 3) carrying all 2 of Player 2's Ink
	var catalog: InlineCardCatalog = _catalog()
	catalog.artist(&"first_artist").summon_pool[&"spirit"] = 1
	catalog.artist(&"second_artist").token_pool[&"ink"] = 2
	var state: GameState = _artists_state()
	_examples.place_unit(state, 0, &"spirit", Vector2i(3, 3))
	state.units[3].tokens[&"ink"] = 2
	var context: EffectRunContext = _context_over(state, catalog, 1)
	assert_false(context.add_tokens_to_zone(Vector2i(0, 0), &"ink", 1), "All of Player 2's Ink should start on the spirit.")

	# When (3, 3) is hit
	var zones: Array[Vector2i] = [Vector2i(3, 3)]
	context.damage_zones(zones)

	# Then the summon is gone, and Player 2's 2 Ink are back in their pool
	assert_null(context.unit(3), "The hit should remove the summon.")
	assert_true(context.add_tokens_to_zone(Vector2i(0, 0), &"ink", 2), "Both Ink should be back in Player 2's pool.")
	# And Player 1 can summon it again
	assert_ne(context.summon_unit(0, &"spirit", Vector2i(4, 4)), EffectContext.SUMMON_FAILED,
			"The spirit should be back in Player 1's pool.")


# Requirement: an Artist hit takes 1 damage (one Masterpiece card face down).
func test_artist_hit_adds_one_damage() -> void:
	# Given Player 2's Artist with 0 damage
	var state: GameState = _artists_state()
	var context: EffectRunContext = _context_over(state, _catalog(), 0)

	# When its zone is hit
	var zones: Array[Vector2i] = [Vector2i(2, 4)]
	context.damage_zones(zones)

	# Then Player 2 has 1 damage and an ARTIST_DAMAGED event names Player 2
	assert_eq(_damage_of(state), [0, 1], "Player 2 should have 1 damage.")
	assert_eq(_described(context.produced_events()), [
		["ARTIST_DAMAGED", {"player": 1, "damage": 1, "zone": Vector2i(2, 4)}],
	], "The damage should be reported once, naming Player 2.")


# Requirement: the game ends the moment an Artist reaches 3 damage.
func test_third_damage_ends_the_game_immediately() -> void:
	# Given Player 2 has 2 damage, and a 3-slot chain is resolving: Player 1's
	#   strike (slot 1), Player 2's strike (slot 2), Player 1's strike (slot 3),
	#   each hitting (2, 4), where Player 2's Artist stands
	var catalog: InlineCardCatalog = _catalog()
	var strike: CardDefinition = _examples.card_with_effect(&"strike", StrikeEffect.new())
	catalog.add_card(strike)
	var strike_reaction: CardDefinition = _examples.card_with_effect(&"strike_back", StrikeEffect.new())
	strike_reaction.effects[0].type = EffectDefinition.Type.REACTION
	catalog.add_card(strike_reaction)
	var runner: EffectRunner = _composition.build_effect_runner(catalog)
	var chain: ChainRules = _composition.build_chain_rules(catalog, runner)
	var state: GameState = _artists_state()
	state.players[1].damage = 2
	state.players[0].hand.assign([&"strike", &"strike_back"])
	state.players[1].hand.assign([&"strike_back"])
	var events: Array[GameEvent] = []
	state = chain.ask_play_or_pass(state, 0)
	for player: int in [0, 1, 0]:
		var card_id: StringName = &"strike" if state.chain.is_empty() else &"strike_back"
		state = chain.apply_play_or_pass(state.copy(), _option_for(state, card_id), player, events)

	# When both pass and slot 3 deals Player 2 their third damage
	events.clear()
	state = chain.apply_play_or_pass(state.copy(), state.pending_choice.options.back(), 1, events)
	state = chain.apply_play_or_pass(state.copy(), state.pending_choice.options.back(), 0, events)

	# Then the outcome is PLAYER_ONE_WINS, and no question is pending
	assert_eq(state.outcome, GameState.Outcome.PLAYER_ONE_WINS, "Player 1 should win at Player 2's third damage.")
	assert_eq(state.phase, Phase.Kind.GAME_OVER, "The game should be over.")
	assert_null(state.pending_choice, "Nothing should be asked once the game is over.")
	# And slots 2 and 1 never resolve
	assert_eq(state.players[1].damage, 3, "Only slot 3's hit should land.")
	var resolved_slots: Array = []
	for event: GameEvent in events:
		if event.kind == GameEvent.Kind.CHAIN_SLOT_RESOLVED:
			resolved_slots.append(event.public_details["slot_index"])
	assert_eq(resolved_slots, [], "No slot should finish resolving once the game has ended.")
	var kinds: Array = events.map(func(event: GameEvent) -> String: return GameEvent.Kind.keys()[event.kind])
	assert_eq(kinds.slice(kinds.find("GAME_ENDED")), ["GAME_ENDED"], "Nothing should happen after the game ends.")


# Requirement: if one effect brings both Artists to 3 damage, it's a tie (rulebook).
func test_simultaneous_lethal_hits_from_one_effect_tie() -> void:
	# Given both players have 2 damage
	var state: GameState = _artists_state()
	state.players[0].damage = 2
	state.players[1].damage = 2
	var context: EffectRunContext = _context_over(state, _catalog(), 0)

	# When one effect hits both Artists' zones
	var zones: Array[Vector2i] = [Vector2i(2, 1), Vector2i(2, 4)]
	context.damage_zones(zones)

	# Then both hits land and the outcome is TIE
	assert_eq(_damage_of(state), [3, 3], "Both hits from one effect should land.")
	assert_eq(state.outcome, GameState.Outcome.TIE, "Both Artists falling to one effect should be a tie.")
	assert_eq(state.phase, Phase.Kind.GAME_OVER, "The game should be over.")
	assert_eq(_described(context.produced_events()).back(), ["GAME_ENDED", {"outcome": GameState.Outcome.TIE}],
			"The tie should be reported last.")


# Requirement: one Artist reaching 3 damage is a win for the other player, not a tie.
func test_one_artist_falling_is_a_win_for_the_other() -> void:
	# Given only Player 2 has 2 damage
	var state: GameState = _artists_state()
	state.players[1].damage = 2
	var context: EffectRunContext = _context_over(state, _catalog(), 0)

	# When an effect hits both Artists
	var zones: Array[Vector2i] = [Vector2i(2, 1), Vector2i(2, 4)]
	context.damage_zones(zones)

	# Then Player 1 wins with 1 damage, and the game is over
	assert_eq(_damage_of(state), [1, 3], "Both hits should land.")
	assert_eq(state.outcome, GameState.Outcome.PLAYER_ONE_WINS, "Only Player 2 fell, so Player 1 should win.")
	assert_eq(state.phase, Phase.Kind.GAME_OVER, "The game should be over.")


# Requirement: a Block token protects whatever stands in its zone, summons too.
func test_block_token_protects_a_summon() -> void:
	# Given Player 1's summon in (1, 1) with a Block token there
	var state: GameState = _artists_state()
	_examples.place_unit(state, 0, &"spirit", Vector2i(1, 1))
	state.board.zone_tokens[Vector2i(1, 1)] = {&"block": 1}
	var context: EffectRunContext = _context_over(state, _catalog(), 1)

	# When (1, 1) is hit
	var zones: Array[Vector2i] = [Vector2i(1, 1)]
	context.damage_zones(zones)

	# Then the summon stays and the Block token is used up
	assert_not_null(context.unit(3), "The Block token should save the summon.")
	assert_eq(context.zone_token_count(Vector2i(1, 1), &"block"), 0, "The Block token should be used up.")


# Requirement: an effect's hits all land before the passives they trigger
# resolve, and those passives don't resolve once the game is over (ruling R20).
func test_passives_triggered_by_hits_resolve_after_all_hits_and_not_after_the_game_ends() -> void:
	# Given both players have a passive that asks them when their Artist is damaged
	var catalog: InlineCardCatalog = _catalog()
	catalog.artist(&"first_artist").passive_triggers.assign([AsksWhenDamaged.new()])
	catalog.artist(&"second_artist").passive_triggers.assign([AsksWhenDamaged.new()])
	catalog.add_card(_examples.card_with_effect(&"double_hit", HitBothArtists.new()))
	var runner: EffectRunner = _composition.build_effect_runner(catalog)

	# When one effect hits both Artists, neither of them falling
	var survived: ResolutionOutcome = runner.run(_examples.card_effect_record(_artists_state(), &"double_hit", 0))

	# Then both hits land before Player 1's passive asks its question
	assert_eq(_described(survived.new_events), [
		["ARTIST_DAMAGED", {"player": 0, "damage": 1, "zone": Vector2i(2, 1)}],
		["ARTIST_DAMAGED", {"player": 1, "damage": 1, "zone": Vector2i(2, 4)}],
	], "Both hits should land before any passive resolves.")
	assert_eq(survived.raised_choice.answering_player, 0, "Player 1's passive should ask first (Turn Player, ruling R17).")

	# And when the same hits finish both Artists, no passive asks anything
	var lethal: GameState = _artists_state()
	lethal.players[0].damage = 2
	lethal.players[1].damage = 2
	var ended: ResolutionOutcome = runner.run(_examples.card_effect_record(lethal, &"double_hit", 0))
	assert_true(ended.is_finished, "Nothing should be asked once the game is over.")
	assert_eq(ended.resulting_state.outcome, GameState.Outcome.TIE, "Both Artists falling to one effect should tie.")
	assert_null(ended.resulting_state.pending_choice, "No question should be pending after the game ends.")


# Requirement: when a chain slot's effect pauses on a question and its answer
# then ends the game, the chain does not carry on.
func test_game_ending_after_a_paused_slot_effect_stops_the_chain() -> void:
	# Given Player 2 has 2 damage, and Player 1's ponder-then-strike in slot 1
	#   is resolving, paused on its question
	var catalog: InlineCardCatalog = _catalog()
	catalog.add_card(_examples.card_with_effect(&"ponder_strike", PonderThenStrike.new()))
	var runner: EffectRunner = _composition.build_effect_runner(catalog)
	var chain: ChainRules = _composition.build_chain_rules(catalog, runner)
	var state: GameState = _artists_state()
	state.players[1].damage = 2
	state.players[0].hand.assign([&"ponder_strike"])
	var events: Array[GameEvent] = []
	state = chain.ask_play_or_pass(state, 0)
	state = chain.apply_play_or_pass(state.copy(), _option_for(state, &"ponder_strike"), 0, events)
	state = chain.apply_play_or_pass(state.copy(), state.pending_choice.options.back(), 1, events)
	state = chain.apply_play_or_pass(state.copy(), state.pending_choice.options.back(), 0, events)
	assert_eq(state.pending_choice.kind, PendingChoice.Kind.CHOOSE_YES_OR_NO, "Slot 1 should be paused on its question.")

	# When the question is answered and the strike lands Player 2's third damage
	var record: ResolutionRecord = _examples.with_answer(state.open_resolution, 0)
	var outcome: ResolutionOutcome = runner.run(record)
	events.clear()
	var after: GameState = chain.resolution_finished(outcome.resulting_state, record, events)

	# Then the game is over and the chain doesn't carry on: no slot finishes and
	#   nobody is asked anything
	assert_eq(after.outcome, GameState.Outcome.PLAYER_ONE_WINS, "Player 2's third damage should end the game.")
	assert_null(after.pending_choice, "Nobody should be asked anything once the game is over.")
	assert_eq(events.size(), 0, "The chain should not carry on after the game ends.")


# --- Helpers ---

func _catalog() -> InlineCardCatalog:
	# Plain-English implementation:
	# 1. Make an empty inline card catalog.
	# 2. Add a plain first Artist and second Artist, each with their own card.
	# 3. Return the catalog.
	var catalog: InlineCardCatalog = InlineCardCatalog.new()
	catalog.add_artist(_composition.plain_artist(&"first_artist", &"first_card"))
	catalog.add_artist(_composition.plain_artist(&"second_artist", &"second_card"))
	return catalog


## Main phase, Player 1's Artist (unit 1) at (2, 1), Player 2's (unit 2) at (2, 4).
func _artists_state() -> GameState:
	# Plain-English implementation:
	# 1. Start from the two-player example state.
	# 2. Put Player 1's refreshed Artist (unit 1) at (2, 1) and Player 2's (unit 2) at (2, 4).
	# 3. Set the next unit id to 3 and return the state.
	var state: GameState = _examples.two_player_state()
	state.units[1] = _examples.unit(1, 0, &"first_artist", Unit.Kind.ARTIST, Vector2i(2, 1), false, {})
	state.units[2] = _examples.unit(2, 1, &"second_artist", Unit.Kind.ARTIST, Vector2i(2, 4), false, {})
	state.next_unit_id = 3
	return state


## A context for `controlling_player`'s effect, working on `state` itself, so the
## test can read the state afterwards.
func _context_over(state: GameState, catalog: CardCatalog, controlling_player: int) -> EffectRunContext:
	# Plain-English implementation:
	# 1. Build a card effect resolution record for `controlling_player` over `state`.
	# 2. Mark the record as not coming from a chain slot.
	# 3. Create an effect context through the catalog's context factory, with no recorded
	#    answers, and return it.
	var record: ResolutionRecord = _examples.card_effect_record(state, &"tested_card", controlling_player)
	record.chain_slot_index = -1
	var no_answers: Array[int] = []
	return _composition.build_effect_context_factory(catalog).create_context(record, state, no_answers)


func _damage_of(state: GameState) -> Array[int]:
	# Plain-English implementation:
	# 1. Return both players' damage, Player 1's first.
	return [state.players[0].damage, state.players[1].damage]


func _option_for(state: GameState, card_id: StringName) -> ChoiceOption:
	# Plain-English implementation:
	# 1. Return the first pending option whose value names `card_id`.
	# 2. If none does, fail the test and return null.
	for option: ChoiceOption in state.pending_choice.options:
		if option.value.get("card_id") == card_id:
			return option
	fail_test("%s should be offered." % card_id)
	return null


func _described(events: Array[GameEvent]) -> Array:
	# Plain-English implementation:
	# 1. Turn each event into [kind name, public details], in order, and return the list.
	var described: Array = []
	for event: GameEvent in events:
		described.append([GameEvent.Kind.keys()[event.kind], event.public_details])
	return described
