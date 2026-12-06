class_name PhonePlayerController
extends PlayerController

## A seat played from a phone, on the table's side, while the match is played:
## what the seat may see goes out over its PlayerConnection, and its answers
## come back. It reads every message on that connection: answers are kept,
## STILL_HERE shows the phone is alive, and anything else is dropped. After a
## drop the MatchCoordinator makes a new controller for the phone's new
## connection.

## Answers waiting to be taken; beyond this, the oldest are dropped (a phone
## sends one answer per question).
const MOST_WAITING_ANSWERS: int = 16

var _connection: PlayerConnection
var _answers: Array[SeatAnswer] = []
var _silent_milliseconds: int = 0


func _init(connection: PlayerConnection) -> void:
	# Plain-English implementation:
	# 1. Keep the connection.
	assert(false, "not implemented: step 3.2")


func poll(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Poll the connection and add the elapsed time to the silence.
	# 2. For each message: any message resets the silence; an ANSWER becomes a
	#    SeatAnswer (its payload was already checked: exactly an int "choice_id"
	#    and an int "option_index"); every other kind is dropped.
	# 3. Keep at most MOST_WAITING_ANSWERS, dropping the oldest.
	assert(false, "not implemented: step 3.2")


func show_step(view: GameView, seen_events: Array[GameEvent]) -> void:
	# Plain-English implementation:
	# 1. Send an EVENT_BATCH with each seen event's to_dict(), when there are any.
	# 2. Send a VIEW_UPDATE with the view's visible_state.
	assert(false, "not implemented: step 3.2")


func take_answer() -> SeatAnswer:
	# Plain-English implementation:
	# 1. Return the oldest kept answer and forget it, or null when there is none.
	assert(false, "not implemented: step 3.2")
	return null


func is_present() -> bool:
	# Plain-English implementation:
	# 1. Return whether the connection is open and the phone has been heard from
	#    within ProtocolMessage.SILENCE_LIMIT_MILLISECONDS.
	assert(false, "not implemented: step 3.2")
	return false
