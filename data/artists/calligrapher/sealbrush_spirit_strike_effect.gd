class_name SealbrushSpiritStrikeEffect
extends CardEffect

## Sealbrush Spirit B: "If I am **Inked**, I deal 1 damage to the target zone
## [target-zone icon]." Cost: "EXHAUST ME / TARGET AN ADJACENT ZONE [adjacent
## icon]".

const MOVES: CalligrapherMoves = preload("res://data/artists/calligrapher/pieces/calligrapher_moves.tres")
const EXHAUST_ME: ExhaustMeCost = preload("res://data/shared/exhaust_me_cost.tres")


func can_pay_cost(context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. EXHAUST ME: this Spirit is on the board and refreshed.
	return EXHAUST_ME.can_pay(context)


func pay_cost(context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Exhaust this Spirit (EXHAUST ME).
	# 2. If it is somehow gone, nothing more is paid.
	# 3. Otherwise ask me to choose one of the on-board zones adjacent to this
	#    Spirit and store it as the slot's target zone (TARGET AN ADJACENT
	#    ZONE). The target stays even if the Spirit moves later (FAQ page).
	EXHAUST_ME.pay(context)
	var spirit: Unit = context.unit(context.source_unit_id())
	if spirit == null:
		return
	var zone: Vector2i = context.choose_zone(context.controlling_player(), context.board().adjacent_zones(spirit.zone), "Target which adjacent zone?")
	context.set_chain_target_zone(zone)


func resolve(context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. If this Spirit is no longer on the board, nothing happens ("I deal":
	#    ruling R25).
	# 2. If this Spirit carries no Ink now, at resolution, nothing happens ("If I
	#    am Inked"; reference card: "if they're inked at resolution").
	# 3. Otherwise deal 1 damage to the target zone.
	var spirit: Unit = context.unit(context.source_unit_id())
	if spirit == null or spirit.tokens.get(MOVES.INK, 0) <= 0:
		return
	context.damage_zones([context.chain_target_zone()])
