class_name DivingStepEffect
extends CardEffect

## Diving Step: "I move to an unoccupied zone [zone icon] in my row or column.
## This movement is not blocked by other **Artists and Summons**. (Note: This
## drops scale tokens in every zone [zone icon] I've passed through.)"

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
	# 2. Ask me to choose an unoccupied zone in my row or column (reading order),
	#    chosen now (ruling R13); with none, nothing happens.
	# 3. Teleport me there along the row or column: other units don't block it,
	#    and I enter only the destination (ruling R24).
	# 4. My passive then leaves a Scale in the zone I left and every zone I
	#    passed (rulings R24, R34).
	var me: int = context.controlling_player()
	var him: Unit = context.unit(context.artist_unit_id(me))
	if him == null:
		return
	var zones: Array[Vector2i] = []
	for zone: Vector2i in context.board().all_zones_in_order():
		var is_in_line: bool = (zone.x == him.zone.x) != (zone.y == him.zone.y)
		if is_in_line and context.unit_in_zone(zone) == -1:
			zones.append(zone)
	if zones.is_empty():
		return
	context.teleport_unit_through(him.unit_id, context.choose_zone(me, zones, "Dive to which zone?"))
