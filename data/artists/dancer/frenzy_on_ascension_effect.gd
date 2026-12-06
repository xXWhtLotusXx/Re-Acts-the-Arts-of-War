class_name FrenzyOnAscensionEffect
extends CardEffect

## The Dancer Ascended (PASSIVE): "When I **Ascend**, Place 3 **Frenzy** tokens
## on me, then **Descend** me. I cannot have more than 5 **Frenzy** tokens."

const MOVES: DancerMoves = preload("res://data/artists/dancer/pieces/dancer_moves.tres")
const FRENZY_GAINED: int = 3
const MOST_FRENZY_HE_CAN_HOLD: int = 5


func can_pay_cost(_context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. Never played: this runs when my passive fires, so it is never offered.
	return false


func pay_cost(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Nothing to pay.
	pass


func resolve(context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Find my Artist unit (the Dancer); if he isn't on the board, the Frenzy
	#    can't be placed.
	# 2. Otherwise place up to 3 Frenzy on me, never above 5 on me ("I cannot
	#    have more than 5 Frenzy tokens"). His pool holds exactly 5 and Frenzy
	#    only ever sits on him, so the pool already enforces this; the explicit
	#    cap keeps the printed rule visible if that ever changes.
	# 3. Then Descend me.
	var me: int = context.controlling_player()
	var him: Unit = context.unit(context.artist_unit_id(me))
	if him != null:
		var room: int = MOST_FRENZY_HE_CAN_HOLD - him.tokens.get(MOVES.FRENZY, 0)
		context.add_tokens_to_unit(him.unit_id, MOVES.FRENZY, mini(FRENZY_GAINED, room))
	context.descend(me)
