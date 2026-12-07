class_name TableCamera
extends CameraRig

## A camera looking down at the table at about 50 degrees from behind player
## 0's edge: close enough that the board fills the screen and the cards beside
## it read on a TV, shallow enough that the standees still show their art. It
## holds still during play.

const WHOLE_TABLE_POSITION: Vector3 = Vector3(0.0, 10.4, 8.6)
const WHOLE_TABLE_LOOK_AT: Vector3 = Vector3(0.0, 0.0, 0.6)
const FIELD_OF_VIEW_DEGREES: float = 30.0
var _camera: Camera3D
var _whole_table_transform: Transform3D


func _ready() -> void:
	# Plain-English implementation:
	# 1. Add a Camera3D and work out the transform that frames the whole
	#    board and both card rows; start there.
	_camera = Camera3D.new()
	_camera.fov = FIELD_OF_VIEW_DEGREES
	add_child(_camera)
	_whole_table_transform = Transform3D.IDENTITY.translated(WHOLE_TABLE_POSITION).looking_at(WHOLE_TABLE_LOOK_AT, Vector3.UP)
	_camera.transform = _whole_table_transform


func frame_whole_table() -> void:
	# Plain-English implementation:
	# 1. Put the camera at the whole-table transform.
	_camera.transform = _whole_table_transform


## The camera itself, for tests to check what is in view.
func camera() -> Camera3D:
	# Plain-English implementation:
	# 1. Return the Camera3D.
	return _camera
