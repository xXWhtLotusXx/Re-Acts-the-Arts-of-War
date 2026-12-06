extends GutTest

## The Dancer's cards and passives (step 2.4), played through the real rules
## engine with the real card data. Each test quotes its card and includes a case
## where the card should not do something (vetting rule V6). His opponent is a
## plain Artist; where a test needs the opponent to move him, it gives the
## opponent an inline Reaction that does.

const PLAYER_ONE: int = 0
const PLAYER_TWO: int = 1
const DANCER: StringName = &"dancer"
const THE_DANCER: StringName = &"dancer.the_dancer"
const GOLDEN: StringName = &"dancer.dancing_fish_golden"
const MAGENTA: StringName = &"dancer.dancing_fish_magenta"
const CYAN: StringName = &"dancer.dancing_fish_cyan"
const PIVOTING_STEP: StringName = &"dancer.pivoting_step"
const DIVING_STEP: StringName = &"dancer.diving_step"
const CALLING_STEP: StringName = &"dancer.calling_step"
const CONVERGING_STEP: StringName = &"dancer.converging_step"
const SHOVE: StringName = &"opponent.shove"
const SCALE: StringName = &"scale"
const FRENZY: StringName = &"frenzy"
const HIM: int = 1
const OPPONENT: int = 2
const FAR_CORNER: Vector2i = Vector2i(0, 5)

var _table: CardTable
var _examples: StateExamples = StateExamples.new()


