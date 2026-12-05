class_name ReactPhaseRules
extends PhaseRules

## Setup and turn flow per the rulebook and rulings R4, R10, R14, Q3, Q4.

const OPENING_HAND_SIZE: int = 4

var _catalog: CardCatalog
var _chain_rules: ChainRules
var _masterpiece_rules: MasterpieceRules
var _effect_runner: EffectRunner


func _init(
		catalog: CardCatalog,
		chain_rules: ChainRules,
		masterpiece_rules: MasterpieceRules,
		effect_runner: EffectRunner) -> void:
	_catalog = catalog
	_chain_rules = chain_rules
	_masterpiece_rules = masterpiece_rules
	_effect_runner = effect_runner


func run_setup(working_state: GameState, setup: MatchSetup, events: Array[GameEvent]) -> void:
	# Plain-English implementation (only the parts that never ask a question):
	# 1. Choose the first player before anything else (ruling R14):
	#    COIN_FLIP draws next_integer_below(2) as the very first random draw
	#    (ruling Q4); PLAYER_ONE / PLAYER_TWO use the override. Record
	#    FIRST_PLAYER_CHOSEN; set first_player and turn_player.
	# 2. Place each Artist's unit refreshed on its start zone.
	# 3. Shuffle each deck with the game's random number generator.
	# 4. Set phase to SETUP and artists_set_up to 0. The Artists' own setup
	#    behaviours may ask questions, so advance_until_question runs them.
	assert(false, "not implemented: step 1.2")


func advance_until_question(working_state: GameState, events: Array[GameEvent]) -> void:
	# Plain-English implementation (loop until a question is pending or the
	# game is over):
	# 0. SETUP: while artists_set_up < 2, open a resolution for the next
	#    Artist's setup behaviour (first player first) and run it. If it stops
	#    on a question, store the question and return; the answer resumes it,
	#    and when it finishes artists_set_up goes up by 1. Once both are done,
	#    each player with a deck draws OPENING_HAND_SIZE cards, turn_number
	#    becomes 1 and the phase becomes START_OF_TURN.
	# 1. START_OF_TURN: resolve start-of-turn passive triggers, the Turn Player's
	#    first; then go to MASTERPIECE.
	# 2. MASTERPIECE: skip on the first player's first turn; otherwise ask the
	#    Turn Player the progress question (ruling R10) and stop.
	# 3. DRAW: both players draw 1, the Turn Player first. A draw at the hand
	#    limit fails; an empty deck loses unless the Artist has no deck (R4).
	#    Then MAIN.
	# 4. MAIN: when the chain is empty, ask the Turn Player PLAY_OR_PASS (their
	#    Intentions, or Pass to end the Main phase); when the chain is building,
	#    ask whoever has priority; when it is resolving, run the next slot.
	# 5. END: refresh every exhausted unit of both players; resolve end-of-turn
	#    triggers, the Turn Player's first (ruling Q3); make the other player the
	#    Turn Player, add 1 to turn_number, go to START_OF_TURN.
	# 6. Stop as soon as outcome is not IN_PROGRESS (phase GAME_OVER, no question).
	assert(false, "not implemented: step 1.2")
