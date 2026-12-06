extends GutTest

## The Calligrapher's cards (step 2.3), played through the real rules engine with
## the real card data. Each test quotes its card and includes a case where the
## card should not do something (vetting rule V6). Her opponent is a plain
## Artist with no passives, so only her cards act.

const PLAYER_ONE: int = 0
const PLAYER_TWO: int = 1
const CALLIGRAPHER: StringName = &"calligrapher"
const THE_CALLIGRAPHER: StringName = &"calligrapher.the_calligrapher"
const ASCENDED: StringName = &"calligrapher.the_calligrapher_ascended"
const BLUE: StringName = &"calligrapher.sealbrush_spirit_blue"
const GREEN: StringName = &"calligrapher.sealbrush_spirit_green"
const PURPLE: StringName = &"calligrapher.sealbrush_spirit_purple"
const YELLOW: StringName = &"calligrapher.sealbrush_spirit_yellow"
const FLOWING_INK: StringName = &"calligrapher.flowing_ink"
const ALIGNING_INK: StringName = &"calligrapher.aligning_ink"
const CLOSING_INK: StringName = &"calligrapher.closing_ink"
const SUMMONING_INK: StringName = &"calligrapher.summoning_ink"
const SHEATHING_RESPITE: StringName = &"calligrapher.sheathing_respite"
const HER: int = 1
const OPPONENT: int = 2
const HER_ZONE: Vector2i = Vector2i(2, 0)
const OPPONENT_ZONE: Vector2i = Vector2i(2, 5)

var _table: CardTable


func before_each() -> void:
	# Plain-English implementation:
	# 1. Set up a fresh table with the Calligrapher's real cards.
	_table = CardTable.new(CALLIGRAPHER)


# Card: SET UP "Summon a **Sealbrush Spirit** in a zone adjacent [adjacent icon]
# to me."
func test_setup_summons_a_spirit_next_to_her() -> void:
	# Given a new match, the Calligrapher as Player 1 on (2, 0)
	var started: StepResult = _table.rules.start_match(MatchSetup.new(CALLIGRAPHER, CardTable.OPPONENT_ARTIST, 7, RuleSettings.new(RuleSettings.FirstPlayerSelection.PLAYER_ONE)))
	var state: GameState = started.state
	# When setup asks where, and she answers (2, 1)
	assert_eq(state.pending_choice.kind, PendingChoice.Kind.CHOOSE_ZONE, "Her setup should ask where to summon.")
	# Then the question offered only (2, 1), (1, 0) and (3, 0), not (2, 2) or any
	#   zone off the board
	assert_eq(_zones_offered(state), [Vector2i(2, 1), Vector2i(1, 0), Vector2i(3, 0)] as Array[Vector2i], "Only the zones adjacent to her should be offered.")
	state = _table.answer(state, {"zone": Vector2i(2, 1)})
	# And the blue Sealbrush Spirit stands refreshed in (2, 1)
	var spirit: Unit = _unit_in(state, Vector2i(2, 1))
	assert_not_null(spirit, "A Spirit should stand in (2, 1).")
	assert_eq(spirit.definition_id, BLUE, "The first free Spirit is the blue one (ruling R29).")
	assert_false(spirit.is_exhausted, "A summon arrives refreshed.")