## The opponent's test Reaction: "Move the Dancer 1 space RIGHT."
class ShoveTheDancerRight extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Always payable.
		return true

	func pay_cost(_context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Nothing to pay.
		pass

	func resolve(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Move the other player's Artist (the Dancer) 1 space RIGHT.
		context.move_unit(context.artist_unit_id(1 - context.controlling_player()), Direction.Kind.RIGHT, 1)


## The opponent's test passive, standing in for a mural like the Journey Mural:
## whenever the other player's Artist moves into (3, 2), it moves him 1 space
## TOWARD_PLAYER_TWO.
class PushesHimOnFromThreeTwo extends TriggerCondition:
	func fires_on(event: GameEvent, state: GameState, owner_player: int) -> bool:
		# Plain-English implementation:
		# 1. Fire on a UNIT_MOVED event whose unit is the other player's Artist and
		#    whose destination is (3, 2).
		if event.kind != GameEvent.Kind.UNIT_MOVED or event.public_details["to"] != Vector2i(3, 2):
			return false
		var moved: Unit = state.units.get(event.public_details["unit_id"])
		return moved != null and moved.owner_player != owner_player and moved.kind == Unit.Kind.ARTIST

	func triggered_behaviour() -> CardEffect:
		# Plain-English implementation:
		# 1. Return a new behaviour that pushes him on.
		return PushHimOn.new()


class PushHimOn extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Never played; it only runs when its passive fires.
		return false

	func pay_cost(_context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Nothing to pay.
		pass

	func resolve(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Move the other player's Artist 1 space TOWARD_PLAYER_TWO.
		context.move_unit(context.artist_unit_id(1 - context.controlling_player()), Direction.Kind.TOWARD_PLAYER_TWO, 1)


func before_each() -> void:
	# Plain-English implementation:
	# 1. Set up a fresh table with the Dancer's real cards.
	# 2. Add the opponent's shove Reaction to its catalog.
	_table = CardTable.new(DANCER)
	var shove: CardDefinition = _examples.card_with_effect(SHOVE, ShoveTheDancerRight.new())
	shove.effects[0].type = EffectDefinition.Type.REACTION
	shove.copies = 1
	_table.catalog.add_card(shove)


# Card: SET UP "Place 1 **Scale** token in each of my 3 adjacent zones."
func test_setup_places_a_scale_next_to_him() -> void:
	# Given a new match, the Dancer as Player 2 on (2, 5)
	var started: StepResult = _table.rules.start_match(MatchSetup.new(CardTable.OPPONENT_ARTIST, DANCER, 7, RuleSettings.new(RuleSettings.FirstPlayerSelection.PLAYER_ONE)))
	# When setup runs
	var scales: Dictionary = _scales_on_board(started.state)
	# Then (1, 5), (3, 5) and (2, 4) each hold 1 Scale, and no other zone does
	assert_eq(scales, {Vector2i(2, 4): 1, Vector2i(1, 5): 1, Vector2i(3, 5): 1}, "One Scale should sit in each zone next to him, and nowhere else.")


# Passive: "Whenever I move or am moved, place a **Scale** token in every zone I
# move out of, jump over, or pass through."
func test_he_leaves_scales_wherever_he_moves_or_is_moved() -> void:
	# Given the Dancer at (2, 2) with a unit at (3, 2) and (4, 2) empty beyond
	var state: GameState = _table.main_phase(Vector2i(2, 2), Vector2i(3, 2))
	# When he Jumps RIGHT over (3, 2) to (4, 2) (his A's first Jump)
	state = _table.pass_until_resolved(_table.play(_table.ask(state), THE_DANCER, 0, HIM))
	state = _table.answer(state, {"direction": Direction.Kind.RIGHT})
	# Then (2, 2) and (3, 2) each gain a Scale
	assert_eq(state.units[HIM].zone, Vector2i(4, 2), "He should land beyond the unit.")
	assert_eq(_scales_on_board(state), {Vector2i(2, 2): 1, Vector2i(3, 2): 1}, "He should leave a Scale where he left and where he jumped over.")

	# And when an opponent's effect moves him, he still leaves a Scale behind
	var shoved: GameState = _table.main_phase(Vector2i(2, 2), FAR_CORNER)
	shoved.players[PLAYER_ONE].hand.assign([DIVING_STEP])
	shoved.players[PLAYER_TWO].hand.assign([SHOVE])
	shoved = _table.play(_table.ask(shoved), DIVING_STEP, 0)
	shoved = _table.pass_until_resolved(_table.play(shoved, SHOVE, 0))
	assert_eq(shoved.units[HIM].zone, Vector2i(3, 2), "The opponent's Reaction should move him.")
	assert_eq(_scales_on_board(shoved), {Vector2i(2, 2): 1}, "Being moved leaves a Scale too.")

	# And when he swaps, only the zone he left gains one (ruling R26), and the
	#   unit he swapped with, though it moved, leaves none
	var swapping: GameState = _table.main_phase(Vector2i(2, 2), Vector2i(2, 3))
	var opener: int = _table.place(swapping, PLAYER_ONE, MAGENTA, Unit.Kind.SUMMON, Vector2i(4, 0), 0)
	swapping.players[PLAYER_ONE].hand.assign([PIVOTING_STEP])
	swapping = _open_the_chain_with_a_fish_jump(swapping, opener)
	swapping = _table.pass_until_resolved(_table.play(swapping, PIVOTING_STEP, 0))
	swapping = _table.answer(swapping, {"unit_id": OPPONENT})
	assert_eq(_scales_on_board(swapping), {Vector2i(2, 2): 1}, "A swap leaves one Scale, where he left.")


# Passive: "When a zone has 3 **Scales**, immediately remove them, then choose
# to either summon a **Dancing Fish** or deal 1 damage to that zone."
func test_a_third_scale_summons_a_fish_or_deals_damage() -> void:
	# Given an empty zone holding 2 Scales that the Dancer is about to leave
	var state: GameState = _table.main_phase(Vector2i(2, 2), FAR_CORNER)
	_set_scales(state, Vector2i(2, 2), 2)
	# When he moves out of it and chooses to summon
	state = _table.pass_until_resolved(_table.play(_table.ask(state), THE_DANCER, 0, HIM))
	state = _table.answer(state, {"direction": Direction.Kind.RIGHT})
	assert_eq(state.pending_choice.kind, PendingChoice.Kind.CHOOSE_YES_OR_NO, "The third Scale should ask at once.")
	state = _table.answer(state, {"yes": true})
	# Then the zone holds no Scales and the golden Fish stands there
	assert_eq(_scales_on_board(state), {}, "The three Scales should be removed.")
	assert_eq(_unit_in(state, Vector2i(2, 2)).definition_id, GOLDEN, "The first free Fish should be summoned there.")

	# And when the zone is occupied by an opponent's unit and he chooses damage,
	#   that unit is hit
	var hit: GameState = _swap_onto_two_scales()
	hit = _table.answer(hit, {"yes": false})
	assert_eq(hit.players[PLAYER_TWO].damage, 1, "The opponent who just entered should be hit.")
	# But choosing summon there fails, and nobody is hit
	var crowded: GameState = _swap_onto_two_scales()
	crowded = _table.answer(crowded, {"yes": true})
	assert_eq(crowded.players[PLAYER_TWO].damage, 0, "Choosing the summon deals no damage.")
	assert_eq(_unit_in(crowded, Vector2i(2, 2)).unit_id, OPPONENT, "The summon fails in an occupied zone.")
	assert_eq(_scales_on_board(crowded), {}, "The Scales are removed either way.")

	# And when an opponent's effect makes the third Scale, the Dancer's player
	#   still answers it
	var shoved: GameState = _table.main_phase(Vector2i(2, 2), FAR_CORNER)
	_set_scales(shoved, Vector2i(2, 2), 2)
	shoved.players[PLAYER_ONE].hand.assign([DIVING_STEP])
	shoved.players[PLAYER_TWO].hand.assign([SHOVE])
	shoved = _table.play(_table.ask(shoved), DIVING_STEP, 0)
	shoved = _table.pass_until_resolved(_table.play(shoved, SHOVE, 0))
	assert_eq(shoved.pending_choice.kind, PendingChoice.Kind.CHOOSE_YES_OR_NO, "The third Scale should ask.")
	assert_eq(shoved.pending_choice.answering_player, PLAYER_ONE, "The Dancer's player chooses.")

	# And a third Scale in a zone he jumps over hits the unit standing there
	var jumped_over: GameState = _table.main_phase(Vector2i(2, 2), Vector2i(3, 2))
	_set_scales(jumped_over, Vector2i(3, 2), 2)
	jumped_over = _table.pass_until_resolved(_table.play(_table.ask(jumped_over), THE_DANCER, 0, HIM))
	jumped_over = _table.answer(jumped_over, {"direction": Direction.Kind.RIGHT})
	jumped_over = _table.answer(jumped_over, {"yes": false})
	assert_eq(jumped_over.players[PLAYER_TWO].damage, 1, "The unit he jumped over should be hit.")

	# And two third Scales in one move act in the order he leaves the zones
	#   (ruling R36): the zone he left first, then the zone he passed
	var two_at_once: GameState = _table.main_phase(Vector2i(0, 2), FAR_CORNER)
	_set_scales(two_at_once, Vector2i(0, 2), 2)
	_set_scales(two_at_once, Vector2i(2, 2), 2)
	two_at_once.players[PLAYER_ONE].hand.assign([DIVING_STEP])
	two_at_once = _table.pass_until_resolved(_table.play(_table.ask(two_at_once), DIVING_STEP, 0))
	two_at_once = _table.answer(two_at_once, {"zone": Vector2i(4, 2)})
	two_at_once = _table.answer(two_at_once, {"yes": true})
	two_at_once = _table.answer(two_at_once, {"yes": true})
	assert_eq(_unit_in(two_at_once, Vector2i(0, 2)).definition_id, GOLDEN, "The zone he left acts first and gets the first Fish.")
	assert_eq(_unit_in(two_at_once, Vector2i(2, 2)).definition_id, MAGENTA, "The zone he passed acts second.")

	# And with all three Fish on the board, choosing the summon fails
	var no_fish: GameState = _table.main_phase(Vector2i(2, 2), FAR_CORNER)
	_set_scales(no_fish, Vector2i(2, 2), 2)
	for fish_index: int in range(3):
		_table.place(no_fish, PLAYER_ONE, [GOLDEN, MAGENTA, CYAN][fish_index], Unit.Kind.SUMMON, Vector2i(fish_index, 4), 0)
	no_fish = _table.pass_until_resolved(_table.play(_table.ask(no_fish), THE_DANCER, 0, HIM))
	no_fish = _table.answer(no_fish, {"direction": Direction.Kind.RIGHT})
	no_fish = _table.answer(no_fish, {"yes": true})
	assert_null(_unit_in(no_fish, Vector2i(2, 2)), "No Fish is left to summon.")


# Card: The Dancer A, "I **Jump** once in any direction. I then **Jump** once
# again in any direction without backtracking." Cost: EXHAUST ME.
func test_the_dancer_a_jumps_twice_without_backtracking() -> void:
	# Given the Dancer at (2, 2) on an empty board
	var state: GameState = _table.main_phase(Vector2i(2, 2), FAR_CORNER)
	# When he plays A and jumps RIGHT, then TOWARD_PLAYER_TWO
	state = _table.pass_until_resolved(_table.play(_table.ask(state), THE_DANCER, 0, HIM))
	state = _table.answer(state, {"direction": Direction.Kind.RIGHT})
	# Then the second question did not offer LEFT (ruling R23)
	var second_offer: Array = _table.option_values(state).map(func(value: Dictionary) -> Direction.Kind: return value["direction"])
	assert_eq(second_offer, [Direction.Kind.TOWARD_PLAYER_TWO, Direction.Kind.TOWARD_PLAYER_ONE, Direction.Kind.RIGHT], "Backtracking LEFT shouldn't be offered.")
	state = _table.answer(state, {"direction": Direction.Kind.TOWARD_PLAYER_TWO})
	# And he is at (3, 3), exhausted, with Scales on (2, 2) and (3, 2)
	assert_eq(state.units[HIM].zone, Vector2i(3, 3), "He should end at (3, 3).")
	assert_true(state.units[HIM].is_exhausted, "EXHAUST ME should exhaust him.")
	assert_eq(_scales_on_board(state), {Vector2i(2, 2): 1, Vector2i(3, 2): 1}, "Each zone he left should hold a Scale.")
	_assert_back_to_his_main_phase(state)

	# But when something moves him after the first Jump, he may go any way
	#   (ruling R23: "as he is no longer backtracking"): here an opponent's
	#   passive pushes him on from (3, 2) to (3, 3)
	_table.catalog.artist(CardTable.OPPONENT_ARTIST).passive_triggers.assign([PushesHimOnFromThreeTwo.new()])
	var pushed: GameState = _table.main_phase(Vector2i(2, 2), FAR_CORNER)
	pushed = _table.pass_until_resolved(_table.play(_table.ask(pushed), THE_DANCER, 0, HIM))
	pushed = _table.answer(pushed, {"direction": Direction.Kind.RIGHT})
	assert_eq(pushed.units[HIM].zone, Vector2i(3, 3), "The passive should have pushed him on.")
	assert_eq(_table.option_values(pushed).size(), 4, "After being moved, all four directions should be offered.")
	_table.catalog.artist(CardTable.OPPONENT_ARTIST).passive_triggers.clear()

	# And when the first Jump fails at the edge, all four are offered too
	var edge: GameState = _table.main_phase(Vector2i(4, 2), FAR_CORNER)
	edge = _table.pass_until_resolved(_table.play(_table.ask(edge), THE_DANCER, 0, HIM))
	edge = _table.answer(edge, {"direction": Direction.Kind.RIGHT})
	assert_eq(edge.units[HIM].zone, Vector2i(4, 2), "A Jump off the board fails.")
	assert_eq(_table.option_values(edge).size(), 4, "A failed Jump isn't backtracked from.")


# Card: The Dancer B, "Progress my **Masterpiece**. I **Jump** once in any
# direction." Cost: EXHAUST ME.
func test_the_dancer_b_progresses_and_jumps() -> void:
	# Given an empty Masterpiece zone
	var state: GameState = _table.main_phase(Vector2i(2, 2), FAR_CORNER)
	# When he plays B, places a card, then jumps LEFT
	state = _table.pass_until_resolved(_table.play(_table.ask(state), THE_DANCER, 1, HIM))
	state = _table.answer(state, {"progress": MasterpieceRules.Progress.PLACE, "slot": 0, "card_position": 0})
	state = _table.answer(state, {"direction": Direction.Kind.LEFT})
	# Then his card is in the zone and he moved left, leaving a Scale
	assert_eq(state.masterpiece.slot_owner[0], PLAYER_ONE, "His Masterpiece card should be placed.")
	assert_eq(state.units[HIM].zone, Vector2i(1, 2), "He should jump left.")
	assert_eq(_scales_on_board(state), {Vector2i(2, 2): 1}, "He should leave a Scale behind.")
	_assert_back_to_his_main_phase(state)

	# And when he is exhausted, B is not offered
	var tired: GameState = _table.main_phase(Vector2i(2, 2), FAR_CORNER)
	tired.units[HIM].is_exhausted = true
	assert_false(_table.offers(_table.ask(tired), THE_DANCER, 1, HIM), "An exhausted Dancer can't pay EXHAUST ME.")


# Card: The Dancer Ascended (Passive), "When I **Ascend**, Place 3 **Frenzy**
# tokens on me, then **Descend** me. I cannot have more than 5 **Frenzy**
# tokens."
func test_ascending_gives_frenzy_then_descends() -> void:
	# Given the Dancer carrying 0 Frenzy
	# When he completes his Masterpiece
	var state: GameState = _complete_his_masterpiece(0)
	# Then he carries 3 Frenzy and is no longer Ascended
	assert_eq(state.units[HIM].tokens.get(FRENZY, 0), 3, "Ascending should place 3 Frenzy on him.")
	assert_false(state.players[PLAYER_ONE].is_ascended, "He should Descend at once.")
	# And carrying 4 Frenzy when he Ascends, he ends with 5, not 7 (his pool of
	#   5 Frenzy enforces this as well as the printed cap, so this case can't
	#   tell the two apart; it guards the outcome)
	var capped: GameState = _complete_his_masterpiece(4)
	assert_eq(capped.units[HIM].tokens.get(FRENZY, 0), 5, "He can't carry more than 5 Frenzy.")

	# And Ascending in his Masterpiece phase (a passive queued by the phase
	#   rules) works the same way
	var phase: GameState = _table.main_phase(Vector2i(2, 2), FAR_CORNER)
	_one_card_from_complete(phase)
	phase.phase = Phase.Kind.MASTERPIECE
	phase.phase_step = 0
	phase = _table.advance(phase)
	phase = _table.answer(phase, {"progress": MasterpieceRules.Progress.PLACE, "slot": 2, "card_position": 2})
	assert_eq(phase.units[HIM].tokens.get(FRENZY, 0), 3, "Ascending in the Masterpiece phase should place 3 Frenzy.")
	assert_false(phase.players[PLAYER_ONE].is_ascended, "He should Descend at once.")


# Card: Dancing Fish, "I **Jump** once in the chosen direction. I may then
# spend 1 of the Dancer's **Frenzy** tokens to deal 1 damage to an adjacent
# zone." Cost: EXHAUST ME / CHOOSE A DIRECTION.
func test_a_dancing_fish_jumps_and_may_spend_frenzy_to_hit() -> void:
	# Given a Fish next to the opponent after its jump, and the Dancer carrying
	#   1 Frenzy
	var state: GameState = _table.main_phase(Vector2i(0, 0), Vector2i(4, 4))
	state.units[HIM].tokens[FRENZY] = 1
	var fish: int = _table.place(state, PLAYER_ONE, GOLDEN, Unit.Kind.SUMMON, Vector2i(2, 4), 0)
	# When it jumps and spends the Frenzy on the opponent's zone
	state = _table.play(_table.ask(state), GOLDEN, 0, fish)
	state = _table.pass_until_resolved(_table.answer(state, {"direction": Direction.Kind.RIGHT}))
	state = _table.answer(state, {"yes": true})
	state = _table.answer(state, {"zone": Vector2i(4, 4)})
	# Then the opponent takes 1 damage and the Dancer carries 0 Frenzy
	assert_eq(state.units[fish].zone, Vector2i(3, 4), "The Fish should jump right.")
	assert_eq(state.players[PLAYER_TWO].damage, 1, "The Frenzy should buy 1 damage.")
	assert_eq(state.units[HIM].tokens.get(FRENZY, 0), 0, "The Frenzy should be spent.")
	_assert_back_to_his_main_phase(state)

	# And when he declines to spend it, nobody is hit and the Frenzy stays
	var declined: GameState = _table.main_phase(Vector2i(0, 0), Vector2i(4, 4))
	declined.units[HIM].tokens[FRENZY] = 1
	var declined_fish: int = _table.place(declined, PLAYER_ONE, GOLDEN, Unit.Kind.SUMMON, Vector2i(2, 4), 0)
	declined = _table.play(_table.ask(declined), GOLDEN, 0, declined_fish)
	declined = _table.pass_until_resolved(_table.answer(declined, {"direction": Direction.Kind.RIGHT}))
	declined = _table.answer(declined, {"yes": false})
	assert_eq(declined.players[PLAYER_TWO].damage, 0, "Declining should deal no damage.")
	assert_eq(declined.units[HIM].tokens.get(FRENZY, 0), 1, "Declining should keep the Frenzy.")

	# And with no Frenzy on the Dancer, it jumps but isn't asked to hit
	var calm: GameState = _table.main_phase(Vector2i(0, 0), Vector2i(4, 4))
	var calm_fish: int = _table.place(calm, PLAYER_ONE, GOLDEN, Unit.Kind.SUMMON, Vector2i(2, 4), 0)
	calm = _table.play(_table.ask(calm), GOLDEN, 0, calm_fish)
	calm = _table.pass_until_resolved(_table.answer(calm, {"direction": Direction.Kind.RIGHT}))
	assert_eq(calm.units[calm_fish].zone, Vector2i(3, 4), "The Fish should still jump.")
	_assert_back_to_his_main_phase(calm)


# Card: Pivoting Step, "I swap with an adjacent **Artist or Summon** up to 3
# consecutive times. I cannot swap with the same **Artist or Summon** twice."
func test_pivoting_step_swaps_up_to_three_times_never_the_same_unit_twice() -> void:
	# Given the Dancer at (2, 2) with the opponent next to him at (2, 3), and a
	#   Fish at (2, 4) that is next to (2, 3)
	var state: GameState = _table.main_phase(Vector2i(2, 2), Vector2i(2, 3))
	var fish: int = _table.place(state, PLAYER_ONE, GOLDEN, Unit.Kind.SUMMON, Vector2i(2, 4), 0)
	var opener: int = _table.place(state, PLAYER_ONE, MAGENTA, Unit.Kind.SUMMON, Vector2i(4, 0), 0)
	state.players[PLAYER_ONE].hand.assign([PIVOTING_STEP])
	state = _open_the_chain_with_a_fish_jump(state, opener)
	# When he swaps with the first, then the second
	state = _table.pass_until_resolved(_table.play(state, PIVOTING_STEP, 0))
	state = _table.answer(state, {"unit_id": OPPONENT})
	# Then the first unit is not offered again after the first swap
	assert_eq(_table.option_values(state), [{"unit_id": fish}, {"done": true}] as Array[Dictionary], "The opponent he already swapped with shouldn't be offered again.")
	state = _table.answer(state, {"unit_id": fish})
	# And each swap leaves a Scale only in the zone he left (ruling R26)
	assert_eq(state.units[HIM].zone, Vector2i(2, 4), "He should end where the Fish was.")
	assert_eq(state.units[OPPONENT].zone, Vector2i(2, 2), "The opponent should be where he started.")
	assert_eq(state.units[fish].zone, Vector2i(2, 3), "The Fish should be where the opponent was.")
	assert_eq(_scales_on_board(state), {Vector2i(2, 2): 1, Vector2i(2, 3): 1}, "Only the zones he left should hold Scales.")

	# And he swaps at most 3 times: with a fourth unit next to him after the
	#   third swap, he isn't offered it (his own A opens the chain here)
	var chain_of_four: GameState = _table.main_phase(Vector2i(2, 2), Vector2i(2, 3))
	_table.place(chain_of_four, PLAYER_ONE, GOLDEN, Unit.Kind.SUMMON, Vector2i(2, 4), 0)
	_table.place(chain_of_four, PLAYER_ONE, MAGENTA, Unit.Kind.SUMMON, Vector2i(2, 5), 0)
	_table.place(chain_of_four, PLAYER_ONE, CYAN, Unit.Kind.SUMMON, Vector2i(1, 5), 0)
	chain_of_four.players[PLAYER_ONE].hand.assign([PIVOTING_STEP])
	chain_of_four = _table.play(_table.ask(chain_of_four), THE_DANCER, 0, HIM)
	chain_of_four = _table.answer(chain_of_four, {"play_or_pass": ChainRules.PlayOrPass.PASS})
	chain_of_four = _table.pass_until_resolved(_table.play(chain_of_four, PIVOTING_STEP, 0))
	for swap_partner: Vector2i in [Vector2i(2, 3), Vector2i(2, 4), Vector2i(2, 5)]:
		chain_of_four = _table.answer(chain_of_four, {"unit_id": _unit_in(chain_of_four, swap_partner).unit_id})
	assert_eq(chain_of_four.units[HIM].zone, Vector2i(2, 5), "Three swaps should take him to (2, 5).")
	assert_eq(chain_of_four.pending_choice.kind, PendingChoice.Kind.CHOOSE_DIRECTION, "No fourth swap: the chain moves on to his A.")

	# And choosing Done at once swaps nothing
	var done_at_once: GameState = _table.main_phase(Vector2i(2, 2), Vector2i(2, 3))
	var done_opener: int = _table.place(done_at_once, PLAYER_ONE, MAGENTA, Unit.Kind.SUMMON, Vector2i(4, 0), 0)
	done_at_once.players[PLAYER_ONE].hand.assign([PIVOTING_STEP])
	done_at_once = _open_the_chain_with_a_fish_jump(done_at_once, done_opener)
	done_at_once = _table.pass_until_resolved(_table.play(done_at_once, PIVOTING_STEP, 0))
	done_at_once = _table.answer(done_at_once, {"done": true})
	assert_eq(done_at_once.units[HIM].zone, Vector2i(2, 2), "Done should leave him where he was.")
	assert_eq(_scales_on_board(done_at_once), {}, "Done should leave no Scale.")


# Card: Diving Step, "I move to an unoccupied zone in my row or column. This
# movement is not blocked by other **Artists and Summons**."
func test_diving_step_teleports_along_a_line_leaving_scales() -> void:
	# Given the Dancer at (0, 2) and a unit at (2, 2)
	var state: GameState = _table.main_phase(Vector2i(0, 2), Vector2i(2, 2))
	state.players[PLAYER_ONE].hand.assign([DIVING_STEP])
	state = _table.pass_until_resolved(_table.play(_table.ask(state), DIVING_STEP, 0))
	# Then occupied zones, and zones off his row and column, aren't offered
	assert_eq(_zones_offered(state), [Vector2i(0, 0), Vector2i(0, 1), Vector2i(1, 2), Vector2i(3, 2), Vector2i(4, 2), Vector2i(0, 3), Vector2i(0, 4), Vector2i(0, 5)] as Array[Vector2i],
			"Only unoccupied zones in his row and column should be offered.")
	# When he dives to (4, 2)
	state = _table.answer(state, {"zone": Vector2i(4, 2)})
	# Then he is at (4, 2), and (0, 2), (1, 2), (2, 2) and (3, 2) each gain a
	#   Scale (ruling R24)
	assert_eq(state.units[HIM].zone, Vector2i(4, 2), "He should arrive past the unit in the way.")
	assert_eq(_scales_on_board(state), {Vector2i(0, 2): 1, Vector2i(1, 2): 1, Vector2i(2, 2): 1, Vector2i(3, 2): 1}, "He should leave a Scale in every zone he left or passed.")


# Card: Calling Step, "Choose another **Artist or Summon** in my row or column
# and make it **Jump** once towards me. I **Jump** once in any direction."
func test_calling_step_pulls_a_unit_over_him_then_he_jumps() -> void:
	# Given the Dancer at (2, 2) and the opponent's Artist at (2, 3), and a
	#   Fish at (4, 4), outside his row and column
	var state: GameState = _table.main_phase(Vector2i(2, 2), Vector2i(2, 3))
	_table.place(state, PLAYER_ONE, GOLDEN, Unit.Kind.SUMMON, Vector2i(4, 4), 0)
	state.players[PLAYER_ONE].hand.assign([CALLING_STEP])
	state = _table.pass_until_resolved(_table.play(_table.ask(state), CALLING_STEP, 0))
	# Then units outside his row and column aren't offered
	assert_eq(_table.option_values(state), [{"unit_id": OPPONENT}] as Array[Dictionary], "Only units in his row or column should be offered.")
	# When Calling Step chooses the opponent, then he jumps LEFT
	state = _table.answer(state, {"unit_id": OPPONENT})
	state = _table.answer(state, {"direction": Direction.Kind.LEFT})
	# Then the opponent jumped over him to (2, 1), and he is at (1, 2)
	assert_eq(state.units[OPPONENT].zone, Vector2i(2, 1), "The opponent should jump over him, towards him.")
	assert_eq(state.units[HIM].zone, Vector2i(1, 2), "He should jump left.")
	assert_eq(_scales_on_board(state), {Vector2i(2, 2): 1}, "Only his own move leaves a Scale.")

	# And a called unit further away moves only to the first empty zone
	#   towards him
	var far: GameState = _table.main_phase(Vector2i(2, 2), Vector2i(2, 5))
	far.players[PLAYER_ONE].hand.assign([CALLING_STEP])
	far = _table.pass_until_resolved(_table.play(_table.ask(far), CALLING_STEP, 0))
	far = _table.answer(far, {"unit_id": OPPONENT})
	assert_eq(far.units[OPPONENT].zone, Vector2i(2, 4), "A Jump stops in the first empty zone.")

	# And with nobody in his row or column, he goes straight to his own Jump
	var alone: GameState = _table.main_phase(Vector2i(2, 2), Vector2i(4, 4))
	alone.players[PLAYER_ONE].hand.assign([CALLING_STEP])
	alone = _table.pass_until_resolved(_table.play(_table.ask(alone), CALLING_STEP, 0))
	assert_eq(alone.pending_choice.kind, PendingChoice.Kind.CHOOSE_DIRECTION, "With no unit to call, he should just Jump.")


# Card: Converging Step, "Remove up to 7 **Scales** from anywhere on the board.
# If 3 or more **Scales** were removed, summon a **Dancing Fish** in the target
# zone. If 7 **Scales** were removed, I also draw 1 card." Cost: TARGET ANY 1
# ZONE CONTAINING A SCALE.
func test_converging_step_removes_scales_to_summon_and_draw() -> void:
	# Given 7 Scales across the board and a target zone holding one of them
	var state: GameState = _scattered_scales()
	state = _table.play(state, CONVERGING_STEP, 0)
	# Then zones without a Scale can't be targeted
	assert_eq(_zones_offered(state), [Vector2i(0, 0), Vector2i(1, 1), Vector2i(3, 3), Vector2i(4, 4)] as Array[Vector2i], "Only zones holding a Scale may be targeted.")
	state = _table.pass_until_resolved(_table.answer(state, {"zone": Vector2i(3, 3)}))
	# When he removes all 7
	for zone: Vector2i in [Vector2i(0, 0), Vector2i(0, 0), Vector2i(1, 1), Vector2i(1, 1), Vector2i(4, 4), Vector2i(4, 4), Vector2i(3, 3)]:
		state = _table.answer(state, {"zone": zone})
	# Then a Fish stands in the target zone (its own Scale was removed too,
	#   ruling R35) and he has drawn 1 card
	assert_eq(_scales_on_board(state), {}, "All 7 Scales should be removed.")
	assert_eq(_unit_in(state, Vector2i(3, 3)).definition_id, GOLDEN, "The first free Fish should be summoned in the target zone.")
	assert_eq(state.players[PLAYER_ONE].hand.size(), 1, "Removing 7 should draw 1 card.")

	# And removing only 2 summons nothing and draws nothing
	var few: GameState = _scattered_scales()
	few = _table.play(few, CONVERGING_STEP, 0)
	few = _table.pass_until_resolved(_table.answer(few, {"zone": Vector2i(3, 3)}))
	few = _table.answer(few, {"zone": Vector2i(0, 0)})
	few = _table.answer(few, {"zone": Vector2i(1, 1)})
	few = _table.answer(few, {"done": true})
	assert_null(_unit_in(few, Vector2i(3, 3)), "2 Scales summon nothing.")
	assert_eq(few.players[PLAYER_ONE].hand.size(), 0, "2 Scales draw nothing.")
	assert_eq(_scales_on_board(few), {Vector2i(0, 0): 1, Vector2i(1, 1): 1, Vector2i(3, 3): 1, Vector2i(4, 4): 2}, "Only the 2 chosen Scales should be removed.")

	# And removing exactly 3 summons but doesn't draw, and neither does 6
	for removed_count: int in [3, 6]:
		var some: GameState = _scattered_scales()
		some = _table.play(some, CONVERGING_STEP, 0)
		some = _table.pass_until_resolved(_table.answer(some, {"zone": Vector2i(3, 3)}))
		for zone: Vector2i in [Vector2i(0, 0), Vector2i(0, 0), Vector2i(1, 1), Vector2i(1, 1), Vector2i(4, 4), Vector2i(4, 4)].slice(0, removed_count):
			some = _table.answer(some, {"zone": zone})
		some = _table.answer(some, {"done": true})
		assert_not_null(_unit_in(some, Vector2i(3, 3)), "%d Scales should summon a Fish." % removed_count)
		assert_eq(some.players[PLAYER_ONE].hand.size(), 0, "%d Scales shouldn't draw a card." % removed_count)

	# And with a unit standing in the target zone, the summon fails
	var blocked: GameState = _scattered_scales()
	_table.place(blocked, PLAYER_ONE, GOLDEN, Unit.Kind.SUMMON, Vector2i(3, 3), 0)
	blocked = _table.play(blocked, CONVERGING_STEP, 0)
	blocked = _table.pass_until_resolved(_table.answer(blocked, {"zone": Vector2i(3, 3)}))
	for zone: Vector2i in [Vector2i(0, 0), Vector2i(0, 0), Vector2i(1, 1)]:
		blocked = _table.answer(blocked, {"zone": zone})
	blocked = _table.answer(blocked, {"done": true})
	assert_eq(_unit_in(blocked, Vector2i(3, 3)).definition_id, GOLDEN, "The Fish already there stays, and no other is summoned.")
	assert_eq(blocked.units.size(), 4, "No new unit should appear.")


# --- Helpers ---

## Plays `fish`'s jump (EXHAUST ME, choosing TOWARD_PLAYER_TWO) and lets the
## opponent pass, so Player 1 holds priority with the chain open and may react.
func _open_the_chain_with_a_fish_jump(state: GameState, fish: int) -> GameState:
	# Plain-English implementation:
	# 1. Ask Player 1, play the Fish's jump and choose TOWARD_PLAYER_TWO.
	# 2. The opponent passes; return the state, Player 1 to answer.
	var definition_id: StringName = state.units[fish].definition_id
	var opened: GameState = _table.play(_table.ask(state), definition_id, 0, fish)
	opened = _table.answer(opened, {"direction": Direction.Kind.TOWARD_PLAYER_TWO})
	return _table.answer(opened, {"play_or_pass": ChainRules.PlayOrPass.PASS})


## The Dancer at (2, 2) on 2 Scales swaps with the opponent at (2, 3), so the
## opponent enters a zone that now holds a third Scale; returns the state at the
## third Scale's question.
func _swap_onto_two_scales() -> GameState:
	# Plain-English implementation:
	# 1. Put the Dancer on (2, 2) holding 2 Scales, the opponent on (2, 3), and an
	#    opening Fish at (4, 0); give him a Pivoting Step.
	# 2. Open the chain with the Fish's jump, play the Pivoting Step, let it
	#    resolve, and swap with the opponent; return the state at the question.
	var state: GameState = _table.main_phase(Vector2i(2, 2), Vector2i(2, 3))
	_set_scales(state, Vector2i(2, 2), 2)
	var opener: int = _table.place(state, PLAYER_ONE, MAGENTA, Unit.Kind.SUMMON, Vector2i(4, 0), 0)
	state.players[PLAYER_ONE].hand.assign([PIVOTING_STEP])
	state = _open_the_chain_with_a_fish_jump(state, opener)
	state = _table.pass_until_resolved(_table.play(state, PIVOTING_STEP, 0))
	return _table.answer(state, {"unit_id": OPPONENT})


## Plays The Dancer B with his mural one card from complete (cards 0 and 1 in
## slots 0 and 1), places card 2 in slot 2, and returns the state at B's jump
## question. He carries `frenzy` Frenzy beforehand.
func _complete_his_masterpiece(frenzy: int) -> GameState:
	# Plain-English implementation:
	# 1. Put his cards 0 and 1 in slots 0 and 1, leaving card 2 in his supply, and
	#    `frenzy` Frenzy on him.
	# 2. Play B, let it resolve, and place card 2 in slot 2; return the state.
	var state: GameState = _table.main_phase(Vector2i(2, 2), FAR_CORNER)
	_one_card_from_complete(state)
	if frenzy > 0:
		state.units[HIM].tokens[FRENZY] = frenzy
	state = _table.pass_until_resolved(_table.play(_table.ask(state), THE_DANCER, 1, HIM))
	return _table.answer(state, {"progress": MasterpieceRules.Progress.PLACE, "slot": 2, "card_position": 2})


## The Dancer far away, a Converging Step in hand, 7 Scales spread over (0, 0),
## (1, 1), (4, 4) (2 each) and (3, 3) (1), and the chain opened by a Fish.
func _scattered_scales() -> GameState:
	# Plain-English implementation:
	# 1. Place the Scales and an opening Fish at (4, 0), and give him the card.
	# 2. Open the chain with the Fish's jump and return the state.
	var state: GameState = _table.main_phase(Vector2i(2, 0), FAR_CORNER)
	_set_scales(state, Vector2i(0, 0), 2)
	_set_scales(state, Vector2i(1, 1), 2)
	_set_scales(state, Vector2i(4, 4), 2)
	_set_scales(state, Vector2i(3, 3), 1)
	var opener: int = _table.place(state, PLAYER_ONE, MAGENTA, Unit.Kind.SUMMON, Vector2i(4, 0), 0)
	state.players[PLAYER_ONE].hand.assign([CONVERGING_STEP])
	return _open_the_chain_with_a_fish_jump(state, opener)


## His cards 0 and 1 in slots 0 and 1, card 2 left in his supply.
func _one_card_from_complete(state: GameState) -> void:
	# Plain-English implementation:
	# 1. Put his cards 0 and 1 in slots 0 and 1, and leave card 2 in his supply.
	state.masterpiece.slot_owner[0] = PLAYER_ONE
	state.masterpiece.slot_card_position[0] = 0
	state.masterpiece.slot_owner[1] = PLAYER_ONE
	state.masterpiece.slot_card_position[1] = 1
	state.players[PLAYER_ONE].masterpiece_supply.assign([2])


func _set_scales(state: GameState, zone: Vector2i, count: int) -> void:
	# Plain-English implementation:
	# 1. Put `count` Scales in the zone.
	state.board.zone_tokens[zone] = {SCALE: count} as Dictionary[StringName, int]


func _scales_on_board(state: GameState) -> Dictionary:
	# Plain-English implementation:
	# 1. Return each zone holding Scales mapped to how many, leaving out empty ones.
	var scales: Dictionary = {}
	for zone: Vector2i in state.board.zone_tokens:
		var count: int = state.board.zone_tokens[zone].get(SCALE, 0)
		if count > 0:
			scales[zone] = count
	return scales


func _assert_back_to_his_main_phase(state: GameState) -> void:
	# Plain-English implementation:
	# 1. Assert the chain is empty and Player 1 is asked to play or pass again,
	#    so no other question was left open.
	assert_true(state.chain.slots.is_empty(), "The chain should have resolved.")
	assert_eq(state.pending_choice.kind, PendingChoice.Kind.PLAY_OR_PASS, "No other question should be left open.")
	assert_eq(state.pending_choice.answering_player, PLAYER_ONE, "It should be his Main phase again.")


func _zones_offered(state: GameState) -> Array[Vector2i]:
	# Plain-English implementation:
	# 1. Return the zone of each pending option, in order.
	var zones: Array[Vector2i] = []
	for value: Dictionary in _table.option_values(state):
		zones.append(value["zone"])
	return zones


func _unit_in(state: GameState, zone: Vector2i) -> Unit:
	# Plain-English implementation:
	# 1. Return the unit standing in `zone`, or null.
	for unit_id: int in state.units:
		if state.units[unit_id].zone == zone:
			return state.units[unit_id]
	return null
