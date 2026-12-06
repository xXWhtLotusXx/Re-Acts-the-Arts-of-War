class_name SheathingRespiteEffect
extends CardEffect

## Sheathing Respite: "I draw 2 cards, then end my turn." Cost: "DISCARD 1 CARD
## / REMOVE 2 INKS FROM 1 ZONE [target-zone icon]".

const MOVES: CalligrapherMoves = preload("res://data/artists/calligrapher/pieces/calligrapher_moves.tres")


func can_pay_cost(context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. I hold at least 1 card in hand, and some unit on the board carries 2 or
	#    more Ink (ruling R27: the 2 Ink come from one unit).
	if context.hand(context.controlling_player()).is_empty():
		return false
	return not _units_with_two_ink(context).is_empty()


func pay_cost(context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Ask me which card in my hand to discard, and discard it (DISCARD 1
	#    CARD).
	# 2. Ask me which unit carrying 2 or more Ink to use (none left: nothing more
	#    is paid), record its zone as the slot's target zone (the printed
	#    "FROM 1 ZONE", so the table can show it), and remove 2 Ink from it
	#    (ruling R27).
	var me: int = context.controlling_player()
	context.discard_card(me, context.choose_card(me, context.hand(me), "Discard which card?"))
	var holders: Array[int] = _units_with_two_ink(context)
	if holders.is_empty():
		return
	var chosen: int = context.choose_unit(me, holders, "Take 2 Ink from which unit?")
	var holder: Unit = context.unit(chosen)
	if holder != null:
		context.set_chain_target_zone(holder.zone)
	context.remove_tokens_from_unit(chosen, MOVES.INK, 2)


func resolve(context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Draw 2 cards (each draw follows the usual draw rules).
	# 2. Then end my turn: the chain finishes, then the End phase runs.
	context.draw_cards(context.controlling_player(), 2)
	context.end_turn()


func _units_with_two_ink(context: EffectContext) -> Array[int]:
	# Plain-English implementation:
	# 1. Return the ids of the units carrying 2 or more Ink, in unit-id order.
	var holders: Array[int] = []
	for candidate: Unit in context.units():
		if candidate.tokens.get(MOVES.INK, 0) >= 2:
			holders.append(candidate.unit_id)
	return holders