# Card: The Calligrapher A, "I **Ink** every single **Artist and Summon** on the
# board, including my opponent's **Artists and Summons**." Cost: EXHAUST ME.
func test_the_calligrapher_a_inks_every_unit() -> void:
	# Given the Calligrapher, a Sealbrush Spirit and the opponent's Artist on the
	#   board, none Inked
	var state: GameState = _table.main_phase(HER_ZONE, OPPONENT_ZONE)
	var spirit: int = _table.place(state, PLAYER_ONE, BLUE, Unit.Kind.SUMMON, Vector2i(0, 0), 0)
	# When she plays A
	state = _table.play(_table.ask(state), THE_CALLIGRAPHER, 0, HER)
	state = _table.pass_until_resolved(state)
	# Then she is exhausted and each of the 3 units carries exactly 1 Ink: 3 of
	#   her 20 Ink used, 17 left, with no question asked
	assert_true(state.units[HER].is_exhausted, "EXHAUST ME should exhaust her.")
	for unit_id: int in [HER, OPPONENT, spirit]:
		assert_eq(_ink_on(state, unit_id), 1, "Unit %d should carry exactly 1 Ink." % unit_id)
	assert_eq(_ink_on_board(state), 3, "3 of her 20 Ink should be on the board.")
	_assert_back_to_her_main_phase(state)

	# And when only 2 of her Ink are left for those 3 units, she is asked which
	#   unit gets each one, and the third unit gets none (ruling R32)
	var short: GameState = _table.main_phase(HER_ZONE, OPPONENT_ZONE)
	var soaked: int = _table.place(short, PLAYER_ONE, BLUE, Unit.Kind.SUMMON, Vector2i(0, 0), 18)
	short = _table.pass_until_resolved(_table.play(_table.ask(short), THE_CALLIGRAPHER, 0, HER))
	assert_eq(short.pending_choice.kind, PendingChoice.Kind.CHOOSE_UNIT, "She should choose who gets her last Ink.")
	short = _table.answer(short, {"unit_id": OPPONENT})
	short = _table.answer(short, {"unit_id": soaked})
	assert_eq(_ink_on(short, OPPONENT), 1, "The opponent was chosen and gets 1 Ink.")
	assert_eq(_ink_on(short, soaked), 19, "The Spirit was chosen and gets 1 Ink.")
	assert_eq(_ink_on(short, HER), 0, "With her Ink gone, she gets none.")
	_assert_back_to_her_main_phase(short)

	# And when she is already exhausted, A is not offered
	var tired: GameState = _table.main_phase(HER_ZONE, OPPONENT_ZONE)
	tired.units[HER].is_exhausted = true
	assert_false(_table.offers(_table.ask(tired), THE_CALLIGRAPHER, 0, HER), "An exhausted Calligrapher can't pay EXHAUST ME.")


# Card: The Calligrapher B, "Progress my **Masterpiece**. I summon a
# **Sealbrush Spirit** in an adjacent zone [adjacent icon]." Cost: EXHAUST ME.
func test_the_calligrapher_b_progresses_and_summons() -> void:
	# Given one Spirit already on the board and an empty Masterpiece zone
	var state: GameState = _table.main_phase(HER_ZONE, OPPONENT_ZONE)
	_table.place(state, PLAYER_ONE, BLUE, Unit.Kind.SUMMON, Vector2i(0, 4), 0)
	# When she plays B, places a Masterpiece card, then chooses an empty zone
	#   adjacent to her
	state = _table.pass_until_resolved(_table.play(_table.ask(state), THE_CALLIGRAPHER, 1, HER))
	state = _table.answer(state, {"progress": MasterpieceRules.Progress.PLACE, "slot": 0, "card_position": 0})
	state = _table.answer(state, {"zone": Vector2i(3, 0)})
	# Then her card is in the Masterpiece zone and the green Spirit stands there
	assert_eq(state.masterpiece.slot_owner[0], PLAYER_ONE, "Her Masterpiece card should be placed.")
	assert_eq(_unit_in(state, Vector2i(3, 0)).definition_id, GREEN, "The green Spirit is the first free one.")
	_assert_back_to_her_main_phase(state)

	# And when all four Spirits are already on the board, the progress still
	#   happens and the summon fails without asking for a zone (ruling R29)
	var crowded: GameState = _table.main_phase(HER_ZONE, OPPONENT_ZONE)
	for spirit_index: int in range(4):
		_table.place(crowded, PLAYER_ONE, [BLUE, GREEN, PURPLE, YELLOW][spirit_index], Unit.Kind.SUMMON, Vector2i(spirit_index, 4), 0)
	crowded = _table.pass_until_resolved(_table.play(_table.ask(crowded), THE_CALLIGRAPHER, 1, HER))
	crowded = _table.answer(crowded, {"progress": MasterpieceRules.Progress.PLACE, "slot": 0, "card_position": 0})
	assert_eq(crowded.masterpiece.slot_owner[0], PLAYER_ONE, "The progress should still happen.")
	assert_eq(crowded.units.size(), 6, "With no Spirit left, nothing is summoned.")
	# (and no zone is asked for: she is straight back in her Main phase)
	_assert_back_to_her_main_phase(crowded)


