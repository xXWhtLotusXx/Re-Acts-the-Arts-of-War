extends GutTest

## Vetting rule V21, checked over the real card data (step 2.5): every card
## effect, setup and passive behaviour (with its trigger's check) gives the same
## result every time it runs from the same start with the same answers,
## whatever the global random seed; each one actually does something in at
## least one of the runs; and every *_effect.gd file under data/ is among those
## run.

const ARTISTS: Array[StringName] = [&"calligrapher", &"dancer"]
const CALLIGRAPHER_PLAYER: int = 0
const DANCER_PLAYER: int = 1
const DATA_FOLDER: String = "res://data/"
## Far more answers than any one behaviour asks; a run still asking here loops.
const MAXIMUM_ANSWERS: int = 60
## Several global seeds, not two: a behaviour that leans on the global random
## generator for a small choice (one card or two) could come out the same under
## two seeds by chance.
const GLOBAL_SEEDS: Array[int] = [11, 987654, 4242, 2026, 77, 31337]

## How a run answers each question, so different branches are reached.
enum AnswerRule {
	ROTATING,
	ALWAYS_FIRST,
	ALWAYS_LAST,
}

var _catalog: ResourceCardCatalog = ResourceCardCatalog.new(ARTISTS)
var _composition: EngineTestComposition = EngineTestComposition.new()
var _examples: StateExamples = StateExamples.new()
var _scanner: SourceScanner = SourceScanner.new()


# Requirement: every behaviour behind the Calligrapher's and the Dancer's cards,
# setups and passives is repeatable (V21): run to the end from the same position
# with the same answers, it gives identical states and events under every one
# of several global random seeds. Each behaviour does something in some run (a
# run that does nothing would prove nothing), and no effect script is left
# out: the behaviours run are exactly the *_effect.gd files under data/.
func test_every_effect_gives_the_same_result_under_every_seed() -> void:
	# Given two positions (a busy one, and a crowded one with every Summon on the
	#   board), and every behaviour in the catalog in each: each card effect box,
	#   each setup, and each passive with an event its own trigger fires on
	var runs: Array[Dictionary] = _every_behaviour_run(_busy_position(), "busy") + _every_behaviour_run(_crowded_position(), "crowded")
	var findings: Array[String] = []
	var scripts_run: Dictionary[String, bool] = {}
	var acted: Dictionary[String, bool] = {}
	for run: Dictionary in runs:
		acted[run["name"]] = acted.get(run["name"], false)
		for rule: AnswerRule in [AnswerRule.ROTATING, AnswerRule.ALWAYS_FIRST, AnswerRule.ALWAYS_LAST]:
			# When it is run to the end under each global seed, each question
			#   answered by the same rule
			var fingerprints: Dictionary[String, bool] = {}
			for global_seed: int in GLOBAL_SEEDS:
				seed(global_seed)
				var result: Dictionary = _run_to_the_end(run, rule)
				fingerprints[result["fingerprint"]] = true
				if result["event_count"] > 0:
					acted[run["name"]] = true
			# Then every run gives the same fingerprint
			if fingerprints.size() != 1:
				findings.append("%s (%s position, %s answers) gave %d different results" % [run["name"], run["position"], AnswerRule.keys()[rule], fingerprints.size()])
		scripts_run[run["script_path"]] = true
	randomize()
	assert_eq(findings, [] as Array[String], "Every behaviour should give the same result from the same start and answers.")
	# And every behaviour did something in some position under some answers
	var idle: Array[String] = []
	for behaviour_name: String in acted:
		if not acted[behaviour_name]:
			idle.append(behaviour_name)
	assert_eq(idle, [] as Array[String], "Every behaviour should record at least one event in some run.")
	# And the behaviours run are exactly the effect scripts on disk
	var run_paths: Array[String] = []
	run_paths.assign(scripts_run.keys())
	run_paths.sort()
	assert_eq(run_paths, _effect_script_paths(), "Every *_effect.gd under data/ should be run, and nothing else.")


