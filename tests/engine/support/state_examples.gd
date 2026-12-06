class_name StateExamples
extends RefCounted

## Hand-built states for engine tests. Every value is written out here, so a
## reader can see exactly what each test starts from.


## A mid-game state with every part of GameState filled in:
## - Player 1 (index 0, "first_artist"): Artist unit 1 at (2, 1) with 2 Ink,
##   exhausted; hand [&"first_card_a", &"first_card_b"]; deck of 3; 1 damage.
## - Player 2 (index 1, "second_artist"): Artist unit 2 at (2, 4); summon unit 3
##   at (3, 4); hand [&"second_card_a", &"second_card_b", &"second_card_c"];
##   deck of 2.
## - Two Scales in zone (1, 3); a Mural tile in (4, 0).
## - Chain slot 1: Player 1's &"first_card_a" effect 0, targeting (2, 4).
## - Masterpiece slot 1: Player 1's card 0.
## - Generator seeded with 81723 and advanced 3 draws.
## - Turn 3, Main phase, Player 1 is the Turn Player.
## - A pending question for Player 2 with two options.
## - An open resolution paying slot 1's cost, with answers [1, 0].
## - Player 2's first passive queued to resolve; Main phase step 1.
func mid_game_state() -> GameState:
	var state: GameState = GameState.new()
	state.turn_number = 3
	state.turn_player = 0
	state.first_player = 0
	state.phase = Phase.Kind.MAIN
	state.phase_step = 1
	state.outcome = GameState.Outcome.IN_PROGRESS
	state.artists_set_up = 2
	state.choices_asked = 7
	state.next_unit_id = 4

	var first_player: PlayerState = PlayerState.new()
	first_player.player_index = 0
	first_player.artist_id = &"first_artist"
	first_player.has_deck = true
	first_player.hand.assign([&"first_card_a", &"first_card_b"])
	first_player.deck.assign([&"first_card_c", &"first_card_d", &"first_card_e"])
	first_player.discard_pile.assign([&"first_card_f"])
	first_player.damage = 1
	first_player.masterpiece_supply.assign([1, 2])
	first_player.is_ascended = false

	var second_player: PlayerState = PlayerState.new()
	second_player.player_index = 1
	second_player.artist_id = &"second_artist"
	second_player.has_deck = true
	second_player.hand.assign([&"second_card_a", &"second_card_b", &"second_card_c"])
	second_player.deck.assign([&"second_card_d", &"second_card_e"])
	second_player.discard_pile.assign([])
	second_player.damage = 0
	second_player.masterpiece_supply.assign([0, 1, 2])
	second_player.is_ascended = false
	state.players.assign([first_player, second_player])

	state.units[1] = unit(1, 0, &"first_artist", Unit.Kind.ARTIST, Vector2i(2, 1), true, {&"ink": 2})
	state.units[2] = unit(2, 1, &"second_artist", Unit.Kind.ARTIST, Vector2i(2, 4), false, {})
	state.units[3] = unit(3, 1, &"second_summon", Unit.Kind.SUMMON, Vector2i(3, 4), false, {})

	state.board = Board.new()
	state.board.zone_tokens[Vector2i(1, 3)] = {&"scale": 2}
	state.board.zone_tiles[Vector2i(4, 0)] = &"mural"

	state.chain = Chain.new()
	state.chain.capacity = Chain.STANDARD_CAPACITY
	state.chain.consecutive_passes = 0
	state.chain.is_resolving = false
	var slot: ChainSlot = ChainSlot.new()
	slot.index = 1
	slot.owner_player = 0
	slot.source = EffectReference.new()
	slot.source.card_id = &"first_card_a"
	slot.source.effect_index = 0
	slot.source.unit_id = EffectReference.NO_UNIT
	slot.has_target_zone = true
	slot.target_zone = Vector2i(2, 4)
	slot.has_direction = false
	slot.direction = Direction.Kind.TOWARD_PLAYER_TWO
	slot.is_face_down = false
	state.chain.slots.assign([slot])

	state.masterpiece = MasterpieceZone.new()
	state.masterpiece.slot_owner.assign([MasterpieceZone.EMPTY, 0, MasterpieceZone.EMPTY, MasterpieceZone.EMPTY, MasterpieceZone.EMPTY])
	state.masterpiece.slot_card_position.assign([MasterpieceZone.EMPTY, 0, MasterpieceZone.EMPTY, MasterpieceZone.EMPTY, MasterpieceZone.EMPTY])

	state.random_number_generator = SeededRandomNumberGenerator.from_seed(81723)
	for draw_number: int in range(3):
		state.random_number_generator.next_unsigned_32()

	state.pending_choice = PendingChoice.new()
	state.pending_choice.choice_id = 7
	state.pending_choice.answering_player = 1
	state.pending_choice.kind = PendingChoice.Kind.PLAY_OR_PASS
	state.pending_choice.prompt = "React or pass"
	state.pending_choice.options.assign([
		option({"card_id": &"second_card_a", "effect_index": 0, "unit_id": EffectReference.NO_UNIT}, "Play second_card_a"),
		option({"pass": true}, "Pass"),
	])

	var record: ResolutionRecord = ResolutionRecord.new()
	record.kind = ResolutionRecord.Kind.PAYING_COST
	record.source = BehaviourReference.new()
	record.source.kind = BehaviourReference.Kind.CARD_EFFECT
	record.source.card_id = &"first_card_a"
	record.source.effect_index = 0
	record.source.unit_id = BehaviourReference.NO_UNIT
	record.source.artist_id = &""
	record.source.passive_index = -1
	record.chain_slot_index = 1
	record.controlling_player = 0
	record.starting_state = {"marker": "a full saved state would be here"}
	record.answers.assign([1, 0])
	record.asked_choice_fingerprints.assign(["first question", "second question"])
	record.reported_event_count = 2
	record.reported_events_fingerprint = "the first two events"
	state.open_resolution = record

	var queued: QueuedTrigger = QueuedTrigger.new()
	queued.player = 1
	queued.artist_id = &"second_artist"
	queued.passive_index = 0
	state.queued_triggers.assign([queued])
	return state


