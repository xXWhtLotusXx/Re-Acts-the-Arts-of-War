class_name InkEveryUnitEffect
extends CardEffect

## The Calligrapher A: "I **Ink** every single **Artist and Summon** on the
## board, including my opponent's **Artists and Summons**." Cost: "EXHAUST ME".
## The Calligrapher Ascended A: "I **Ink** every single **Artist and Summon**
## on the board, including my opponent's **Artists and Summons**." Cost:
## "EXHAUST ME".

const MOVES: CalligrapherMoves = preload("res://data/artists/calligrapher/pieces/calligrapher_moves.tres")
const EXHAUST_ME: ExhaustMeCost = preload("res://data/shared/exhaust_me_cost.tres")


func can_pay_cost(context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. EXHAUST ME: my unit (the card's unit) is on the board and refreshed.
	return EXHAUST_ME.can_pay(context)


func pay_cost(context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Exhaust my unit (EXHAUST ME).
	EXHAUST_ME.pay(context)


func resolve(context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. List every Artist and Summon on the board, both players' ("including my
	#    opponent's"), in unit-id order.
	# 2. When her Ink left covers them all, place 1 Ink on each; no question is
	#    asked.
	# 3. Otherwise she chooses which unit gets each Ink she has left, one at a
	#    time, never the same unit twice (ruling R32); the rest get none
	#    (ruling R18).
	var everyone: Array[int] = []
	for candidate: Unit in context.units():
		everyone.append(candidate.unit_id)
	var ink_left: int = context.tokens_left_in_pool(MOVES.INK)
	if ink_left >= everyone.size():
		for unit_id: int in everyone:
			context.add_tokens_to_unit(unit_id, MOVES.INK, 1)
		return
	var waiting: Array[int] = everyone.duplicate()
	for ink_number: int in range(ink_left):
		var chosen: int = context.choose_unit(context.controlling_player(), waiting, "Ink which Artist or Summon?")
		context.add_tokens_to_unit(chosen, MOVES.INK, 1)
		waiting.erase(chosen)
