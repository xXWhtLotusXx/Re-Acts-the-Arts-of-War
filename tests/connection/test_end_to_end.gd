extends GutTest

## The whole connection stack on this machine (step 3.4): a table and two real
## Wi-Fi connections over loopback, playing a real match. Step 3.4 also runs
## this file 20 times in a row once, to rule out flakiness, and records the
## result in its commit. No physical phone is needed: the two "phones" are
## connections this test makes, over real sockets on 127.0.0.1.

const LOOPBACK: String = "127.0.0.1"
const POLL_MILLISECONDS: int = 16
## A phone says STILL_HERE about this often, counted in polls.
const POLLS_BETWEEN_STILL_HERE: int = 100
## Far more polls than any one exchange needs on loopback.
const MOST_POLLS_PER_EXCHANGE: int = 600
## The golden game this match must reproduce (tests/cards/golden/).
const GOLDEN_SEED: int = 20261295

var _codec: MessageCodec = VariantMessageCodec.new()
var _discovery: LocalNetworkDiscoveryMessages = LocalNetworkDiscoveryTextMessages.new()
var _factory: LocalNetworkConnectionFactory = LocalNetworkWebSocketConnectionFactory.new(_codec, _discovery)
var _composition: EngineTestComposition = EngineTestComposition.new()
var _host: LocalNetworkTableHost
var _session: MatchSession
var _coordinator: MatchCoordinator
var _join: JoinMethod
var _phones: Array[PlayerConnection] = []
var _received: Array[Array] = []
var _polls: int = 0
## Phones (by index) that have gone to sleep: no longer polled, silent.
var _sleeping_phones: Dictionary[int, bool] = {}


func before_each() -> void:
	# Plain-English implementation:
	# 1. Build a table: a LocalNetworkTableHost on 127.0.0.1 with discovery port
	#    0, a match session over the real rules engine with both Artists' real
	#    cards, fixed secrets with the golden seed, and the phone controller
	#    factory; open it.
	# 2. Build the phones' join method: a finder asking 127.0.0.1 on the table's
	#    discovery port.
	_host = LocalNetworkTableHost.new(_factory, _discovery, 0, LOOPBACK)
	_session = MatchSession.new(_composition.build_rules_engine(ResourceCardCatalog.new(TableWithPhones.ARTISTS)))
	_coordinator = MatchCoordinator.new(_host, _session, FixedSessionSecrets.new("e2e", GOLDEN_SEED), PhonePlayerControllerFactory.new(), TableWithPhones.ARTISTS)
	assert_eq(_coordinator.open(), OK, "The table should open on loopback.")
	_join = QrCodeJoin.new(LocalNetworkTableFinder.new(_factory, _discovery, LOOPBACK, _host.bound_discovery_port()))
	_phones.clear()
	_received.clear()
	_polls = 0
	_sleeping_phones.clear()


func after_each() -> void:
	# Plain-English implementation:
	# 1. Close every phone and the table, so their ports are free again.
	for phone: PlayerConnection in _phones:
		phone.close()
	_host.close()


