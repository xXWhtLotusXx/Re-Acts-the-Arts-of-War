class_name TableCompositionRoot
extends Node

## The table app's composition root: the one place that creates the table's
## concrete classes and wires them together. It runs the match through the
## MatchCoordinator, shows the lobby until the match starts, then the 3D table,
## and passes every frame's elapsed milliseconds to everything that moves.

const IMPLEMENTED_ARTISTS: Array[StringName] = [&"calligrapher", &"dancer"]
## How long the program waits at exit after stopping the music: the audio
## thread frees a stopped theme's playback only on its next mix, and a program
## that ends before then reports the theme's stream leaked.
const AUDIO_RELEASE_MILLISECONDS: int = 100

var _coordinator: MatchCoordinator
var _join_method: JoinMethod
var _lobby: LobbyDisplay
var _controls: TableControls
var _table: Node3D
var _presenter: MatchPresenter
var _music: MatchMusic
var _shown_stage: MatchCoordinator.Stage = MatchCoordinator.Stage.WAITING_FOR_CREATOR
var _has_shown_first_view: bool = false
## Milliseconds of frame time not yet passed on (frames rarely last a whole
## number of milliseconds).
var _leftover_milliseconds: float = 0.0


func _ready() -> void:
	# Plain-English implementation:
	# 1. Build the card catalog and the visuals catalog for IMPLEMENTED_ARTISTS.
	# 2. Build the rules engine and match session, random session secrets, the
	#    local network table host and finder, the QR code join method and the
	#    phone controller factory, and the MatchCoordinator over them.
	# 3. Build the lobby screen and the table controls, and the 3D table: the
	#    playmat board, the card rows, the camera, the character parent, the
	#    scene visual effect player, the announcement layer and the Ascension
	#    presentation (each Artist's awakening video, for now); then the
	#    standee factory and the animated presenter over them. Hide the table. Add an AudioStreamPlayer and build the match
	#    music over it and the visuals catalog.
	# 4. Connect the table controls' requests to the coordinator's
	#    remove_seat, end_match and new_lobby.
	# 5. Open the coordinator; on failure show it on the lobby screen.
	var catalog: CardCatalog = ResourceCardCatalog.new(IMPLEMENTED_ARTISTS)
	var visuals: VisualsCatalog = ResourceVisualsCatalog.new(IMPLEMENTED_ARTISTS)

	var codec: MessageCodec = VariantMessageCodec.new()
	var discovery: LocalNetworkDiscoveryMessages = LocalNetworkDiscoveryTextMessages.new()
	var connection_factory: LocalNetworkConnectionFactory = LocalNetworkWebSocketConnectionFactory.new(codec, discovery)
	var host: TableHost = LocalNetworkTableHost.new(connection_factory, discovery)
	var session: MatchSession = MatchSession.new(_build_rules_engine(catalog))
	_coordinator = MatchCoordinator.new(host, session, RandomSessionSecrets.new(), PhonePlayerControllerFactory.new(), IMPLEMENTED_ARTISTS)
	_join_method = QrCodeJoin.new(LocalNetworkTableFinder.new(connection_factory, discovery))

	var artist_names: Dictionary[StringName, String] = {}
	for artist_id: StringName in IMPLEMENTED_ARTISTS:
		artist_names[artist_id] = catalog.artist(artist_id).name
	_table = Node3D.new()
	add_child(_table)
	_table.add_child(TableLighting.new())
	var board: PlaymatBoard = PlaymatBoard.new()
	_table.add_child(board)
	var card_rows: TableCardRows = TableCardRows.new()
	_table.add_child(card_rows)
	var camera: TableCamera = TableCamera.new()
	_table.add_child(camera)
	var characters: Node3D = Node3D.new()
	_table.add_child(characters)
	var effects: SceneVisualEffectPlayer = SceneVisualEffectPlayer.new(visuals, IMPLEMENTED_ARTISTS)
	_table.add_child(effects)
	var overlay: CanvasLayer = CanvasLayer.new()
	add_child(overlay)
	var announcements: TableAnnouncementLayer = TableAnnouncementLayer.new()
	overlay.add_child(announcements)
	var ascension: AscensionPresentation = VideoAwakeningPresentation.new()
	add_child(ascension)
	_presenter = AnimatedMatchPresenter.new(board, card_rows, camera, StandeePresentationFactory.new(visuals), characters, effects, announcements, ascension, visuals)
	_table.visible = false
	var music_player: AudioStreamPlayer = AudioStreamPlayer.new()
	add_child(music_player)
	_music = ArtistThemeMatchMusic.new(visuals, music_player)

	_lobby = TableLobbyScreen.new(artist_names)
	overlay.add_child(_lobby)
	_controls = TableControls.new()
	overlay.add_child(_controls)
	_controls.remove_seat_requested.connect(func(seat: int) -> void: _coordinator.remove_seat(seat))
	_controls.end_match_requested.connect(func() -> void: _coordinator.end_match())
	_controls.new_lobby_requested.connect(func() -> void: _coordinator.new_lobby())

	var opened: Error = _coordinator.open()
	if opened != OK:
		_lobby.show_open_failure(error_string(opened))


