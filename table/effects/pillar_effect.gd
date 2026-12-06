class_name PillarEffect
extends PlayedVisualEffect

## A column of light rising from a point (or sinking into it), with a ring at
## its foot: a Summon appearing, a Masterpiece completing, an Artist
## Ascending or Descending.

@export var colour: Color = Color(1.0, 0.85, 0.35, 0.7)
@export var height: float = 2.0
@export var radius: float = 0.4
## The column sinks from full height into the table instead of rising.
@export var sinks: bool = false
@export var duration_milliseconds: int = 1200

var _column: MeshInstance3D
var _ring: MeshInstance3D
var _column_material: StandardMaterial3D
var _ring_material: StandardMaterial3D
var _elapsed_milliseconds: int = 0


func start(_owner_player: int) -> int:
	# Plain-English implementation:
	# 1. Make an open-ended see-through column and a flat ring at its foot.
	# 2. Show the first frame and return the duration.
	var cylinder: CylinderMesh = CylinderMesh.new()
	cylinder.top_radius = radius * 0.7
	cylinder.bottom_radius = radius
	cylinder.height = 1.0
	cylinder.cap_top = false
	cylinder.cap_bottom = false
	_column_material = _glow_material()
	_column = MeshInstance3D.new()
	_column.mesh = cylinder
	_column.material_override = _column_material
	add_child(_column)
	var torus: TorusMesh = TorusMesh.new()
	torus.inner_radius = radius * 0.9
	torus.outer_radius = radius * 1.15
	_ring_material = _glow_material()
	_ring = MeshInstance3D.new()
	_ring.mesh = torus
	_ring.material_override = _ring_material
	_ring.position.y = 0.03
	add_child(_ring)
	advance(0)
	return duration_milliseconds


func advance(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Move the clock on and work out how far through the effect it is.
	# 2. The column's height grows to full over the first half (or shrinks from
	#    full, when sinking), standing on the table; the ring widens.
	# 3. Both fade over the last 40%.
	_elapsed_milliseconds += elapsed_milliseconds
	var progress: float = clampf(float(_elapsed_milliseconds) / max(duration_milliseconds, 1), 0.0, 1.0)
	var growth: float = ease(clampf(progress / 0.5, 0.0, 1.0), 0.4)
	if sinks:
		growth = 1.0 - growth
	var column_height: float = max(height * growth, 0.001)
	_column.scale = Vector3(1.0, column_height, 1.0)
	_column.position.y = column_height * 0.5
	var ring_scale: float = 0.6 + 0.8 * progress
	_ring.scale = Vector3(ring_scale, 1.0, ring_scale)
	var fade: float = clampf((progress - 0.6) / 0.4, 0.0, 1.0)
	_column_material.albedo_color.a = colour.a * (1.0 - fade)
	_ring_material.albedo_color.a = colour.a * (1.0 - fade)


func _glow_material() -> StandardMaterial3D:
	# Plain-English implementation:
	# 1. Return an unshaded, see-through, double-sided material of the colour.
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.albedo_color = colour
	return material
