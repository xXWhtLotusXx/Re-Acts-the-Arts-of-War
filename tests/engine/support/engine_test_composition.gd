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


## A minimal Artist for engine tests: no setup behaviour, no passives, and a deck
## of `deck_size` copies of one plain card, named after what the test needs.
func plain_artist(artist_id: StringName, deck_card_id: StringName) -> ArtistDefinition:
	# Plain-English implementation:
	# 1. Create an ArtistDefinition with the given id and name, has_deck true,
	#    deck_card_ids [deck_card_id], no Ability cards, an empty summon pool,
	#    a setup behaviour that does nothing, and no passive triggers.
	assert(false, "not implemented: step 1.2")
	return null
