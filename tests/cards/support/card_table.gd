class_name CardTable
extends RefCounted

## A table for card tests: one Artist's real card data, loaded from data/,
## facing a plain opponent who has no passives and plays nothing. Cards are
## played through the real rules engine, one answer at a time, as a phone would.

const PLAYER_ONE: int = 0
const PLAYER_TWO: int = 1
const OPPONENT_ARTIST: StringName = &"opponent"
const OPPONENT_CARD: StringName = &"opponent.card"

var catalog: InlineCardCatalog
var rules: RulesEngine

var _composition: EngineTestComposition = EngineTestComposition.new()
var _examples: StateExamples = StateExamples.new()
var _chain_rules: ChainRules
var _artist_id: StringName


func _init(artist_id: StringName) -> void:
	# Plain-English implementation:
	# 1. Load the Artist's real definition and every card it lists from data/.
	# 2. Put them in an inline catalog together with a plain opponent whose deck
	#    is one card that does nothing (30 copies).
	# 3. Build the real rules engine and chain rules over that catalog.
	_artist_id = artist_id
	var real_cards: ResourceCardCatalog = ResourceCardCatalog.new([artist_id])
	catalog = InlineCardCatalog.new()
	var artist: ArtistDefinition = real_cards.artist(artist_id)
	catalog.add_artist(artist)
	var listed: Array[StringName] = artist.deck_card_ids + artist.ability_card_ids
	if artist.ascended_ability_card_id != &"":
		listed.append(artist.ascended_ability_card_id)
	for card_id: StringName in listed:
		catalog.add_card(real_cards.card(card_id))
	catalog.add_artist(_composition.plain_artist(OPPONENT_ARTIST, OPPONENT_CARD))
	var opponent_card: CardDefinition = _examples.card_with_effect(OPPONENT_CARD, DoNothingEffect.new())
	opponent_card.copies = 30
	catalog.add_card(opponent_card)
	rules = _composition.build_rules_engine(catalog)
	_chain_rules = _composition.build_chain_rules(catalog, _composition.build_effect_runner(catalog))


## Turn 2's Main phase, Player 1 (this table's Artist) to act: Player 1's Artist
## is unit 1 at `artist_zone`, the opponent's is unit 2 at `opponent_zone`, both
## refreshed. Hands are empty and each deck holds 10 cards.
func main_phase(artist_zone: Vector2i, opponent_zone: Vector2i) -> GameState:
	# Plain-English implementation:
	# 1. Start from the two-player example state at turn 2, Main phase, Player 1
	#    the Turn Player, with Player 1 playing this table's Artist and Player 2
	#    the plain opponent.
	# 2. Place both Artists, refreshed, and set the next unit id to 3.
	# 3. Give each player a 10-card deck of their own first deck card.
	var state: GameState = _examples.two_player_state()
	state.turn_number = 2
	state.turn_player = PLAYER_ONE
	state.phase = Phase.Kind.MAIN
	state.phase_step = 0
	state.players[PLAYER_ONE].artist_id = _artist_id
	state.players[PLAYER_TWO].artist_id = OPPONENT_ARTIST
	state.units[1] = _examples.unit(1, PLAYER_ONE, _artist_id, Unit.Kind.ARTIST, artist_zone, false, {})
	state.units[2] = _examples.unit(2, PLAYER_TWO, OPPONENT_ARTIST, Unit.Kind.ARTIST, opponent_zone, false, {})
	state.next_unit_id = 3
	var artist_deck_card: StringName = catalog.artist(_artist_id).deck_card_ids[0]
	for player: int in [PLAYER_ONE, PLAYER_TWO]:
		var deck: Array[StringName] = []
		for card_number: int in range(10):
			deck.append(artist_deck_card if player == PLAYER_ONE else OPPONENT_CARD)
		state.players[player].deck.assign(deck)
	return state


## Places a unit for `owner_player` and returns its id.
func place(state: GameState, owner_player: int, definition_id: StringName, kind: Unit.Kind, zone: Vector2i, ink: int) -> int:
	# Plain-English implementation:
	# 1. Add a refreshed unit with the next unit id, carrying `ink` Ink when above 0.
	# 2. Raise the next unit id and return the new unit's id.
	var unit_id: int = state.next_unit_id
	var tokens: Dictionary[StringName, int] = {}
	if ink > 0:
		tokens[&"ink"] = ink
	state.units[unit_id] = _examples.unit(unit_id, owner_player, definition_id, kind, zone, false, tokens)
	state.next_unit_id += 1
	return unit_id


