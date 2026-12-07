class_name RecordTableMatch
extends Node

## Records a scripted Calligrapher against Dancer match on the 3D table, for
## the user to judge the visuals and effects in the pull request (the plan's
## verification for pull request 4). The tool's entry script, so it is a
## composition root. Run with Godot's Movie Maker mode:
##
##   godot --path . --write-movie build/table_match.avi --fixed-fps 60 res://tools/table_recording/record_table_match.tscn
##
## Movie Maker gives every frame the same time step, so the recording is the
## same on every computer; run without it, the match plays live in real time.
## Uses the tests' in-memory phones and scripted answers, so it runs only from
## the project, never in an exported build.

## The golden game recorded; the first of the three golden seeds.
const MATCH_SEED: int = 20261295
## Answers recorded at most; the golden game ends well before this.
const MOST_ANSWERS: int = 1000
## Frames held on the first and the final position.
const HOLD_FRAMES: int = 60
const ARTISTS: Array[StringName] = [&"calligrapher", &"dancer"]
## How long the program waits at exit after stopping the music: the audio
## thread frees a stopped theme's playback only on its next mix, and a program
## that ends before then reports the theme's stream leaked.
const AUDIO_RELEASE_MILLISECONDS: int = 100

var _presenter: MatchPresenter
var _music: MatchMusic
var _table: TableWithPhones
var _phones: Array[InMemoryConnection] = []
var _answers: VariedScriptedAnswers = VariedScriptedAnswers.new()
var _answers_given: int = 0
var _frames_held: int = 0
var _has_finished: bool = false
var _frame_milliseconds_left: float = 0.0


func _ready() -> void:
	# Plain-English implementation:
	# 1. Build the 3D table as the table's composition root does (lighting,
	#    board, card rows, camera, standees, effects, announcements,
	#    the Ascension presentation, presenter), with the real visuals.
	# 2. Start a match over in-memory phones answered by the golden games'
	#    varied scripted answers, and show its first view.
	# 3. Start the match's music, as the table does, so Movie Maker records it.
	var visuals: VisualsCatalog = ResourceVisualsCatalog.new(ARTISTS)
	var world: Node3D = Node3D.new()
	add_child(world)
	world.add_child(TableLighting.new())
	var board: PlaymatBoard = PlaymatBoard.new()
	world.add_child(board)
	var card_rows: TableCardRows = TableCardRows.new()
	world.add_child(card_rows)
	var camera: TableCamera = TableCamera.new()
	world.add_child(camera)
	var characters: Node3D = Node3D.new()
	world.add_child(characters)
	var effects: SceneVisualEffectPlayer = SceneVisualEffectPlayer.new(visuals, ARTISTS)
	world.add_child(effects)
	var overlay: CanvasLayer = CanvasLayer.new()
	add_child(overlay)
	var announcements: TableAnnouncementLayer = TableAnnouncementLayer.new()
	overlay.add_child(announcements)
	var ascension: AscensionPresentation = VideoAwakeningPresentation.new()
	add_child(ascension)
	_presenter = AnimatedMatchPresenter.new(board, card_rows, camera, StandeePresentationFactory.new(visuals), characters, effects, announcements, ascension, visuals)

	_table = TableWithPhones.new(null, "7ab1e", MATCH_SEED)
	_phones = _table.start_match()
	# The first view already shows the setup, so its events are dropped.
	_table.coordinator.take_table_events()
	_presenter.show_view(_table.coordinator.table_view())

	var music_player: AudioStreamPlayer = AudioStreamPlayer.new()
	add_child(music_player)
	_music = ArtistThemeMatchMusic.new(visuals, music_player)
	_music.start_for_match(_table.coordinator.match_setup())


func _process(delta: float) -> void:
	# Plain-English implementation:
	# 1. Advance the presenter by the frame's time in whole milliseconds,
	#    carrying the fraction (Movie Maker makes every frame's time the same).
	# 2. Hold the first position for HOLD_FRAMES frames.
	# 3. When the presenter is idle, give the next scripted answer and present
	#    its events and view; after MOST_ANSWERS or the match's end, hold
	#    HOLD_FRAMES frames and quit, stopping the music as the hold starts
	#    (Movie Maker mixes audio only as frames are written, so the stopped
	#    theme is let go during the hold, not at exit).
	_frame_milliseconds_left += delta * 1000.0
	var elapsed_milliseconds: int = int(_frame_milliseconds_left)
	_frame_milliseconds_left -= elapsed_milliseconds
	_presenter.advance(elapsed_milliseconds)

	if _frames_held < HOLD_FRAMES and _answers_given == 0:
		_frames_held += 1
		return
	if not _presenter.is_idle():
		return
	if not _has_finished:
		var is_over: bool = _table.coordinator.stage() == MatchCoordinator.Stage.FINISHED or _answers_given >= MOST_ANSWERS
		if not is_over:
			_table.answer_by(_answers, _phones)
			_answers_given += 1
			_presenter.present(_table.coordinator.take_table_events(), _table.coordinator.table_view())
			return
		_has_finished = true
		_frames_held = 0
		_music.stop()
	_frames_held += 1
	if _frames_held >= HOLD_FRAMES:
		get_tree().quit()


func _exit_tree() -> void:
	# Plain-English implementation:
	# 1. If a theme is still playing (the program was ended before the match
	#    did, by --quit-after or a closed window), stop it and give the audio
	#    thread AUDIO_RELEASE_MILLISECONDS to let it go.
	if _music != null and _music.is_playing():
		_music.stop()
		OS.delay_msec(AUDIO_RELEASE_MILLISECONDS)