# Requirement: a match played by two phones over the real connection is exactly
# the match the engine plays directly.
func test_two_phones_play_a_whole_match_over_loopback() -> void:
	# Given a MatchCoordinator with a LocalNetworkTableHost on 127.0.0.1
	#   (discovery port 0) and fixed secrets (seed 20261295), and two phones
	#   using LocalNetworkTableFinders asking 127.0.0.1 on that discovery port,
	#   each sending STILL_HERE as a phone does
	# When the first phone joins by the table's QR ticket and creates the private
	#   lobby "Friday Night" with the password "open sesame", the second finds it
	#   in its lobby list and joins with that password, they choose the
	#   Calligrapher and the Dancer, and they answer every question by the varied
	#   scripted answers until the game ends
	var hashing: HashingContext = HashingContext.new()
	hashing.start(HashingContext.HASH_SHA256)
	_seat_both_phones_in_a_private_lobby()
	assert_eq(_coordinator.stage(), MatchCoordinator.Stage.PLAYING, "The match should start over the network.")
	if _coordinator.stage() != MatchCoordinator.Stage.PLAYING:
		return
	hashing.update(_session.current().fingerprint().to_utf8_buffer())
	var answers: AnswerPolicy = VariedScriptedAnswers.new()
	var answers_given: int = 0
	var views_matched: bool = true
	while _coordinator.stage() == MatchCoordinator.Stage.PLAYING and answers_given < ScriptedCardGame.MAXIMUM_ANSWERS:
		var state: GameState = _session.current().state
		# (the answering phone first receives its view of the question)
		var player: int = state.pending_choice.answering_player
		_poll_until(func() -> bool: return _last_question_id_seen_by(player) == state.pending_choice.choice_id)
		# Then at every step each phone's last VIEW_UPDATE equals view_for its
		#   player
		for seat: int in range(2):
			_poll_until(func() -> bool: return _last_view_of(seat) == var_to_str(state.view_for(seat).visible_state))
			views_matched = views_matched and _last_view_of(seat) == var_to_str(state.view_for(seat).visible_state)
		var command: Command = answers.answer_for(state)
		_phones[command.player].send(ProtocolMessage.new(ProtocolMessage.Kind.ANSWER, {"choice_id": command.choice_id, "option_index": command.option_index}))
		var steps_before: int = _session.command_log().size()
		_poll_until(func() -> bool: return _session.command_log().size() > steps_before)
		assert_eq(_session.command_log().size(), steps_before + 1, "Each answer should arrive and be applied.")
		if _session.command_log().size() == steps_before:
			return
		hashing.update(_session.current().fingerprint().to_utf8_buffer())
		answers_given += 1
	assert_true(views_matched, "Every phone should see exactly its own view at every step.")
	# And the step fingerprints, the number of answers and the ending are those
	#   of the same game played directly (the committed golden game for this
	#   seed)
	var golden: GoldenReplay = load(ScriptedCardGame.new().golden_file_for(GOLDEN_SEED)) as GoldenReplay
	assert_eq(answers_given, golden.answers_given, "The networked game should take as many answers as the direct one.")
	assert_eq(_session.current().state.outcome, golden.outcome, "The networked game should end the same way.")
	assert_eq(hashing.finish().hex_encode(), golden.steps_sha256, "Every step should match the direct game exactly.")


