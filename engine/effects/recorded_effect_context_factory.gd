class_name RecordedEffectContextFactory
extends EffectContextFactory

## Creates RecordedEffectContexts wired to the rules they need for damage,
## Masterpiece progress and drawing. A factory creating its product is the
## composition-root rule's allowed exception: the factory itself is built in the
## composition root.

var _catalog: CardCatalog
var _damage_rules: DamageRules
var _masterpiece_rules: MasterpieceRules
var _deck_rules: DeckRules


func _init(catalog: CardCatalog, damage_rules: DamageRules, masterpiece_rules: MasterpieceRules, deck_rules: DeckRules) -> void:
	# Plain-English implementation:
	# 1. Keep the catalog and the damage, Masterpiece and deck rules for every context
	#    this factory creates.
	_catalog = catalog
	_damage_rules = damage_rules
	_masterpiece_rules = masterpiece_rules
	_deck_rules = deck_rules


func create_context(
		record: ResolutionRecord,
		working_state: GameState,
		answers: Array[int]) -> EffectRunContext:
	# Plain-English implementation:
	# 1. Return a new RecordedEffectContext over working_state, with the record,
	#    the answers, the catalog, and the damage, Masterpiece and deck rules.
	#    (A factory creating its product is the composition-root rule's allowed
	#    exception: this factory is itself built in the composition root.)
	return RecordedEffectContext.new(record, working_state, answers, _catalog, _damage_rules, _masterpiece_rules, _deck_rules)
