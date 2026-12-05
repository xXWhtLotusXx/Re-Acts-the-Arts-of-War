class_name RecordedEffectContextFactory
extends EffectContextFactory

## Creates RecordedEffectContexts wired to the rules they need for damage,
## Masterpiece progress and triggers. A factory creating its product is the
## composition-root rule's allowed exception: the factory itself is built in the
## composition root.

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
		answers: Array[int]) -> EffectRunContext:
	return RecordedEffectContext.new(record, working_state, answers, _catalog, _damage_rules, _masterpiece_rules)
