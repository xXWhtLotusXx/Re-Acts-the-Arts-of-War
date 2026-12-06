class_name ConvergingStepEffect
extends CardEffect

## Converging Step: "Remove up to 7 **Scales** from anywhere on the board. If 3
## or more **Scales** were removed, summon a **Dancing Fish** in the target
## zone [target-zone icon]. If 7 **Scales** were removed, I also draw 1 card."
## Cost: "TARGET ANY 1 ZONE [target-zone icon] CONTAINING A SCALE".

const MOVES: DancerMoves = preload("res://data/artists/dancer/pieces/dancer_moves.tres")


func can_pay_cost(context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. Some zone on the board holds at least 1 Scale.
	return not _zones_with_scales(context).is_empty()


func pay_cost(context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Ask me to choose a zone holding a Scale and store it as the slot's
	#    target zone (TARGET ANY 1 ZONE CONTAINING A SCALE).
	var zone: Vector2i = context.choose_zone(context.controlling_player(), _zones_with_scales(context), "Target which zone holding a Scale?")
	context.set_chain_target_zone(zone)


func resolve(context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Up to 7 times: offer every zone holding a Scale (reading order), plus
	#    Done; on a pick, remove 1 Scale from it. Scales in the target zone
	#    count too. Stop on Done or when no Scale is left.
	# 2. If 3 or more Scales were removed, summon a Dancing Fish in the target
	#    zone, even if its own Scale is gone by now (ruling R35): the first free
	#    one (ruling R29); it fails if the zone is occupied or none is left.
	# 3. If 7 were removed, I also draw 1 card.
	var me: int = context.controlling_player()
	var removed: int = 0
	while removed < 7:
		var candidates: Array[Dictionary] = []
		for zone: Vector2i in _zones_with_scales(context):
			candidates.append({"zone": zone})
		if candidates.is_empty():
			break
		var picked: Dictionary = context.pick_one_or_done(me, candidates, "Remove a Scale from which zone? (%d removed)" % removed)
		if picked.is_empty():
			break
		if not context.remove_tokens_from_zone(picked["zone"], MOVES.SCALE, 1):
			break
		removed += 1
	if removed >= 3:
		context.summon_first_available(me, MOVES.DANCING_FISH, context.chain_target_zone())
	if removed == 7:
		context.draw_cards(me, 1)


func _zones_with_scales(context: EffectContext) -> Array[Vector2i]:
	# Plain-English implementation:
	# 1. Return every zone holding at least 1 Scale, in reading order.
	var zones: Array[Vector2i] = []
	for zone: Vector2i in context.board().all_zones_in_order():
		if context.zone_token_count(zone, MOVES.SCALE) > 0:
			zones.append(zone)
	return zones
