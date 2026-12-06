class_name RippleEffect
extends PlayedVisualEffect

## Rings spreading out from a point and fading, one after another: water for
## the Dancer, a soft pulse for a rest, dust for a hit on an empty zone.

@export var colour: Color = Color(0.3, 0.85, 1.0, 0.9)
@export var ring_count: int = 3
@export var largest_radius: float = 1.2
@export var ring_thickness: float = 0.06
@export var duration_milliseconds: int = 1100

var _rings: Array[MeshInstance3D] = []
var _materials: Array[StandardMaterial3D] = []
var _elapsed_milliseconds: int = 0


func start(_owner_player: int) -> int:
	# Plain-English implementation:
	# 1. Make ring_count flat rings lying just above the table, each with its
	#    own see-through material.
	# 2. Show the first frame and return the duration.
	for ring_index: int in range(ring_count):
		var torus: TorusMesh = TorusMesh.new()
		torus.inner_radius = 1.0 - ring_thickness
		torus.outer_radius = 1.0
		torus.rings = 48
		var material: StandardMaterial3D = StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.albedo_color = colour
		var ring: MeshInstance3D = MeshInstance3D.new()
		ring.mesh = torus
		ring.material_override = material
		ring.position.y = 0.03
		add_child(ring)
		_rings.append(ring)
		_materials.append(material)
	advance(0)
	return duration_milliseconds


func advance(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Move the clock on and work out how far through the effect it is.
	# 2. Each ring starts a little after the one before, grows from nothing to
	#    the largest radius, and fades as it grows.
	_elapsed_milliseconds += elapsed_milliseconds
	var progress: float = clampf(float(_elapsed_milliseconds) / max(duration_milliseconds, 1), 0.0, 1.0)
	for ring_index: int in range(_rings.size()):
		var delay: float = 0.45 * ring_index / max(_rings.size(), 1)
		var ring_progress: float = clampf((progress - delay) / (1.0 - delay), 0.0, 1.0)
		var radius: float = max(largest_radius * ease(ring_progress, 0.5), 0.001)
		_rings[ring_index].scale = Vector3(radius, 1.0, radius)
		_rings[ring_index].visible = ring_progress > 0.0
		_materials[ring_index].albedo_color.a = colour.a * (1.0 - ring_progress)
