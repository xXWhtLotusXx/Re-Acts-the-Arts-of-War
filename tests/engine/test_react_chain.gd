extends GutTest

## Requirements for the React Chain (step 1.3). Effects are small CardEffect
## classes defined here: a "mark" Intention whose cost targets a zone and which
## exhausts the unit standing there, a "dodge" Reaction whose cost chooses a
## direction and which moves its owner's Artist 1 space, a "brace" Reaction with
## no cost and no effect, and a "guard" Ability Reaction whose cost exhausts its
## own unit.
##
## These tests drive the chain rules on their own: _answer does for them what
## RulesEngine.apply_answer does for the chain (re-run an open resolution with
## the new answer, or hand a PLAY_OR_PASS answer to the chain rules), without
## the phase rules carrying the turn on afterwards.

const MARK_TARGETS: Array[Vector2i] = [Vector2i(2, 4), Vector2i(1, 1)]
const DIRECTION_RIGHT: int = 3
const YES: int = 0
const PASS: Dictionary = {"play_or_pass": ChainRules.PlayOrPass.PASS}

var _examples: StateExamples = StateExamples.new()
var _composition: EngineTestComposition = EngineTestComposition.new()
var _catalog: InlineCardCatalog
var _runner: EffectRunner
var _chain: ChainRules


