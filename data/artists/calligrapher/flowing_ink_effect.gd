class_name FlowingInkEffect
extends CardEffect

## Flowing Ink: "**Ink** any 1 **Artist or Summon**. Move all **Inked Artists
## and Summons** 1 space in the chosen direction simultaneously (if they are
## able to do so)." Cost: "CHOOSE A DIRECTION [direction icon]".

const MOVES: CalligrapherMoves = preload("res://data/artists/calligrapher/pieces/calligrapher_moves.tres")


func can_pay_cost(_context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. Always payable: any direction may be chosen.
	return true


func pay_cost(context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Ask me to choose a direction and store it on the slot (CHOOSE A
	#    DIRECTION).
	context.set_chain_direction(context.choose_direction(context.controlling_player(), "Choose a direction."))


func resolve(context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Ink any 1 Artist or Summon (fails if her Ink has run out).
	# 2. Move every Inked Artist and Summon 1 space in the stored direction
	#    together, in one shift (ruling R31: an Inked unit moves if its
	#    destination is on the board and empty or held by an Inked unit that is
	#    itself moving; one blocked by the edge or an un-Inked unit stays, and so
	#    do the Inked units lined up behind it).
	MOVES.ink_any_one_unit(context)
	var inked: Array[int] = []
	for candidate: Unit in context.units():
		if candidate.tokens.get(MOVES.INK, 0) > 0:
			inked.append(candidate.unit_id)
	context.move_units_together(inked, context.chain_direction())
