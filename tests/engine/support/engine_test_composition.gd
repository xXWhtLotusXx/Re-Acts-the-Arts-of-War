class_name EngineTestComposition
extends RefCounted

## Wires the real rules engine for engine tests, exactly as the composition root
## will, around a catalog the test fills in itself. Tests may create concrete
## classes; production code may only do so in a composition root.


## A ReactRulesEngine whose collaborators are the real implementations, wired
## as the composition root will wire them.
func build_rules_engine(catalog: CardCatalog) -> RulesEngine:
	var effect_runner: EffectRunner = build_effect_runner(catalog)
	var chain_rules: ChainRules = build_chain_rules(catalog, effect_runner)
	return ReactRulesEngine.new(catalog, _phase_rules_around(catalog, chain_rules, effect_runner), chain_rules, effect_runner)


## The real phase rules, wired as in build_rules_engine, for tests that start a
## phase from a hand-built state.
func build_phase_rules(catalog: CardCatalog) -> PhaseRules:
	var effect_runner: EffectRunner = build_effect_runner(catalog)
	return _phase_rules_around(catalog, build_chain_rules(catalog, effect_runner), effect_runner)


## The real effect runner, wired exactly as the composition root will wire it.
func build_effect_runner(catalog: CardCatalog) -> EffectRunner:
	return ReplayingEffectRunner.new(catalog, build_effect_context_factory(catalog))


## The real chain rules around `effect_runner`, which should be built from the
## same catalog.
func build_chain_rules(catalog: CardCatalog, effect_runner: EffectRunner) -> ChainRules:
	return ReactChainRules.new(catalog, effect_runner)


func build_masterpiece_rules() -> MasterpieceRules:
	return ReactMasterpieceRules.new()


## The real effect context factory, with the real damage, Masterpiece and deck
## rules.
func build_effect_context_factory(catalog: CardCatalog) -> EffectContextFactory:
	var damage_rules: DamageRules = _build_damage_rules()
	return RecordedEffectContextFactory.new(catalog, damage_rules, build_masterpiece_rules(), ReactDeckRules.new(damage_rules))


func _build_damage_rules() -> DamageRules:
	return ReactDamageRules.new([BlockTokenHitModifier.new()])


func _phase_rules_around(catalog: CardCatalog, chain_rules: ChainRules, effect_runner: EffectRunner) -> PhaseRules:
	return ReactPhaseRules.new(catalog, chain_rules, build_masterpiece_rules(), effect_runner, ReactDeckRules.new(_build_damage_rules()))


## A minimal Artist for engine tests: a deck of one plain card, no Ability cards,
## empty summon and token pools, a setup that does nothing, and no passives. Tests
## fill in whatever pools or passives they need.
func plain_artist(artist_id: StringName, deck_card_id: StringName) -> ArtistDefinition:
	var artist: ArtistDefinition = ArtistDefinition.new()
	artist.id = artist_id
	artist.name = String(artist_id)
	artist.has_deck = true
	artist.deck_card_ids.assign([deck_card_id])
	artist.setup_behaviour = DoNothingEffect.new()
	return artist
