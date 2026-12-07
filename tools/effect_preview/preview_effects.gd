class_name PreviewEffects
extends Node

## Plays chosen visual effects, one after another, on the real table, for
## judging them frame by frame. The tool's entry script, so it is a
## composition root. Run with Movie Maker, naming the effects after `--`:
##
##   godot --path . --write-movie <folder>/frame.png --fixed-fps 60 res://tools/effect_preview/preview_effects.tscn -- calligrapher.flowing_ink/0 DAMAGE_HIT@dancer ASCENSION@calligrapher
##
## A card effect is "card_id/effect_index"; a shared effect is its
## GeneralVisualEffect kind, "@" and the acting Artist; ASCENSION@<artist> is
## that Artist's awakening. Each plays on the middle zone, beside a standee of
## each Artist, with PAUSE_FRAMES between; then the tool quits.

const ARTISTS: Array[StringName] = [&"calligrapher", &"dancer"]
const PAUSE_FRAMES: int = 12
const PLAY_ZONE: Vector2i = Vector2i(2, 2)

var _visuals: VisualsCatalog
var _effects: SceneVisualEffectPlayer
var _ascension: ArtistAwakeningSequence
var _board: PlaymatBoard
var _names: Array[String] = []
var _frames_left: int = PAUSE_FRAMES
var _milliseconds_left: int = 0
var _frame_milliseconds_left: float = 0.0


func _ready() -> void:
	# Plain-English implementation:
	# 1. Build the table as the composition root does: lighting, both mats,
	#    the camera, a standee of each Artist beside the middle zone, the
	#    effect player and the Ascension sequence.
	# 2. Read the effects to play from the command line's user arguments.
	_visuals = ResourceVisualsCatalog.new(ARTISTS)
	var world: Node3D = Node3D.new()
	add_child(world)
	world.add_child(TableLighting.new())
	_board = PlaymatBoard.new()
	world.add_child(_board)
	_board.show_mats(_visuals.artist_visuals(ARTISTS[0]).playmat, _visuals.artist_visuals(ARTISTS[1]).playmat)
	world.add_child(TableCamera.new())
	var factory: StandeePresentationFactory = StandeePresentationFactory.new(_visuals)
	for index: int in range(ARTISTS.size()):
		var standee: CharacterPresentation = factory.create(ARTISTS[index], ARTISTS[index])
		world.add_child(standee)
		standee.stand_at(_board.zone_position(PLAY_ZONE + Vector2i(-1 + 2 * index, 1 - index)))
	_effects = SceneVisualEffectPlayer.new(_visuals, ARTISTS)
	world.add_child(_effects)
	_ascension = ArtistAwakeningSequence.new()
	add_child(_ascension)
	_names.assign(OS.get_cmdline_user_args())


func _process(delta: float) -> void:
	# Plain-English implementation:
	# 1. Advance the effects and the sequence by the frame's whole
	#    milliseconds, carrying the fraction.
	# 2. While an effect plays, count its time down; then pause PAUSE_FRAMES
	#    frames; then start the next named effect, or quit when none is left.
	_frame_milliseconds_left += delta * 1000.0
	var elapsed_milliseconds: int = int(_frame_milliseconds_left)
	_frame_milliseconds_left -= elapsed_milliseconds
	_effects.advance(elapsed_milliseconds)
	_ascension.advance(elapsed_milliseconds)
	if _milliseconds_left > 0:
		_milliseconds_left -= elapsed_milliseconds
		return
	if _frames_left > 0:
		_frames_left -= 1
		return
	if _names.is_empty():
		get_tree().quit()
		return
	_milliseconds_left = _start(_names.pop_front())
	_frames_left = PAUSE_FRAMES


func _start(effect_name: String) -> int:
	# Plain-English implementation:
	# 1. "ASCENSION@artist": play that Artist's awakening.
	# 2. "KIND@artist": play the shared effect in that Artist's palette.
	# 3. "card_id/effect_index": play the card effect.
	# 4. Print what started, and return its time.
	var point: Vector3 = _board.zone_position(PLAY_ZONE)
	var milliseconds: int = 0
	if effect_name.contains("@"):
		var parts: PackedStringArray = effect_name.split("@")
		var visuals: ArtistVisuals = _visuals.artist_visuals(StringName(parts[1]))
		if parts[0] == "ASCENSION":
			milliseconds = _ascension.play(visuals)
		else:
			milliseconds = _effects.play_general_effect(GeneralVisualEffect.Kind[parts[0]], point, visuals.effect_palette)
	else:
		var parts: PackedStringArray = effect_name.split("/")
		milliseconds = _effects.play_card_effect(StringName(parts[0]), int(parts[1]), point)
	print("Preview: %s (%d ms) from frame %d" % [effect_name, milliseconds, Engine.get_frames_drawn()])
	return milliseconds
