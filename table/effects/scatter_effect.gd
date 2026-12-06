class_name ScatterEffect
extends PlayedVisualEffect

## Small six-sided pieces tumbling out from a point, or in towards it: the
## Dancer's Scales, a Block shattering, smoke as a Summon vanishes.

@export var colour: Color = Color(0.35, 0.9, 1.0)
@export var piece_count: int = 8
@export var spread: float = 1.0
@export var piece_size: float = 0.1
@export var rise: float = 0.5
## Pieces fly in from the spread to the point instead of out from it.
@export var converges: bool = false
@export var duration_milliseconds: int = 900

var _pieces: Array[MeshInstance3D] = []
var _materials: Array[StandardMaterial3D] = []
var _directions: Array[Vector3] = []
var _elapsed_milliseconds: int = 0


func start(_owner_player: int) -> int:
	# Plain-English implementation:
	# 1. Make piece_count thin hexagonal pieces, each with its own
	#    see-through material and a direction spread evenly around the circle.
	# 2. Show the first frame and return the duration.
	for piece_index: int in range(piece_count):
		var angle: float = TAU * piece_index / max(piece_count, 1) + 0.21 * (piece_index % 2)
		var reach: float = spread * (0.7 + 0.3 * float(piece_index % 3) / 2.0)
		_directions.append(Vector3(cos(angle) * reach, 0.0, sin(angle) * reach))
		var hexagon: CylinderMesh = CylinderMesh.new()
		hexagon.top_radius = piece_size
		hexagon.bottom_radius = piece_size
		hexagon.height = piece_size * 0.25
		hexagon.radial_segments = 6
		var material: StandardMaterial3D = StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.albedo_color = colour
		var piece: MeshInstance3D = MeshInstance3D.new()
		piece.mesh = hexagon
		piece.material_override = material
		add_child(piece)
		_pieces.append(piece)
		_materials.append(material)
	advance(0)
	return duration_milliseconds


func advance(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Move the clock on and work out how far through the effect it is.
	# 2. Each piece travels along a low arc (outwards, or inwards when
	#    converging), spinning as it goes.
	# 3. In the last 40% the pieces fade out.
	_elapsed_milliseconds += elapsed_milliseconds
	var progress: float = clampf(float(_elapsed_milliseconds) / max(duration_milliseconds, 1), 0.0, 1.0)
	var travel: float = ease(progress, 0.5)
	if converges:
		travel = 1.0 - ease(progress, 2.0)
	var fade: float = clampf((progress - 0.6) / 0.4, 0.0, 1.0)
	for piece_index: int in range(_pieces.size()):
		var piece: MeshInstance3D = _pieces[piece_index]
		piece.position = _directions[piece_index] * travel + Vector3.UP * (rise * 4.0 * travel * (1.0 - travel) + 0.03)
		piece.rotation = Vector3(progress * 7.0 + piece_index, progress * 5.0, progress * 3.0)
		_materials[piece_index].albedo_color.a = colour.a * (1.0 - fade)
