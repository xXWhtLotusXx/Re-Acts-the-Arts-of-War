class_name ReactDeckRules
extends DeckRules

## Drawing per the rulebook and ruling R4. Losing goes through the damage rules,
## which own every way the game ends.

var _damage_rules: DamageRules


func _init(damage_rules: DamageRules) -> void:
	_damage_rules = damage_rules


func draw_card(working_state: GameState, player: int, events: Array[GameEvent]) -> bool:
	var drawing: PlayerState = working_state.players[player]
	# The hand limit comes first: a draw at 6 fails without touching the deck,
	# even an empty one (ruling R19).
	if drawing.hand.size() >= PlayerState.HAND_LIMIT:
		events.append(_event(GameEvent.Kind.DRAW_FAILED_HAND_FULL, {"player": player}))
		return false
	if not drawing.has_deck:
		# Never a loss (ruling R4): the Artist's passive replaces the draw.
		events.append(_event(GameEvent.Kind.DRAW_REPLACED, {"player": player}))
		return false
	if drawing.deck.is_empty():
		_damage_rules.declare_loss(working_state, player, events)
		return false
	var card_id: StringName = drawing.deck.pop_back()
	drawing.hand.append(card_id)
	var drawn: GameEvent = _event(GameEvent.Kind.CARD_DRAWN, {"player": player})
	drawn.private_details = {"card_id": card_id}
	drawn.private_viewer = player
	events.append(drawn)
	return true


func _event(kind: GameEvent.Kind, public_details: Dictionary) -> GameEvent:
	var event: GameEvent = GameEvent.new()
	event.kind = kind
	event.public_details = public_details
	event.private_viewer = GameEvent.NO_PRIVATE_VIEWER
	return event