# Card: The Calligrapher Ascended (Reaction), "Each **Inked Sealbrush Spirit**
# deals 1 damage to all adjacent zones [adjacent icon]. This does not damage me
# or my **Summons**. Then remove all **Inked Sealbrush Spirits** and **Descend**
# me." Cost: EXHAUST ME.
func test_the_ascended_calligrapher_detonates_inked_spirits() -> void:
	# Given the Ascended Calligrapher, two Inked Spirits that both touch the
	#   opponent's Artist's zone, one un-Inked Spirit right next to one of them,
	#   and one Inked Spirit next to the Calligrapher
	var state: GameState = _table.main_phase(HER_ZONE, Vector2i(2, 3))
	state.players[PLAYER_ONE].is_ascended = true
	var left_of_opponent: int = _table.place(state, PLAYER_ONE, BLUE, Unit.Kind.SUMMON, Vector2i(1, 3), 1)
	var right_of_opponent: int = _table.place(state, PLAYER_ONE, GREEN, Unit.Kind.SUMMON, Vector2i(3, 3), 1)
	var un_inked: int = _table.place(state, PLAYER_ONE, PURPLE, Unit.Kind.SUMMON, Vector2i(1, 2), 0)
	var beside_her: int = _table.place(state, PLAYER_ONE, YELLOW, Unit.Kind.SUMMON, Vector2i(2, 1), 1)
	# When she plays the Reaction (after the un-Inked Spirit's move opens the chain)
	state = _open_the_chain_with_a_spirit_move(state, un_inked)
	state = _table.pass_until_resolved(_table.play(state, ASCENDED, 2, HER))
	# Then the opponent's Artist takes 2 damage (one hit per Inked Spirit,
	#   ruling R28), the Calligrapher and her Spirits take none, the Inked
	#   Spirits are removed, the un-Inked one stays, and she is no longer
	#   Ascended
	assert_eq(state.players[PLAYER_TWO].damage, 2, "Each Inked Spirit touching the opponent should hit once.")
	assert_eq(state.players[PLAYER_ONE].damage, 0, "This does not damage me.")
	for removed: int in [left_of_opponent, right_of_opponent, beside_her]:
		assert_false(state.units.has(removed), "Inked Spirit %d should be removed." % removed)
	assert_true(state.units.has(un_inked), "The un-Inked Spirit, though next to an Inked one, takes no hit and stays.")
	assert_false(state.players[PLAYER_ONE].is_ascended, "She should Descend.")

	# And when she isn't Ascended, the Reaction isn't offered
	var normal: GameState = _table.main_phase(HER_ZONE, OPPONENT_ZONE)
	var opener: int = _table.place(normal, PLAYER_ONE, BLUE, Unit.Kind.SUMMON, Vector2i(4, 0), 1)
	normal = _open_the_chain_with_a_spirit_move(normal, opener)
	assert_false(_table.offers(normal, ASCENDED, 2, HER), "Only the Ascended side has this Reaction.")


# Card: The Calligrapher Ascended A and B, printed like the Normal side's: "I
# **Ink** every single **Artist and Summon** on the board..." and "Progress my
# **Masterpiece**. I summon a **Sealbrush Spirit** in an adjacent zone." Cost:
# EXHAUST ME.
func test_the_ascended_side_keeps_a_and_b() -> void:
	# Given the Ascended Calligrapher and the opponent's Artist on the board
	var state: GameState = _table.main_phase(HER_ZONE, OPPONENT_ZONE)
	state.players[PLAYER_ONE].is_ascended = true
	# When she plays the Ascended side's A
	var asked: GameState = _table.ask(state)
	# Then the Normal side isn't offered while she is Ascended
	assert_false(_table.offers(asked, THE_CALLIGRAPHER, 0, HER), "The Normal side is set aside while she is Ascended.")
	var inked: GameState = _table.pass_until_resolved(_table.play(asked, ASCENDED, 0, HER))
	# Then both units carry 1 Ink and she is exhausted
	assert_eq(_ink_on(inked, HER), 1, "A should Ink her.")
	assert_eq(_ink_on(inked, OPPONENT), 1, "A should Ink the opponent.")
	assert_true(inked.units[HER].is_exhausted, "EXHAUST ME should exhaust her.")
	# And when she plays the Ascended side's B instead, she progresses and summons
	var progressed: GameState = _table.pass_until_resolved(_table.play(_table.ask(state), ASCENDED, 1, HER))
	progressed = _table.answer(progressed, {"progress": MasterpieceRules.Progress.PLACE, "slot": 0, "card_position": 0})
	progressed = _table.answer(progressed, {"zone": Vector2i(2, 1)})
	assert_eq(progressed.masterpiece.slot_owner[0], PLAYER_ONE, "B should progress her Masterpiece.")
	assert_eq(_unit_in(progressed, Vector2i(2, 1)).definition_id, BLUE, "B should summon a Spirit.")


