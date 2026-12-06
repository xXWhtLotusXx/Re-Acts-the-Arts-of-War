class_name AligningInkEffect
extends CardEffect

## Aligning Ink: "**Ink** any 1 **Artist or Summon**. I may remove 2 **Ink**
## from 1 **Artist or Summon** to exhaust it OR remove 3 **Ink** to refresh it.
## (Note: You cannot exhaust something that already exhausted themselves as a
## cost.)"

const MOVES: CalligrapherMoves = preload("res://data/artists/calligrapher/pieces/calligrapher_moves.tres")

## What removing Ink does to the chosen unit.
enum Alignment {
	EXHAUST,
	REFRESH,
}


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
	# 1. Ink any 1 Artist or Summon.
	# 2. List what I may do, unit by unit: remove 2 Ink from a refreshed unit
	#    carrying 2 or more to exhaust it; remove 3 Ink from an exhausted unit
	#    carrying 3 or more to refresh it. Either player's units count, and the
	#    Ink just placed counts (ruling R30). An exhausted unit is never offered
	#    to be exhausted (the card's note).
	# 3. With nothing to offer, stop. Otherwise I pick one, or Done ("I may").
	# 4. Remove the Ink, then exhaust or refresh the unit.
	MOVES.ink_any_one_unit(context)
	var candidates: Array[Dictionary] = []
	for candidate: Unit in context.units():
		var ink: int = candidate.tokens.get(MOVES.INK, 0)
		if not candidate.is_exhausted and ink >= 2:
			candidates.append({"unit_id": candidate.unit_id, "alignment": Alignment.EXHAUST})
		elif candidate.is_exhausted and ink >= 3:
			candidates.append({"unit_id": candidate.unit_id, "alignment": Alignment.REFRESH})
	if candidates.is_empty():
		return
	var picked: Dictionary = context.pick_one_or_done(context.controlling_player(), candidates, "Remove Ink to exhaust or refresh a unit?")
	if picked.is_empty():
		return
	if picked["alignment"] == Alignment.EXHAUST:
		context.remove_tokens_from_unit(picked["unit_id"], MOVES.INK, 2)
		context.exhaust_unit(picked["unit_id"])
	else:
		context.remove_tokens_from_unit(picked["unit_id"], MOVES.INK, 3)
		context.refresh_unit(picked["unit_id"])
