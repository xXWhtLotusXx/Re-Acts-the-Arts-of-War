class_name ReactDamageRules
extends DamageRules

## Damage per the rulebook and rulings R2 (damage is zone-based) and R7 (each hit
## is separate).

var _hit_modifiers: Array[HitModifier]


func _init(hit_modifiers: Array[HitModifier]) -> void:
	_hit_modifiers = hit_modifiers


func resolve_hit(hit: DamageHit, working_state: GameState, events: Array[GameEvent]) -> void:
	var landing: DamageHit = hit
	for modifier: HitModifier in _hit_modifiers:
		landing = modifier.modify_hit(landing, working_state, events)
		if landing.is_prevented:
			return
	# Damage is zone-based, so whoever stands there is hit, the attacker's own
	# units included (ruling R2).
	var hit_unit: Unit = _unit_in_zone(working_state, landing.zone)
	if hit_unit == null:
		events.append(_event(GameEvent.Kind.HIT_ON_EMPTY_ZONE, {"zone": landing.zone}))
		return
	if hit_unit.kind == Unit.Kind.SUMMON:
		# Pools are worked out from what is on the board, so the summon and its
		# riding tokens are back in their owners' pools once it is gone.
		working_state.units.erase(hit_unit.unit_id)
		events.append(_event(GameEvent.Kind.UNIT_REMOVED, {
			"unit_id": hit_unit.unit_id,
			"owner_player": hit_unit.owner_player,
			"definition_id": hit_unit.definition_id,
			"zone": hit_unit.zone,
		}))
		return
	var damaged: PlayerState = working_state.players[hit_unit.owner_player]
	damaged.damage += 1
	events.append(_event(GameEvent.Kind.ARTIST_DAMAGED, {
		"player": hit_unit.owner_player,
		"damage": damaged.damage,
		"zone": landing.zone,
	}))


func settle_game_end(working_state: GameState, events: Array[GameEvent]) -> void:
	if working_state.outcome != GameState.Outcome.IN_PROGRESS:
		return
	var first_is_beaten: bool = working_state.players[0].damage >= PlayerState.DAMAGE_TO_LOSE
	var second_is_beaten: bool = working_state.players[1].damage >= PlayerState.DAMAGE_TO_LOSE
	if first_is_beaten and second_is_beaten:
		_end_game(working_state, GameState.Outcome.TIE, events)
	elif first_is_beaten:
		_end_game(working_state, GameState.Outcome.PLAYER_TWO_WINS, events)
	elif second_is_beaten:
		_end_game(working_state, GameState.Outcome.PLAYER_ONE_WINS, events)


func declare_loss(working_state: GameState, losing_player: int, events: Array[GameEvent]) -> void:
	if working_state.outcome != GameState.Outcome.IN_PROGRESS:
		return
	var outcome: GameState.Outcome = GameState.Outcome.PLAYER_TWO_WINS if losing_player == 0 else GameState.Outcome.PLAYER_ONE_WINS
	_end_game(working_state, outcome, events)


func _end_game(working_state: GameState, outcome: GameState.Outcome, events: Array[GameEvent]) -> void:
	working_state.outcome = outcome
	working_state.phase = Phase.Kind.GAME_OVER
	working_state.pending_choice = null
	events.append(_event(GameEvent.Kind.GAME_ENDED, {"outcome": outcome}))


func _unit_in_zone(working_state: GameState, zone: Vector2i) -> Unit:
	for unit_id: int in working_state.units:
		if working_state.units[unit_id].zone == zone:
			return working_state.units[unit_id]
	return null


func _event(kind: GameEvent.Kind, public_details: Dictionary) -> GameEvent:
	var event: GameEvent = GameEvent.new()
	event.kind = kind
	event.public_details = public_details
	event.private_viewer = GameEvent.NO_PRIVATE_VIEWER
	return event