# Card: Sealbrush Spirit A, "I move 1 space [adjacent icon]." Cost: EXHAUST ME.
func test_sealbrush_spirit_a_moves_one_space() -> void:
	# Given a refreshed Spirit at (1, 1)
	var state: GameState = _table.main_phase(HER_ZONE, OPPONENT_ZONE)
	var spirit: int = _table.place(state, PLAYER_ONE, BLUE, Unit.Kind.SUMMON, Vector2i(1, 1), 0)
	# When its A resolves with the direction RIGHT
	state = _table.pass_until_resolved(_table.play(_table.ask(state), BLUE, 0, spirit))
	state = _table.answer(state, {"direction": Direction.Kind.RIGHT})
	# Then it is at (2, 1), exhausted
	assert_eq(state.units[spirit].zone, Vector2i(2, 1), "The Spirit should move 1 space right.")
	assert_true(state.units[spirit].is_exhausted, "EXHAUST ME should exhaust the Spirit.")
	_assert_back_to_her_main_phase(state)

	# And when the Spirit was removed before its card resolved, nothing moves
	#   (ruling R25): here the Ascended Calligrapher's Reaction removes it
	var removed: GameState = _table.main_phase(HER_ZONE, OPPONENT_ZONE)
	removed.players[PLAYER_ONE].is_ascended = true
	var inked_spirit: int = _table.place(removed, PLAYER_ONE, BLUE, Unit.Kind.SUMMON, Vector2i(1, 1), 1)
	removed = _open_the_chain_with_a_spirit_move(removed, inked_spirit)
	removed = _table.pass_until_resolved(_table.play(removed, ASCENDED, 2, HER))
	assert_false(removed.units.has(inked_spirit), "The Spirit should be gone.")
	_assert_back_to_her_main_phase(removed)


# Card: Sealbrush Spirit B, "If I am **Inked**, I deal 1 damage to the target
# zone [target-zone icon]." Cost: EXHAUST ME / TARGET AN ADJACENT ZONE.
func test_sealbrush_spirit_b_hits_only_when_inked_at_resolution() -> void:
	# Given an Inked Spirit next to the opponent's Artist, targeting its zone
	var state: GameState = _table.main_phase(HER_ZONE, OPPONENT_ZONE)
	var spirit: int = _table.place(state, PLAYER_ONE, BLUE, Unit.Kind.SUMMON, Vector2i(2, 4), 1)
	state = _table.play(_table.ask(state), BLUE, 1, spirit)
	# (only the zones adjacent to the Spirit may be targeted)
	assert_eq(_zones_offered(state), [Vector2i(2, 5), Vector2i(2, 3), Vector2i(1, 4), Vector2i(3, 4)] as Array[Vector2i], "Only adjacent zones may be targeted.")
	state = _table.answer(state, {"zone": OPPONENT_ZONE})
	# When B resolves
	state = _table.pass_until_resolved(state)
	# Then the opponent takes 1 damage
	assert_eq(state.players[PLAYER_TWO].damage, 1, "An Inked Spirit should deal 1 damage.")

	# And when an Aligning Ink resolved first and removed the Spirit's Ink, B
	#   deals no damage ("if they're inked at resolution"): the Ink it places
	#   makes 3, and removing 3 refreshes the Spirit
	var cleaned: GameState = _table.main_phase(HER_ZONE, OPPONENT_ZONE)
	var cleaned_spirit: int = _table.place(cleaned, PLAYER_ONE, BLUE, Unit.Kind.SUMMON, Vector2i(2, 4), 2)
	cleaned.players[PLAYER_ONE].hand.assign([ALIGNING_INK])
	cleaned = _table.play(_table.ask(cleaned), BLUE, 1, cleaned_spirit)
	cleaned = _table.answer(cleaned, {"zone": OPPONENT_ZONE})
	cleaned = _table.answer(cleaned, {"play_or_pass": ChainRules.PlayOrPass.PASS})
	cleaned = _table.pass_until_resolved(_table.play(cleaned, ALIGNING_INK, 0))
	cleaned = _table.answer(cleaned, {"unit_id": cleaned_spirit})
	cleaned = _table.answer(cleaned, {"unit_id": cleaned_spirit, "alignment": AligningInkEffect.Alignment.REFRESH})
	cleaned = _table.pass_until_resolved(cleaned)
	assert_eq(_ink_on(cleaned, cleaned_spirit), 0, "Aligning Ink should have taken the Spirit's Ink.")
	assert_eq(cleaned.players[PLAYER_TWO].damage, 0, "An un-Inked Spirit deals no damage.")


