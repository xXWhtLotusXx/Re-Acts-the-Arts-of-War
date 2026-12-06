class_name ProgressAndSummonSpiritEffect
extends CardEffect

## The Calligrapher B: "Progress my **Masterpiece**. I summon a **Sealbrush
## Spirit** in an adjacent zone [adjacent icon]." Cost: "EXHAUST ME".
## The Calligrapher Ascended B: "Progress my **Masterpiece**. I summon a
## **Sealbrush Spirit** in an adjacent zone [adjacent icon]." Cost: "EXHAUST
## ME".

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
	# 1. Progress my Masterpiece (the usual progress question).
	# 2. If I am no longer on the board, the summon fails.
	# 3. Otherwise ask me to choose a zone adjacent to me, chosen now at
	#    resolution (ruling R13), and summon the first free Sealbrush Spirit
	#    there (ruling R29); with none left, no zone is asked for.
	context.progress_masterpiece(context.controlling_player())
	var her: Unit = context.unit(context.source_unit_id())
	if her == null:
		return
	MOVES.summon_a_spirit_in_one_of(context, context.board().adjacent_zones(her.zone))
