class_name InkSplashEffect
extends PlayedVisualEffect

## Drops of ink thrown up and out from a point, landing as flat splats that
## then fade: the Calligrapher's ink, a hit, a burst.

@export var colour: Color = Color(0.05, 0.03, 0.08)
@export var drop_count: int = 10
## How far the drops land from the centre, in zones.
@export var spread: float = 1.0
@export var throw_height: float = 0.8
@export var drop_size: float = 0.16
@export var duration_milliseconds: int = 900

var _drops: Array[MeshInstance3D] = []
var _materials: Array[StandardMaterial3D] = []
var _directions: Array[Vector3] = []
var _elapsed_milliseconds: int = 0


func start(_owner_player: int) -> int:
	# Plain-English implementation:
	# 1. Make drop_count small spheres at the centre, each with its own
	#    see-through material and a direction spread evenly around the circle
	#    (every other one landing a little nearer, so the splash isn't a ring).
	# 2. Show the first frame and return the duration.
	for drop_index: int in range(drop_count):
		var angle: float = TAU * drop_index / max(drop_count, 1) + 0.37 * (drop_index % 3)
		var reach: float = spread * (1.0 if drop_index % 2 == 0 else 0.62)
		_directions.append(Vector3(cos(angle) * reach, 0.0, sin(angle) * reach))
		var material: StandardMaterial3D = _see_through_material(colour)
		var sphere: SphereMesh = SphereMesh.new()
		sphere.radius = drop_size
		sphere.height = drop_size * 2.0
		var drop: MeshInstance3D = MeshInstance3D.new()
		drop.mesh = sphere
		drop.material_override = material
		add_child(drop)
		_drops.append(drop)
		_materials.append(material)
	advance(0)
	return duration_milliseconds


func advance(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Move the clock on and work out how far through the effect it is.
	# 2. For the first 45%, each drop flies along an arc to its landing point;
	#    then it lies there, flattening into a splat.
	# 3. In the last 35%, every drop fades out.
	_elapsed_milliseconds += elapsed_milliseconds
	var progress: float = clampf(float(_elapsed_milliseconds) / max(duration_milliseconds, 1), 0.0, 1.0)
	var flight: float = clampf(progress / 0.45, 0.0, 1.0)
	var fade: float = clampf((progress - 0.65) / 0.35, 0.0, 1.0)
	for drop_index: int in range(_drops.size()):
		var drop: MeshInstance3D = _drops[drop_index]
		drop.position = _directions[drop_index] * flight + Vector3.UP * (throw_height * 4.0 * flight * (1.0 - flight) + 0.02)
		var flatten: float = clampf((progress - 0.4) / 0.15, 0.0, 1.0)
		drop.scale = Vector3(1.0 + flatten * 0.8, 1.0 - flatten * 0.85, 1.0 + flatten * 0.8)
		_materials[drop_index].albedo_color.a = colour.a * (1.0 - fade)


func _see_through_material(material_colour: Color) -> StandardMaterial3D:
	# Plain-English implementation:
	# 1. Return an unshaded material of the colour that can fade.
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = material_colour
	return material
