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
		return true

	func pay_cost(_context: EffectContext) -> void:
		pass

	func resolve(context: EffectContext) -> void:
		var zones: Array[Vector2i] = [Vector2i(1, 1), Vector2i(3, 1)]
		var zone: Vector2i = context.choose_zone(context.controlling_player(), zones, "Where does your spirit start?")
		context.summon_unit(context.controlling_player(), SPIRIT, zone)


## Intention. Cost: target the zone of one of the opponent's units. Effect: hit
## it, or (if chosen as it resolves) hit it twice.
class StrikeEffect extends CardEffect:
	func can_pay_cost(context: EffectContext) -> bool:
		return not _opponent_zones(context).is_empty()

	func pay_cost(context: EffectContext) -> void:
		context.set_chain_target_zone(context.choose_zone(context.controlling_player(), _opponent_zones(context), "Strike which zone?"))

	func resolve(context: EffectContext) -> void:
		var zones: Array[Vector2i] = [context.chain_target_zone()]
		if context.choose_yes_or_no(context.controlling_player(), "Strike twice?"):
			zones.append(context.chain_target_zone())
		context.damage_zones(zones)

	func _opponent_zones(context: EffectContext) -> Array[Vector2i]:
		var zones: Array[Vector2i] = []
		for board_unit: Unit in context.units():
			if board_unit.owner_player != context.controlling_player():
				zones.append(board_unit.zone)
		return zones


## Reaction. Cost: choose a direction. Effect: my Artist moves 1 space that way,
## then I may move it 1 more (so this effect asks after it has already acted).
class DodgeEffect extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		return true

	func pay_cost(context: EffectContext) -> void:
		context.set_chain_direction(context.choose_direction(context.controlling_player(), "Dodge which way?"))

	func resolve(context: EffectContext) -> void:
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
		return event.kind == GameEvent.Kind.TURN_STARTED and event.public_details["player"] == owner_player

	func triggered_behaviour() -> CardEffect:
		return PlaceBlockOnMyArtist.new()


class PlaceBlockOnMyArtist extends CardEffect:
	func can_pay_cost(_context: EffectContext) -> bool:
		return true

	func pay_cost(_context: EffectContext) -> void:
		pass

	func resolve(context: EffectContext) -> void:
		if not context.choose_yes_or_no(context.controlling_player(), "Place a Block token?"):
			return
		for board_unit: Unit in context.units():
			if board_unit.owner_player == context.controlling_player() and board_unit.kind == Unit.Kind.ARTIST:
				context.add_tokens_to_zone(board_unit.zone, BLOCK, 1)


func catalog() -> InlineCardCatalog:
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
	return MatchSetup.new(FIRST_ARTIST, SECOND_ARTIST, random_seed, RuleSettings.new(RuleSettings.FirstPlayerSelection.COIN_FLIP))


## The answer to whatever is pending, worked out from the state alone so the
## same setup always plays out the same way:
## - with no chain, start one only while holding 5 or more cards (so a game
##   lasts several turns), otherwise end the Main phase;
## - on a building chain, react with the first card offered;
## - anything else: an option picked from the question's id.
func answer_for(state: GameState) -> Command:
	var question: PendingChoice = state.pending_choice
	var option_index: int = (question.choice_id * 7 + 3) % question.options.size()
	if question.kind == PendingChoice.Kind.PLAY_OR_PASS:
		var pass_index: int = question.options.size() - 1
		var holds_enough: bool = state.players[question.answering_player].hand.size() >= 5
		option_index = 0 if not state.chain.is_empty() or holds_enough else pass_index
	return Command.new(question.answering_player, question.choice_id, option_index)
