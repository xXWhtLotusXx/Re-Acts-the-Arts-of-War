class_name ShapeLayer
extends EffectLayer

## One stylised shape: a flash, a core, a ring, a seal stamp, a mark left on
## the table. It grows along its scale curve, erodes along its erosion curve,
## and either lies on the table or stands up facing the camera.

@export var look: ShapeLook
@export var start_milliseconds: int = 0
@export var length_milliseconds: int = 650
## Its full width and height in table units (a zone is 1 wide).
@export var size: Vector2 = Vector2.ONE
## Lies flat on the table; otherwise stands up, facing the camera.
@export var lies_flat: bool = true
## Height of its middle above the table.
@export var height: float = 0.03
## Life (0 to 1) -> size multiplier; none keeps 1.
@export var scale_curve: Curve
## Life -> erosion (0 whole, 1 gone); none keeps 0.
@export var erosion_curve: Curve
## Life -> opacity; none keeps 1.
@export var opacity_curve: Curve
## Turns this far about its facing axis over its life.
@export var turn_degrees: float = 0.0
## Its starting turn about its facing axis.
@export var start_turn_degrees: float = 0.0
@export var noise_seed: float = 0.0

var _clock: EffectClock
var _mesh: MeshInstance3D
var _material: ShaderMaterial
var _base_basis: Basis


func begin(palette: EffectPalette, variation_seed: int) -> void:
	# Plain-English implementation:
	# 1. Make a unit quad with the look's material, hidden; its ragged edge
	#    follows a noise seed shifted by the play's variation seed.
	# 2. Work out its resting basis: flat on the table, or facing the camera.
	_clock = EffectClock.new(start_milliseconds, length_milliseconds)
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2.ONE
	_material = look.make_material(palette, noise_seed + float(posmod(variation_seed, 1000)) * 0.37)
	_mesh = MeshInstance3D.new()
	_mesh.mesh = quad
	_mesh.material_override = _material
	_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mesh.visible = false
	add_child(_mesh)
	var facing: CameraFacing = CameraFacing.new()
	_base_basis = Basis(Vector3.RIGHT, -PI * 0.5) if lies_flat else facing.basis_facing(facing.direction_from(self), Vector3.UP)


func show_at(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Hide it outside its time.
	# 2. Otherwise size it by the scale curve, turn it, and set its erosion,
	#    opacity and hand-drawn frame for its life.
	_mesh.visible = _clock.is_showing_at(elapsed_milliseconds)
	if not _mesh.visible:
		return
	var life: float = _clock.life_at(elapsed_milliseconds)
	var growth: float = maxf(_sample(scale_curve, life, 1.0), 0.001)
	var turn: float = deg_to_rad(start_turn_degrees + turn_degrees * life)
	var turned: Basis = _base_basis * Basis(Vector3.BACK, turn)
	_mesh.transform = Transform3D(turned * Basis.from_scale(Vector3(size.x * growth, size.y * growth, 1.0)), Vector3(0.0, height, 0.0))
	_material.set_shader_parameter("erosion", _sample(erosion_curve, life, 0.0))
	_material.set_shader_parameter("opacity", _sample(opacity_curve, life, 1.0))
	_material.set_shader_parameter("boil_frame", float(_clock.boil_frame_at(elapsed_milliseconds)))
	_material.set_shader_parameter("flow_offset", look.flow_offset_at(elapsed_milliseconds))


func end_milliseconds() -> int:
	# Plain-English implementation:
	# 1. Its start plus its length.
	return start_milliseconds + length_milliseconds


func _sample(curve: Curve, life: float, fallback: float) -> float:
	# Plain-English implementation:
	# 1. The curve's value at the life, or the fallback without a curve.
	return fallback if curve == null else curve.sample(life)
