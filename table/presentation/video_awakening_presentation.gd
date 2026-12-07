class_name VideoAwakeningPresentation
extends AscensionPresentation

## The Ascending Artist's awakening video, full screen above the table: a
## stopgap for the code-built ArtistAwakeningSequence, at the maintainer's
## request ("for now, just play the reference MP4 videos when ascending").
## The video plays on its player's own clock; advance() only counts the time
## so the presenter knows when the table shows again.

## Drawn above the table and its announcements, as the code-built sequence is.
const LAYER: int = 10
## Used when the stream can't say how long it is: the reference clips' length.
const FALLBACK_LENGTH_MILLISECONDS: int = 10000

var _player: VideoStreamPlayer
var _length_milliseconds: int = 0
var _elapsed_milliseconds: int = 0
var _is_playing: bool = false


func _ready() -> void:
	# Plain-English implementation:
	# 1. Sit above the table's other layers, hidden.
	# 2. Add a black backdrop filling the screen, so nothing of the table
	#    shows around a video of another shape.
	# 3. Add the video player filling the screen, its picture stretched to
	#    it, letting clicks through.
	layer = LAYER
	visible = false
	var backdrop: ColorRect = ColorRect.new()
	backdrop.color = Color.BLACK
	backdrop.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(backdrop)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_player = VideoStreamPlayer.new()
	_player.expand = true
	_player.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_player)
	_player.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)


func play(visuals: ArtistVisuals) -> int:
	# Plain-English implementation:
	# 1. Without visuals or an awakening video, show nothing and return 0.
	# 2. Give the player the Artist's video, start the clock at 0, show the
	#    layer and play the video from its start.
	# 3. Its length is the stream's, in whole milliseconds, or
	#    FALLBACK_LENGTH_MILLISECONDS when the stream can't say. Return it.
	if visuals == null or visuals.awakening_video == null:
		return 0
	_player.stop()
	_player.stream = visuals.awakening_video
	_elapsed_milliseconds = 0
	_is_playing = true
	visible = true
	_player.play()
	var stream_milliseconds: int = roundi(_player.get_stream_length() * 1000.0)
	_length_milliseconds = stream_milliseconds if stream_milliseconds > 0 else FALLBACK_LENGTH_MILLISECONDS
	return _length_milliseconds


func advance(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Do nothing unless playing.
	# 2. Move the clock on; once it reaches the video's length, stop the
	#    player and hide the layer.
	if not _is_playing:
		return
	_elapsed_milliseconds += elapsed_milliseconds
	if _elapsed_milliseconds >= _length_milliseconds:
		_is_playing = false
		_player.stop()
		visible = false


func is_playing() -> bool:
	# Plain-English implementation:
	# 1. Return whether the awakening is showing.
	return _is_playing


## Whether the player is playing its video now, for tests.
func is_video_playing() -> bool:
	# Plain-English implementation:
	# 1. Return the player's own playing state.
	return _player.is_playing()


## Where the video is drawn on the screen, for tests.
func video_rectangle() -> Rect2:
	# Plain-English implementation:
	# 1. Return the player's rectangle.
	return _player.get_rect()


## The video the player was last given, for tests.
func playing_video() -> VideoStream:
	# Plain-English implementation:
	# 1. Return the player's stream.
	return _player.stream


func _exit_tree() -> void:
	# Plain-English implementation:
	# 1. Stop the player, so a video still playing when the program ends
	#    doesn't keep its stream in use past exit.
	_player.stop()