# Requirement: broken or hostile input over the real connection is refused and
# never changes the match.
func test_broken_inputs_over_the_network_change_nothing() -> void:
	# Given a match in progress over loopback
	_seat_both_phones_in_a_private_lobby()
	assert_eq(_coordinator.stage(), MatchCoordinator.Stage.PLAYING, "The match should start over the network.")
	if _coordinator.stage() != MatchCoordinator.Stage.PLAYING:
		return
	var question: PendingChoice = _session.current().state.pending_choice
	var asker: int = question.answering_player
	var other: int = 1 - asker
	_poll_until(func() -> bool: return _last_question_id_seen_by(asker) == question.choice_id)
	var before: String = _session.current().fingerprint()
	# When phones send, in turn: a JOIN with the wrong password; an answer to an
	#   old choice id; an option index past the end; an answer from the wrong seat;
	#   a duplicate answer after a rejoin; and a JOIN in another protocol version
	var wrong_password: PlayerConnection = _new_phone(_coordinator.ticket())
	wrong_password.send(ProtocolMessage.new(ProtocolMessage.Kind.JOIN, {"session_token": _coordinator.ticket().session_token, "password": "open sesame?"}))
	var newer: PlayerConnection = _new_phone(_coordinator.ticket())
	var newer_join: ProtocolMessage = ProtocolMessage.new(ProtocolMessage.Kind.JOIN, {"session_token": _coordinator.ticket().session_token, "password": ""})
	newer_join.protocol_version = ProtocolMessage.PROTOCOL_VERSION + 1
	newer.send(newer_join)
	_phones[asker].send(_answer(question.choice_id - 1, 0))
	_phones[asker].send(_answer(question.choice_id, question.options.size()))
	_phones[other].send(_answer(question.choice_id, 0))
	# Then each is refused with the matching rejection
	_poll_until(func() -> bool: return _join_rejection_of(2) != -1 and _join_rejection_of(3) != -1 and _answer_rejections_of(asker).size() == 2 and _answer_rejections_of(other).size() == 1)
	assert_eq(_join_rejection_of(2), ProtocolMessage.JoinRejection.TABLE_FULL, "A table playing a match is full, whatever the password.")
	assert_eq(_join_rejection_of(3), ProtocolMessage.JoinRejection.VERSION_MISMATCH, "Another protocol version is refused politely.")
	assert_eq(_answer_rejections_of(asker), [StepResult.Rejection.STALE_CHOICE, StepResult.Rejection.OPTION_OUT_OF_RANGE], "Old and out-of-range answers are refused.")
	assert_eq(_answer_rejections_of(other), [StepResult.Rejection.WRONG_PLAYER], "An answer from the wrong seat is refused.")
	# And the state's fingerprint is unchanged by every one
	assert_eq(_session.current().fingerprint(), before, "Nothing should change.")
	# And after answering properly, a duplicate of that answer from a rejoined
	#   phone is refused as old
	var command: Command = VariedScriptedAnswers.new().answer_for(_session.current().state)
	_phones[command.player].send(_answer(command.choice_id, command.option_index))
	var steps_before: int = _session.command_log().size()
	_poll_until(func() -> bool: return _session.command_log().size() > steps_before)
	var seat_token: String = _seat_token_of(command.player)
	_phones[command.player].close()
	var rejoined: PlayerConnection = _new_phone(_coordinator.ticket())
	rejoined.send(ProtocolMessage.new(ProtocolMessage.Kind.REJOIN, {"session_token": _coordinator.ticket().session_token, "seat_token": seat_token}))
	var rejoined_index: int = _phones.size() - 1
	_poll_until(func() -> bool: return _coordinator.stage() == MatchCoordinator.Stage.PLAYING and _has_message(rejoined_index, ProtocolMessage.Kind.JOIN_ACCEPTED))
	var after_answer: String = _session.current().fingerprint()
	rejoined.send(_answer(command.choice_id, command.option_index))
	_poll_until(func() -> bool: return not _answer_rejections_of(rejoined_index).is_empty())
	assert_true(_answer_rejections_of(rejoined_index).has(StepResult.Rejection.STALE_CHOICE) or _answer_rejections_of(rejoined_index).has(StepResult.Rejection.WRONG_PLAYER),
			"A duplicate answer after rejoining should be refused as old.")
	assert_eq(_session.current().fingerprint(), after_answer, "The duplicate should change nothing.")



# Requirement: over real connections, a phone that goes to sleep (its
# connection still open, but silent) pauses the match, and it can rejoin on a
# new connection while the old one still looks open.
func test_a_sleeping_phone_pauses_the_match_and_rejoins() -> void:
	# Given a match in progress over loopback
	_seat_both_phones_in_a_private_lobby()
	assert_eq(_coordinator.stage(), MatchCoordinator.Stage.PLAYING, "The match should start over the network.")
	if _coordinator.stage() != MatchCoordinator.Stage.PLAYING:
		return
	var seat_token: String = _seat_token_of(1)
	# When Player 2's phone stops (no polls, no STILL_HERE) while the table runs
	#   past SILENCE_LIMIT_MILLISECONDS
	_sleeping_phones[1] = true
	_poll_until(func() -> bool: return _coordinator.stage() == MatchCoordinator.Stage.PAUSED)
	# Then the match pauses, though the sleeping phone's connection still looks
	#   open
	assert_eq(_coordinator.stage(), MatchCoordinator.Stage.PAUSED, "A silent phone should pause the match.")
	assert_false(_phones[1].is_closed(), "The sleeping phone's connection still looks open.")
	# And when the phone wakes on a new connection and rejoins, the match resumes
	var woken: PlayerConnection = _new_phone(_coordinator.ticket())
	woken.send(ProtocolMessage.new(ProtocolMessage.Kind.REJOIN, {"session_token": _coordinator.ticket().session_token, "seat_token": seat_token}))
	_poll_until(func() -> bool: return _coordinator.stage() == MatchCoordinator.Stage.PLAYING)
	assert_eq(_coordinator.stage(), MatchCoordinator.Stage.PLAYING, "The match should resume after the rejoin.")
	assert_true(_has_message(_phones.size() - 1, ProtocolMessage.Kind.VIEW_UPDATE), "The woken phone should see the position at once.")

