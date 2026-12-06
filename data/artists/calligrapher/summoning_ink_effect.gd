class_name SummoningInkEffect
extends CardEffect

## Summoning Ink: "**Ink** any 1 **Artist or Summon**. Summon a **Sealbrush
## Spirit** adjacent [adjacent icon] to an **Inked Sealbrush Spirit** OR
## adjacent [adjacent icon] to me."

func can_pay_cost(_context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. Always payable (blank cost bar).
	assert(false, "not implemented: step 2.3")
	return false


func pay_cost(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Nothing to pay.
	assert(false, "not implemented: step 2.3")


func resolve(_context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. Ask me to choose any 1 Artist or Summon on the board, and place 1 Ink on it.
	# 2. Then ask me to choose a zone adjacent to an Inked Sealbrush Spirit or adjacent to me (each zone offered once, in reading order), chosen now (ruling R13).
	# 3. Summon the first Sealbrush Spirit not on the board (ruling R29) there; it fails if the zone is occupied or none is left.
	assert(false, "not implemented: step 2.3")
