class_name MatchCoordinator
extends RefCounted

## The table's side of a local match: seats two phones, runs the match through
## the rules engine (the single source of truth), shows each seat only what it
## may see, and turns each seat's answers into Commands with that seat's player.
## It knows nothing about the network: phones arrive through a TableHost as
## PlayerConnections (vetting rules V22, V23). Built in the table's composition
## root (pull request 4) or in tests, with everything it uses passed in.
##
## It owns each seat's connection for the lobby and for protocol messages
## (pause, rejection, rejoin); while the match is played, the seat's
## PlayerController reads that connection and gives the answers.

enum Stage {
	## Waiting for two phones to join and choose their Artists.
	LOBBY,
	## The match is being played.
	PLAYING,
	## A seated phone dropped; answers wait until every seat is back.
	PAUSED,
	## The match has ended. Phones may still rejoin to see the final position;
	## answers are refused (GAME_ALREADY_OVER); drops change nothing.
	FINISHED,
}

const SEAT_COUNT: int = 2
## A new connection must send JOIN or REJOIN within this time, and at most this
## many may wait at once (the oldest is closed).
const JOIN_WITHIN_MILLISECONDS: int = 5000
const MOST_WAITING_CONNECTIONS: int = 8

var _host: TableHost
var _session: MatchSession
var _secrets: SessionSecrets
var _controller_factory: PlayerControllerFactory
var _artist_ids: Array[StringName]
var _ticket: JoinTicket
var _stage: Stage = Stage.LOBBY
## Seat (player index) -> its phone's connection, while seated.
var _seat_connections: Dictionary[int, PlayerConnection] = {}
var _seat_tokens: Dictionary[int, String] = {}
## Seat -> the controller answering for it, once the match has started.
var _controllers: Dictionary[int, PlayerController] = {}
var _artist_choices: Dictionary[int, StringName] = {}
var _waiting_connections: Array[PlayerConnection] = []
var _waiting_ages: Array[int] = []
var _table_events: Array[GameEvent] = []


## `artist_ids` are the Artists phones may choose (those in the card catalog).
func _init(host: TableHost, session: MatchSession, secrets: SessionSecrets, controller_factory: PlayerControllerFactory, artist_ids: Array[StringName]) -> void:
	# Plain-English implementation:
	# 1. Keep the host, the match session, the session secrets, the controller
	#    factory and the Artists that may be chosen.
	assert(false, "not implemented: step 3.2")


## Opens the table for phones. OK, or why it couldn't open (for the lobby to
## say so); the ticket is then in ticket().
func open() -> Error:
	# Plain-English implementation:
	# 1. Make a new ticket from the session secrets and open the host with it.
	# 2. Return the host's result.
	assert(false, "not implemented: step 3.2")
	return FAILED


## The ticket the lobby shows (as QR and code, through the JoinMethod).
func ticket() -> JoinTicket:
	# Plain-English implementation:
	# 1. Return the ticket made by open().
	assert(false, "not implemented: step 3.2")
	return null


