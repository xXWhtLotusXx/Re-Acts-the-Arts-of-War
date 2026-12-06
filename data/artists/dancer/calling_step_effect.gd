class_name CallingStepEffect
extends CardEffect

## Calling Step: "Choose another **Artist or Summon** in my row or column and
## make it **Jump** once towards me. I **Jump** once in any direction
## [direction icon]."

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
	# 1. Find me; if I'm not on the board, nothing happens.
	# 2. Ask me to choose another Artist or Summon in my row or column
	#    (unit-id order); with none, skip to step 4.
	# 3. That unit Jumps once towards me; if it was next to me it jumps over me
	#    to the first empty zone beyond (reference card: "possibly throwing them
	#    over himself"); a Jump with nowhere to land fails.
	# 4. Then, if I'm still on the board, ask me to choose a direction (all
	#    four), and I Jump once that way.
	var me: int = context.controlling_player()
	var him: Unit = context.unit(context.artist_unit_id(me))
	if him == null:
		return
	var in_line: Array[int] = []
	for candidate: Unit in context.units():
		if candidate.unit_id != him.unit_id and (candidate.zone.x == him.zone.x) != (candidate.zone.y == him.zone.y):
			in_line.append(candidate.unit_id)
	if not in_line.is_empty():
		var called: int = context.choose_unit(me, in_line, "Make which unit Jump towards you?")
		var called_unit: Unit = context.unit(called)
		if called_unit != null:
			context.jump_unit(called, MOVES.direction_towards(called_unit.zone, him.zone))
	if context.unit(him.unit_id) == null:
		return
	MOVES.jump_in_a_chosen_direction(context, him.unit_id, Direction.all_in_order())
