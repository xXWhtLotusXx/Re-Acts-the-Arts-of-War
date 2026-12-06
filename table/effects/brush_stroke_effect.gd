class_name BrushStrokeEffect
extends PlayedVisualEffect

## Brush strokes painted across a point, each growing from one end like a
## stroke of the brush, then fading: the Calligrapher's scripts.

@export var colour: Color = Color(0.08, 0.05, 0.12)
@export var stroke_count: int = 1
@export var length: float = 1.6
@export var width: float = 0.18
## The first stroke's angle across the board, in degrees; each further stroke
## turns by stroke_turn_degrees.
@export var angle_degrees: float = -30.0
@export var stroke_turn_degrees: float = 60.0
@export var duration_milliseconds: int = 1000

var _strokes: Array[Node3D] = []
var _materials: Array[StandardMaterial3D] = []
var _elapsed_milliseconds: int = 0


func start(_owner_player: int) -> int:
	# Plain-English implementation:
	# 1. For each stroke, make a pivot turned to its angle holding a thin flat
	#    box whose near end sits on the pivot, centred on the point, so it grows
	#    from one end.
	# 2. Show the first frame and return the duration.
	for stroke_index: int in range(stroke_count):
		var pivot: Node3D = Node3D.new()
		pivot.rotation.y = deg_to_rad(angle_degrees + stroke_turn_degrees * stroke_index)
		add_child(pivot)
		var box: BoxMesh = BoxMesh.new()
		box.size = Vector3(length, 0.02, width * (1.0 - 0.15 * stroke_index))
		var material: StandardMaterial3D = StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.albedo_color = colour
		var stroke: MeshInstance3D = MeshInstance3D.new()
		stroke.mesh = box
		stroke.material_override = material
		stroke.position = Vector3(length * 0.5 - length * 0.5, 0.04 + 0.01 * stroke_index, 0.0)
		pivot.add_child(stroke)
		_strokes.append(pivot)
		_materials.append(material)
	advance(0)
	return duration_milliseconds


func advance(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Move the clock on and work out how far through the effect it is.
	# 2. Each stroke grows from its start to full length over its share of the
	#    first 60% (the strokes one after another), sliding so it stays anchored
	#    at its starting end.
	# 3. In the last 30% they fade out.
	_elapsed_milliseconds += elapsed_milliseconds
	var progress: float = clampf(float(_elapsed_milliseconds) / max(duration_milliseconds, 1), 0.0, 1.0)
	var fade: float = clampf((progress - 0.7) / 0.3, 0.0, 1.0)
	for stroke_index: int in range(_strokes.size()):
		var share_start: float = 0.6 * stroke_index / max(_strokes.size(), 1)
		var share_length: float = 0.6 / max(_strokes.size(), 1)
		var growth: float = ease(clampf((progress - share_start) / share_length, 0.0, 1.0), 0.4)
		var stroke: MeshInstance3D = _strokes[stroke_index].get_child(0) as MeshInstance3D
		stroke.scale.x = max(growth, 0.001)
		stroke.position.x = -length * 0.5 + length * growth * 0.5
		_materials[stroke_index].albedo_color.a = colour.a * (1.0 - fade)
