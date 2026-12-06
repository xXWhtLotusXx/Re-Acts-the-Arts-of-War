class_name CalligrapherSetupEffect
extends CardEffect

## SET UP: "Summon a **Sealbrush Spirit** in a zone adjacent [adjacent icon] to
## me."

const MOVES: CalligrapherMoves = preload("res://data/artists/calligrapher/pieces/calligrapher_moves.tres")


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
	# 1. Find my Artist unit (the Calligrapher); if she isn't on the board,
	#    nothing happens.
	# 2. Ask me to choose one of the on-board zones adjacent to her, in Direction
	#    order, and summon the first free Sealbrush Spirit there (ruling R29;
	#    occupied zones are offered too, and make the summon fail).
	var her: Unit = context.unit(context.artist_unit_id(context.controlling_player()))
	if her == null:
		return
	MOVES.summon_a_spirit_in_one_of(context, context.board().adjacent_zones(her.zone))