## Moves everything along; call once a frame with the milliseconds since the
## last call.
func poll(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Poll the host and take its new connections as waiting (closing the
	#    oldest beyond MOST_WAITING_CONNECTIONS).
	# 2. Poll each waiting connection and age it. Its first message decides:
	#    JOIN (step 3.2, _join_with), REJOIN (step 3.3, _rejoin_with); anything
	#    else, or nothing within JOIN_WITHIN_MILLISECONDS, closes it. Messages
	#    after the first are dropped (a phone waits for JOIN_ACCEPTED).
	# 3. LOBBY: poll each seated connection. A seat whose connection closed or
	#    went silent for SILENCE_LIMIT_MILLISECONDS is freed (its token and
	#    choice forgotten). CHOOSE_ARTIST: an Artist not among the choices, or
	#    already chosen by the other seat, gets ARTIST_REFUSED; otherwise it is
	#    that seat's choice. Other messages are dropped. After any change, every
	#    seated phone gets LOBBY_UPDATE. When both seats are present and have
	#    chosen, start the match (step 4).
	# 4. Starting: make each seat's controller with the factory; start the
	#    session with MatchSetup(seat 0's Artist, seat 1's Artist, a new seed
	#    from the session secrets, RuleSettings with a coin flip for the first
	#    player); the stage becomes PLAYING; show the first step.
	# 5. PLAYING: poll every controller. If any seat isn't present, pause for the
	#    absent seats (step 3.3). Otherwise, seat 0 then seat 1, take each
	#    waiting answer in turn: make a Command with that seat's player and
	#    apply it; a rejection goes back to that phone alone as ANSWER_REJECTED
	#    and changes nothing; an accepted step is shown, and if the match is now
	#    over the stage becomes FINISHED.
	# 6. PAUSED: poll every controller; answers stay waiting in them. (Rejoining
	#    resumes the match: _rejoin_with.)
	# 7. FINISHED: poll every controller and refuse each answer with
	#    ANSWER_REJECTED (GAME_ALREADY_OVER).
	assert(false, "not implemented: step 3.2")


func stage() -> Stage:
	# Plain-English implementation:
	# 1. Return the current stage.
	assert(false, "not implemented: step 3.2")
	return Stage.LOBBY


## What the shared table screen may see now (GameView.TABLE), or null before
## the match starts.
func table_view() -> GameView:
	# Plain-English implementation:
	# 1. Return the session state's view for the table, or null in the lobby.
	assert(false, "not implemented: step 3.2")
	return null


## The events since the last call, as the table may see them, for the table's
## presenter to animate.
func take_table_events() -> Array[GameEvent]:
	# Plain-English implementation:
	# 1. Return the kept table events in order and forget them.
	assert(false, "not implemented: step 3.2")
	return []


## A JOIN on a waiting connection.
func _join_with(connection: PlayerConnection, message: ProtocolMessage) -> void:
	# Plain-English implementation:
	# 1. Refuse (JOIN_REJECTED, then close) a different protocol version
	#    (VERSION_MISMATCH), a wrong code (WRONG_CODE), a session token that is
	#    given but isn't this table's (WRONG_SESSION), outside the lobby or with
	#    both seats taken (TABLE_FULL).
	# 2. Otherwise seat it in the first free seat (seat 0 is Player 1), with a new
	#    seat token from the session secrets, and reply JOIN_ACCEPTED; every
	#    seated phone then gets LOBBY_UPDATE.
	assert(false, "not implemented: step 3.2")


func _show_step(result: StepResult) -> void:
	# Plain-English implementation:
	# 1. Show each seat's controller view_for(its player) and the step's events
	#    as that player may see them.
	# 2. Keep the events as the table may see them for take_table_events.
	assert(false, "not implemented: step 3.2")


## A REJOIN on a waiting connection: {"code", "seat_token"}.
func _rejoin_with(connection: PlayerConnection, message: ProtocolMessage) -> void:
	# Plain-English implementation:
	# 1. Refuse (JOIN_REJECTED, then close) a different protocol version, a
	#    wrong code, or a seat token that matches no seat (UNKNOWN_SEAT_TOKEN).
	# 2. Close the seat's old connection if it is still around (a phone that
	#    rejoins has left it), and make the new one the seat's; reply
	#    JOIN_ACCEPTED with the same seat and token.
	# 3. LOBBY: send it LOBBY_UPDATE. Otherwise make the seat a new controller
	#    for the new connection, and send it the current view (with any open
	#    question, so it can answer it now); no events are replayed, the view is
	#    the whole truth.
	# 4. If the match was PAUSED and every seat is present again, it goes back to
	#    PLAYING and every phone gets RESUMED.
	assert(false, "not implemented: step 3.3")


func _pause_for(absent_seats: Array[int]) -> void:
	# Plain-English implementation:
	# 1. The stage becomes PAUSED, and every present phone gets PAUSED with the
	#    absent seats. Answers that arrive meanwhile wait in the controllers and
	#    are applied in order once play resumes.
	assert(false, "not implemented: step 3.3")
