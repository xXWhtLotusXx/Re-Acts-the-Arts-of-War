class_name ReactDamageRules
extends DamageRules

## Damage per the rulebook and rulings R2 (damage is zone-based) and R7 (each hit
## is separate).

var _hit_modifiers: Array[HitModifier]


func _init(hit_modifiers: Array[HitModifier]) -> void:
	_hit_modifiers = hit_modifiers


func resolve_hit(hit: DamageHit, working_state: GameState, events: Array[GameEvent]) -> void:
	# Plain-English implementation:
	# 1. Pass the hit through every hit modifier in order (Block tokens first).
	#    Stop if a modifier prevents it.
	# 2. No unit in the zone: record HIT_ON_EMPTY_ZONE. Any unit in the zone is
	#    hit, including the attacker's own (ruling R2).
	# 3. A summon: remove it; its riding tokens return to their owners' pools;
	#    it returns to its owner's summon pool; record UNIT_REMOVED.
	# 4. An Artist: add 1 to its owner's damage (one Masterpiece card turns face
	#    down); record ARTIST_DAMAGED.
	# 5. Do not decide the outcome here: settle_game_end runs once the whole
	#    effect step's hits have landed, so simultaneous lethal hits tie.
	assert(false, "not implemented: step 1.5")


func settle_game_end(working_state: GameState, events: Array[GameEvent]) -> void:
	# Plain-English implementation:
	# 1. Find which players have damage >= 3.
	# 2. Both: outcome TIE. One: the other player wins. None: unchanged.
	# 3. When decided: phase GAME_OVER, no pending question, record GAME_ENDED.
	assert(false, "not implemented: step 1.5")