## One entry per behaviour in `state`: its name, the position's name, its
## script path, the record that starts it, for a card the record that pays its
## cost first, and for a passive its trigger, event and player.
func _every_behaviour_run(state: GameState, position_name: String) -> Array[Dictionary]:
	# Plain-English implementation:
	# 1. For each Artist: its setup, run as a setup resolution; each passive,
	#    run as a triggered resolution with the first sample event its trigger
	#    fires on (asserting there is one).
	# 2. For each card and each effect box with a behaviour: its cost, then its
	#    effect, on a chain slot owned by the Artist's player, for the unit the
	#    card belongs to (if any).
	# 3. Tag every entry with the position's name.
	var runs: Array[Dictionary] = []
	for player: int in [CALLIGRAPHER_PLAYER, DANCER_PLAYER]:
		var artist: ArtistDefinition = _catalog.artist(ARTISTS[player])
		var setup: ResolutionRecord = _artist_record(state, ResolutionRecord.Kind.RUNNING_SETUP, BehaviourReference.Kind.ARTIST_SETUP, player, -1)
		runs.append({"name": "%s setup" % artist.id, "script_path": artist.setup_behaviour.get_script().resource_path, "record": setup})
		for passive_index: int in range(artist.passive_triggers.size()):
			var trigger: TriggerCondition = artist.passive_triggers[passive_index]
			var passive: ResolutionRecord = _artist_record(state, ResolutionRecord.Kind.RESOLVING_TRIGGER, BehaviourReference.Kind.ARTIST_PASSIVE, player, passive_index)
			passive.triggering_event = _sample_event_for(trigger, state, player)
			assert_not_null(passive.triggering_event, "Some sample event should fire %s passive %d." % [artist.id, passive_index])
			runs.append({"name": "%s passive %d" % [artist.id, passive_index], "script_path": trigger.triggered_behaviour().get_script().resource_path, "record": passive,
					"trigger": trigger, "state": state, "player": player})
		for card_id: StringName in _card_ids_of(artist):
			var card: CardDefinition = _catalog.card(card_id)
			for effect_index: int in range(card.effects.size()):
				var behaviour: CardEffect = card.effects[effect_index].behaviour
				if behaviour == null:
					continue
				runs.append(_card_run(state, player, card, effect_index, behaviour))
	for run: Dictionary in runs:
		run["position"] = position_name
	return runs


func _card_run(state: GameState, player: int, card: CardDefinition, effect_index: int, behaviour: CardEffect) -> Dictionary:
	# Plain-English implementation:
	# 1. Find the unit the card belongs to: the unit of its unit definition (the
	#    Artist or a Summon), or none.
	# 2. Put the card on the chain as slot 1, owned by `player`, in a copy of the
	#    position.
	# 3. Return its name, script path, and the records that pay its cost and
	#    resolve it.
	var unit_id: int = EffectReference.NO_UNIT
	for candidate_id: int in state.units:
		if card.unit_definition_id != &"" and state.units[candidate_id].definition_id == card.unit_definition_id:
			unit_id = candidate_id
			break
	var on_chain: GameState = state.copy()
	var slot: ChainSlot = ChainSlot.new()
	slot.index = 1
	slot.owner_player = player
	slot.source = EffectReference.new()
	slot.source.card_id = card.id
	slot.source.effect_index = effect_index
	slot.source.unit_id = unit_id
	on_chain.chain.slots.append(slot)
	return {
		"name": "%s effect %d" % [card.id, effect_index],
		"script_path": behaviour.get_script().resource_path,
		"paying": _card_record(on_chain, ResolutionRecord.Kind.PAYING_COST, slot),
		"record": _card_record(on_chain, ResolutionRecord.Kind.RESOLVING_CHAIN_SLOT, slot),
	}


