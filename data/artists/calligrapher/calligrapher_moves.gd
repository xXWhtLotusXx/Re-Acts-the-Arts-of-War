class_name CalligrapherMoves
extends Resource

## The pieces several of the Calligrapher's cards share. Her effects hold the
## one instance in pieces/calligrapher_moves.tres as a constant; like a card
## effect it keeps nothing between calls (no variables).

const INK: StringName = &"ink"
## Her Sealbrush Spirits, in the order a summon takes the first free one
## (ruling R29).
const SEALBRUSH_SPIRITS: Array[StringName] = [
	&"calligrapher.sealbrush_spirit_blue",
	&"calligrapher.sealbrush_spirit_green",
	&"calligrapher.sealbrush_spirit_purple",
	&"calligrapher.sealbrush_spirit_yellow",
]


## "**Ink** any 1 **Artist or Summon**", the opening of most of her Action cards.
func ink_any_one_unit(context: EffectContext) -> void:
	# Plain-English implementation:
	# 1. List every unit on the board, both players', in unit-id order.
	# 2. Ask her to choose one, and place 1 Ink on it (it fails if her Ink has
	#    run out, ruling R18).
	var everyone: Array[int] = []
	for candidate: Unit in context.units():
		everyone.append(candidate.unit_id)
	if everyone.is_empty():
		return
	var chosen: int = context.choose_unit(context.controlling_player(), everyone, "Ink which Artist or Summon?")
	context.add_tokens_to_unit(chosen, INK, 1)


## Her Sealbrush Spirits carrying 1 or more Ink, in unit-id order.
func inked_spirits(context: EffectContext) -> Array[Unit]:
	# Plain-English implementation:
	# 1. Keep each unit she owns that is a Sealbrush Spirit carrying Ink.
	var me: int = context.controlling_player()
	var found: Array[Unit] = []
	for candidate: Unit in context.units():
		if candidate.owner_player == me and SEALBRUSH_SPIRITS.has(candidate.definition_id) and candidate.tokens.get(INK, 0) > 0:
			found.append(candidate)
	return found


## "Summon a **Sealbrush Spirit**" in one of `zones`, chosen now (ruling R13).
func summon_a_spirit_in_one_of(context: EffectContext, zones: Array[Vector2i]) -> void:
	# Plain-English implementation:
	# 1. If no zone is offered, or all four Spirits are already on the board,
	#    the summon fails without a question (ruling R29).
	# 2. Otherwise ask her to choose one of `zones` (occupied ones included: a
	#    choice may fail, rulebook).
	# 3. Summon the first free Spirit there; an occupied zone makes it fail.
	if zones.is_empty() or not _has_a_spirit_left(context):
		return
	var me: int = context.controlling_player()
	var zone: Vector2i = context.choose_zone(me, zones, "Summon a Sealbrush Spirit where?")
	context.summon_first_available(me, SEALBRUSH_SPIRITS, zone)


func _has_a_spirit_left(context: EffectContext) -> bool:
	# Plain-English implementation:
	# 1. Return true when her pool still holds any Sealbrush Spirit colour.
	var me: int = context.controlling_player()
	for spirit: StringName in SEALBRUSH_SPIRITS:
		if context.summons_left(me, spirit) > 0:
			return true
	return false
