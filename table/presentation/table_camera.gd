class_name TableCamera
extends CameraRig

## A camera looking down at the table from behind player 0's edge at a slant,
## so both halves, the standees and the card rows read on a TV. Leaning in
## moves it part of the way towards a point and eases back.

## How far the camera moves towards a point when leaning in, as a share of
## the way.
const LEAN_SHARE: float = 0.25
const EASING_MILLISECONDS: int = 600

var _camera: Camera3D
var _whole_table_transform: Transform3D
var _target_transform: Transform3D


func _ready() -> void:
	# Plain-English implementation:
	# 1. Add a Camera3D and work out the transform that frames the whole
	#    board and both card rows with a margin; start there.
	assert(false, "not implemented: step 4.2")


func frame_whole_table() -> void:
	# Plain-English implementation:
	# 1. Aim for the whole-table transform.
	assert(false, "not implemented: step 4.2")


func lean_toward(point: Vector3) -> void:
	# Plain-English implementation:
	# 1. Aim for the whole-table transform moved LEAN_SHARE of the way towards
	#    the point, still looking at it.
	assert(false, "not implemented: step 4.2")


func advance(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Ease the camera towards the aimed transform, reaching it over
	#    EASING_MILLISECONDS.
	assert(false, "not implemented: step 4.2")


## The camera itself, for tests to check what is in view.
func camera() -> Camera3D:
	# Plain-English implementation:
	# 1. Return the Camera3D.
	assert(false, "not implemented: step 4.2")
	return null
