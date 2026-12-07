class_name EffectClock
extends RefCounted

## The timing every layer shares: when it shows, how far through its life it
## is, and which hand-drawn frame its ragged edges are on.

## Ragged edges change this many times a second ("drawn on twos" at 24 frames
## a second).
const BOIL_FRAMES_PER_SECOND: int = 12

var start_milliseconds: int
var length_milliseconds: int


func _init(start: int, length: int) -> void:
	# Plain-English implementation:
	# 1. Keep the start and the length (at least 1 millisecond).
	start_milliseconds = start
	length_milliseconds = maxi(length, 1)


## Whether the layer shows at that time: from its start until its end.
func is_showing_at(elapsed_milliseconds: int) -> bool:
	# Plain-English implementation:
	# 1. True from the start (inclusive) to the end (exclusive).
	return elapsed_milliseconds >= start_milliseconds and elapsed_milliseconds < end_milliseconds()


## How far through its life the layer is at that time, 0 to 1.
func life_at(elapsed_milliseconds: int) -> float:
	# Plain-English implementation:
	# 1. The time since the start over the length, clamped to 0 to 1.
	return clampf(float(elapsed_milliseconds - start_milliseconds) / length_milliseconds, 0.0, 1.0)


func end_milliseconds() -> int:
	# Plain-English implementation:
	# 1. The start plus the length.
	return start_milliseconds + length_milliseconds


## The hand-drawn frame the ragged edges show at that time.
func boil_frame_at(elapsed_milliseconds: int) -> int:
	# Plain-English implementation:
	# 1. Whole twelfths of a second since the effect started.
	return int(floor(elapsed_milliseconds * BOIL_FRAMES_PER_SECOND / 1000.0))
