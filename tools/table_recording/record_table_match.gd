class_name RecordTableMatch
extends Node

## Records a scripted Calligrapher against Dancer match on the 3D table, for
## the user to judge the visuals and effects in the pull request (the plan's
## verification for pull request 4). The tool's entry script, so it is a
## composition root. Run with Godot's Movie Maker mode:
##
##   godot --path . --write-movie build/table_match.avi --fixed-fps 30 res://tools/table_recording/record_table_match.tscn
##
## Every frame advances exactly 1000 / 30 milliseconds, so the recording is the
## same on every computer.

const FRAMES_PER_SECOND: int = 30
## The golden game recorded; the first of the three golden seeds.
const MATCH_SEED: int = 20261295
## Answers recorded at most, to keep the video a few minutes long.
const MOST_ANSWERS: int = 150
## Frames held on the final position before quitting.
const FINAL_HOLD_FRAMES: int = 90


func _ready() -> void:
	# Plain-English implementation:
	# 1. Build the 3D table as the table's composition root does (board, card
	#    rows, camera, standees, effects, announcements, presenter), with the
	#    real visuals.
	# 2. Start a match over in-memory phones answered by the golden games'
	#    varied scripted answers, and show its first view.
	assert(false, "not implemented: step 4.6")


func _process(_delta: float) -> void:
	# Plain-English implementation:
	# 1. Advance the presenter by one frame's milliseconds (1000 /
	#    FRAMES_PER_SECOND, not the real delta, so the video is the same on
	#    every computer).
	# 2. When it is idle, give the next scripted answer and present its events
	#    and view; after MOST_ANSWERS or the match's end, hold
	#    FINAL_HOLD_FRAMES frames and quit.
	assert(false, "not implemented: step 4.6")