# --- Helpers ---

## The first phone joins by QR ticket and creates the private lobby; the second
## finds it in its lobby list and joins with the password; they choose the
## Calligrapher and the Dancer.
func _seat_both_phones_in_a_private_lobby() -> void:
	# Plain-English implementation:
	# 1. Phone 0 connects with the table's ticket (as from its QR), joins, and
	#    once accepted creates "Friday Night", PRIVATE, "open sesame".
	# 2. Phone 1 searches for lobbies until "Friday Night" is listed (private),
	#    connects with that listing's ticket and joins with the password.
	# 3. Each chooses its Artist; poll until the match starts.
	var creator: PlayerConnection = _new_phone(_join.ticket_from_qr_text(_join.qr_text_for(_coordinator.ticket())))
	creator.send(ProtocolMessage.new(ProtocolMessage.Kind.JOIN, {"session_token": _coordinator.ticket().session_token, "password": ""}))
	_poll_until(func() -> bool: return _has_message(0, ProtocolMessage.Kind.JOIN_ACCEPTED))
	creator.send(ProtocolMessage.new(ProtocolMessage.Kind.CREATE_LOBBY, {"lobby_name": "Friday Night", "visibility": LobbyListing.Visibility.PRIVATE, "password": "open sesame"}))
	_poll_until(func() -> bool: return _has_message(0, ProtocolMessage.Kind.LOBBY_UPDATE))
	_join.search_for_lobbies()
	_poll_until(func() -> bool:
		_join.poll(POLL_MILLISECONDS)
		return not _join.lobbies_found().is_empty() and _join.lobbies_found()[0].lobby_name == "Friday Night")
	assert_eq(_join.lobbies_found()[0].visibility if not _join.lobbies_found().is_empty() else -1, LobbyListing.Visibility.PRIVATE, "The lobby list should show the private lobby.")
	if _join.lobbies_found().is_empty():
		return
	var guest: PlayerConnection = _new_phone(_join.ticket_for(_join.lobbies_found()[0]))
	guest.send(ProtocolMessage.new(ProtocolMessage.Kind.JOIN, {"session_token": _join.lobbies_found()[0].session_token, "password": "open sesame"}))
	_poll_until(func() -> bool: return _has_message(1, ProtocolMessage.Kind.JOIN_ACCEPTED))
	creator.send(ProtocolMessage.new(ProtocolMessage.Kind.CHOOSE_ARTIST, {"artist_id": &"calligrapher"}))
	guest.send(ProtocolMessage.new(ProtocolMessage.Kind.CHOOSE_ARTIST, {"artist_id": &"dancer"}))
	_poll_until(func() -> bool: return _coordinator.stage() == MatchCoordinator.Stage.PLAYING)


## A new phone connecting with `ticket`, its messages kept in _received.
func _new_phone(ticket: JoinTicket) -> PlayerConnection:
	# Plain-English implementation:
	# 1. Connect with the join method and keep the connection and an empty
	#    message list.
	var phone: PlayerConnection = _join.connect_to(ticket)
	_phones.append(phone)
	_received.append([])
	return phone