## Runs a behaviour to the end, answering each question by `rule`, and returns
## {"fingerprint": SHA-256 of everything it did, "event_count": events
## recorded}. A card pays its cost first, then resolves from the state the cost
## left; a passive first asks its trigger again, so the trigger's check is
## covered too.
func _run_to_the_end(run: Dictionary, rule: AnswerRule) -> Dictionary:
	# Plain-English implementation:
	# 1. For a passive, ask its trigger whether it fires on the sample event (on
	#    copies), and keep the answer.
	# 2. For a card, run its cost to the end and start its effect's record from
	#    the state the cost left.
	# 3. Run the record to the end.
	# 4. Return SHA-256 of every part, and how many events were recorded.
	var parts: Array = []
	var record: ResolutionRecord = run["record"]
	if run.has("trigger"):
		var trigger: TriggerCondition = run["trigger"]
		var state: GameState = run["state"]
		parts.append(trigger.fires_on(GameEvent.from_dict(record.triggering_event.to_dict()), state.copy(), run["player"]))
	if run.has("paying"):
		var paid: ResolutionOutcome = _resolve_fully(run["paying"], rule)
		parts.append(_summary_of(paid))
		var after_cost: ResolutionRecord = ResolutionRecord.from_dict(record.to_dict())
		var paid_state: GameState = paid.resulting_state.copy()
		paid_state.open_resolution = null
		paid_state.pending_choice = null
		after_cost.starting_state = paid_state.to_dict()
		record = after_cost
	parts.append(_summary_of(_resolve_fully(record, rule)))
	var event_count: int = 0
	for part: Variant in parts:
		if part is Dictionary:
			event_count += (part["events"] as Array).size()
	var hashing: HashingContext = HashingContext.new()
	hashing.start(HashingContext.HASH_SHA256)
	hashing.update(var_to_bytes(parts))
	return {"fingerprint": hashing.finish().hex_encode(), "event_count": event_count}


func _resolve_fully(record: ResolutionRecord, rule: AnswerRule) -> ResolutionOutcome:
	# Plain-English implementation:
	# 1. Run the record with the effect runner.
	# 2. While it stops on a question, answer it by `rule` (the first option, the
	#    last, or rotating: option (answers so far * 7 + 3) modulo the option
	#    count), and run it again; stop after MAXIMUM_ANSWERS (asserting it never
	#    gets there).
	# 3. Return the finished outcome.
	var runner: EffectRunner = _composition.build_effect_runner(_catalog)
	var outcome: ResolutionOutcome = runner.run(record)
	var answers_given: int = 0
	while not outcome.is_finished and answers_given < MAXIMUM_ANSWERS:
		var question: PendingChoice = outcome.raised_choice
		var option_index: int = (answers_given * 7 + 3) % question.options.size()
		if rule == AnswerRule.ALWAYS_FIRST:
			option_index = 0
		elif rule == AnswerRule.ALWAYS_LAST:
			option_index = question.options.size() - 1
		var answered: ResolutionRecord = _examples.with_answer(outcome.resulting_state.open_resolution, option_index)
		outcome = runner.run(answered)
		answers_given += 1
	assert_true(outcome.is_finished, "A behaviour should finish within %d answers." % MAXIMUM_ANSWERS)
	assert_false(outcome.is_replay_mismatch, "A behaviour should never mismatch its own replay.")
	return outcome


func _summary_of(outcome: ResolutionOutcome) -> Dictionary:
	# Plain-English implementation:
	# 1. Return the final state's dictionary and every event's dictionary.
	var events: Array[Dictionary] = []
	for event: GameEvent in outcome.new_events:
		events.append(event.to_dict())
	return {"state": outcome.resulting_state.to_dict(), "events": events}


## Turn 2's Main phase with plenty going on: the Calligrapher (Player 1) at
## (2, 0) with 1 Ink, two Spirits (one Inked twice), the Dancer (Player 2) at
## (2, 5) with 2 Frenzy, two Fish, Scales in four zones (one zone at 3, so the
## third-Scale passive has something to act on), both Artists' cards in hand
## and deck, and Masterpiece cards to place. Some Summons are still in their
## pools, so summoning cards can summon.
func _busy_position() -> GameState:
	# Plain-English implementation:
	# 1. Start from the shared base position.
	# 2. Add the blue and green Spirits and the golden and magenta Fish, and
	#    return the state.
	var state: GameState = _base_position()
	_add_unit(state, CALLIGRAPHER_PLAYER, &"calligrapher.sealbrush_spirit_blue", Vector2i(2, 4), false, {&"ink": 2})
	_add_unit(state, CALLIGRAPHER_PLAYER, &"calligrapher.sealbrush_spirit_green", Vector2i(1, 1), false, {})
	_add_unit(state, DANCER_PLAYER, &"dancer.dancing_fish_golden", Vector2i(3, 3), false, {})
	_add_unit(state, DANCER_PLAYER, &"dancer.dancing_fish_magenta", Vector2i(1, 4), false, {})
	return state


