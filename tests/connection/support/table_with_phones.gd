class_name TableWithPhones
extends RefCounted

## A table (MatchCoordinator over an in-memory host) with phones the test drives
## by hand: the Calligrapher's and the Dancer's real cards, fixed secrets, and
## every phone's received messages kept in order. Time moves only when a test
## ticks it, and each tick every phone still open says STILL_HERE, as a real
## phone does.

const ARTISTS: Array[StringName] = [&"calligrapher", &"dancer"]
## One tick of the table's clock, like one frame.
const TICK_MILLISECONDS: int = 16

var coordinator: MatchCoordinator
var host: InMemoryTableHost
var session: MatchSession
var codec: MessageCodec = VariantMessageCodec.new()

var _composition: EngineTestComposition = EngineTestComposition.new()
var _phones: Array[InMemoryConnection] = []
var _phone_messages: Dictionary[InMemoryConnection, Array] = {}
var _silent_phones: Dictionary[InMemoryConnection, bool] = {}


## A table over `catalog` (both Artists' real cards unless given), with fixed
## secrets whose session token ends in `session_suffix`.
func _init(catalog: CardCatalog = null, session_suffix: String = "a1", match_seed: int = 20261295) -> void:
	# Plain-English implementation:
	# 1. Use the real cards of both Artists unless a catalog is given.
	# 2. Build the in-memory host, a match session over the real rules engine, and
	#    the coordinator with fixed secrets, the phone controller factory and
	#    both Artists.
	var cards: CardCatalog = catalog if catalog != null else ResourceCardCatalog.new(ARTISTS)
	host = InMemoryTableHost.new(codec)
	session = MatchSession.new(_composition.build_rules_engine(cards))
	coordinator = MatchCoordinator.new(host, session, FixedSessionSecrets.new(session_suffix, match_seed), PhonePlayerControllerFactory.new(), ARTISTS)


## Opens the table and returns its session token.
func open() -> String:
	# Plain-English implementation:
	# 1. Open the coordinator (asserting it opened) and return its ticket's token.
	var opened: Error = coordinator.open()
	assert(opened == OK, "The in-memory table should always open.")
	return coordinator.ticket().session_token


## A new phone connected to the table; it has sent nothing yet.
func new_phone() -> InMemoryConnection:
	# Plain-English implementation:
	# 1. Join a new in-memory phone through the host and start its message list.
	var phone: InMemoryConnection = host.phone_joins()
	_phones.append(phone)
	_phone_messages[phone] = []
	return phone


## A new phone that has sent JOIN with this table's token and `password`, and
## one tick has passed.
func join(password: String = "") -> InMemoryConnection:
	# Plain-English implementation:
	# 1. Make a new phone, send JOIN with the table's session token and the
	#    password, and tick.
	var phone: InMemoryConnection = new_phone()
	send(phone, ProtocolMessage.Kind.JOIN, {"session_token": coordinator.ticket().session_token, "password": password})
	tick()
	return phone


func send(phone: InMemoryConnection, kind: ProtocolMessage.Kind, payload: Dictionary) -> void:
	# Plain-English implementation:
	# 1. Send a message of that kind and payload from the phone.
	phone.send(ProtocolMessage.new(kind, payload))


## Moves time on by `milliseconds` in ticks: each tick, every open phone that
## isn't kept silent says STILL_HERE, the table polls, and every phone's new
## messages are kept.
func tick(milliseconds: int = TICK_MILLISECONDS) -> void:
	# Plain-English implementation:
	# 1. Until `milliseconds` have passed, one tick at a time: send STILL_HERE
	#    from every open, non-silent phone; poll the coordinator; then poll every
	#    phone and keep its messages.
	var remaining: int = milliseconds
	while remaining > 0:
		var step: int = mini(TICK_MILLISECONDS, remaining)
		remaining -= step
		for phone: InMemoryConnection in _phones:
			if phone.is_open() and not _silent_phones.has(phone):
				send(phone, ProtocolMessage.Kind.STILL_HERE, {})
		coordinator.poll(step)
		for phone: InMemoryConnection in _phones:
			phone.poll(step)
			_phone_messages[phone].append_array(phone.take_messages())


## Stops a phone saying STILL_HERE, as a phone that left the Wi-Fi.
func keep_silent(phone: InMemoryConnection) -> void:
	# Plain-English implementation:
	# 1. Mark the phone silent.
	_silent_phones[phone] = true


