@abstract
class_name CameraRig
extends Node3D

## The table's camera: it frames the whole board and both card rows, and holds
## still during play (the user, 2026-12-06: a moving camera was "very rough to
## watch").

## Frames the whole board and the card rows.
@abstract func frame_whole_table() -> void