# Card: Sheathing Respite, "I draw 2 cards, then end my turn." Cost: DISCARD 1
# CARD / REMOVE 2 INKS FROM 1 ZONE.
func test_sheathing_respite_draws_two_and_ends_the_turn() -> void:
	# Given a unit carrying 2 Ink and 2 cards in hand
	var state: GameState = _table.main_phase(HER_ZONE, OPPONENT_ZONE)
	state.units[OPPONENT].tokens[&"ink"] = 2
	state.players[PLAYER_ONE].hand.assign([FLOWING_INK, CLOSING_INK])
	# When she plays it, discards one card and takes the 2 Ink
	state = _table.play(_table.ask(state), SHEATHING_RESPITE, 0)
	state = _table.answer(state, {"card_id": FLOWING_INK})
	state = _table.answer(state, {"unit_id": OPPONENT})
	state = _table.pass_until_resolved(state)
	# Then she has drawn 2, the unit has no Ink, and once the chain resolves the
	#   turn passes to the opponent
	assert_eq(state.players[PLAYER_ONE].hand.size(), 3, "One card kept plus two drawn.")
	assert_eq(state.players[PLAYER_ONE].discard_pile, [FLOWING_INK] as Array[StringName], "The discarded card should be in her discard pile.")
	assert_eq(_ink_on(state, OPPONENT), 0, "The 2 Ink should be removed.")
	assert_eq(state.turn_player, PLAYER_TWO, "Her turn should end.")

	# And when no unit carries 2 Ink (only 1 each on two units), it is not
	#   offered (ruling R27)
	var thin: GameState = _table.main_phase(HER_ZONE, OPPONENT_ZONE)
	thin.units[HER].tokens[&"ink"] = 1
	thin.units[OPPONENT].tokens[&"ink"] = 1
	thin.players[PLAYER_ONE].hand.assign([FLOWING_INK])
	assert_false(_table.offers(_table.ask(thin), SHEATHING_RESPITE, 0), "2 Ink must come from one unit.")
	# And with an empty hand there is nothing to discard, so it is not offered
	var empty_handed: GameState = _table.main_phase(HER_ZONE, OPPONENT_ZONE)
	empty_handed.units[OPPONENT].tokens[&"ink"] = 2
	assert_false(_table.offers(_table.ask(empty_handed), SHEATHING_RESPITE, 0), "DISCARD 1 CARD needs a card in hand.")


# Card: Flowing Ink, "**Ink** any 1 **Artist or Summon**. Move all **Inked
# Artists and Summons** 1 space in the chosen direction simultaneously (if they
# are able to do so)." Cost: CHOOSE A DIRECTION.
func test_flowing_ink_moves_all_inked_units_together() -> void:
	# Given Inked units at (1, 1) and (1, 2), an un-Inked unit at (3, 3), and
	#   the direction TOWARD_PLAYER_TWO
	var state: GameState = _table.main_phase(HER_ZONE, OPPONENT_ZONE)
	var back: int = _table.place(state, PLAYER_ONE, BLUE, Unit.Kind.SUMMON, Vector2i(1, 1), 1)
	var front: int = _table.place(state, PLAYER_ONE, GREEN, Unit.Kind.SUMMON, Vector2i(1, 2), 1)
	var plain: int = _table.place(state, PLAYER_ONE, PURPLE, Unit.Kind.SUMMON, Vector2i(3, 3), 0)
	var opener: int = _table.place(state, PLAYER_ONE, YELLOW, Unit.Kind.SUMMON, Vector2i(4, 0), 0)
	state.players[PLAYER_ONE].hand.assign([FLOWING_INK])
	# When Flowing Ink Inks the unit at (3, 3) and resolves
	state = _open_the_chain_with_a_spirit_move(state, opener)
	state = _table.play(state, FLOWING_INK, 0)
	state = _table.answer(state, {"direction": Direction.Kind.TOWARD_PLAYER_TWO})
	state = _table.pass_until_resolved(state)
	state = _table.answer(state, {"unit_id": plain})
	# Then all three move one row up: (1, 2), (1, 3), (3, 4) (ruling R31)
	assert_eq(state.units[back].zone, Vector2i(1, 2), "The back unit should follow into the front unit's zone.")
	assert_eq(state.units[front].zone, Vector2i(1, 3), "The front unit should move 1 space.")
	assert_eq(state.units[plain].zone, Vector2i(3, 4), "The unit just Inked should move too.")
	assert_eq(state.units[HER].zone, HER_ZONE, "Un-Inked units stay.")

	# And an Inked unit with an un-Inked unit in front of it doesn't move
	var blocked: GameState = _table.main_phase(HER_ZONE, OPPONENT_ZONE)
	var stuck: int = _table.place(blocked, PLAYER_ONE, BLUE, Unit.Kind.SUMMON, Vector2i(0, 1), 1)
	_table.place(blocked, PLAYER_ONE, GREEN, Unit.Kind.SUMMON, Vector2i(0, 2), 0)
	var blocked_opener: int = _table.place(blocked, PLAYER_ONE, YELLOW, Unit.Kind.SUMMON, Vector2i(4, 0), 0)
	blocked.players[PLAYER_ONE].hand.assign([FLOWING_INK])
	blocked = _open_the_chain_with_a_spirit_move(blocked, blocked_opener)
	blocked = _table.play(blocked, FLOWING_INK, 0)
	blocked = _table.answer(blocked, {"direction": Direction.Kind.TOWARD_PLAYER_TWO})
	blocked = _table.pass_until_resolved(blocked)
	blocked = _table.answer(blocked, {"unit_id": OPPONENT})
	assert_eq(blocked.units[stuck].zone, Vector2i(0, 1), "An Inked unit behind an un-Inked one should stay.")


