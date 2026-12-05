class_name EngineTestComposition
extends RefCounted

## Wires the real rules engine for engine tests, exactly as the composition root
## will, around a catalog the test fills in itself. Tests may create concrete
## classes; production code may only do so in a composition root.


## A ReactRulesEngine whose collaborators are the real implementations.
func build_rules_engine(catalog: CardCatalog) -> RulesEngine:
	# Plain-English implementation:
	# 1. damage_rules = ReactDamageRules with [BlockTokenHitModifier].
	# 2. masterpiece_rules = ReactMasterpieceRules.
	# 3. effect_runner = ReplayingEffectRunner(catalog,
	#    RecordedEffectContextFactory(catalog, damage_rules, masterpiece_rules)).
	# 4. chain_rules = ReactChainRules(catalog, effect_runner).
	# 5. phase_rules = ReactPhaseRules(catalog, chain_rules, masterpiece_rules, effect_runner).
	# 6. Return ReactRulesEngine(catalog, phase_rules, chain_rules,
	#    masterpiece_rules, effect_runner).
	assert(false, "not implemented: step 1.2")
	return null


## The real effect runner, wired exactly as the composition root will wire it.
func build_effect_runner(catalog: CardCatalog) -> EffectRunner:
	return ReplayingEffectRunner.new(catalog, build_effect_context_factory(catalog))


## The real chain rules around `effect_runner`, which should be built from the
## same catalog.
func build_chain_rules(catalog: CardCatalog, effect_runner: EffectRunner) -> ChainRules:
	return ReactChainRules.new(catalog, effect_runner)


func build_masterpiece_rules() -> MasterpieceRules:
	return ReactMasterpieceRules.new()


## The real effect context factory, with the real damage and Masterpiece rules.
func build_effect_context_factory(catalog: CardCatalog) -> EffectContextFactory:
	var damage_rules: DamageRules = ReactDamageRules.new([BlockTokenHitModifier.new()])
	var masterpiece_rules: MasterpieceRules = ReactMasterpieceRules.new()
	return RecordedEffectContextFactory.new(catalog, damage_rules, masterpiece_rules)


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
