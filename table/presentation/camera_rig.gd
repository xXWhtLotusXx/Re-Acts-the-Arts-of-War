@abstract
class_name CameraRig
extends Node3D

## The table's camera: it frames the whole board and both card rows, and can
## lean in on where the action is, then back out.

## Frames the whole board and the card rows.
@abstract func frame_whole_table() -> void

## Leans in towards a point on the table (a zone, a chain slot), keeping the
## whole board in view; frame_whole_table() leans back out.
@abstract func lean_toward(point: Vector3) -> void

## Moves the camera on by the milliseconds since the last call.
@abstract func advance(elapsed_milliseconds: int) -> void