# Card: Aligning Ink, "**Ink** any 1 **Artist or Summon**. I may remove 2
# **Ink** from 1 **Artist or Summon** to exhaust it OR remove 3 **Ink** to
# refresh it."
func test_aligning_ink_exhausts_or_refreshes_with_ink() -> void:
	# Given the opponent's refreshed Artist carrying 1 Ink, and a Spirit with 2
	#   Ink that exhausted itself to move (the move opens the chain)
	var state: GameState = _table.main_phase(HER_ZONE, OPPONENT_ZONE)
	state.units[OPPONENT].tokens[&"ink"] = 1
	var self_exhausted: int = _table.place(state, PLAYER_ONE, BLUE, Unit.Kind.SUMMON, Vector2i(4, 0), 2)
	state.players[PLAYER_ONE].hand.assign([ALIGNING_INK])
	state = _open_the_chain_with_a_spirit_move(state, self_exhausted)
	# When Aligning Ink Inks it and removes 2 Ink to exhaust it
	state = _table.pass_until_resolved(_table.play(state, ALIGNING_INK, 0))
	state = _table.answer(state, {"unit_id": OPPONENT})
	# Then a unit that already exhausted itself is not offered to be exhausted
	#   (the card's note)
	assert_false(_table.option_values(state).has({"unit_id": self_exhausted, "alignment": AligningInkEffect.Alignment.EXHAUST}), "A Spirit that exhausted itself can't be exhausted again.")
	state = _table.answer(state, {"unit_id": OPPONENT, "alignment": AligningInkEffect.Alignment.EXHAUST})
	# And the opponent's Artist is exhausted with 0 Ink (the Ink just placed
	#   counted, ruling R30)
	assert_true(state.units[OPPONENT].is_exhausted, "The opponent's Artist should be exhausted.")
	assert_eq(_ink_on(state, OPPONENT), 0, "2 Ink should be removed.")


# Card: Aligning Ink, "...OR remove 3 **Ink** to refresh it." The removal is
# optional ("I may").
func test_aligning_ink_may_refresh_or_do_nothing() -> void:
	# Given an exhausted Spirit with 2 Ink that opens the chain by moving, and the
	#   opponent's refreshed Artist with no Ink
	var state: GameState = _table.main_phase(HER_ZONE, OPPONENT_ZONE)
	var spirit: int = _table.place(state, PLAYER_ONE, BLUE, Unit.Kind.SUMMON, Vector2i(4, 0), 2)
	state.players[PLAYER_ONE].hand.assign([ALIGNING_INK, ALIGNING_INK])
	state = _open_the_chain_with_a_spirit_move(state, spirit)
	# When Aligning Ink Inks the Spirit (3 Ink)
	var aligning: GameState = _table.pass_until_resolved(_table.play(state, ALIGNING_INK, 0))
	aligning = _table.answer(aligning, {"unit_id": spirit})
	# Then only refreshing the Spirit is offered: the opponent's Artist carries
	#   no Ink to remove
	assert_eq(_table.option_values(aligning), [{"unit_id": spirit, "alignment": AligningInkEffect.Alignment.REFRESH}, {"done": true}] as Array[Dictionary],
			"Only the Spirit may be refreshed.")
	# And choosing it removes 3 Ink and refreshes the Spirit
	var refreshed: GameState = _table.answer(aligning, {"unit_id": spirit, "alignment": AligningInkEffect.Alignment.REFRESH})
	assert_false(refreshed.units[spirit].is_exhausted, "The Spirit should be refreshed.")
	assert_eq(_ink_on(refreshed, spirit), 0, "3 Ink should be removed.")
	# But choosing Done leaves the Spirit exhausted with its 3 Ink
	var declined: GameState = _table.answer(aligning, {"done": true})
	assert_true(declined.units[spirit].is_exhausted, "Done should change nothing.")
	assert_eq(_ink_on(declined, spirit), 3, "Done should remove no Ink.")


