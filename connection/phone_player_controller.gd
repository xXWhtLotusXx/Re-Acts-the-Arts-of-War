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
	_connection = connection


func poll(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Poll the connection and add the elapsed time to the silence.
	# 2. For each message: any message resets the silence; an ANSWER becomes a
	#    SeatAnswer (its payload was already checked: exactly an int "choice_id"
	#    and an int "option_index"); every other kind is dropped.
	# 3. Keep at most MOST_WAITING_ANSWERS, dropping the oldest.
	_connection.poll(elapsed_milliseconds)
	_silent_milliseconds += elapsed_milliseconds
	for message: ProtocolMessage in _connection.take_messages():
		_silent_milliseconds = 0
		if message.kind == ProtocolMessage.Kind.ANSWER:
			_answers.append(SeatAnswer.new(message.payload["choice_id"], message.payload["option_index"]))
	while _answers.size() > MOST_WAITING_ANSWERS:
		_answers.pop_front()


func show_step(view: GameView, seen_events: Array[GameEvent]) -> void:
	# Plain-English implementation:
	# 1. Send an EVENT_BATCH with each seen event's to_dict(), when there are any.
	# 2. Send a VIEW_UPDATE with the view's visible_state.
	if not seen_events.is_empty():
		var saved_events: Array[Dictionary] = []
		for event: GameEvent in seen_events:
			saved_events.append(event.to_dict())
		_connection.send(ProtocolMessage.new(ProtocolMessage.Kind.EVENT_BATCH, {"events": saved_events}))
	_connection.send(ProtocolMessage.new(ProtocolMessage.Kind.VIEW_UPDATE, {"view": view.visible_state}))


func take_answer() -> SeatAnswer:
	# Plain-English implementation:
	# 1. Return the oldest kept answer and forget it, or null when there is none.
	if _answers.is_empty():
		return null
	return _answers.pop_front()


func is_present() -> bool:
	# Plain-English implementation:
	# 1. Return whether the connection is open and the phone has been heard from
	#    within ProtocolMessage.SILENCE_LIMIT_MILLISECONDS.
	return _connection.is_open() and _silent_milliseconds <= ProtocolMessage.SILENCE_LIMIT_MILLISECONDS
