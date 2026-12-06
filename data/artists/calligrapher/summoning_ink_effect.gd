class_name SummoningInkEffect
extends CardEffect

## Summoning Ink: "**Ink** any 1 **Artist or Summon**. Summon a **Sealbrush
## Spirit** adjacent [adjacent icon] to an **Inked Sealbrush Spirit** OR
## adjacent [adjacent icon] to me."

const MOVES: CalligrapherMoves = preload("res://data/artists/calligrapher/pieces/calligrapher_moves.tres")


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
	# 1. Ink any 1 Artist or Summon (a Spirit Inked now counts below).
	# 2. List the on-board zones adjacent to an Inked Sealbrush Spirit of mine
	#    or adjacent to me, each once, in reading order, chosen now
	#    (ruling R13).
	# 3. Ask me to choose one and summon the first free Sealbrush Spirit there
	#    (ruling R29); with none left, no zone is asked for.
	MOVES.ink_any_one_unit(context)
	var centres: Array[Vector2i] = []
	var her: Unit = context.unit(context.artist_unit_id(context.controlling_player()))
	if her != null:
		centres.append(her.zone)
	for spirit: Unit in MOVES.inked_spirits(context):
		centres.append(spirit.zone)
	var board: Board = context.board()
	var zones: Array[Vector2i] = []
	for zone: Vector2i in board.all_zones_in_order():
		for centre: Vector2i in centres:
			if board.adjacent_zones(centre).has(zone):
				zones.append(zone)
				break
	MOVES.summon_a_spirit_in_one_of(context, zones)
