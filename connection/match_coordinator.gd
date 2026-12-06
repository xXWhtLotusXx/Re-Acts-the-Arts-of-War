class_name MatchCoordinator
extends RefCounted

## The table's side of a local match: lets the first phone create the lobby
## (public, or private with a password), seats a second phone, runs the match
## through the rules engine (the single source of truth), shows each seat only
## what it may see, and turns each seat's answers into Commands with that seat's
## player. It knows nothing about the network: phones arrive through a TableHost
## as PlayerConnections (vetting rules V22, V23). Built in the table's
## composition root (pull request 4) or in tests, with everything it uses passed
## in.
##
## It owns each seat's connection for the lobby and for protocol messages
## (pause, rejection, rejoin); while the match is played, the seat's
## PlayerController reads that connection and gives the answers.

enum Stage {
	## No phone has joined yet; the first to join creates the lobby.
	WAITING_FOR_CREATOR,
	## The creator has joined but not yet chosen the lobby's settings.
	CREATING,
	## The lobby exists: waiting for a second phone, and for both Artists.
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
## Wrong passwords allowed in a row before every password join is refused for a
## while (TOO_MANY_ATTEMPTS), so a private lobby's password can't be guessed by
## trying many quickly.
const WRONG_PASSWORDS_ALLOWED: int = 5
const LOCKED_OUT_MILLISECONDS: int = 60000

var _host: TableHost
var _session: MatchSession
var _secrets: SessionSecrets
var _controller_factory: PlayerControllerFactory
var _artist_ids: Array[StringName]
var _ticket: JoinTicket
var _stage: Stage = Stage.WAITING_FOR_CREATOR
var _lobby_name: String
var _visibility: LobbyListing.Visibility = LobbyListing.Visibility.WAITING_FOR_CREATOR
## Kept only on the table; never sent to any phone or advertised.
var _password: String
var _wrong_passwords: int = 0
var _locked_out_milliseconds: int = 0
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


## Opens the table for phones. OK, or why it couldn't open (for the lobby screen
## to say so); the ticket is then in ticket().
func open() -> Error:
	# Plain-English implementation:
	# 1. Make a new ticket from the session secrets and open the host with it.
	# 2. Advertise the table as waiting for a creator.
	# 3. Return the host's result.
	assert(false, "not implemented: step 3.2")
	return FAILED


## The ticket the table's lobby screen shows as a QR code (through the
## JoinMethod).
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
	#    oldest beyond MOST_WAITING_CONNECTIONS). Count down any lock-out.
	# 2. Poll each waiting connection and age it. Its first message decides:
	#    JOIN (_join_with), REJOIN (step 3.3, _rejoin_with); anything else, or
	#    nothing within JOIN_WITHIN_MILLISECONDS, closes it. Messages after the
	#    first are dropped (a phone waits for JOIN_ACCEPTED).
	# 3. CREATING: poll the creator's connection. CREATE_LOBBY with a name of 1
	#    to LONGEST_LOBBY_NAME characters, and PUBLIC with no password or
	#    PRIVATE with a password of SHORTEST_PASSWORD to LONGEST_PASSWORD
	#    characters, creates the lobby: keep the settings, the stage becomes
	#    LOBBY, advertise it (name, visibility, one seat free), send the creator
	#    LOBBY_UPDATE. Bad settings get LOBBY_SETTINGS_REFUSED with the problem.
	#    If the creator drops, the table goes back to WAITING_FOR_CREATOR.
	# 4. LOBBY: poll each seated connection. A seat whose connection closed or
	#    went silent for SILENCE_LIMIT_MILLISECONDS is freed (its token and
	#    choice forgotten); the lobby and its settings stay while any seat is
	#    taken, and when both seats are empty the table goes back to
	#    WAITING_FOR_CREATOR (the lobby is gone). CHOOSE_ARTIST: an Artist not
	#    among the choices, or already chosen by the other seat, gets
	#    ARTIST_REFUSED; otherwise it is that seat's choice. Other messages are
	#    dropped. After any change, every seated phone gets LOBBY_UPDATE and the
	#    advertised listing is updated. When both seats are present and have
	#    chosen, start the match (step 5).
	# 5. Starting: make each seat's controller with the factory; start the
	#    session with MatchSetup(seat 0's Artist, seat 1's Artist, a new seed
	#    from the session secrets, RuleSettings with a coin flip for the first
	#    player); advertise no free seats; the stage becomes PLAYING; show the
	#    first step.
	# 6. PLAYING: poll every controller. If any seat isn't present, pause for the
	#    absent seats (step 3.3). Otherwise, seat 0 then seat 1, take each
	#    waiting answer in turn: make a Command with that seat's player and
	#    apply it; a rejection goes back to that phone alone as ANSWER_REJECTED
	#    and changes nothing; an accepted step is shown, and if the match is now
	#    over the stage becomes FINISHED.
	# 7. PAUSED: poll every controller; answers stay waiting in them. (Rejoining
	#    resumes the match: _rejoin_with.)
	# 8. FINISHED: poll every controller and refuse each answer with
	#    ANSWER_REJECTED (GAME_ALREADY_OVER).
	assert(false, "not implemented: step 3.2")


func stage() -> Stage:
	# Plain-English implementation:
	# 1. Return the current stage.
	assert(false, "not implemented: step 3.2")
	return Stage.WAITING_FOR_CREATOR


## What the shared table screen may see now (GameView.TABLE), or null before
## the match starts.
func table_view() -> GameView:
	# Plain-English implementation:
	# 1. Return the session state's view for the table, or null before the match.
	assert(false, "not implemented: step 3.2")
	return null


## The events since the last call, as the table may see them, for the table's
## presenter to animate.
func take_table_events() -> Array[GameEvent]:
	# Plain-English implementation:
	# 1. Return the kept table events in order and forget them.
	assert(false, "not implemented: step 3.2")
	return []


## A JOIN on a waiting connection: {"session_token", "password"}.
func _join_with(connection: PlayerConnection, message: ProtocolMessage) -> void:
	# Plain-English implementation:
	# 1. Refuse (JOIN_REJECTED, then close) a different protocol version
	#    (VERSION_MISMATCH), or a session token that isn't this table's
	#    (WRONG_SESSION).
	# 2. WAITING_FOR_CREATOR: seat it as seat 0 (Player 1) with a new seat token,
	#    reply JOIN_ACCEPTED with creates_lobby true; the stage becomes
	#    CREATING.
	# 3. CREATING: refuse with LOBBY_NOT_READY. PLAYING, PAUSED or FINISHED, or
	#    both seats taken: refuse with TABLE_FULL.
	# 4. LOBBY, PRIVATE: while locked out, refuse with TOO_MANY_ATTEMPTS. A
	#    password that isn't the lobby's: refuse with WRONG_PASSWORD and count
	#    it; at WRONG_PASSWORDS_ALLOWED in a row, lock out every password join
	#    for LOCKED_OUT_MILLISECONDS. A right one resets the count. (PUBLIC: the
	#    password is ignored.)
	# 5. Otherwise seat it in the free seat with a new seat token, reply
	#    JOIN_ACCEPTED with creates_lobby false; every seated phone then gets
	#    LOBBY_UPDATE, and the advertised listing is updated.
	assert(false, "not implemented: step 3.2")


func _show_step(result: StepResult) -> void:
	# Plain-English implementation:
	# 1. Show each seat's controller view_for(its player) and the step's events
	#    as that player may see them.
	# 2. Keep the events as the table may see them for take_table_events.
	assert(false, "not implemented: step 3.2")


## A REJOIN on a waiting connection: {"session_token", "seat_token"}.
func _rejoin_with(connection: PlayerConnection, message: ProtocolMessage) -> void:
	# Plain-English implementation:
	# 1. Refuse (JOIN_REJECTED, then close) a different protocol version, a
	#    session token that isn't this table's (WRONG_SESSION), or a seat token
	#    that matches no seat (UNKNOWN_SEAT_TOKEN). (The seat token proves the
	#    seat; no password is asked again.)
	# 2. Close the seat's old connection if it is still around (a phone that
	#    rejoins has left it), and make the new one the seat's; reply
	#    JOIN_ACCEPTED with the same seat and token, and creates_lobby true only
	#    while that seat is still creating the lobby.
	# 3. Before the match (CREATING or LOBBY): send it LOBBY_UPDATE when the
	#    lobby exists. Otherwise make the seat a new controller for the new
	#    connection, and send it the current view (with any open question, so it
	#    can answer it now); no events are replayed, the view is the whole truth.
	# 4. If the match was PAUSED and every seat is present again, it goes back to
	#    PLAYING and every phone gets RESUMED.
	assert(false, "not implemented: step 3.3")


func _pause_for(absent_seats: Array[int]) -> void:
	# Plain-English implementation:
	# 1. The stage becomes PAUSED, and every present phone gets PAUSED with the
	#    absent seats. Answers that arrive meanwhile wait in the controllers and
	#    are applied in order once play resumes.
	assert(false, "not implemented: step 3.3")