## The same position with every Summon on the board, so every Summon's own card
## has its unit: all four Spirits (one exhausted with 3 Ink, so refreshing is
## possible; one Inked next to the Dancer) and all three Fish.
func _crowded_position() -> GameState:
	# Plain-English implementation:
	# 1. Start from the shared base position.
	# 2. Add all four Spirits and all three Fish, and return the state.
	var state: GameState = _base_position()
	_add_unit(state, CALLIGRAPHER_PLAYER, &"calligrapher.sealbrush_spirit_blue", Vector2i(2, 4), false, {&"ink": 2})
	_add_unit(state, CALLIGRAPHER_PLAYER, &"calligrapher.sealbrush_spirit_green", Vector2i(1, 1), false, {&"ink": 1})
	_add_unit(state, CALLIGRAPHER_PLAYER, &"calligrapher.sealbrush_spirit_purple", Vector2i(3, 1), false, {&"ink": 1})
	_add_unit(state, CALLIGRAPHER_PLAYER, &"calligrapher.sealbrush_spirit_yellow", Vector2i(0, 2), true, {&"ink": 3})
	_add_unit(state, DANCER_PLAYER, &"dancer.dancing_fish_golden", Vector2i(3, 3), false, {})
	_add_unit(state, DANCER_PLAYER, &"dancer.dancing_fish_magenta", Vector2i(1, 4), false, {})
	_add_unit(state, DANCER_PLAYER, &"dancer.dancing_fish_cyan", Vector2i(4, 4), false, {})
	return state


## Turn 2's Main phase: both Artists (the Calligrapher at (2, 0) with 1 Ink, the
## Dancer at (2, 5) with 2 Frenzy), Scales in four zones (one at 3), and each
## player with two cards in hand and six in the deck from their own deck list.
func _base_position() -> GameState:
	# Plain-English implementation:
	# 1. Start from the two-player example, the Calligrapher as Player 1 and the
	#    Dancer as Player 2, at turn 2's Main phase.
	# 2. Place both Artists and the Scales.
	# 3. Give each player their hand and deck, and return the state.
	var state: GameState = _examples.two_player_state()
	state.turn_number = 2
	state.players[CALLIGRAPHER_PLAYER].artist_id = ARTISTS[CALLIGRAPHER_PLAYER]
	state.players[DANCER_PLAYER].artist_id = ARTISTS[DANCER_PLAYER]
	state.units[1] = _examples.unit(1, CALLIGRAPHER_PLAYER, &"calligrapher", Unit.Kind.ARTIST, Vector2i(2, 0), false, {&"ink": 1})
	state.units[2] = _examples.unit(2, DANCER_PLAYER, &"dancer", Unit.Kind.ARTIST, Vector2i(2, 5), false, {&"frenzy": 2})
	state.next_unit_id = 3
	for zone_and_count: Array in [[Vector2i(0, 3), 3], [Vector2i(3, 4), 2], [Vector2i(4, 1), 1], [Vector2i(2, 2), 1]]:
		state.board.zone_tokens[zone_and_count[0]] = {&"scale": zone_and_count[1]} as Dictionary[StringName, int]
	for player: int in [CALLIGRAPHER_PLAYER, DANCER_PLAYER]:
		var deck_list: Array[StringName] = _catalog.artist(ARTISTS[player]).deck_card_ids
		var cards: Array[StringName] = []
		for card_number: int in range(8):
			cards.append(deck_list[card_number % deck_list.size()])
		state.players[player].hand.assign(cards.slice(0, 2))
		state.players[player].deck.assign(cards.slice(2))
	return state


