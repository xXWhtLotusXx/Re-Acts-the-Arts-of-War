class_name ClosingInkEffect
extends CardEffect

## Closing Ink: "**Ink** any 1 **Artist or Summon**. I may remove 1 **Ink**
## from 1 **Artist or Summon** to move it 1 space in the chosen direction
## [direction icon] OR remove 3 **ink** to move it 2 spaces in the chosen
## direction [direction icon]." Cost: "CHOOSE A DIRECTION [direction icon]".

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
	# 1. Ink any 1 Artist or Summon.
	# 2. List what I may do, unit by unit: remove 1 Ink from a unit carrying 1 or
	#    more to move it 1 space in the stored direction; remove 3 Ink from a
	#    unit carrying 3 or more to move it 2 spaces.
	# 3. With nothing to offer, stop. Otherwise I pick one, or Done ("I may").
	# 4. Remove the Ink, then move the unit; it goes as far as it can
	#    (ruling R16).
	MOVES.ink_any_one_unit(context)
	var candidates: Array[Dictionary] = []
	for candidate: Unit in context.units():
		var ink: int = candidate.tokens.get(MOVES.INK, 0)
		if ink >= 1:
			candidates.append({"unit_id": candidate.unit_id, "spaces": 1})
		if ink >= 3:
			candidates.append({"unit_id": candidate.unit_id, "spaces": 2})
	if candidates.is_empty():
		return
	var picked: Dictionary = context.pick_one_or_done(context.controlling_player(), candidates, "Remove Ink to move a unit?")
	if picked.is_empty():
		return
	var spaces: int = picked["spaces"]
	context.remove_tokens_from_unit(picked["unit_id"], MOVES.INK, 1 if spaces == 1 else 3)
	context.move_unit(picked["unit_id"], context.chain_direction(), spaces)
