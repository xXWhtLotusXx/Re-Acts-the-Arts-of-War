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
	assert(false, "not implemented: step 1")


func play(visuals: ArtistVisuals) -> int:
	# Plain-English implementation:
	# 1. Without visuals or an awakening video, show nothing and return 0.
	# 2. Give the player the Artist's video, start the clock at 0, show the
	#    layer and play the video from its start.
	# 3. Its length is the stream's, in whole milliseconds, or
	#    FALLBACK_LENGTH_MILLISECONDS when the stream can't say. Return it.
	assert(false, "not implemented: step 1")
	return 0


func advance(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Do nothing unless playing.
	# 2. Move the clock on; once it reaches the video's length, stop the
	#    player and hide the layer.
	assert(false, "not implemented: step 1")


func is_playing() -> bool:
	# Plain-English implementation:
	# 1. Return whether the awakening is showing.
	assert(false, "not implemented: step 1")
	return false


## The video the player was last given, for tests.
func playing_video() -> VideoStream:
	# Plain-English implementation:
	# 1. Return the player's stream.
	assert(false, "not implemented: step 1")
	return null


func _exit_tree() -> void:
	# Plain-English implementation:
	# 1. Stop the player, so a video still playing when the program ends
	#    doesn't keep its stream in use past exit.
	assert(false, "not implemented: step 1")
