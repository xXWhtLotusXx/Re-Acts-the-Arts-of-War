class_name CameraFacing
extends RefCounted

## Which way is "towards the viewer" for an effect: shapes that stand up off
## the table turn to face the table's camera, which never moves.

## Used when no camera is in view (tests building an effect on its own): up
## and towards player 0's edge, as the table camera looks.
const FALLBACK_DIRECTION: Vector3 = Vector3(0.0, 0.77, 0.64)


## The unit direction from the node towards the viewport's camera, in the
## node's own space (so a turned or scaled group still faces the camera).
func direction_from(node: Node3D) -> Vector3:
	# Plain-English implementation:
	# 1. Without a camera (or with the node on top of it), the fallback.
	# 2. Otherwise the direction from the node to the camera, turned into the
	#    node's own space, normalised.
	var camera: Camera3D = node.get_viewport().get_camera_3d() if node.is_inside_tree() else null
	var towards: Vector3 = FALLBACK_DIRECTION if camera == null else camera.global_position - node.global_position
	if towards.length() < 0.001:
		towards = FALLBACK_DIRECTION
	var local: Vector3 = node.global_transform.basis.inverse() * towards if node.is_inside_tree() else towards
	return local.normalized()


## A basis whose quad (facing +Z) faces the direction, with its up as close to
## `up_hint` as the facing allows.
func basis_facing(direction: Vector3, up_hint: Vector3) -> Basis:
	# Plain-English implementation:
	# 1. Z is the direction; X is up_hint × Z (or world X when they are
	#    parallel); Y is Z × X.
	var z_axis: Vector3 = direction.normalized()
	var x_axis: Vector3 = up_hint.cross(z_axis)
	if x_axis.length() < 0.0001:
		x_axis = Vector3.RIGHT
	x_axis = x_axis.normalized()
	var y_axis: Vector3 = z_axis.cross(x_axis).normalized()
	return Basis(x_axis, y_axis, z_axis)
