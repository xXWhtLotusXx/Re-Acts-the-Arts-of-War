class_name PlaceScalesBehindEffect
extends CardEffect

## PASSIVE: "Whenever I move or am moved, place a **Scale** token in every zone
## [zone icon] I move out of, jump over, or pass through."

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
	# 1. Read the movement that fired the passive (the triggering event) and find
	#    me, the Dancer.
	# 2. For a move, jump or teleport: place 1 Scale in the zone I left and 1 in
	#    every zone I jumped over or passed through (rulings R1, R24, R34).
	# 3. For a swap: place 1 Scale only in the zone I left (ruling R26).
	# 4. Each Scale is placed on its own, in that order, so a third Scale in a
	#    zone acts at once, before the next Scale is placed (ruling R36).
	var event: GameEvent = context.triggering_event()
	var my_unit: int = context.artist_unit_id(context.controlling_player())
	var zones: Array[Vector2i] = []
	if event.kind == GameEvent.Kind.UNIT_MOVED:
		zones.append(event.public_details["from"])
		zones.append_array(event.public_details["skipped_zones"])
	elif event.public_details["first_unit_id"] == my_unit:
		zones.append(event.public_details["first_from"])
	else:
		zones.append(event.public_details["second_from"])
	for zone: Vector2i in zones:
		context.add_tokens_to_zone(zone, MOVES.SCALE, 1)
