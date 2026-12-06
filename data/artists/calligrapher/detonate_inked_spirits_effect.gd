class_name DetonateInkedSpiritsEffect
extends CardEffect

## The Calligrapher Ascended: "Each **Inked Sealbrush Spirit** deals 1 damage
## to all adjacent zones [adjacent icon]. This does not damage me or my
## **Summons**. Then remove all **Inked Sealbrush Spirits** and **Descend**
## me." Cost: "EXHAUST ME".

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
	# 1. Find every Inked Sealbrush Spirit of mine.
	# 2. For each, list its adjacent zones; a zone next to two Inked Spirits is
	#    listed twice (two hits, ruling R7).
	# 3. Leave out every zone holding me or one of my Summons ("This does not
	#    damage me or my Summons").
	# 4. Deal all those hits in one damage call, so they are simultaneous and
	#    can tie (rulings R28, R20).
	# 5. Then remove every Inked Sealbrush Spirit, found again now ("Then
	#    remove"), and Descend me.
	var me: int = context.controlling_player()
	var my_zones: Array[Vector2i] = []
	for candidate: Unit in context.units():
		if candidate.owner_player == me:
			my_zones.append(candidate.zone)
	var hits: Array[Vector2i] = []
	for spirit: Unit in MOVES.inked_spirits(context):
		for zone: Vector2i in context.board().adjacent_zones(spirit.zone):
			if not my_zones.has(zone):
				hits.append(zone)
	context.damage_zones(hits)
	for spirit: Unit in MOVES.inked_spirits(context):
		context.remove_unit(spirit.unit_id)
	context.descend(me)