## A plain start for effect tests: Player 1 ("first_artist") and Player 2
## ("second_artist") with empty hands, decks and discard piles, no units, an empty
## board, chain and Masterpiece zone, the generator seeded with 2026, turn 1,
## Main phase, Player 1 the Turn Player, nothing pending.
func two_player_state() -> GameState:
	var state: GameState = GameState.new()
	state.turn_number = 1
	state.turn_player = 0
	state.first_player = 0
	state.phase = Phase.Kind.MAIN
	state.outcome = GameState.Outcome.IN_PROGRESS
	state.artists_set_up = 2
	state.choices_asked = 0
	state.next_unit_id = 1
	for player_index: int in range(2):
		var player: PlayerState = PlayerState.new()
		player.player_index = player_index
		player.artist_id = &"first_artist" if player_index == 0 else &"second_artist"
		player.has_deck = true
		player.masterpiece_supply.assign([0, 1, 2])
		state.players.append(player)
	state.board = Board.new()
	state.chain = Chain.new()
	state.chain.capacity = Chain.STANDARD_CAPACITY
	state.masterpiece = MasterpieceZone.new()
	for slot_number: int in range(MasterpieceZone.SLOT_COUNT):
		state.masterpiece.slot_owner.append(MasterpieceZone.EMPTY)
		state.masterpiece.slot_card_position.append(MasterpieceZone.EMPTY)
	state.random_number_generator = SeededRandomNumberGenerator.from_seed(2026)
	return state


## Adds a unit to `state` with the next unit id and returns that id.
func place_unit(state: GameState, owner_player: int, definition_id: StringName, zone: Vector2i) -> int:
	var unit_id: int = state.next_unit_id
	state.units[unit_id] = unit(unit_id, owner_player, definition_id, Unit.Kind.SUMMON, zone, false, {})
	state.next_unit_id += 1
	return unit_id


## A fresh record for resolving card `card_id`'s first effect box from `state`,
## controlled by `controlling_player`, with no answers yet.
func card_effect_record(state: GameState, card_id: StringName, controlling_player: int) -> ResolutionRecord:
	var record: ResolutionRecord = ResolutionRecord.new()
	record.kind = ResolutionRecord.Kind.RESOLVING_CHAIN_SLOT
	record.source = BehaviourReference.new()
	record.source.kind = BehaviourReference.Kind.CARD_EFFECT
	record.source.card_id = card_id
	record.source.effect_index = 0
	record.source.unit_id = BehaviourReference.NO_UNIT
	record.source.passive_index = -1
	record.chain_slot_index = 1
	record.controlling_player = controlling_player
	record.starting_state = state.to_dict()
	return record


## A copy of `record` with one more answer, as applying a player's answer would
## make it.
func with_answer(record: ResolutionRecord, option_index: int) -> ResolutionRecord:
	var answered: ResolutionRecord = ResolutionRecord.from_dict(record.to_dict())
	answered.answers.append(option_index)
	return answered


## A card with one Intention effect box carrying `behaviour`.
func card_with_effect(card_id: StringName, behaviour: CardEffect) -> CardDefinition:
	var effect: EffectDefinition = EffectDefinition.new()
	effect.type = EffectDefinition.Type.INTENTION
	effect.behaviour = behaviour
	var definition: CardDefinition = CardDefinition.new()
	definition.id = card_id
	definition.name = String(card_id)
	definition.kind = CardDefinition.Kind.ACTION
	definition.copies = 1
	definition.effects.assign([effect])
	return definition


func unit(
		unit_id: int,
		owner_player: int,
		definition_id: StringName,
		kind: Unit.Kind,
		zone: Vector2i,
		is_exhausted: bool,
		tokens: Dictionary) -> Unit:
	var new_unit: Unit = Unit.new()
	new_unit.unit_id = unit_id
	new_unit.owner_player = owner_player
	new_unit.definition_id = definition_id
	new_unit.kind = kind
	new_unit.zone = zone
	new_unit.is_exhausted = is_exhausted
	for token_name: StringName in tokens:
		new_unit.tokens[token_name] = tokens[token_name]
	return new_unit


func option(value: Dictionary, description: String) -> ChoiceOption:
	var new_option: ChoiceOption = ChoiceOption.new()
	new_option.value = value
	new_option.description = description
	return new_option
