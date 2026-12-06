class_name DancerSetupEffect
extends CardEffect

## SET UP: "Place 1 **Scale** token in each of my 3 adjacent zones [adjacent
## icon]."

const MOVES: DancerMoves = preload("res://data/artists/dancer/pieces/dancer_moves.tres")


func can_pay_cost(_context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. Always payable: setup has no cost.
	return true


func pay_cost(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Nothing to pay.
	pass


func resolve(context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Find my Artist unit (the Dancer); if he isn't on the board, nothing
	#    happens.
	# 2. Place 1 Scale in each zone adjacent to him that is on the board; zones
	#    off the board are skipped. (From his star, as the printed "each of my 3
	#    adjacent zones" assumes, that is 3.)
	var him: Unit = context.unit(context.artist_unit_id(context.controlling_player()))
	if him == null:
		return
	for zone: Vector2i in context.board().adjacent_zones(him.zone):
		context.add_tokens_to_zone(zone, MOVES.SCALE, 1)
