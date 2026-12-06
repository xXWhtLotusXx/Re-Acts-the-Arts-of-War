class_name EngineTestComposition
extends RefCounted

## Wires the real rules engine for engine tests, exactly as the composition root
## will, around a catalog the test fills in itself. Tests may create concrete
## classes; production code may only do so in a composition root.


## A ReactRulesEngine whose collaborators are the real implementations, wired
## as the composition root will wire them.
func build_rules_engine(catalog: CardCatalog) -> RulesEngine:
	# Plain-English implementation:
	# 1. effect_runner = build_effect_runner(catalog): a ReplayingEffectRunner
	#    around a RecordedEffectContextFactory with ReactDamageRules
	#    [BlockTokenHitModifier], ReactMasterpieceRules and ReactDeckRules.
	# 2. chain_rules = ReactChainRules(catalog, effect_runner).
	# 3. phase_rules = ReactPhaseRules(catalog, chain_rules, ReactMasterpieceRules,
	#    effect_runner, ReactDeckRules).
	# 4. Return ReactRulesEngine(catalog, phase_rules, chain_rules, effect_runner).
	var effect_runner: EffectRunner = build_effect_runner(catalog)
	var chain_rules: ChainRules = build_chain_rules(catalog, effect_runner)
	return ReactRulesEngine.new(catalog, _phase_rules_around(catalog, chain_rules, effect_runner), chain_rules, effect_runner)


## The real phase rules, wired as in build_rules_engine, for tests that start a
## phase from a hand-built state.
func build_phase_rules(catalog: CardCatalog) -> PhaseRules:
	# Plain-English implementation:
	# 1. Build the real effect runner around the catalog.
	# 2. Build the real chain rules around the catalog and that runner.
	# 3. Return the real phase rules wired around the catalog, chain rules and runner.
	var effect_runner: EffectRunner = build_effect_runner(catalog)
	return _phase_rules_around(catalog, build_chain_rules(catalog, effect_runner), effect_runner)


## The real effect runner, wired exactly as the composition root will wire it.
func build_effect_runner(catalog: CardCatalog) -> EffectRunner:
	# Plain-English implementation:
	# 1. Return a ReplayingEffectRunner around the catalog and the real effect context factory.
	return ReplayingEffectRunner.new(catalog, build_effect_context_factory(catalog))


## The real chain rules around `effect_runner`, which should be built from the
## same catalog.
func build_chain_rules(catalog: CardCatalog, effect_runner: EffectRunner) -> ChainRules:
	# Plain-English implementation:
	# 1. Return ReactChainRules around the catalog and the given effect runner.
	return ReactChainRules.new(catalog, effect_runner)


func build_masterpiece_rules() -> MasterpieceRules:
	# Plain-English implementation:
	# 1. Return new ReactMasterpieceRules.
	return ReactMasterpieceRules.new()


## The real effect context factory, with the real damage, Masterpiece and deck
## rules.
func build_effect_context_factory(catalog: CardCatalog) -> EffectContextFactory:
	# Plain-English implementation:
	# 1. Build the real damage rules.
	# 2. Return a RecordedEffectContextFactory around the catalog, those damage rules, the real
	#    Masterpiece rules and ReactDeckRules built on the same damage rules.
	var damage_rules: DamageRules = _build_damage_rules()
	return RecordedEffectContextFactory.new(catalog, damage_rules, build_masterpiece_rules(), ReactDeckRules.new(damage_rules))


func _build_damage_rules() -> DamageRules:
	# Plain-English implementation:
	# 1. Return ReactDamageRules with a BlockTokenHitModifier as its only hit modifier.
	return ReactDamageRules.new([BlockTokenHitModifier.new()])


func _phase_rules_around(catalog: CardCatalog, chain_rules: ChainRules, effect_runner: EffectRunner) -> PhaseRules:
	# Plain-English implementation:
	# 1. Return ReactPhaseRules around the catalog, the given chain rules, new Masterpiece rules,
	#    the given effect runner, and ReactDeckRules built on new damage rules.
	return ReactPhaseRules.new(catalog, chain_rules, build_masterpiece_rules(), effect_runner, ReactDeckRules.new(_build_damage_rules()))


## A minimal Artist for engine tests: a deck of one plain card, no Ability cards,
## empty summon and token pools, a setup that does nothing, and no passives. Tests
## fill in whatever pools or passives they need.
func plain_artist(artist_id: StringName, deck_card_id: StringName) -> ArtistDefinition:
	# Plain-English implementation:
	# 1. Create an ArtistDefinition with the given id, its name spelled from that
	#    id, has_deck true and deck_card_ids [deck_card_id].
	# 2. Give it a setup behaviour that does nothing; leave Ability cards, summon
	#    and token pools and passive triggers empty.
	var artist: ArtistDefinition = ArtistDefinition.new()
	artist.id = artist_id
	artist.name = String(artist_id)
	artist.has_deck = true
	artist.deck_card_ids.assign([deck_card_id])
	artist.setup_behaviour = DoNothingEffect.new()
	return artist