## Advances the turn's phases from `state` until the next question, as the rules
## engine does between answers (for example into the Masterpiece phase).
func advance(state: GameState) -> GameState:
	# Plain-English implementation:
	# 1. Let the real phase rules run on a copy of the state until a question is
	#    pending or the game ends, and return it.
	var events: Array[GameEvent] = []
	return _composition.build_phase_rules(catalog).advance_until_question(state.copy(), events)


## The play-or-pass question the Turn Player sees in `state`.
func ask(state: GameState) -> GameState:
	# Plain-English implementation:
	# 1. Ask the Turn Player whether to play or pass, and return the state.
	return _chain_rules.ask_play_or_pass(state, state.turn_player)


## Whether the pending play-or-pass question offers `card_id`'s effect
## `effect_index` (for `unit_id` when given).
func offers(state: GameState, card_id: StringName, effect_index: int, unit_id: int = EffectReference.NO_UNIT) -> bool:
	# Plain-English implementation:
	# 1. Return whether some pending option's value names that card, effect and unit.
	return _option_matching(state, _play_value(card_id, effect_index, unit_id)) != -1


## Plays `card_id`'s effect `effect_index` (for `unit_id`) from the pending
## play-or-pass question.
func play(state: GameState, card_id: StringName, effect_index: int, unit_id: int = EffectReference.NO_UNIT) -> GameState:
	# Plain-English implementation:
	# 1. Answer the pending question with the option playing that effect.
	return answer(state, _play_value(card_id, effect_index, unit_id))


## Answers the pending question with the first option whose value holds every
## key and value of `wanted`. Fails the calling test (by assert) when there is
## none, or when the answer is rejected.
func answer(state: GameState, wanted: Dictionary) -> GameState:
	# Plain-English implementation:
	# 1. Find the option matching `wanted`; assert there is one.
	# 2. Answer it as the answering player through the rules engine.
	# 3. Assert the answer was accepted and return its state.
	var option_index: int = _option_matching(state, wanted)
	assert(option_index != -1, "No option matches %s among %s." % [wanted, _option_values(state)])
	var result: StepResult = rules.apply_answer(state, Command.new(state.pending_choice.answering_player, state.pending_choice.choice_id, option_index))
	assert(result.rejection == StepResult.Rejection.NONE, "The answer %s was rejected: %s." % [wanted, result.rejection])
	return result.state


## Every player passes until the chain has resolved and the Turn Player is asked
## to play or pass on an empty chain (or another question comes up).
func pass_until_resolved(state: GameState) -> GameState:
	# Plain-English implementation:
	# 1. While a play-or-pass question is pending and the chain is not empty,
	#    answer it with Pass.
	# 2. Return the state that is left.
	var current: GameState = state
	while current.pending_choice != null and current.pending_choice.kind == PendingChoice.Kind.PLAY_OR_PASS and not current.chain.slots.is_empty():
		current = answer(current, {"play_or_pass": ChainRules.PlayOrPass.PASS})
	return current


## The values of the pending question's options, in order.
func option_values(state: GameState) -> Array[Dictionary]:
	# Plain-English implementation:
	# 1. Return each pending option's value.
	return _option_values(state)


func _option_values(state: GameState) -> Array[Dictionary]:
	# Plain-English implementation:
	# 1. Collect the value of each option of the pending question, in order.
	var values: Array[Dictionary] = []
	for option: ChoiceOption in state.pending_choice.options:
		values.append(option.value)
	return values


func _option_matching(state: GameState, wanted: Dictionary) -> int:
	# Plain-English implementation:
	# 1. Walk the pending options in order.
	# 2. Return the index of the first whose value holds every key of `wanted`
	#    with an equal value; -1 when none does.
	var values: Array[Dictionary] = _option_values(state)
	for option_index: int in range(values.size()):
		var matches: bool = true
		for key: Variant in wanted:
			if not values[option_index].has(key) or values[option_index][key] != wanted[key]:
				matches = false
				break
		if matches:
			return option_index
	return -1


func _play_value(card_id: StringName, effect_index: int, unit_id: int) -> Dictionary:
	# Plain-English implementation:
	# 1. Return the play-or-pass value that plays that card's effect for that unit.
	return {"card_id": card_id, "effect_index": effect_index, "unit_id": unit_id, "play_or_pass": ChainRules.PlayOrPass.PLAY}
