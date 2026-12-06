class_name ScriptedMatch
extends RefCounted

## A small but complete match for whole-game tests, built from inline effects (no
## card data), that asks every kind of question:
## - Player 1's setup asks where to summon a spirit;
## - strikes ask for a target as their cost, and "strike twice?" as they resolve;
## - dodges ask a direction as their cost, and "one more space?" after moving;
## - Player 2's start-of-turn passive asks whether to place a Block token;
## - the Masterpiece phase and the chain ask the rest.
## answer_for() picks every answer from the state alone, so the same setup always
## plays out the same way.

const FIRST_ARTIST: StringName = &"scripted_first"
const SECOND_ARTIST: StringName = &"scripted_second"
const STRIKE: StringName = &"scripted_strike"
const DODGE: StringName = &"scripted_dodge"
const SPIRIT: StringName = &"scripted_spirit"
const BLOCK: StringName = &"block"
## Far more answers than any scripted game needs (they finish in under 100), so a
## loop that stops here has found a match that never ends.
const MAXIMUM_ANSWERS: int = 1000


## Player 1's setup: "summon my spirit in (1, 1) or (3, 1)".
class SummonSpiritSetup extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Return true: choosing where to summon is part of the effect, not a cost.
		return true

	func pay_cost(_context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Do nothing: there is no cost to pay.
		pass

	func resolve(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Offer the zones (1, 1) and (3, 1).
		# 2. Ask the controlling player where the spirit starts.
		# 3. Summon the controlling player's spirit in the chosen zone.
		var zones: Array[Vector2i] = [Vector2i(1, 1), Vector2i(3, 1)]
		var zone: Vector2i = context.choose_zone(context.controlling_player(), zones, "Where does your spirit start?")
		context.summon_unit(context.controlling_player(), SPIRIT, zone)


## Intention. Cost: target the zone of one of the opponent's units. Effect: hit
## it, or (if chosen as it resolves) hit it twice.
class StrikeEffect extends CardEffect:
	func can_pay_cost(context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Return true when at least one of the opponent's units is on the board.
		return not _opponent_zones(context).is_empty()

	func pay_cost(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Ask the controlling player which opponent unit's zone to strike.
		# 2. Record that zone as the chain slot's target.
		context.set_chain_target_zone(context.choose_zone(context.controlling_player(), _opponent_zones(context), "Strike which zone?"))

	func resolve(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Start with the chain slot's target zone.
		# 2. Ask the controlling player whether to strike twice; if so, add the target zone again.
		# 3. Damage every zone in the list, once per entry.
		var zones: Array[Vector2i] = [context.chain_target_zone()]
		if context.choose_yes_or_no(context.controlling_player(), "Strike twice?"):
			zones.append(context.chain_target_zone())
		context.damage_zones(zones)

	func _opponent_zones(context: EffectContext) -> Array[Vector2i]:
		# Plain-English implementation:
		# 1. Go through every unit on the board.
		# 2. Collect the zone of each unit the controlling player does not own.
		# 3. Return those zones.
		var zones: Array[Vector2i] = []
		for board_unit: Unit in context.units():
			if board_unit.owner_player != context.controlling_player():
				zones.append(board_unit.zone)
		return zones


## Reaction. Cost: choose a direction. Effect: my Artist moves 1 space that way,
## then I may move it 1 more (so this effect asks after it has already acted).
class DodgeEffect extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Return true: choosing a direction can always be done.
		return true

	func pay_cost(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Ask the controlling player which way to dodge.
		# 2. Record that direction on the chain slot.
		context.set_chain_direction(context.choose_direction(context.controlling_player(), "Dodge which way?"))

	func resolve(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Find the unit id of the controlling player's Artist (none found leaves it at -1).
		# 2. Move that Artist 1 space in the chain slot's direction.
		# 3. Ask the controlling player whether to dodge one more space; if so, move it 1 more space
		#    the same way.
		var my_artist: int = -1
		for board_unit: Unit in context.units():
			if board_unit.owner_player == context.controlling_player() and board_unit.kind == Unit.Kind.ARTIST:
				my_artist = board_unit.unit_id
		context.move_unit(my_artist, context.chain_direction(), 1)
		if context.choose_yes_or_no(context.controlling_player(), "Dodge one more space?"):
			context.move_unit(my_artist, context.chain_direction(), 1)


## Player 2's passive: at the start of their own turn, they may put a Block token
## in their Artist's zone.
class BlockAtTurnStart extends TriggerCondition:
	func fires_on(event: GameEvent, _state: GameState, owner_player: int) -> bool:
		# Plain-English implementation:
		# 1. Return true only for a TURN_STARTED event whose player is the passive's owner.
		return event.kind == GameEvent.Kind.TURN_STARTED and event.public_details["player"] == owner_player

	func triggered_behaviour() -> CardEffect:
		# Plain-English implementation:
		# 1. Return a new PlaceBlockOnMyArtist behaviour.
		return PlaceBlockOnMyArtist.new()


class PlaceBlockOnMyArtist extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		# Plain-English implementation:
		# 1. Return true: there is no cost.
		return true

	func pay_cost(_context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Do nothing: there is no cost to pay.
		pass

	func resolve(context: EffectContext) -> void:
		# Plain-English implementation:
		# 1. Ask the controlling player whether to place a Block token; stop if they say no.
		# 2. Add 1 Block token to the zone of each of the controlling player's Artist units.
		if not context.choose_yes_or_no(context.controlling_player(), "Place a Block token?"):
			return
		for board_unit: Unit in context.units():
			if board_unit.owner_player == context.controlling_player() and board_unit.kind == Unit.Kind.ARTIST:
				context.add_tokens_to_zone(board_unit.zone, BLOCK, 1)


func catalog() -> InlineCardCatalog:
	# Plain-English implementation:
	# 1. Make an empty inline catalog.
	# 2. Add the strike card (20 copies) and the dodge card (10 copies, its effect a Reaction).
	# 3. Add the first Artist: a deck of strikes and dodges, the summon-spirit setup, and one
	#    spirit in its summon pool.
	# 4. Add the second Artist: a deck of strikes and dodges, the Block-at-turn-start passive, and
	#    3 Block tokens in its token pool.
	# 5. Return the catalog.
	var examples: StateExamples = StateExamples.new()
	var composition: EngineTestComposition = EngineTestComposition.new()
	var built: InlineCardCatalog = InlineCardCatalog.new()

	var strike: CardDefinition = examples.card_with_effect(STRIKE, StrikeEffect.new())
	strike.copies = 20
	built.add_card(strike)
	var dodge: CardDefinition = examples.card_with_effect(DODGE, DodgeEffect.new())
	dodge.copies = 10
	dodge.effects[0].type = EffectDefinition.Type.REACTION
	built.add_card(dodge)

	var first: ArtistDefinition = composition.plain_artist(FIRST_ARTIST, STRIKE)
	first.deck_card_ids.assign([STRIKE, DODGE])
	first.setup_behaviour = SummonSpiritSetup.new()
	first.summon_pool[SPIRIT] = 1
	built.add_artist(first)

	var second: ArtistDefinition = composition.plain_artist(SECOND_ARTIST, STRIKE)
	second.deck_card_ids.assign([STRIKE, DODGE])
	second.passive_triggers.assign([BlockAtTurnStart.new()])
	second.token_pool[BLOCK] = 3
	built.add_artist(second)
	return built


func setup(random_seed: int) -> MatchSetup:
	# Plain-English implementation:
	# 1. Return a match setup pairing the two scripted Artists with the given seed, the first
	#    player picked by coin flip.
	return MatchSetup.new(FIRST_ARTIST, SECOND_ARTIST, random_seed, RuleSettings.new(RuleSettings.FirstPlayerSelection.COIN_FLIP))


## The answer to whatever is pending, worked out from the state alone so the
## same setup always plays out the same way:
## - with no chain, start one only while holding 5 or more cards (so a game
##   lasts several turns), otherwise end the Main phase;
## - on a building chain, react with the first card offered;
## - anything else: an option picked from the question's id.
func answer_for(state: GameState) -> Command:
	# Plain-English implementation:
	# 1. Pick an option from the pending question's id: (id * 7 + 3) modulo the option count.
	# 2. For a play-or-pass question, play the first option while a chain is building or while
	#    the answering player holds 5 or more cards; otherwise pass (the last option).
	# 3. Return a command answering the question with that option.
	var question: PendingChoice = state.pending_choice
	var option_index: int = (question.choice_id * 7 + 3) % question.options.size()
	if question.kind == PendingChoice.Kind.PLAY_OR_PASS:
		var pass_index: int = question.options.size() - 1
		var holds_enough: bool = state.players[question.answering_player].hand.size() >= 5
		option_index = 0 if not state.chain.is_empty() or holds_enough else pass_index
	return Command.new(question.answering_player, question.choice_id, option_index)