## Polls the table and every phone until `done` is true or the limit passes;
## each phone says STILL_HERE as a real phone does.
func _poll_until(done: Callable) -> void:
	# Plain-English implementation:
	# 1. Up to MOST_POLLS_PER_EXCHANGE times: stop if done; otherwise poll the
	#    coordinator and every phone that isn't asleep (keeping their messages),
	#    send STILL_HERE from every open, awake phone every
	#    POLLS_BETWEEN_STILL_HERE polls, and pause 1 real millisecond so the
	#    operating system can move packets.
	for poll_number: int in range(MOST_POLLS_PER_EXCHANGE):
		if done.call():
			return
		_polls += 1
		_coordinator.poll(POLL_MILLISECONDS)
		for index: int in range(_phones.size()):
			if _sleeping_phones.has(index):
				continue
			var phone: PlayerConnection = _phones[index]
			if _polls % POLLS_BETWEEN_STILL_HERE == 0 and phone.is_open():
				phone.send(ProtocolMessage.new(ProtocolMessage.Kind.STILL_HERE, {}))
			phone.poll(POLL_MILLISECONDS)
			_received[index].append_array(phone.take_messages())
		OS.delay_msec(1)


func _has_message(phone_index: int, kind: ProtocolMessage.Kind) -> bool:
	# Plain-English implementation:
	# 1. Return whether the phone has received a message of that kind.
	return _received[phone_index].any(func(message: ProtocolMessage) -> bool: return message.kind == kind)


## The phone's last VIEW_UPDATE's view, as text ("" before any).
func _last_view_of(phone_index: int) -> String:
	# Plain-English implementation:
	# 1. Return var_to_str of the last VIEW_UPDATE's view, or "".
	for index: int in range(_received[phone_index].size() - 1, -1, -1):
		var message: ProtocolMessage = _received[phone_index][index]
		if message.kind == ProtocolMessage.Kind.VIEW_UPDATE:
			return var_to_str(message.payload["view"])
	return ""


## The choice id of the question in the phone's last VIEW_UPDATE, or -1.
func _last_question_id_seen_by(phone_index: int) -> int:
	# Plain-English implementation:
	# 1. Return the pending question's choice id in the last VIEW_UPDATE, or -1.
	for index: int in range(_received[phone_index].size() - 1, -1, -1):
		var message: ProtocolMessage = _received[phone_index][index]
		if message.kind == ProtocolMessage.Kind.VIEW_UPDATE:
			var pending: Variant = message.payload["view"].get("pending_choice")
			return pending["choice_id"] if pending is Dictionary else -1
	return -1


func _join_rejection_of(phone_index: int) -> int:
	# Plain-English implementation:
	# 1. Return the reason of the phone's JOIN_REJECTED, or -1.
	for message: ProtocolMessage in _received[phone_index]:
		if message.kind == ProtocolMessage.Kind.JOIN_REJECTED:
			return message.payload["reason"]
	return -1


func _answer_rejections_of(phone_index: int) -> Array:
	# Plain-English implementation:
	# 1. Return the reasons of the phone's ANSWER_REJECTED messages, in order.
	var reasons: Array = []
	for message: ProtocolMessage in _received[phone_index]:
		if message.kind == ProtocolMessage.Kind.ANSWER_REJECTED:
			reasons.append(message.payload["reason"])
	return reasons


func _seat_token_of(phone_index: int) -> String:
	# Plain-English implementation:
	# 1. Return the seat token from the phone's JOIN_ACCEPTED, or "".
	for message: ProtocolMessage in _received[phone_index]:
		if message.kind == ProtocolMessage.Kind.JOIN_ACCEPTED:
			return message.payload["seat_token"]
	return ""


func _answer(choice_id: int, option_index: int) -> ProtocolMessage:
	# Plain-English implementation:
	# 1. Return an ANSWER message.
	return ProtocolMessage.new(ProtocolMessage.Kind.ANSWER, {"choice_id": choice_id, "option_index": option_index})
