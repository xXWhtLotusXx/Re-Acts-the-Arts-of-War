class_name FlashBurstEffect
extends PlayedVisualEffect

## A bright flash that swells and fades, with a shock ring racing out along
## the table: damage landing on an Artist.

@export var colour: Color = Color(1.0, 0.25, 0.2, 0.85)
@export var flash_radius: float = 0.55
@export var ring_radius: float = 1.3
@export var duration_milliseconds: int = 650

var _flash: MeshInstance3D
var _ring: MeshInstance3D
var _flash_material: StandardMaterial3D
var _ring_material: StandardMaterial3D
var _elapsed_milliseconds: int = 0


func start(_owner_player: int) -> int:
	# Plain-English implementation:
	# 1. Make a glowing sphere at standee height and a flat ring on the table.
	# 2. Show the first frame and return the duration.
	var sphere: SphereMesh = SphereMesh.new()
	sphere.radius = 1.0
	sphere.height = 2.0
	_flash_material = _glow_material()
	_flash = MeshInstance3D.new()
	_flash.mesh = sphere
	_flash.material_override = _flash_material
	_flash.position.y = 0.5
	add_child(_flash)
	var torus: TorusMesh = TorusMesh.new()
	torus.inner_radius = 0.92
	torus.outer_radius = 1.0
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
	# 2. The flash swells fast to its radius and fades; the ring races out to
	#    its radius and fades.
	_elapsed_milliseconds += elapsed_milliseconds
	var progress: float = clampf(float(_elapsed_milliseconds) / max(duration_milliseconds, 1), 0.0, 1.0)
	var swell: float = max(flash_radius * ease(clampf(progress / 0.3, 0.0, 1.0), 0.3), 0.001)
	_flash.scale = Vector3.ONE * swell
	_flash_material.albedo_color.a = colour.a * (1.0 - progress)
	var spread: float = max(ring_radius * ease(progress, 0.4), 0.001)
	_ring.scale = Vector3(spread, 1.0, spread)
	_ring_material.albedo_color.a = colour.a * (1.0 - progress)


func _glow_material() -> StandardMaterial3D:
	# Plain-English implementation:
	# 1. Return an unshaded, see-through material of the colour.
	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = colour
	return material
