class_name PivotingStepEffect
extends CardEffect

## Pivoting Step: "I swap with an adjacent [adjacent icon] **Artist or Summon**
## up to 3 consecutive times. I cannot swap with the same **Artist or Summon**
## twice."

const MOVES: DancerMoves = preload("res://data/artists/dancer/pieces/dancer_moves.tres")


func can_pay_cost(_context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. Always payable (blank cost bar).
	return true


func pay_cost(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Nothing to pay.
	pass


func resolve(context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Up to 3 times: offer every unit adjacent to me that I haven't swapped
	#    with during this card (unit-id order), plus Done; on a pick, swap with
	#    it ("I cannot swap with the same Artist or Summon twice").
	# 2. Stop early on Done, with nobody left to offer, or if I leave the board.
	# 3. Each swap leaves 1 Scale only in the zone I swapped out of (ruling R26,
	#    through my passive).
	var me: int = context.controlling_player()
	var swapped: Array[int] = []
	for swap_number: int in range(3):
		var him: Unit = context.unit(context.artist_unit_id(me))
		if him == null:
			return
		var neighbours: Array[Vector2i] = context.board().adjacent_zones(him.zone)
		var candidates: Array[Dictionary] = []
		for candidate: Unit in context.units():
			if candidate.unit_id != him.unit_id and neighbours.has(candidate.zone) and not swapped.has(candidate.unit_id):
				candidates.append({"unit_id": candidate.unit_id})
		if candidates.is_empty():
			return
		var picked: Dictionary = context.pick_one_or_done(me, candidates, "Swap with which unit?")
		if picked.is_empty():
			return
		context.swap_units(him.unit_id, picked["unit_id"])
		swapped.append(picked["unit_id"])