## Every message the phone has received, in order.
func messages(phone: InMemoryConnection) -> Array[ProtocolMessage]:
	# Plain-English implementation:
	# 1. Return the phone's kept messages.
	var kept: Array[ProtocolMessage] = []
	kept.assign(_phone_messages[phone])
	return kept


## The phone's messages of one kind, in order.
func messages_of(phone: InMemoryConnection, kind: ProtocolMessage.Kind) -> Array[ProtocolMessage]:
	# Plain-English implementation:
	# 1. Return the kept messages of that kind.
	var of_kind: Array[ProtocolMessage] = []
	of_kind.assign(messages(phone).filter(func(message: ProtocolMessage) -> bool: return message.kind == kind))
	return of_kind


## The phone's last message of one kind, or null.
func last_of(phone: InMemoryConnection, kind: ProtocolMessage.Kind) -> ProtocolMessage:
	# Plain-English implementation:
	# 1. Return the last kept message of that kind, or null when there is none.
	var of_kind: Array[ProtocolMessage] = messages_of(phone, kind)
	return null if of_kind.is_empty() else of_kind.back()


## Forgets the phone's kept messages, so a test can look at what comes next.
func forget_messages(phone: InMemoryConnection) -> void:
	# Plain-English implementation:
	# 1. Empty the phone's kept messages.
	_phone_messages[phone] = []


## Two phones in a public lobby that has started its match: the first created
## the lobby and chose `first_artist`, the second joined and chose
## `second_artist`. Returns [Player 1's phone, Player 2's phone].
func start_match(first_artist: StringName = &"calligrapher", second_artist: StringName = &"dancer") -> Array[InMemoryConnection]:
	# Plain-English implementation:
	# 1. Open the table; the first phone joins and creates a public lobby.
	# 2. The second phone joins; each chooses its Artist; tick until the match
	#    has started (asserting it did).
	open()
	var first: InMemoryConnection = join()
	send(first, ProtocolMessage.Kind.CREATE_LOBBY, {"lobby_name": "Test Lobby", "visibility": LobbyListing.Visibility.PUBLIC, "password": ""})
	tick()
	var second: InMemoryConnection = join()
	send(first, ProtocolMessage.Kind.CHOOSE_ARTIST, {"artist_id": first_artist})
	send(second, ProtocolMessage.Kind.CHOOSE_ARTIST, {"artist_id": second_artist})
	tick()
	assert(coordinator.stage() == MatchCoordinator.Stage.PLAYING, "The match should have started.")
	var phones: Array[InMemoryConnection] = [first, second]
	return phones


## Answers the pending question from the phone of the player who must answer,
## with `policy`'s answer, and ticks once.
func answer_by(policy: AnswerPolicy, phones: Array[InMemoryConnection]) -> void:
	# Plain-English implementation:
	# 1. Ask the policy for its answer to the session's current state.
	# 2. Send it from that player's phone as an ANSWER (no player in it), and tick.
	var command: Command = policy.answer_for(session.current().state)
	send(phones[command.player], ProtocolMessage.Kind.ANSWER, {"choice_id": command.choice_id, "option_index": command.option_index})
	tick()


## The seat token the phone was given in its JOIN_ACCEPTED ("" if none).
func seat_token_of(phone: InMemoryConnection) -> String:
	# Plain-English implementation:
	# 1. Return the seat token of the phone's last JOIN_ACCEPTED, or "".
	var accepted: ProtocolMessage = last_of(phone, ProtocolMessage.Kind.JOIN_ACCEPTED)
	return accepted.payload["seat_token"] if accepted != null else ""


## A new phone that has sent REJOIN with `seat_token` (and this table's session
## token unless another is given), and one tick has passed.
func rejoin(seat_token: String, session_token: String = "") -> InMemoryConnection:
	# Plain-English implementation:
	# 1. Make a new phone, send REJOIN with the session token (the table's when
	#    none is given) and the seat token, and tick.
	var phone: InMemoryConnection = new_phone()
	var token: String = session_token if not session_token.is_empty() else coordinator.ticket().session_token
	send(phone, ProtocolMessage.Kind.REJOIN, {"session_token": token, "seat_token": seat_token})
	tick()
	return phone
