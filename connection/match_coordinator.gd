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
## Waiting connections one device may hold: a stranger can't fill every waiting
## place with silent connections and so keep a dropped phone from rejoining.
const MOST_WAITING_CONNECTIONS_PER_DEVICE: int = 2
## Connections waiting to be closed at once; beyond this they close at once.
const MOST_CLOSING_CONNECTIONS: int = 16
## Wrong passwords one device may send in a row before its password joins are
## refused for a while (TOO_MANY_ATTEMPTS); each further lock-out of that device
## lasts twice as long. Kept per device, so a stranger can't lock friends out.
const WRONG_PASSWORDS_ALLOWED: int = 5
const LOCKED_OUT_MILLISECONDS: int = 60000
## The creator has this long to create the lobby; a phone that joins first and
## never creates it would otherwise hold the table.
const CREATE_WITHIN_MILLISECONDS: int = 60000
## A refused or dropped connection is closed this long after its last message,
## so that message arrives first (closing at once can drop it on a real
## connection).
const CLOSE_REFUSED_AFTER_MILLISECONDS: int = 1000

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
## Per device (PlayerConnection.sender_key): wrong passwords in a row, lock-outs
## so far, and the milliseconds of lock-out left.
var _wrong_passwords: Dictionary[String, int] = {}
var _lock_outs: Dictionary[String, int] = {}
var _locked_out_milliseconds: Dictionary[String, int] = {}
var _creating_milliseconds: int = 0
## Seat (player index) -> its phone's connection, while seated.
var _seat_connections: Dictionary[int, PlayerConnection] = {}
var _seat_tokens: Dictionary[int, String] = {}
## Seat -> the controller answering for it, once the match has started.
var _controllers: Dictionary[int, PlayerController] = {}
var _artist_choices: Dictionary[int, StringName] = {}
var _waiting_connections: Array[PlayerConnection] = []
var _waiting_ages: Array[int] = []
var _refused_connections: Array[PlayerConnection] = []
var _refused_ages: Array[int] = []
## Seat -> milliseconds since its phone was last heard from, before the match
## (the controllers watch it once the match starts).
var _seat_silences: Dictionary[int, int] = {}
var _table_events: Array[GameEvent] = []
## The seats absent while PAUSED.
var _absent_seats: Array[int] = []
## Seat -> answers a replaced controller had received but not yet given, kept
## when its phone rejoins so they aren't lost (taken before the new
## controller's).
var _carried_answers: Dictionary[int, Array] = {}


## `artist_ids` are the Artists phones may choose (those in the card catalog).
func _init(host: TableHost, session: MatchSession, secrets: SessionSecrets, controller_factory: PlayerControllerFactory, artist_ids: Array[StringName]) -> void:
	# Plain-English implementation:
	# 1. Keep the host, the match session, the session secrets, the controller
	#    factory and the Artists that may be chosen.
	_host = host
	_session = session
	_secrets = secrets
	_controller_factory = controller_factory
	_artist_ids = artist_ids.duplicate()


## Opens the table for phones. OK, or why it couldn't open (for the lobby screen
## to say so); the ticket is then in ticket().
func open() -> Error:
	# Plain-English implementation:
	# 1. Make a new ticket from the session secrets and open the host with it.
	# 2. Advertise the table as waiting for a creator.
	# 3. Return the host's result.
	_ticket = _secrets.new_ticket()
	var opened: Error = _host.open(_ticket)
	_advertise()
	return opened


## The ticket the table's lobby screen shows as a QR code (through the
## JoinMethod).
func ticket() -> JoinTicket:
	# Plain-English implementation:
	# 1. Return the ticket made by open().
	return _ticket