# Card: Closing Ink, "**Ink** any 1 **Artist or Summon**. I may remove 1 **Ink**
# from 1 **Artist or Summon** to move it 1 space in the chosen direction OR
# remove 3 **ink** to move it 2 spaces in the chosen direction." Cost: CHOOSE A
# DIRECTION.
func test_closing_ink_moves_a_unit_for_ink() -> void:
	# Given a unit carrying 2 Ink at (1, 1) and the direction RIGHT
	var state: GameState = _table.main_phase(HER_ZONE, OPPONENT_ZONE)
	var spirit: int = _table.place(state, PLAYER_ONE, BLUE, Unit.Kind.SUMMON, Vector2i(1, 1), 2)
	state = _play_closing_ink_inking(state, spirit)
	# When Closing Ink Inks it (3 Ink) and removes 3 to move it 2 spaces
	state = _table.answer(state, {"unit_id": spirit, "spaces": 2})
	# Then it is at (3, 1) with 0 Ink
	assert_eq(state.units[spirit].zone, Vector2i(3, 1), "The unit should move 2 spaces right.")
	assert_eq(_ink_on(state, spirit), 0, "3 Ink should be removed.")

	# And with a unit in (3, 1) it stops at (2, 1) (ruling R16)
	var blocked: GameState = _table.main_phase(HER_ZONE, OPPONENT_ZONE)
	var blocked_spirit: int = _table.place(blocked, PLAYER_ONE, BLUE, Unit.Kind.SUMMON, Vector2i(1, 1), 2)
	_table.place(blocked, PLAYER_ONE, GREEN, Unit.Kind.SUMMON, Vector2i(3, 1), 0)
	blocked = _play_closing_ink_inking(blocked, blocked_spirit)
	blocked = _table.answer(blocked, {"unit_id": blocked_spirit, "spaces": 2})
	assert_eq(blocked.units[blocked_spirit].zone, Vector2i(2, 1), "The move should stop before the blocker.")

	# But a unit with no Ink isn't offered a move, and one with only 1 Ink isn't
	#   offered 2 spaces
	var bare: GameState = _table.main_phase(HER_ZONE, OPPONENT_ZONE)
	var bare_spirit: int = _table.place(bare, PLAYER_ONE, BLUE, Unit.Kind.SUMMON, Vector2i(1, 1), 0)
	bare = _play_closing_ink_inking(bare, OPPONENT)
	assert_eq(_table.option_values(bare), [{"unit_id": OPPONENT, "spaces": 1}, {"done": true}] as Array[Dictionary],
			"Only the unit just Inked may move, and only 1 space.")
	assert_eq(_ink_on(bare, bare_spirit), 0, "The bare Spirit is untouched.")