class MarkEffect extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Report that the cost can always be paid.
		return true

	func pay_cost(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Ask the controlling player to choose zone (2, 4) or (1, 1) to mark.
		# 2. Store the chosen zone as the chain slot's target zone.
		var zones: Array[Vector2i] = [Vector2i(2, 4), Vector2i(1, 1)]
		context.set_chain_target_zone(context.choose_zone(context.controlling_player(), zones, "Mark which zone?"))

	func resolve(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Find the unit standing in the stored target zone.
		# 2. If there is one, exhaust it.
		var marked_unit: int = context.unit_in_zone(context.chain_target_zone())
		if marked_unit != -1:
			context.exhaust_unit(marked_unit)


class DodgeEffect extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Report that the cost can always be paid.
		return true

	func pay_cost(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Ask the controlling player to choose a direction to dodge.
		# 2. Store it as the chain slot's direction.
		context.set_chain_direction(context.choose_direction(context.controlling_player(), "Dodge which way?"))

	func resolve(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Look through every unit on the board.
		# 2. Move each Artist the controlling player owns 1 space in the stored direction.
		for board_unit: Unit in context.units():
			if board_unit.owner_player == context.controlling_player() and board_unit.kind == Unit.Kind.ARTIST:
				context.move_unit(board_unit.unit_id, context.chain_direction(), 1)


## Like the mark, but its effect deals 1 damage to the target zone.
class StrikeEffect extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Report that the cost can always be paid.
		return true

	func pay_cost(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Ask the controlling player to choose zone (2, 4) or (1, 1) to strike.
		# 2. Store the chosen zone as the chain slot's target zone.
		var zones: Array[Vector2i] = [Vector2i(2, 4), Vector2i(1, 1)]
		context.set_chain_target_zone(context.choose_zone(context.controlling_player(), zones, "Strike which zone?"))

	func resolve(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Put the stored target zone in a list.
		# 2. Deal damage to that zone.
		var hit_zones: Array[Vector2i] = [context.chain_target_zone()]
		context.damage_zones(hit_zones)


class GuardEffect extends CardEffect:
	func can_pay_cost(context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Report that the cost can be paid only while the source unit is not exhausted.
		return not context.unit(context.source_unit_id()).is_exhausted

	func pay_cost(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Exhaust the source unit.
		context.exhaust_unit(context.source_unit_id())

	func resolve(_context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Do nothing; the guard has no effect beyond its cost.
		pass


## A Reaction whose effect asks its player yes or no when it resolves.
class PonderEffect extends CardEffect:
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
		# 1. Ask the controlling player yes or no whether to ponder.
		context.choose_yes_or_no(context.controlling_player(), "Ponder?")


## A Reaction whose effect draws its player 1 card.
class OverdrawEffect extends CardEffect:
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
		# 1. Draw the controlling player 1 card.
		context.draw_cards(context.controlling_player(), 1)


# Requirement: an Intention can start a chain only from the Turn Player, and
# only when the chain is empty (rulebook).
func test_only_the_turn_player_may_start_a_chain() -> void:
	# Given an empty chain, Player 1 the Turn Player, and both players holding a
	#   mark Intention and a dodge Reaction (Player 1 holds two marks, which are
	#   offered once)
	var state: GameState = _main_phase_state()
	state.players[0].hand.assign([&"mark", &"dodge", &"mark"])
	state.players[1].hand.assign([&"mark", &"dodge"])

	# When the Turn Player is asked PLAY_OR_PASS
	# Then their Intention is offered, and the Reaction is not (nothing to react to)
	assert_eq(_option_values(_chain.play_or_pass_question(state, 0)), [_play(&"mark"), PASS],
			"The Turn Player should be offered their Intention, then Pass.")
	# And the other player may not start a chain
	assert_eq(_option_values(_chain.play_or_pass_question(state, 1)), [PASS],
			"The player who isn't the Turn Player should only be able to pass.")

	# And when a chain is building, no Intention is offered to either player
	state = _start_with_mark(state)
	assert_eq(_option_values(_chain.play_or_pass_question(state, 1)), [_play(&"dodge"), PASS],
			"Player 2 should be offered only their Reaction while the chain builds.")
	assert_eq(_option_values(_chain.play_or_pass_question(state, 0)), [_play(&"dodge"), PASS],
			"Player 1 should be offered only their Reaction while the chain builds.")


# Requirement: Reactions fill the next slot in order, and priority alternates.
func test_reactions_fill_the_next_slot() -> void:
	# Given a mark Intention in slot 1
	var state: GameState = _main_phase_state()
	state.players[0].hand.assign([&"mark", &"dodge"])
	state.players[1].hand.assign([&"dodge"])
	state = _start_with_mark(state)
	assert_eq(state.pending_choice.answering_player, 1, "Player 2 should have priority after the Intention.")

	# When Player 2 reacts with a dodge, then Player 1 reacts with a dodge
	var events: Array[GameEvent] = []
	state = _play_dodge(state, events)
	assert_eq(state.pending_choice.answering_player, 0, "Priority should pass back to Player 1.")
	state = _play_dodge(state, events)

	# Then the slots are 1 (mark, Player 1), 2 (dodge, Player 2), 3 (dodge, Player 1)
	assert_eq(_slots(state), [[1, 0, &"mark"], [2, 1, &"dodge"], [3, 0, &"dodge"]],
			"Each card should take the next slot, owned by whoever played it.")
	assert_eq(state.pending_choice.answering_player, 1, "Priority should pass to Player 2 again.")


# Requirement: the chain resolves last in, first out, from the highest slot to 1.
func test_chain_resolves_last_in_first_out() -> void:
	# Given mark (slot 1, Player 1), brace (slot 2, Player 2), brace (slot 3, Player 1)
	var state: GameState = _main_phase_state()
	state.players[0].hand.assign([&"mark", &"brace"])
	state.players[1].hand.assign([&"brace"])
	state = _start_with_mark(state)
	var events: Array[GameEvent] = []
	state = _answer(state, _option_index(state, &"brace"), events)
	state = _answer(state, _option_index(state, &"brace"), events)

	# When both players pass back to back
	events.clear()
	state = _answer(state, _pass_index(state), events)
	state = _answer(state, _pass_index(state), events)

	# Then the slots resolve 3, 2, 1 (the mark exhausting Player 2's Artist in
	#   (2, 4) as slot 1 resolves), and the chain is cleared
	assert_eq(_chain_events(events), [
		["PRIORITY_PASSED", {"player": 1}],
		["PRIORITY_PASSED", {"player": 0}],
		["CHAIN_RESOLUTION_STARTED", {"slot_count": 3}],
		["CHAIN_SLOT_RESOLVED", {"slot_index": 3, "player": 0, "card_id": &"brace", "effect_index": 0}],
		["CHAIN_SLOT_RESOLVED", {"slot_index": 2, "player": 1, "card_id": &"brace", "effect_index": 0}],
		["UNIT_EXHAUSTED", {"unit_id": 2}],
		["CHAIN_SLOT_RESOLVED", {"slot_index": 1, "player": 0, "card_id": &"mark", "effect_index": 0}],
		["CHAIN_CLEARED", {}],
	], "The chain should resolve from slot 3 down to slot 1, then clear.")


# Requirement: each slot announces itself (CHAIN_SLOT_RESOLVING, with its
# card, effect, unit and target) before the events its effect causes, so the
# table can show the card's own effect first; the slot's CHAIN_SLOT_RESOLVED
# follows them.
func test_each_slot_reports_resolving_before_its_effects() -> void:
	# Given mark (slot 1, Player 1, targeting (2, 4)) and brace (slot 2,
	#   Player 2)
	var state: GameState = _main_phase_state()
	state.players[0].hand.assign([&"mark"])
	state.players[1].hand.assign([&"brace"])
	state = _start_with_mark(state)
	var events: Array[GameEvent] = []
	state = _answer(state, _option_index(state, &"brace"), events)
	# When both players pass and the chain resolves
	events.clear()
	state = _answer(state, _pass_index(state), events)
	state = _answer(state, _pass_index(state), events)
	# Then each slot reports RESOLVING, then its effect's events, then RESOLVED
	assert_eq(_resolution_events(events), [
		["CHAIN_SLOT_RESOLVING", {"slot_index": 2, "player": 1, "card_id": &"brace", "effect_index": 0, "unit_id": EffectReference.NO_UNIT, "has_target_zone": false, "target_zone": Vector2i.ZERO}],
		["CHAIN_SLOT_RESOLVED", {"slot_index": 2, "player": 1, "card_id": &"brace", "effect_index": 0}],
		["CHAIN_SLOT_RESOLVING", {"slot_index": 1, "player": 0, "card_id": &"mark", "effect_index": 0, "unit_id": EffectReference.NO_UNIT, "has_target_zone": true, "target_zone": Vector2i(2, 4)}],
		["UNIT_EXHAUSTED", {"unit_id": 2}],
		["CHAIN_SLOT_RESOLVED", {"slot_index": 1, "player": 0, "card_id": &"mark", "effect_index": 0}],
	], "Each slot should announce itself before its effect's events, and finish after them.")


# Requirement: a slot that pauses on a question announces itself once, not
# again when its question is answered and it carries on.
func test_a_paused_slot_reports_resolving_only_once() -> void:
	# Given mark (slot 1) and Player 2's ponder (slot 2), which asks when it
	#   resolves
	var state: GameState = _main_phase_state()
	state.players[0].hand.assign([&"mark"])
	state.players[1].hand.assign([&"ponder"])
	state = _start_with_mark(state)
	var events: Array[GameEvent] = []
	state = _answer(state, _option_index(state, &"ponder"), events)
	# When both pass, and the ponder's question is answered
	events.clear()
	state = _answer(state, _pass_index(state), events)
	state = _answer(state, _pass_index(state), events)
	var before_the_answer: Array = _resolution_events(events)
	events.clear()
	state = _answer(state, YES, events)
	# Then slot 2 announced itself before its question, and not again after
	assert_eq(before_the_answer.map(func(described: Array) -> String: return described[0]), ["CHAIN_SLOT_RESOLVING"], "Slot 2 should announce itself before it asks.")
	var resolving_slots: Array = _resolution_events(events).filter(func(described: Array) -> bool: return described[0] == "CHAIN_SLOT_RESOLVING").map(func(described: Array) -> int: return described[1]["slot_index"])
	assert_eq(resolving_slots, [1], "After the answer only slot 1 should announce itself; slot 2 already did.")


# Requirement: a pass is not final; a player who passed may react again after
# the opponent reacts (ruling Q1, Chris Lin).
func test_player_who_passed_may_react_again() -> void:
	# Given Player 1 starts a chain and Player 2 passes
	var state: GameState = _main_phase_state()
	state.players[0].hand.assign([&"mark", &"brace"])
	state.players[1].hand.assign([&"brace"])
	state = _start_with_mark(state)
	var events: Array[GameEvent] = []
	state = _answer(state, _pass_index(state), events)
	assert_eq(state.chain.consecutive_passes, 1, "One pass should be counted.")

	# When Player 1 reacts to their own Intention
	state = _answer(state, _option_index(state, &"brace"), events)

	# Then Player 2 is asked PLAY_OR_PASS again, with their Reaction offered
	assert_eq(state.pending_choice.answering_player, 1, "Player 2 should get priority again.")
	assert_eq(_option_values(state.pending_choice), [_play(&"brace"), PASS],
			"Player 2 should be offered their Reaction again after passing once.")
	assert_eq(state.chain.consecutive_passes, 0, "Playing a card should reset the passes in a row.")
	assert_false(state.chain.is_resolving, "One pass, then a card, should not start resolution.")


# Requirement: the chain resolves only after two passes in a row.
func test_two_passes_in_a_row_start_resolution() -> void:
	# Given a mark Intention in slot 1
	var state: GameState = _main_phase_state()
	state.players[0].hand.assign([&"mark"])
	state = _start_with_mark(state)

	# When Player 2 passes
	var events: Array[GameEvent] = []
	state = _answer(state, _pass_index(state), events)
	# Then nothing resolves yet, and Player 1 has priority
	assert_eq(state.chain.slots.size(), 1, "One pass should not resolve the chain.")
	assert_eq(state.pending_choice.answering_player, 0, "Player 1 should get priority after Player 2's pass.")

	# And when Player 1 passes too, the chain resolves and is cleared
	state = _answer(state, _pass_index(state), events)
	assert_true(state.chain.is_empty(), "Two passes in a row should resolve the chain.")
	assert_false(state.chain.is_resolving, "A cleared chain should not be resolving.")
	assert_eq(state.players[0].discard_pile, [&"mark"] as Array[StringName], "The resolved Action card should be discarded.")


# Requirement: the chain resolves as soon as it holds 5 cards.
func test_chain_resolves_immediately_at_five_cards() -> void:
	# Given players alternately adding braces after a mark until there are 5 cards
	var state: GameState = _main_phase_state()
	state.players[0].hand.assign([&"mark", &"brace", &"brace"])
	state.players[1].hand.assign([&"brace", &"brace"])
	state = _start_with_mark(state)
	var events: Array[GameEvent] = []
	for brace_number: int in range(3):
		state = _answer(state, _option_index(state, &"brace"), events)
	assert_eq(state.chain.slots.size(), 4, "Four cards should be on the chain.")

	# When the fifth card is played
	events.clear()
	state = _answer(state, _option_index(state, &"brace"), events)

	# Then the chain resolves without asking anyone PLAY_OR_PASS in between
	var kinds: Array = _chain_events(events).map(func(described: Array) -> String: return described[0])
	assert_eq(kinds, ["CARD_PLAYED_TO_CHAIN", "CHAIN_RESOLUTION_STARTED",
			"CHAIN_SLOT_RESOLVED", "CHAIN_SLOT_RESOLVED", "CHAIN_SLOT_RESOLVED", "CHAIN_SLOT_RESOLVED",
			"UNIT_EXHAUSTED", "CHAIN_SLOT_RESOLVED", "CHAIN_CLEARED"], "The fifth card should start resolution at once, with no passes.")
	assert_true(state.chain.is_empty(), "The full chain should have resolved.")
	# And no sixth card could have been offered
	assert_eq(_option_values(_chain.play_or_pass_question(_full_chain_state(), 1)), [PASS],
			"A full chain should offer nothing but Pass.")


# Requirement: costs are paid immediately, and the target is kept on the slot.
func test_cost_is_paid_when_played_and_target_is_stored_on_the_slot() -> void:
	# Given a mark whose cost asks for a target zone
	var state: GameState = _main_phase_state()
	state.players[0].hand.assign([&"mark"])
	state = _chain.ask_play_or_pass(state, 0)

	# When Player 1 plays it
	var events: Array[GameEvent] = []
	state = _answer(state, _option_index(state, &"mark"), events)
	# Then the cost's zone question comes before Player 2 is asked anything
	assert_eq(state.pending_choice.kind, PendingChoice.Kind.CHOOSE_ZONE, "The cost should ask for the target first.")
	assert_eq(state.pending_choice.answering_player, 0, "The player paying the cost should choose the target.")
	assert_not_null(state.open_resolution, "Paying the cost should be an open resolution.")

	# And when they choose (2, 4), slot 1 holds that target
	state = _answer(state, 0, events)
	var slot: ChainSlot = state.chain.slot_at(1)
	assert_true(slot.has_target_zone, "The slot should have a target zone.")
	assert_eq(slot.target_zone, Vector2i(2, 4), "The slot should hold the chosen target.")
	assert_null(state.open_resolution, "The finished cost should close its resolution.")
	assert_eq(state.pending_choice.kind, PendingChoice.Kind.PLAY_OR_PASS, "Player 2 should be asked to react next.")
	assert_eq(state.pending_choice.answering_player, 1, "Player 2 should be asked next.")


# Requirement: targets are zones, read at resolution; a target that moves away
# is missed (rulebook).
func test_target_that_moves_away_before_resolution_is_missed() -> void:
	# Given Player 1's strike targets Player 2's Artist in zone (2, 4)
	var state: GameState = _main_phase_state()
	state.players[0].hand.assign([&"strike"])
	state.players[1].hand.assign([&"dodge"])
	state = _start_with(state, &"strike")
	# And Player 2 reacts with a dodge to the right
	var events: Array[GameEvent] = []
	state = _play_dodge(state, events)

	# When both pass and the chain resolves
	events.clear()
	state = _answer(state, _pass_index(state), events)
	state = _answer(state, _pass_index(state), events)

	# Then the dodge resolves first, and the strike hits the now-empty (2, 4)
	assert_eq(state.units[2].zone, Vector2i(3, 4), "Player 2's Artist should have dodged to (3, 4).")
	assert_eq(state.players[1].damage, 0, "The strike should miss the Artist that moved away.")
	var hits: Array = []
	for event: GameEvent in events:
		if event.kind in [GameEvent.Kind.HIT_ON_EMPTY_ZONE, GameEvent.Kind.ARTIST_DAMAGED]:
			hits.append([GameEvent.Kind.keys()[event.kind], event.public_details])
	assert_eq(hits, [["HIT_ON_EMPTY_ZONE", {"zone": Vector2i(2, 4)}]], "The strike should land on the empty zone.")


# Requirement: an effect that can't pay its cost is not offered.
func test_unpayable_effect_is_not_offered() -> void:
	# Given Player 2's guard Ability, whose cost exhausts Player 2's Artist, and
	#   Player 1's mark on the chain
	var state: GameState = _main_phase_state()
	state.players[0].hand.assign([&"mark"])
	_catalog.artist(&"second_artist").ability_card_ids.assign([&"guard"])
	state = _start_with_mark(state)

	# When Player 2 is asked PLAY_OR_PASS with their Artist refreshed
	# Then the guard is offered for that unit
	assert_eq(_option_values(_chain.play_or_pass_question(state, 1)),
			[_play_for_unit(&"guard", 2), PASS],
			"A guard whose cost can be paid should be offered.")
	# And with their Artist exhausted, it is not
	state.units[2].is_exhausted = true
	assert_eq(_option_values(_chain.play_or_pass_question(state, 1)), [PASS],
			"A guard whose cost can't be paid should not be offered.")


# Requirement: the turn continues after a chain resolves; the Turn Player may
# start another, and the Main phase ends only when they decline (rulebook).
func test_turn_continues_until_the_turn_player_declines_a_new_chain() -> void:
	# Given a chain has just resolved and cleared
	var state: GameState = _main_phase_state()
	state.players[0].hand.assign([&"mark", &"mark"])
	state = _start_with_mark(state)
	var events: Array[GameEvent] = []
	state = _answer(state, _pass_index(state), events)
	state = _answer(state, _pass_index(state), events)

	# Then the Turn Player is asked PLAY_OR_PASS with an empty chain, and may
	#   start another
	assert_eq(state.pending_choice.answering_player, 0, "The Turn Player should be asked again.")
	assert_eq(_option_values(state.pending_choice), [_play(&"mark"), PASS],
			"The Turn Player should be able to start another chain.")
	assert_eq(state.phase, Phase.Kind.MAIN, "The Main phase should continue.")

	# And when they pass, the Main phase ends (the phase rules run, and announce,
	#   the End phase)
	state = _answer(state, _pass_index(state), events)
	assert_eq(state.phase, Phase.Kind.END, "Declining a new chain should end the Main phase.")
	assert_eq(state.phase_step, 0, "The End phase should start from its first step.")
	assert_null(state.pending_choice, "Nothing should be asked until the phase rules carry on.")


# Requirement: an Action card goes to its owner's discard pile after resolving;
# an Ability card stays with its owner.
func test_action_cards_are_discarded_and_ability_cards_return() -> void:
	# Given an Action mark (Player 1) and Player 2's guard Ability on the chain
	var state: GameState = _main_phase_state()
	state.players[0].hand.assign([&"mark", &"mark"])
	_catalog.artist(&"second_artist").ability_card_ids.assign([&"guard"])
	state = _start_with_mark(state)
	var events: Array[GameEvent] = []
	state = _answer(state, _option_index(state, &"guard"), events)

	# When the chain resolves
	state = _answer(state, _pass_index(state), events)
	state = _answer(state, _pass_index(state), events)

	# Then the Action card is in its owner's discard pile, out of the hand
	assert_eq(state.players[0].discard_pile, [&"mark"] as Array[StringName], "The mark should be discarded.")
	assert_eq(state.players[0].hand, [&"mark"] as Array[StringName], "Only the second mark should be left in hand.")
	# And the Ability card is not discarded, and is offered again once its unit
	#   is refreshed (not while its unit is still exhausted from the cost)
	assert_eq(state.players[1].discard_pile, [] as Array[StringName], "An Ability card should never be discarded.")
	state = _start_with_mark(state)
	assert_eq(_option_values(_chain.play_or_pass_question(state, 1)), [PASS],
			"The guard should not be offered while its unit is exhausted.")
	state.units[2].is_exhausted = false
	assert_eq(_option_values(_chain.play_or_pass_question(state, 1)),
			[_play_for_unit(&"guard", 2), PASS],
			"The guard should be offered again once its unit is refreshed.")


# Requirement: a chain slot whose effect asks a question pauses resolution, and
# once answered the chain carries on down; nobody may play a card meanwhile.
func test_resolution_pauses_on_a_question_and_carries_on_down() -> void:
	# Given mark (slot 1) and Player 2's ponder (slot 2), which asks when it resolves
	var state: GameState = _main_phase_state()
	state.players[0].hand.assign([&"mark"])
	state.players[1].hand.assign([&"ponder", &"brace"])
	state = _start_with_mark(state)
	var events: Array[GameEvent] = []
	state = _answer(state, _option_index(state, &"ponder"), events)

	# When both pass
	state = _answer(state, _pass_index(state), events)
	state = _answer(state, _pass_index(state), events)

	# Then resolution stops on ponder's question for Player 2, with slot 1 untouched
	assert_eq(state.pending_choice.kind, PendingChoice.Kind.CHOOSE_YES_OR_NO, "The ponder should ask as it resolves.")
	assert_eq(state.pending_choice.answering_player, 1, "The ponder's owner should answer.")
	assert_eq(state.open_resolution.kind, ResolutionRecord.Kind.RESOLVING_CHAIN_SLOT, "Slot 2's resolution should be open.")
	assert_eq(_slots(state), [[1, 0, &"mark"], [2, 1, &"ponder"]], "Both slots should stay until slot 2 finishes.")
	# And nobody may play a card while the chain resolves
	assert_eq(_option_values(_chain.play_or_pass_question(state, 1)), [PASS],
			"No card should be offered while the chain resolves.")

	# And once answered, slot 2 finishes and slot 1 resolves, then the chain clears
	events.clear()
	state = _answer(state, YES, events)
	assert_eq(_chain_events(events), [
		["CHAIN_SLOT_RESOLVED", {"slot_index": 2, "player": 1, "card_id": &"ponder", "effect_index": 0}],
		["UNIT_EXHAUSTED", {"unit_id": 2}],
		["CHAIN_SLOT_RESOLVED", {"slot_index": 1, "player": 0, "card_id": &"mark", "effect_index": 0}],
		["CHAIN_CLEARED", {}],
	], "After the answer, the chain should carry on down to slot 1 and clear.")
	assert_eq(state.pending_choice.answering_player, 0, "The Turn Player should be asked next.")


# Requirement: when an effect on the chain ends the game, nothing further
# resolves and nobody is asked anything (rulebook: the game ends immediately).
func test_game_ending_mid_chain_stops_resolution() -> void:
	# Given mark (slot 1) and Player 2's overdraw (slot 2), with Player 2's deck empty
	var state: GameState = _main_phase_state()
	state.players[0].hand.assign([&"mark"])
	state.players[1].hand.assign([&"overdraw"])
	state = _start_with_mark(state)
	var events: Array[GameEvent] = []
	state = _answer(state, _option_index(state, &"overdraw"), events)

	# When both pass and slot 2 resolves
	state = _answer(state, _pass_index(state), events)
	state = _answer(state, _pass_index(state), events)

	# Then Player 2 loses, slot 1 never resolves, and nothing is asked
	assert_eq(state.outcome, GameState.Outcome.PLAYER_ONE_WINS, "Drawing from an empty deck should lose the game.")
	assert_false(state.units[2].is_exhausted, "Slot 1's mark should never resolve.")
	assert_null(state.pending_choice, "Nobody should be asked anything once the game is over.")


# Requirement: an Ability card on the chain is in use until it resolves, so it
# can't be played again in the same chain (rulebook).
func test_ability_card_on_the_chain_is_not_offered_again() -> void:
	# Given Player 2's ward Ability (no cost) and Player 1's mark on the chain
	_catalog.artist(&"second_artist").ability_card_ids.assign([&"ward"])
	var state: GameState = _main_phase_state()
	state.players[0].hand.assign([&"mark", &"brace"])
	state = _start_with_mark(state)
	assert_eq(_option_values(state.pending_choice), [_play_for_unit(&"ward", 2), PASS],
			"The ward should be offered while it's free.")

	# When Player 2 plays the ward and Player 1 reacts with a brace
	var events: Array[GameEvent] = []
	state = _answer(state, _option_index(state, &"ward"), events)
	state = _answer(state, _option_index(state, &"brace"), events)

	# Then Player 2 is not offered the ward again
	assert_eq(state.pending_choice.answering_player, 1, "Player 2 should have priority.")
	assert_eq(_option_values(state.pending_choice), [PASS], "The ward is on the chain, so it should not be offered.")


# Requirement: the Artist Ability card is two-sided; while the Artist is
# Ascended, its Ascended side is in play instead of its Normal side (rulebook).
func test_ascended_artist_offers_the_ascended_side_instead_of_the_normal_side() -> void:
	# Given Player 1's Artist Ability card (Normal side "brushwork", Ascended side
	#   "masterstroke") and another Ability card, "sketch"
	var first_artist: ArtistDefinition = _catalog.artist(&"first_artist")
	first_artist.ability_card_ids.assign([&"brushwork", &"sketch"])
	first_artist.artist_ability_card_id = &"brushwork"
	first_artist.ascended_ability_card_id = &"masterstroke"
	for card_id: StringName in [&"brushwork", &"sketch", &"masterstroke"]:
		_catalog.add_card(_card(card_id, CardDefinition.Kind.ABILITY, EffectDefinition.Type.INTENTION, DoNothingEffect.new(), &""))
	var state: GameState = _main_phase_state()

	# When Player 1 is not Ascended, then is
	var normal_values: Array = _option_values(_chain.play_or_pass_question(state, 0))
	state.players[0].is_ascended = true
	var ascended_values: Array = _option_values(_chain.play_or_pass_question(state, 0))

	# Then the Normal side is offered first, and the Ascended side in its place after
	assert_eq(normal_values, [_play(&"brushwork"), _play(&"sketch"), PASS], "Before Ascending, the Normal side should be offered.")
	assert_eq(ascended_values, [_play(&"masterstroke"), _play(&"sketch"), PASS],
			"While Ascended, the Ascended side should replace the Normal side, and other cards should stay.")


# --- Helpers ---

func before_each() -> void:
	# Plain-English implementation:
	# 1. Make a fresh inline card catalog.
	# 2. Add two plain Artists whose card is the mark.
	# 3. Add the mark and strike Intentions; the dodge, brace, ponder and overdraw Action
	#    Reactions; and the guard and ward Ability Reactions of the second Artist.
	# 4. Build the effect runner and the chain rules over that catalog.
	_catalog = InlineCardCatalog.new()
	_catalog.add_artist(_composition.plain_artist(&"first_artist", &"mark"))
	_catalog.add_artist(_composition.plain_artist(&"second_artist", &"mark"))
	_catalog.add_card(_card(&"mark", CardDefinition.Kind.ACTION, EffectDefinition.Type.INTENTION, MarkEffect.new(), &""))
	_catalog.add_card(_card(&"strike", CardDefinition.Kind.ACTION, EffectDefinition.Type.INTENTION, StrikeEffect.new(), &""))
	_catalog.add_card(_card(&"dodge", CardDefinition.Kind.ACTION, EffectDefinition.Type.REACTION, DodgeEffect.new(), &""))
	_catalog.add_card(_card(&"brace", CardDefinition.Kind.ACTION, EffectDefinition.Type.REACTION, DoNothingEffect.new(), &""))
	_catalog.add_card(_card(&"guard", CardDefinition.Kind.ABILITY, EffectDefinition.Type.REACTION, GuardEffect.new(), &"second_artist"))
	_catalog.add_card(_card(&"ward", CardDefinition.Kind.ABILITY, EffectDefinition.Type.REACTION, DoNothingEffect.new(), &"second_artist"))
	_catalog.add_card(_card(&"ponder", CardDefinition.Kind.ACTION, EffectDefinition.Type.REACTION, PonderEffect.new(), &""))
	_catalog.add_card(_card(&"overdraw", CardDefinition.Kind.ACTION, EffectDefinition.Type.REACTION, OverdrawEffect.new(), &""))
	_runner = _composition.build_effect_runner(_catalog)
	_chain = _composition.build_chain_rules(_catalog, _runner)


## Main phase of turn 1, Player 1 the Turn Player, with Player 1's Artist (unit 1)
## at (2, 1) and Player 2's Artist (unit 2) at (2, 4). Nothing is asked yet.
func _main_phase_state() -> GameState:
	# Plain-English implementation:
	# 1. Start from the two-player example state.
	# 2. Put Player 1's refreshed Artist (unit 1) at (2, 1) and Player 2's (unit 2) at (2, 4).
	# 3. Set the next unit id to 3 and return the state.
	var state: GameState = _examples.two_player_state()
	state.units[1] = _examples.unit(1, 0, &"first_artist", Unit.Kind.ARTIST, Vector2i(2, 1), false, {})
	state.units[2] = _examples.unit(2, 1, &"second_artist", Unit.Kind.ARTIST, Vector2i(2, 4), false, {})
	state.next_unit_id = 3
	return state


## Asks Player 1, who plays the mark and targets (2, 4).
func _start_with_mark(state: GameState) -> GameState:
	# Plain-English implementation:
	# 1. Start the chain with the mark.
	return _start_with(state, &"mark")


## Asks Player 1, who plays `card_id` (a mark or a strike) and targets (2, 4).
func _start_with(state: GameState, card_id: StringName) -> GameState:
	# Plain-English implementation:
	# 1. Ask Player 1 whether to play or pass.
	# 2. Answer by playing `card_id`.
	# 3. Answer its cost's zone question with (2, 4) and return the resulting state.
	var events: Array[GameEvent] = []
	var asked: GameState = _chain.ask_play_or_pass(state, 0)
	var paying: GameState = _answer(asked, _option_index(asked, card_id), events)
	return _answer(paying, MARK_TARGETS.find(Vector2i(2, 4)), events)


## Whoever has priority plays a dodge and chooses RIGHT.
func _play_dodge(state: GameState, events: Array[GameEvent]) -> GameState:
	# Plain-English implementation:
	# 1. Answer the pending question by playing the dodge.
	# 2. Answer the direction question with RIGHT and return the resulting state.
	var paying: GameState = _answer(state, _option_index(state, &"dodge"), events)
	return _answer(paying, DIRECTION_RIGHT, events)


## What RulesEngine.apply_answer does for the chain: answer the pending
## question with option `option_index` and carry on.
func _answer(state: GameState, option_index: int, events: Array[GameEvent]) -> GameState:
	# Plain-English implementation:
	# 1. Work on a copy of the state.
	# 2. If an effect resolution is open, re-run it with the new answer and collect its events.
	# 3. If it paused on another question, return that state; otherwise tell the chain rules
	#    the resolution finished.
	# 4. With no open resolution, hand the chosen option of the pending play-or-pass
	#    question to the chain rules for its answering player.
	var working: GameState = state.copy()
	if working.open_resolution != null:
		var record: ResolutionRecord = _examples.with_answer(working.open_resolution, option_index)
		var outcome: ResolutionOutcome = _runner.run(record)
		events.append_array(outcome.new_events)
		if not outcome.is_finished:
			return outcome.resulting_state
		return _chain.resolution_finished(outcome.resulting_state, record, events)
	var question: PendingChoice = working.pending_choice
	return _chain.apply_play_or_pass(working, question.options[option_index], question.answering_player, events)


## A state whose chain holds 5 braces, Player 2 asked.
func _full_chain_state() -> GameState:
	# Plain-English implementation:
	# 1. Start from the main phase state and give Player 2 a brace in hand.
	# 2. Fill every slot of a standard chain with a brace: odd slots owned by Player 2,
	#    even slots by Player 1.
	# 3. Return the state.
	var state: GameState = _main_phase_state()
	state.players[1].hand.assign([&"brace"])
	for slot_number: int in range(1, Chain.STANDARD_CAPACITY + 1):
		var slot: ChainSlot = ChainSlot.new()
		slot.index = slot_number
		slot.owner_player = slot_number % 2
		slot.source = EffectReference.from_dict(_play(&"brace"))
		state.chain.slots.append(slot)
	return state


func _card(card_id: StringName, kind: CardDefinition.Kind, type: EffectDefinition.Type, behaviour: CardEffect, unit_definition_id: StringName) -> CardDefinition:
	# Plain-English implementation:
	# 1. Make a card definition with `behaviour` as its single effect.
	# 2. Set its kind, 1 copy for an Action card or none for an Ability card, and its unit
	#    definition.
	# 3. Set its effect's type and return the card.
	var definition: CardDefinition = _examples.card_with_effect(card_id, behaviour)
	definition.kind = kind
	definition.copies = 1 if kind == CardDefinition.Kind.ACTION else 0
	definition.unit_definition_id = unit_definition_id
	definition.effects[0].type = type
	return definition


func _play(card_id: StringName) -> Dictionary:
	# Plain-English implementation:
	# 1. Return the play value for `card_id` with no unit attached.
	return _play_for_unit(card_id, EffectReference.NO_UNIT)


func _play_for_unit(card_id: StringName, unit_id: int) -> Dictionary:
	# Plain-English implementation:
	# 1. Return a play-or-pass value that plays the first effect of `card_id` for `unit_id`.
	return {"card_id": card_id, "effect_index": 0, "unit_id": unit_id, "play_or_pass": ChainRules.PlayOrPass.PLAY}


func _option_index(state: GameState, card_id: StringName) -> int:
	# Plain-English implementation:
	# 1. Return the index of the first pending option naming `card_id`.
	# 2. If none does, fail the test and return -1.
	for option_index: int in range(state.pending_choice.options.size()):
		if state.pending_choice.options[option_index].value.get("card_id") == card_id:
			return option_index
	fail_test("%s should be among the options." % card_id)
	return -1


func _pass_index(state: GameState) -> int:
	# Plain-English implementation:
	# 1. Return the index of the last pending option, which is the pass.
	return state.pending_choice.options.size() - 1


func _option_values(question: PendingChoice) -> Array:
	# Plain-English implementation:
	# 1. Collect each option's value, in order, and return the list.
	var values: Array = []
	for option: ChoiceOption in question.options:
		values.append(option.value)
	return values


## Each slot as [slot number, owner, card id], in slot order.
func _slots(state: GameState) -> Array:
	# Plain-English implementation:
	# 1. Walk the chain's slot numbers from 1 to its capacity.
	# 2. For each filled slot, record [slot number, owner, card id].
	# 3. Return the list.
	var described: Array = []
	for slot_number: int in range(1, state.chain.capacity + 1):
		var slot: ChainSlot = state.chain.slot_at(slot_number)
		if slot != null:
			described.append([slot.index, slot.owner_player, slot.source.card_id])
	return described


## The chain's own events, and any exhaustion, as [kind name, public details].
## The resolution's own events: each slot announcing itself, the exhaustion
## the mark causes, and each slot finishing, as [kind name, public details].
func _resolution_events(events: Array[GameEvent]) -> Array:
	# Plain-English implementation:
	# 1. Keep CHAIN_SLOT_RESOLVING, UNIT_EXHAUSTED and CHAIN_SLOT_RESOLVED, in
	#    order, as [kind name, public details].
	var kinds: Array[GameEvent.Kind] = [GameEvent.Kind.CHAIN_SLOT_RESOLVING, GameEvent.Kind.UNIT_EXHAUSTED, GameEvent.Kind.CHAIN_SLOT_RESOLVED]
	var described: Array = []
	for event: GameEvent in events:
		if kinds.has(event.kind):
			described.append([GameEvent.Kind.keys()[event.kind], event.public_details])
	return described


func _chain_events(events: Array[GameEvent]) -> Array:
	# Plain-English implementation:
	# 1. List the kinds to keep: the chain's own events, unit exhaustion and phase changes.
	# 2. Turn each event of those kinds into [kind name, public details], in order, and
	#    return the list.
	var chain_kinds: Array[GameEvent.Kind] = [
		GameEvent.Kind.CARD_PLAYED_TO_CHAIN, GameEvent.Kind.PRIORITY_PASSED,
		GameEvent.Kind.CHAIN_RESOLUTION_STARTED, GameEvent.Kind.CHAIN_SLOT_RESOLVED,
		GameEvent.Kind.CHAIN_CLEARED, GameEvent.Kind.UNIT_EXHAUSTED,
		GameEvent.Kind.PHASE_CHANGED,
	]
	var described: Array = []
	for event: GameEvent in events:
		if chain_kinds.has(event.kind):
			described.append([GameEvent.Kind.keys()[event.kind], event.public_details])
	return described