func _add_unit(state: GameState, owner_player: int, definition_id: StringName, zone: Vector2i, is_exhausted: bool, tokens: Dictionary) -> void:
	# Plain-English implementation:
	# 1. Add a Summon with the next unit id, then raise the next unit id.
	state.units[state.next_unit_id] = _examples.unit(state.next_unit_id, owner_player, definition_id, Unit.Kind.SUMMON, zone, is_exhausted, tokens)
	state.next_unit_id += 1


## The first of a few sample events (a move of the Dancer, a Scale making 3 in
## a zone, an Ascension) that `trigger` fires on for `player`, or null.
func _sample_event_for(trigger: TriggerCondition, state: GameState, player: int) -> GameEvent:
	# Plain-English implementation:
	# 1. Build the sample events.
	# 2. Return the first the trigger fires on, offered copies of the event and
	#    the state; null when none fires it.
	var samples: Array[GameEvent] = [
		_event(GameEvent.Kind.UNIT_MOVED, {"unit_id": 2, "from": Vector2i(1, 5), "to": Vector2i(2, 5), "skipped_zones": [] as Array[Vector2i]}),
		_event(GameEvent.Kind.TOKENS_ADDED, {"zone": Vector2i(0, 3), "token": &"scale", "count": 1}),
		_event(GameEvent.Kind.ARTIST_ASCENDED, {"player": player}),
	]
	for sample: GameEvent in samples:
		if trigger.fires_on(GameEvent.from_dict(sample.to_dict()), state.copy(), player):
			return sample
	return null


func _event(kind: GameEvent.Kind, public_details: Dictionary) -> GameEvent:
	# Plain-English implementation:
	# 1. Return an event of that kind with those public details and no private part.
	var event: GameEvent = GameEvent.new()
	event.kind = kind
	event.public_details = public_details
	event.private_viewer = GameEvent.NO_PRIVATE_VIEWER
	return event


func _artist_record(state: GameState, kind: ResolutionRecord.Kind, source_kind: BehaviourReference.Kind, player: int, passive_index: int) -> ResolutionRecord:
	# Plain-English implementation:
	# 1. Make a record of `kind` for the player's Artist behaviour of `source_kind`
	#    (the given passive index), tied to no chain slot, starting from `state`.
	var record: ResolutionRecord = ResolutionRecord.new()
	record.kind = kind
	record.source = BehaviourReference.new()
	record.source.kind = source_kind
	record.source.card_id = &""
	record.source.effect_index = -1
	record.source.unit_id = BehaviourReference.NO_UNIT
	record.source.artist_id = state.players[player].artist_id
	record.source.passive_index = passive_index
	record.chain_slot_index = -1
	record.controlling_player = player
	record.starting_state = state.to_dict()
	return record


func _card_record(state: GameState, kind: ResolutionRecord.Kind, slot: ChainSlot) -> ResolutionRecord:
	# Plain-English implementation:
	# 1. Make a record of `kind` for the slot's card effect, controlled by the
	#    slot's owner, starting from `state`, as the chain rules do.
	var record: ResolutionRecord = ResolutionRecord.new()
	record.kind = kind
	record.source = BehaviourReference.new()
	record.source.kind = BehaviourReference.Kind.CARD_EFFECT
	record.source.card_id = slot.source.card_id
	record.source.effect_index = slot.source.effect_index
	record.source.unit_id = slot.source.unit_id
	record.source.passive_index = -1
	record.chain_slot_index = slot.index
	record.controlling_player = slot.owner_player
	record.starting_state = state.to_dict()
	return record


func _card_ids_of(artist: ArtistDefinition) -> Array[StringName]:
	# Plain-English implementation:
	# 1. Return the Artist's deck cards, Ability cards and Ascended side.
	var ids: Array[StringName] = artist.deck_card_ids + artist.ability_card_ids
	if artist.ascended_ability_card_id != &"":
		ids.append(artist.ascended_ability_card_id)
	return ids


func _effect_script_paths() -> Array[String]:
	# Plain-English implementation:
	# 1. Return every script under res://data/artists/ whose name ends in
	#    _effect.gd, sorted.
	return _scanner.scripts_under(DATA_FOLDER, [] as Array[String]).filter(
			func(path: String) -> bool: return path.ends_with("_effect.gd"))