# Card: Summoning Ink, "**Ink** any 1 **Artist or Summon**. Summon a
# **Sealbrush Spirit** adjacent to an **Inked Sealbrush Spirit** OR adjacent to
# me."
func test_summoning_ink_summons_next_to_an_inked_spirit_or_her() -> void:
	# Given an Inked Spirit far from the Calligrapher, and an un-Inked one
	var state: GameState = _table.main_phase(HER_ZONE, OPPONENT_ZONE)
	_table.place(state, PLAYER_ONE, BLUE, Unit.Kind.SUMMON, Vector2i(4, 4), 1)
	_table.place(state, PLAYER_ONE, GREEN, Unit.Kind.SUMMON, Vector2i(0, 3), 0)
	state.players[PLAYER_ONE].hand.assign([SUMMONING_INK])
	# When Summoning Ink Inks the opponent and summons next to that Spirit
	state = _table.pass_until_resolved(_table.play(_table.ask(state), SUMMONING_INK, 0))
	state = _table.answer(state, {"unit_id": OPPONENT})
	# Then the zones offered are those next to her or next to the Inked Spirit,
	#   each once, in reading order; zones next to the un-Inked Spirit, and not
	#   next to her, aren't offered
	assert_eq(_zones_offered(state), [Vector2i(1, 0), Vector2i(3, 0), Vector2i(2, 1), Vector2i(4, 3), Vector2i(3, 4), Vector2i(4, 5)] as Array[Vector2i],
			"Only zones next to her or to an Inked Spirit should be offered.")
	state = _table.answer(state, {"zone": Vector2i(4, 3)})
	# And a new Spirit (the first free colour, purple) stands next to the Inked one
	assert_eq(_unit_in(state, Vector2i(4, 3)).definition_id, PURPLE, "The first free Spirit should be summoned there.")

	# And a Spirit Inked by this same card counts: Inking the far, un-Inked
	#   Spirit at (0, 3) offers the zones next to it too
	var extended: GameState = _table.main_phase(HER_ZONE, OPPONENT_ZONE)
	var far_spirit: int = _table.place(extended, PLAYER_ONE, GREEN, Unit.Kind.SUMMON, Vector2i(0, 3), 0)
	extended.players[PLAYER_ONE].hand.assign([SUMMONING_INK])
	extended = _table.pass_until_resolved(_table.play(_table.ask(extended), SUMMONING_INK, 0))
	extended = _table.answer(extended, {"unit_id": far_spirit})
	assert_eq(_zones_offered(extended), [Vector2i(1, 0), Vector2i(3, 0), Vector2i(2, 1), Vector2i(0, 2), Vector2i(1, 3), Vector2i(0, 4)] as Array[Vector2i],
			"The Spirit just Inked should extend where she may summon.")


# --- Helpers ---

## Plays `spirit`'s move (its A) and lets the opponent pass, so Player 1 holds
## priority with the chain open and may react.
func _open_the_chain_with_a_spirit_move(state: GameState, spirit: int) -> GameState:
	# Plain-English implementation:
	# 1. Ask Player 1, play the Spirit's A (it exhausts itself as its cost).
	# 2. The opponent passes; return the state, Player 1 to answer.
	var definition_id: StringName = state.units[spirit].definition_id
	var opened: GameState = _table.play(_table.ask(state), definition_id, 0, spirit)
	return _table.answer(opened, {"play_or_pass": ChainRules.PlayOrPass.PASS})


## Gives Player 1 a Closing Ink and plays it with the direction RIGHT, letting
## the chain resolve; it Inks `inked_unit` and stops on the "remove Ink to move"
## question.
func _play_closing_ink_inking(state: GameState, inked_unit: int) -> GameState:
	# Plain-English implementation:
	# 1. Put a Closing Ink in Player 1's hand and play it, choosing RIGHT.
	# 2. Both players pass, so it resolves; Ink `inked_unit` and return the state.
	state.players[PLAYER_ONE].hand.assign([CLOSING_INK])
	var played: GameState = _table.play(_table.ask(state), CLOSING_INK, 0)
	played = _table.answer(played, {"direction": Direction.Kind.RIGHT})
	played = _table.pass_until_resolved(played)
	return _table.answer(played, {"unit_id": inked_unit})


func _assert_back_to_her_main_phase(state: GameState) -> void:
	# Plain-English implementation:
	# 1. Assert the chain is empty and Player 1 is asked to play or pass again,
	#    so no other question was left open.
	assert_true(state.chain.slots.is_empty(), "The chain should have resolved.")
	assert_eq(state.pending_choice.kind, PendingChoice.Kind.PLAY_OR_PASS, "No other question should be left open.")
	assert_eq(state.pending_choice.answering_player, PLAYER_ONE, "It should be her Main phase again.")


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


func _ink_on(state: GameState, unit_id: int) -> int:
	# Plain-English implementation:
	# 1. Return how much Ink the unit carries.
	return state.units[unit_id].tokens.get(&"ink", 0)


func _ink_on_board(state: GameState) -> int:
	# Plain-English implementation:
	# 1. Add up the Ink on every unit.
	var total: int = 0
	for unit_id: int in state.units:
		total += _ink_on(state, unit_id)
	return total