func _process(delta: float) -> void:
	# Plain-English implementation:
	# 1. Turn delta into whole milliseconds (carrying the fraction to the next
	#    frame) and poll the coordinator with them.
	# 2. Before the match: show the lobby summary and the QR text the join
	#    method makes from the coordinator's ticket.
	# 3. When the match starts: hide the lobby, show the table, and show the
	#    first table view at once, and start the match music for the
	#    coordinator's match setup.
	# 4. During the match: when events arrived since the last frame, present
	#    them with the table view after them (never an empty batch, so the
	#    presenter settles only after real changes); advance the presenter
	#    every frame. Once the match is FINISHED and the presenter has shown
	#    its end, stop the music.
	# 5. When the coordinator goes back to a lobby stage (the match was ended
	#    or a new lobby started): hide the table, stop the music and show the
	#    lobby again.
	# 6. Update the table controls for the coordinator's summary.
	_leftover_milliseconds += delta * 1000.0
	var elapsed_milliseconds: int = int(_leftover_milliseconds)
	_leftover_milliseconds -= elapsed_milliseconds
	_coordinator.poll(elapsed_milliseconds)

	var summary: LobbySummary = _coordinator.lobby_summary()
	if _is_lobby_stage(summary.stage):
		if not _is_lobby_stage(_shown_stage) or not _lobby.visible:
			_table.visible = false
			_music.stop()
			_lobby.visible = true
			_has_shown_first_view = false
		_lobby.show_lobby(summary, _join_method.qr_text_for(_coordinator.ticket()))
	else:
		if not _has_shown_first_view:
			_lobby.visible = false
			_table.visible = true
			_coordinator.take_table_events()
			_presenter.show_view(_coordinator.table_view())
			_music.start_for_match(_coordinator.match_setup())
			_has_shown_first_view = true
		else:
			var events: Array[GameEvent] = _coordinator.take_table_events()
			if not events.is_empty():
				_presenter.present(events, _coordinator.table_view())
		_presenter.advance(elapsed_milliseconds)
		if summary.stage == MatchCoordinator.Stage.FINISHED and _presenter.is_idle() and _music.is_playing():
			_music.stop()
	_controls.update_for(summary)
	_shown_stage = summary.stage


func _exit_tree() -> void:
	# Plain-English implementation:
	# 1. Close the coordinator, so phones are told and sockets released.
	# 2. If a theme is still playing, stop it and give the audio thread
	#    AUDIO_RELEASE_MILLISECONDS to let it go.
	if _coordinator != null:
		_coordinator.close()
	if _music != null and _music.is_playing():
		_music.stop()
		OS.delay_msec(AUDIO_RELEASE_MILLISECONDS)


func _is_lobby_stage(stage: MatchCoordinator.Stage) -> bool:
	# Plain-English implementation:
	# 1. Return whether the stage is before the match: waiting for a creator,
	#    creating, or the lobby.
	return stage in [MatchCoordinator.Stage.WAITING_FOR_CREATOR, MatchCoordinator.Stage.CREATING, MatchCoordinator.Stage.LOBBY]


## The rules engine with every rule the game uses, as the engine's own tests
## build it.
func _build_rules_engine(catalog: CardCatalog) -> RulesEngine:
	# Plain-English implementation:
	# 1. Build the damage rules (with the Block token's hit modifier), the deck
	#    and Masterpiece rules, the effect context factory and the replaying
	#    effect runner.
	# 2. Build the chain rules and phase rules over them, and return the React
	#    rules engine over all of it.
	var damage_rules: DamageRules = ReactDamageRules.new([BlockTokenHitModifier.new()])
	var masterpiece_rules: MasterpieceRules = ReactMasterpieceRules.new()
	var context_factory: EffectContextFactory = RecordedEffectContextFactory.new(catalog, damage_rules, masterpiece_rules, ReactDeckRules.new(damage_rules))
	var effect_runner: EffectRunner = ReplayingEffectRunner.new(catalog, context_factory)
	var chain_rules: ChainRules = ReactChainRules.new(catalog, effect_runner)
	var phase_rules: PhaseRules = ReactPhaseRules.new(catalog, chain_rules, masterpiece_rules, effect_runner, ReactDeckRules.new(damage_rules))
	return ReactRulesEngine.new(catalog, phase_rules, chain_rules, effect_runner)