## Moves everything along; call once a frame with the milliseconds since the
## last call.
func poll(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Poll the host and take its new connections as waiting. A device already
	#    holding MOST_WAITING_CONNECTIONS_PER_DEVICE has its oldest closed; beyond
	#    MOST_WAITING_CONNECTIONS in all, the oldest connection of the device
	#    holding the most is closed (so neither one flooding device nor many can
	#    push out a real phone). Count down every device's lock-out.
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
	#    If the creator drops, or hasn't created it within
	#    CREATE_WITHIN_MILLISECONDS, the table goes back to WAITING_FOR_CREATOR.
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
	_host.poll(elapsed_milliseconds)
	for connection: PlayerConnection in _host.take_new_connections():
		_wait_for(connection)
	for device: String in _locked_out_milliseconds.keys():
		_locked_out_milliseconds[device] -= elapsed_milliseconds
		if _locked_out_milliseconds[device] <= 0:
			_locked_out_milliseconds.erase(device)
	_poll_refused_connections(elapsed_milliseconds)
	_poll_waiting_connections(elapsed_milliseconds)
	match _stage:
		Stage.CREATING:
			_poll_creator(elapsed_milliseconds)
		Stage.LOBBY:
			_poll_lobby(elapsed_milliseconds)
		Stage.PLAYING, Stage.PAUSED, Stage.FINISHED:
			_poll_match(elapsed_milliseconds)


func stage() -> Stage:
	# Plain-English implementation:
	# 1. Return the current stage.
	return _stage


## What the shared table screen may see now (GameView.TABLE), or null before
## the match starts.
func table_view() -> GameView:
	# Plain-English implementation:
	# 1. Return the session state's view for the table, or null before the match.
	if _stage in [Stage.WAITING_FOR_CREATOR, Stage.CREATING, Stage.LOBBY]:
		return null
	return _session.current().state.view_for(GameView.TABLE)


## The setup the match was started with (its Artists and seed), for the
## table's music to choose its theme; null before the match starts. The seed
## stays on the table: it is never sent to a phone.
func match_setup() -> MatchSetup:
	# Plain-English implementation:
	# 1. Return null before the match (WAITING_FOR_CREATOR, CREATING, LOBBY).
	# 2. Otherwise return the session's setup.
	if _stage in [Stage.WAITING_FOR_CREATOR, Stage.CREATING, Stage.LOBBY]:
		return null
	return _session.setup()


## The events since the last call, as the table may see them, for the table's
## presenter to animate.
func take_table_events() -> Array[GameEvent]:
	# Plain-English implementation:
	# 1. Return the kept table events in order and forget them.
	var taken: Array[GameEvent] = _table_events
	_table_events = []
	return taken


## What the table's lobby screen shows now: never the password or any token.
func lobby_summary() -> LobbySummary:
	# Plain-English implementation:
	# 1. Return a summary with the stage, the lobby's name and visibility, the
	#    seated seats in order, and the Artist each has chosen.
	var summary: LobbySummary = LobbySummary.new()
	summary.stage = _stage
	summary.lobby_name = _lobby_name
	summary.visibility = _visibility
	for seat: int in range(SEAT_COUNT):
		if _seat_connections.has(seat):
			summary.seated_players.append(seat)
	summary.artist_choices = _artist_choices.duplicate()
	return summary


## The host frees a seat whose phone holds it without choosing an Artist (step
## 4.6). Only in CREATING or LOBBY; false when the seat is empty, has chosen an
## Artist, or the match has started.
func remove_seat(seat: int) -> bool:
	# Plain-English implementation:
	# 1. Refuse (false) outside CREATING and LOBBY, for an empty seat, or for a
	#    seat that has chosen an Artist.
	# 2. Send the seat's phone JOIN_REJECTED with REMOVED_BY_TABLE and free
	#    the seat (_free_seat closes it after CLOSE_REFUSED_AFTER_MILLISECONDS
	#    and forgets its token, silence and choice).
	# 3. If it was the creator's seat (CREATING), or no phone is left seated,
	#    start a new lobby: a new QR code, so the removed phone, which still
	#    holds the old session token, can't simply join again and create it.
	#    Otherwise send everyone LOBBY_UPDATE and advertise the free seat.
	# 4. Return true.
	if _stage not in [Stage.CREATING, Stage.LOBBY] or not _seat_connections.has(seat) or _artist_choices.has(seat):
		return false
	_seat_connections[seat].send(ProtocolMessage.new(ProtocolMessage.Kind.JOIN_REJECTED, {"reason": ProtocolMessage.JoinRejection.REMOVED_BY_TABLE}))
	_free_seat(seat)
	if _stage == Stage.CREATING or _seat_connections.is_empty():
		new_lobby()
	else:
		_lobby_changed()
	return true


## The host ends a match that stays paused because a phone never came back
## (step 4.6): no winner, and back to the lobby. Only while PAUSED.
func end_match() -> bool:
	# Plain-English implementation:
	# 1. Refuse (false) unless PAUSED.
	# 2. Send every present phone MATCH_ENDED_BY_TABLE.
	# 3. Free the absent seats: an absent phone whose connection is still open
	#    gets JOIN_REJECTED with REMOVED_BY_TABLE first, so it learns why.
	# 4. Drop every controller, carried answer, Artist choice, table event and
	#    absent seat; restart the present seats' silences from zero; keep the
	#    present phones seated.
	# 5. If no phone is left seated, reset to WAITING_FOR_CREATOR; otherwise go
	#    to LOBBY, send everyone LOBBY_UPDATE and advertise. Return true. The
	#    next match starts afresh when both seats choose again.
	if _stage != Stage.PAUSED:
		return false
	_tell_present_phones(ProtocolMessage.new(ProtocolMessage.Kind.MATCH_ENDED_BY_TABLE, {}))
	for seat: int in _absent_seats:
		if _seat_connections.has(seat):
			if not _seat_connections[seat].is_closed():
				_seat_connections[seat].send(ProtocolMessage.new(ProtocolMessage.Kind.JOIN_REJECTED, {"reason": ProtocolMessage.JoinRejection.REMOVED_BY_TABLE}))
			_free_seat(seat)
	_controllers.clear()
	_carried_answers.clear()
	_artist_choices.clear()
	_table_events.clear()
	_absent_seats.clear()
	for seat: int in _seat_connections:
		_seat_silences[seat] = 0
	if _seat_connections.is_empty():
		_reset_to_waiting_for_creator(false)
	else:
		_stage = Stage.LOBBY
		_lobby_changed()
	return true


## The host starts over with a new lobby and a new QR code (step 4.6): when a
## stranger has taken the lobby, or after a finished match. Not while a match
## is being played or is paused (end_match does that).
func new_lobby() -> Error:
	# Plain-English implementation:
	# 1. Refuse (ERR_UNAVAILABLE) while PLAYING or PAUSED.
	# 2. Send every seated and waiting phone JOIN_REJECTED with
	#    REMOVED_BY_TABLE and close them after CLOSE_REFUSED_AFTER_MILLISECONDS.
	# 3. Forget every seat, token, Artist choice, controller, table event, and
	#    the lobby's name, visibility and password. Keep each device's
	#    wrong-password counts and lock-outs: a new lobby mustn't reward the
	#    stranger it removes. (The new session token is advertised in the lobby
	#    list as before, so a new lobby doesn't keep a stranger on the same
	#    Wi-Fi out; a private lobby's password does.)
	# 4. Make a new ticket from the session secrets and give it to the host
	#    (so old QR codes and session tokens stop working), go to
	#    WAITING_FOR_CREATOR, advertise, and return OK.
	if _stage in [Stage.PLAYING, Stage.PAUSED]:
		return ERR_UNAVAILABLE
	for seat: int in _seat_connections.keys():
		if not _seat_connections[seat].is_closed():
			_seat_connections[seat].send(ProtocolMessage.new(ProtocolMessage.Kind.JOIN_REJECTED, {"reason": ProtocolMessage.JoinRejection.REMOVED_BY_TABLE}))
		_free_seat(seat)
	for connection: PlayerConnection in _waiting_connections:
		_refuse(connection, ProtocolMessage.JoinRejection.REMOVED_BY_TABLE)
	_waiting_connections.clear()
	_waiting_ages.clear()
	_controllers.clear()
	_carried_answers.clear()
	_artist_choices.clear()
	_table_events.clear()
	_absent_seats.clear()
	_stage = Stage.WAITING_FOR_CREATOR
	_lobby_name = ""
	_visibility = LobbyListing.Visibility.WAITING_FOR_CREATOR
	_password = ""
	_creating_milliseconds = 0
	_ticket = _secrets.new_ticket()
	_host.change_ticket(_ticket)
	_advertise()
	return OK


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
	# 4. LOBBY, PRIVATE: while this device is locked out, refuse with
	#    TOO_MANY_ATTEMPTS. A password that isn't the lobby's: refuse with
	#    WRONG_PASSWORD and count it for this device; at WRONG_PASSWORDS_ALLOWED
	#    in a row, lock this device out for LOCKED_OUT_MILLISECONDS, doubled for
	#    each earlier lock-out. A right one resets its count. (PUBLIC: the
	#    password is ignored.)
	# 5. Otherwise seat it in the free seat with a new seat token, reply
	#    JOIN_ACCEPTED with creates_lobby false; every seated phone then gets
	#    LOBBY_UPDATE, and the advertised listing is updated.
	if message.protocol_version != ProtocolMessage.PROTOCOL_VERSION:
		_refuse(connection, ProtocolMessage.JoinRejection.VERSION_MISMATCH)
		return
	if message.payload["session_token"] != _ticket.session_token:
		_refuse(connection, ProtocolMessage.JoinRejection.WRONG_SESSION)
		return
	if _stage == Stage.WAITING_FOR_CREATOR:
		_seat(connection, 0, true)
		_stage = Stage.CREATING
		_creating_milliseconds = 0
		return
	if _stage == Stage.CREATING:
		_refuse(connection, ProtocolMessage.JoinRejection.LOBBY_NOT_READY)
		return
	var free_seat: int = _first_free_seat()
	if _stage != Stage.LOBBY or free_seat == -1:
		_refuse(connection, ProtocolMessage.JoinRejection.TABLE_FULL)
		return
	if _visibility == LobbyListing.Visibility.PRIVATE:
		var device: String = connection.sender_key()
		if _locked_out_milliseconds.has(device):
			_refuse(connection, ProtocolMessage.JoinRejection.TOO_MANY_ATTEMPTS)
			return
		if message.payload["password"] != _password:
			_wrong_passwords[device] = _wrong_passwords.get(device, 0) + 1
			if _wrong_passwords[device] >= WRONG_PASSWORDS_ALLOWED:
				_wrong_passwords.erase(device)
				_locked_out_milliseconds[device] = LOCKED_OUT_MILLISECONDS * (1 << _lock_outs.get(device, 0))
				_lock_outs[device] = _lock_outs.get(device, 0) + 1
			_refuse(connection, ProtocolMessage.JoinRejection.WRONG_PASSWORD)
			return
		_wrong_passwords.erase(device)
	_seat(connection, free_seat, false)
	_lobby_changed()


func _show_step(result: StepResult) -> void:
	# Plain-English implementation:
	# 1. Show each seat's controller view_for(its player) and the step's events
	#    as that player may see them.
	# 2. Keep the events as the table may see them for take_table_events.
	for seat: int in _controllers:
		var seen_events: Array[GameEvent] = []
		for event: GameEvent in result.events:
			seen_events.append(event.as_seen_by(seat))
		_controllers[seat].show_step(result.state.view_for(seat), seen_events)
	for event: GameEvent in result.events:
		_table_events.append(event.as_seen_by(GameView.TABLE))


## A REJOIN on a waiting connection: {"session_token", "seat_token"}.
func _rejoin_with(connection: PlayerConnection, message: ProtocolMessage) -> void:
	# Plain-English implementation:
	# 1. Refuse (JOIN_REJECTED, then close) a different protocol version, a
	#    session token that isn't this table's (WRONG_SESSION), or a seat token
	#    that matches no seat (UNKNOWN_SEAT_TOKEN). (The seat token proves the
	#    seat; no password is asked again.)
	# 2. Close the seat's old connection if it is still around (a phone that
	#    rejoins has left it), and make the new one the seat's; give the seat a
	#    new seat token (so a token that leaked works once at most) and reply
	#    JOIN_ACCEPTED with the seat and its new token, and creates_lobby true
	#    only while that seat is still creating the lobby.
	# 3. LOBBY: every seated phone gets LOBBY_UPDATE (_lobby_changed). From the
	#    match on: let the old controller read its connection once more, then keep
	#    every answer it received but hadn't given (an answer sent just before
	#    the drop, even one still unread, isn't lost; a resent copy is then
	#    refused as old; at most MOST_WAITING_ANSWERS are kept), make the seat a new controller for the new
	#    connection, and send it the current view (with any open question, so it
	#    can answer it now); no events are replayed, the view is the whole truth.
	# 4. If the match is PAUSED: once every seat is present again, resume;
	#    otherwise tell the rejoined phone which seats are still absent (PAUSED).
	if message.protocol_version != ProtocolMessage.PROTOCOL_VERSION:
		_refuse(connection, ProtocolMessage.JoinRejection.VERSION_MISMATCH)
		return
	if message.payload["session_token"] != _ticket.session_token:
		_refuse(connection, ProtocolMessage.JoinRejection.WRONG_SESSION)
		return
	var seat: int = _seat_tokens.find_key(message.payload["seat_token"]) if _seat_tokens.values().has(message.payload["seat_token"]) else -1
	if seat == -1:
		_refuse(connection, ProtocolMessage.JoinRejection.UNKNOWN_SEAT_TOKEN)
		return
	var old: PlayerConnection = _seat_connections.get(seat)
	if old != null and old != connection:
		_close_soon(old)
	_seat_connections[seat] = connection
	_seat_silences[seat] = 0
	_seat_tokens[seat] = _secrets.new_seat_token()
	connection.send(ProtocolMessage.new(ProtocolMessage.Kind.JOIN_ACCEPTED, {
		"seat": seat,
		"seat_token": _seat_tokens[seat],
		"creates_lobby": _stage == Stage.CREATING and seat == 0,
	}))
	if _stage == Stage.LOBBY:
		_lobby_changed()
	if _stage in [Stage.PLAYING, Stage.PAUSED, Stage.FINISHED]:
		var carried: Array = _carried_answers.get(seat, [])
		# Let the old controller read its connection once more first: an answer
		# can still be unread there when the rejoin arrives in the same frame
		# (new connections are handled before the controllers read theirs).
		_controllers[seat].poll(0)
		var unanswered: SeatAnswer = _controllers[seat].take_answer()
		while unanswered != null:
			carried.append(unanswered)
			unanswered = _controllers[seat].take_answer()
		while carried.size() > PhonePlayerController.MOST_WAITING_ANSWERS:
			carried.pop_front()
		_carried_answers[seat] = carried
		_controllers[seat] = _controller_factory.phone_controller(connection)
		connection.send(ProtocolMessage.new(ProtocolMessage.Kind.VIEW_UPDATE, {"view": _session.current().state.view_for(seat).visible_state}))
	if _stage == Stage.PAUSED:
		_update_pause(true)


func _pause_for(absent_seats: Array[int]) -> void:
	# Plain-English implementation:
	# 1. The stage becomes PAUSED, and every present phone gets PAUSED with the
	#    absent seats. Answers that arrive meanwhile wait in the controllers and
	#    are applied in order once play resumes.
	_stage = Stage.PAUSED
	_absent_seats = absent_seats.duplicate()
	_tell_present_phones(ProtocolMessage.new(ProtocolMessage.Kind.PAUSED, {"absent_seats": _absent_seats}))


## Waiting connections: the first message decides (see poll, step 2).
func _poll_waiting_connections(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Poll each waiting connection and age it.
	# 2. With a message: a JOIN or REJOIN is handled, anything else closes it;
	#    either way it stops waiting (later messages are dropped).
	# 3. Without one: drop it if closed; close it once it has waited
	#    JOIN_WITHIN_MILLISECONDS; otherwise keep it waiting.
	var still_waiting: Array[PlayerConnection] = []
	var still_waiting_ages: Array[int] = []
	for index: int in range(_waiting_connections.size()):
		var connection: PlayerConnection = _waiting_connections[index]
		var age: int = _waiting_ages[index] + elapsed_milliseconds
		connection.poll(elapsed_milliseconds)
		var messages: Array[ProtocolMessage] = connection.take_messages()
		if not messages.is_empty():
			var first: ProtocolMessage = messages[0]
			if first.kind == ProtocolMessage.Kind.JOIN:
				_join_with(connection, first)
			elif first.kind == ProtocolMessage.Kind.REJOIN:
				_rejoin_with(connection, first)
			else:
				connection.close()
		elif connection.is_closed():
			continue
		elif age > JOIN_WITHIN_MILLISECONDS:
			connection.close()
		else:
			still_waiting.append(connection)
			still_waiting_ages.append(age)
	_waiting_connections = still_waiting
	_waiting_ages = still_waiting_ages


func _poll_refused_connections(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Poll each refused or dropped connection (so its last message, and the
	#    close, go out) and age it.
	# 2. Close and forget it once CLOSE_REFUSED_AFTER_MILLISECONDS have passed or
	#    the phone has closed it already.
	var still_refused: Array[PlayerConnection] = []
	var still_refused_ages: Array[int] = []
	for index: int in range(_refused_connections.size()):
		var connection: PlayerConnection = _refused_connections[index]
		var age: int = _refused_ages[index] + elapsed_milliseconds
		connection.poll(elapsed_milliseconds)
		connection.take_messages()
		if connection.is_closed() or age >= CLOSE_REFUSED_AFTER_MILLISECONDS:
			connection.close()
		else:
			still_refused.append(connection)
			still_refused_ages.append(age)
	_refused_connections = still_refused
	_refused_ages = still_refused_ages


## Sends JOIN_REJECTED, then closes the connection a moment later.
func _refuse(connection: PlayerConnection, reason: ProtocolMessage.JoinRejection) -> void:
	# Plain-English implementation:
	# 1. Send JOIN_REJECTED with the reason.
	# 2. Close the connection shortly.
	connection.send(ProtocolMessage.new(ProtocolMessage.Kind.JOIN_REJECTED, {"reason": reason}))
	_close_soon(connection)


## Closes the connection after CLOSE_REFUSED_AFTER_MILLISECONDS, polling it
## until then so what was sent (and the close itself) goes out.
func _close_soon(connection: PlayerConnection) -> void:
	# Plain-English implementation:
	# 1. With MOST_CLOSING_CONNECTIONS already closing, close it at once.
	# 2. Otherwise keep it among those being closed.
	if _refused_connections.size() >= MOST_CLOSING_CONNECTIONS:
		connection.close()
		return
	_refused_connections.append(connection)
	_refused_ages.append(0)


## Adds a new connection to the waiting ones, within the limits (see poll,
## step 1).
func _wait_for(connection: PlayerConnection) -> void:
	# Plain-English implementation:
	# 1. If its device already has MOST_WAITING_CONNECTIONS_PER_DEVICE waiting,
	#    close that device's oldest.
	# 2. If MOST_WAITING_CONNECTIONS are waiting, close the oldest connection of
	#    the device with the most waiting.
	# 3. Add it, aged 0.
	var device: String = connection.sender_key()
	var from_device: Array[int] = _waiting_indexes_of(device)
	if from_device.size() >= MOST_WAITING_CONNECTIONS_PER_DEVICE:
		_close_waiting(from_device[0])
	if _waiting_connections.size() >= MOST_WAITING_CONNECTIONS:
		var busiest: Array[int] = []
		for index: int in range(_waiting_connections.size()):
			var same_device: Array[int] = _waiting_indexes_of(_waiting_connections[index].sender_key())
			if same_device.size() > busiest.size():
				busiest = same_device
		_close_waiting(busiest[0])
	_waiting_connections.append(connection)
	_waiting_ages.append(0)


func _waiting_indexes_of(device: String) -> Array[int]:
	# Plain-English implementation:
	# 1. Return the indexes, oldest first, of the waiting connections from that
	#    device.
	var indexes: Array[int] = []
	for index: int in range(_waiting_connections.size()):
		if _waiting_connections[index].sender_key() == device:
			indexes.append(index)
	return indexes


func _close_waiting(index: int) -> void:
	# Plain-English implementation:
	# 1. Close the waiting connection at that index and forget it.
	_waiting_connections[index].close()
	_waiting_connections.remove_at(index)
	_waiting_ages.remove_at(index)


## Seats a phone with a new seat token and tells it so.
func _seat(connection: PlayerConnection, seat: int, creates_lobby: bool) -> void:
	# Plain-English implementation:
	# 1. Keep the connection as the seat's, with a new seat token and no silence.
	# 2. Send JOIN_ACCEPTED with the seat, its token and whether it creates the
	#    lobby.
	_seat_connections[seat] = connection
	_seat_tokens[seat] = _secrets.new_seat_token()
	_seat_silences[seat] = 0
	connection.send(ProtocolMessage.new(ProtocolMessage.Kind.JOIN_ACCEPTED, {
		"seat": seat,
		"seat_token": _seat_tokens[seat],
		"creates_lobby": creates_lobby,
	}))


func _first_free_seat() -> int:
	# Plain-English implementation:
	# 1. Return the first seat with no phone, or -1 when both are taken.
	for seat: int in range(SEAT_COUNT):
		if not _seat_connections.has(seat):
			return seat
	return -1


## Polls the seated phones before the match: frees each seat whose phone is
## gone, and returns each remaining seat's messages (STILL_HERE left out).
func _poll_seats(elapsed_milliseconds: int) -> Dictionary[int, Array]:
	# Plain-English implementation:
	# 1. For each seat in order: poll its connection, add to its silence, and
	#    take its messages; any message resets the silence.
	# 2. A seat whose connection closed, or that was silent longer than
	#    SILENCE_LIMIT_MILLISECONDS, is freed.
	# 3. Return the remaining seats' messages other than STILL_HERE.
	var messages_by_seat: Dictionary[int, Array] = {}
	for seat: int in range(SEAT_COUNT):
		if not _seat_connections.has(seat):
			continue
		var connection: PlayerConnection = _seat_connections[seat]
		connection.poll(elapsed_milliseconds)
		_seat_silences[seat] += elapsed_milliseconds
		var kept: Array[ProtocolMessage] = []
		for message: ProtocolMessage in connection.take_messages():
			_seat_silences[seat] = 0
			if message.kind != ProtocolMessage.Kind.STILL_HERE:
				kept.append(message)
		if connection.is_closed() or _seat_silences[seat] > ProtocolMessage.SILENCE_LIMIT_MILLISECONDS:
			_free_seat(seat)
			continue
		messages_by_seat[seat] = kept
	return messages_by_seat


func _free_seat(seat: int) -> void:
	# Plain-English implementation:
	# 1. Close the seat's connection shortly and forget it, its token, its
	#    silence and its Artist choice.
	_close_soon(_seat_connections[seat])
	_seat_connections.erase(seat)
	_seat_tokens.erase(seat)
	_seat_silences.erase(seat)
	_artist_choices.erase(seat)


## CREATING: the creator's CREATE_LOBBY.
func _poll_creator(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Poll the seats; if the creator is gone, or hasn't created the lobby
	#    within CREATE_WITHIN_MILLISECONDS, go back to WAITING_FOR_CREATOR.
	# 2. For each CREATE_LOBBY from the creator: refuse bad settings with
	#    LOBBY_SETTINGS_REFUSED; good ones create the lobby (see poll, step 3).
	#    Other messages are dropped.
	_creating_milliseconds += elapsed_milliseconds
	var messages_by_seat: Dictionary[int, Array] = _poll_seats(elapsed_milliseconds)
	if not messages_by_seat.has(0) or _creating_milliseconds > CREATE_WITHIN_MILLISECONDS:
		_reset_to_waiting_for_creator()
		return
	for message: ProtocolMessage in messages_by_seat[0]:
		if message.kind != ProtocolMessage.Kind.CREATE_LOBBY or _stage != Stage.CREATING:
			continue
		var problem: ProtocolMessage.LobbySettingsProblem = _problem_with(message.payload)
		if problem != ProtocolMessage.LobbySettingsProblem.NONE:
			_seat_connections[0].send(ProtocolMessage.new(ProtocolMessage.Kind.LOBBY_SETTINGS_REFUSED, {"problem": problem}))
			continue
		_lobby_name = message.payload["lobby_name"]
		_visibility = message.payload["visibility"]
		_password = message.payload["password"]
		_stage = Stage.LOBBY
		_lobby_changed()


## The problem with a CREATE_LOBBY's settings, or NONE when they are good.
func _problem_with(settings: Dictionary) -> ProtocolMessage.LobbySettingsProblem:
	# Plain-English implementation:
	# 1. A name that is empty (after trimming spaces), longer than
	#    LONGEST_LOBBY_NAME, or holding control or invisible characters
	#    (LobbyListing.has_a_safe_name) is BAD_NAME.
	# 2. A visibility other than PUBLIC or PRIVATE is BAD_VISIBILITY.
	# 3. PUBLIC with any password, or PRIVATE with a password shorter than
	#    SHORTEST_PASSWORD or longer than LONGEST_PASSWORD, is BAD_PASSWORD.
	# 4. Otherwise there is no problem.
	var lobby_name: String = settings["lobby_name"]
	var named: LobbyListing = LobbyListing.new("", lobby_name, LobbyListing.Visibility.PUBLIC, 0)
	if lobby_name.strip_edges().is_empty() or lobby_name.length() > LobbyListing.LONGEST_LOBBY_NAME or not named.has_a_safe_name():
		return ProtocolMessage.LobbySettingsProblem.BAD_NAME
	var visibility: int = settings["visibility"]
	if visibility != LobbyListing.Visibility.PUBLIC and visibility != LobbyListing.Visibility.PRIVATE:
		return ProtocolMessage.LobbySettingsProblem.BAD_VISIBILITY
	var password: String = settings["password"]
	if visibility == LobbyListing.Visibility.PUBLIC and not password.is_empty():
		return ProtocolMessage.LobbySettingsProblem.BAD_PASSWORD
	if visibility == LobbyListing.Visibility.PRIVATE and (password.length() < LobbyListing.SHORTEST_PASSWORD or password.length() > LobbyListing.LONGEST_PASSWORD):
		return ProtocolMessage.LobbySettingsProblem.BAD_PASSWORD
	return ProtocolMessage.LobbySettingsProblem.NONE


## LOBBY: seats coming and going, and Artist choices.
func _poll_lobby(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Poll the seats. If both are now empty, the lobby is gone: go back to
	#    WAITING_FOR_CREATOR.
	# 2. Each CHOOSE_ARTIST, seat 0 first: refuse an Artist not among the choices
	#    or already chosen by the other seat (ARTIST_REFUSED); otherwise it is
	#    the seat's choice. Other messages are dropped.
	# 3. After any change, send every seated phone LOBBY_UPDATE and update the
	#    advertised listing.
	# 4. When both seats are present and have chosen, start the match.
	var seats_before: int = _seat_connections.size()
	var messages_by_seat: Dictionary[int, Array] = _poll_seats(elapsed_milliseconds)
	if _seat_connections.is_empty():
		_reset_to_waiting_for_creator()
		return
	var changed: bool = _seat_connections.size() != seats_before
	for seat: int in messages_by_seat:
		for message: ProtocolMessage in messages_by_seat[seat]:
			if message.kind != ProtocolMessage.Kind.CHOOSE_ARTIST:
				continue
			var artist_id: StringName = message.payload["artist_id"]
			if not _artist_ids.has(artist_id) or _artist_choices.get(1 - seat, &"") == artist_id:
				_seat_connections[seat].send(ProtocolMessage.new(ProtocolMessage.Kind.ARTIST_REFUSED, {"artist_id": artist_id}))
				continue
			_artist_choices[seat] = artist_id
			changed = true
	if changed:
		_lobby_changed()
	if _seat_connections.size() == SEAT_COUNT and _artist_choices.size() == SEAT_COUNT:
		_start_match()


## Tells every seated phone how the lobby stands, and updates the listing.
func _lobby_changed() -> void:
	# Plain-English implementation:
	# 1. Send every seated phone LOBBY_UPDATE: the lobby's name and visibility,
	#    which seats are taken and which Artists are chosen (never the password).
	# 2. Advertise the lobby with its free seats.
	var seats_present: Array[bool] = []
	var artists_chosen: Array[StringName] = []
	for seat: int in range(SEAT_COUNT):
		seats_present.append(_seat_connections.has(seat))
		artists_chosen.append(_artist_choices.get(seat, &""))
	var update: ProtocolMessage = ProtocolMessage.new(ProtocolMessage.Kind.LOBBY_UPDATE, {
		"lobby_name": _lobby_name,
		"visibility": _visibility,
		"seats_present": seats_present,
		"artists_chosen": artists_chosen,
	})
	for seat: int in _seat_connections:
		_seat_connections[seat].send(update)
	_advertise()


## The listing phones see for this table now.
func _advertise() -> void:
	# Plain-English implementation:
	# 1. Advertise the session token, the lobby name, the visibility and the free
	#    seats (none once the match has started).
	var seats_free: int = SEAT_COUNT - _seat_connections.size()
	if _stage in [Stage.PLAYING, Stage.PAUSED, Stage.FINISHED]:
		seats_free = 0
	_host.advertise(LobbyListing.new(_ticket.session_token, _lobby_name, _visibility, seats_free))


## `forgets_lock_outs` is false when the host emptied the table (a removed
## seat, an ended match): that mustn't reward a stranger who was guessing.
func _reset_to_waiting_for_creator(forgets_lock_outs: bool = true) -> void:
	# Plain-English implementation:
	# 1. Free every seat, forget the lobby's settings (and, unless told not
	#    to, every device's password counts and lock-outs), and advertise the
	#    table as waiting for a creator.
	for seat: int in _seat_connections.keys():
		_free_seat(seat)
	_stage = Stage.WAITING_FOR_CREATOR
	_lobby_name = ""
	_visibility = LobbyListing.Visibility.WAITING_FOR_CREATOR
	_password = ""
	if forgets_lock_outs:
		_wrong_passwords.clear()
		_lock_outs.clear()
		_locked_out_milliseconds.clear()
	_advertise()


func _start_match() -> void:
	# Plain-English implementation:
	# 1. Make each seat's controller with the factory.
	# 2. Start the session: seat 0's Artist against seat 1's, a new seed from the
	#    session secrets, a coin flip for the first player.
	# 3. The stage becomes PLAYING (FINISHED if the match somehow ended at once);
	#    advertise no free seats; show the first step.
	for seat: int in _seat_connections:
		_controllers[seat] = _controller_factory.phone_controller(_seat_connections[seat])
	var setup: MatchSetup = MatchSetup.new(_artist_choices[0], _artist_choices[1], _secrets.new_match_seed(),
			RuleSettings.new(RuleSettings.FirstPlayerSelection.COIN_FLIP))
	var result: StepResult = _session.start(setup)
	_stage = Stage.PLAYING if result.state.outcome == GameState.Outcome.IN_PROGRESS else Stage.FINISHED
	_advertise()
	_show_step(result)


## PLAYING, PAUSED and FINISHED: answers, drops and the end.
func _poll_match(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Poll every controller.
	# 2. FINISHED: refuse every answer with GAME_ALREADY_OVER; nothing else.
	# 3. PLAYING with an absent seat: pause for the absent seats.
	# 4. PAUSED: see whether the absent seats changed or all came back
	#    (_update_pause); answers wait in the controllers.
	# 5. PLAYING: seat 0 then seat 1, apply each waiting answer (answers carried
	#    over a rejoin first) while still playing.
	for seat: int in _controllers:
		_controllers[seat].poll(elapsed_milliseconds)
	if _stage == Stage.FINISHED:
		for seat: int in _controllers:
			var late: SeatAnswer = _next_answer(seat)
			while late != null:
				_send_rejection(seat, late.choice_id, StepResult.Rejection.GAME_ALREADY_OVER)
				late = _next_answer(seat)
		return
	if _stage == Stage.PLAYING:
		var absent_seats: Array[int] = []
		for seat: int in range(SEAT_COUNT):
			if not _controllers[seat].is_present():
				absent_seats.append(seat)
		if not absent_seats.is_empty():
			_pause_for(absent_seats)
	elif _stage == Stage.PAUSED:
		_update_pause(false)
	for seat: int in range(SEAT_COUNT):
		while _stage == Stage.PLAYING:
			var answer: SeatAnswer = _next_answer(seat)
			if answer == null:
				break
			_apply(seat, answer)


## Applies one seat's answer as a Command with that seat's own player.
func _apply(seat: int, answer: SeatAnswer) -> void:
	# Plain-English implementation:
	# 1. Make the Command with the seat's player, the answer's choice id and
	#    option index, and apply it through the session.
	# 2. A rejection goes back to that phone alone; nothing else changes.
	# 3. Otherwise show the step, and if the match is over the stage becomes
	#    FINISHED.
	var result: StepResult = _session.apply(Command.new(seat, answer.choice_id, answer.option_index))
	if result.rejection != StepResult.Rejection.NONE:
		_send_rejection(seat, answer.choice_id, result.rejection)
		return
	_show_step(result)
	if result.state.outcome != GameState.Outcome.IN_PROGRESS:
		_stage = Stage.FINISHED


func _send_rejection(seat: int, choice_id: int, reason: StepResult.Rejection) -> void:
	# Plain-English implementation:
	# 1. Send that seat's phone ANSWER_REJECTED with the choice id and reason.
	_seat_connections[seat].send(ProtocolMessage.new(ProtocolMessage.Kind.ANSWER_REJECTED, {"choice_id": choice_id, "reason": reason}))


## While PAUSED: resume once every seat is present; otherwise, if the absent
## seats changed (or `a_phone_just_rejoined`), tell the present phones.
func _update_pause(a_phone_just_rejoined: bool) -> void:
	# Plain-English implementation:
	# 1. Work out which seats are absent now.
	# 2. None: the stage goes back to PLAYING and every phone gets RESUMED.
	# 3. Otherwise, when that differs from before, keep it and tell every present
	#    phone (PAUSED with the absent seats); a phone that just rejoined is
	#    always told.
	var absent_now: Array[int] = []
	for seat: int in range(SEAT_COUNT):
		if not _controllers[seat].is_present():
			absent_now.append(seat)
	if absent_now.is_empty():
		_stage = Stage.PLAYING
		_absent_seats.clear()
		_tell_present_phones(ProtocolMessage.new(ProtocolMessage.Kind.RESUMED, {}))
		return
	if absent_now == _absent_seats and not a_phone_just_rejoined:
		return
	_absent_seats = absent_now
	_tell_present_phones(ProtocolMessage.new(ProtocolMessage.Kind.PAUSED, {"absent_seats": _absent_seats}))


func _tell_present_phones(message: ProtocolMessage) -> void:
	# Plain-English implementation:
	# 1. Send the message to every seat whose controller is present.
	for seat: int in range(SEAT_COUNT):
		if _controllers[seat].is_present():
			_seat_connections[seat].send(message)


## Closes the table: no more phones, and every connection closed.
func close() -> void:
	# Plain-English implementation:
	# 1. Close the host, every seated, waiting and closing connection, and
	#    forget them.
	_host.close()
	for connection: PlayerConnection in _seat_connections.values() + _waiting_connections + _refused_connections:
		connection.close()
	_seat_connections.clear()
	_waiting_connections.clear()
	_waiting_ages.clear()
	_refused_connections.clear()
	_refused_ages.clear()


## The seat's next answer: one carried over a rejoin first, then its
## controller's; null when there is none.
func _next_answer(seat: int) -> SeatAnswer:
	# Plain-English implementation:
	# 1. Return and forget the oldest carried answer, if any.
	# 2. Otherwise return the controller's next answer.
	var carried: Array = _carried_answers.get(seat, [])
	if not carried.is_empty():
		return carried.pop_front()
	return _controllers[seat].take_answer()
