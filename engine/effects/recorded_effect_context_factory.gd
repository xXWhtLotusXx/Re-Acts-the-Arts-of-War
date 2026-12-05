class_name RecordedEffectContextFactory
extends EffectContextFactory

## Creates RecordedEffectContexts wired to the rules they need for damage,
## Masterpiece progress and triggers.

var _catalog: CardCatalog
var _damage_rules: DamageRules
var _masterpiece_rules: MasterpieceRules


func _init(catalog: CardCatalog, damage_rules: DamageRules, masterpiece_rules: MasterpieceRules) -> void:
	_catalog = catalog
	_damage_rules = damage_rules
	_masterpiece_rules = masterpiece_rules


func create_context(
		record: ResolutionRecord,
		working_state: GameState,
		answers: Array[int]) -> EffectContext:
	# Plain-English implementation:
	# 1. Return a new RecordedEffectContext over working_state, with the record,
	#    the answers, the catalog, and both rule collaborators.
	#    (A factory creating its product is the composition-root rule's allowed
	#    exception: this factory is itself built in the composition root.)
	assert(false, "not implemented: step 1.4")
	return null
