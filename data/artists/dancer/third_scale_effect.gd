class_name ThirdScaleEffect
extends CardEffect

## PASSIVE: "When a zone [zone icon] has 3 **Scales**, immediately remove them,
## then choose to either summon a **Dancing Fish** or deal 1 damage to that
## zone [zone icon]."

const MOVES: DancerMoves = preload("res://data/artists/dancer/pieces/dancer_moves.tres")


func can_pay_cost(_context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. Never played: this runs when my passive fires, so it is never offered.
	return false


func pay_cost(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Nothing to pay.
	pass


func resolve(context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Read the zone from the event that fired the passive.
	# 2. Remove 3 Scales from that zone at once ("immediately remove them").
	# 3. Ask me: summon a Dancing Fish there, or deal 1 damage to that zone. The
	#    summon fails in an occupied zone or with no Fish left (printed FAQ;
	#    ruling R26).
	var zone: Vector2i = context.triggering_event().public_details["zone"]
	context.remove_tokens_from_zone(zone, MOVES.SCALE, 3)
	var me: int = context.controlling_player()
	if context.choose_yes_or_no(me, "Summon a Dancing Fish there? (No: deal 1 damage to that zone.)"):
		context.summon_first_available(me, MOVES.DANCING_FISH, zone)
	else:
		context.damage_zones([zone])
