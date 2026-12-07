class_name RibbonLayer
extends EffectLayer

## A ribbon along a path: a brush stroke painted by a moving brush head, a
## water ribbon flowing, a koi's bending body. Its head and tail travel along
## the path by their curves, so only the span between them shows; the strip is
## rebuilt from that span every time it is shown.

enum Path {
	## A quadratic Bézier from path_start through path_control to path_end.
	CURVE,
	## An arc about arc_centre, widening or narrowing from arc_radius to
	## arc_end_radius and rising by arc_rise (circles, spirals, helices).
	ARC,
}

@export var look: ShapeLook
@export var start_milliseconds: int = 0
@export var length_milliseconds: int = 650
@export var path: Path = Path.CURVE
@export var path_start: Vector3 = Vector3(-0.6, 0.03, 0.0)
@export var path_control: Vector3 = Vector3(0.0, 0.03, -0.3)
@export var path_end: Vector3 = Vector3(0.6, 0.03, 0.0)
@export var arc_centre: Vector3 = Vector3(0.0, 0.03, 0.0)
@export var arc_radius: float = 0.5
@export var arc_end_radius: float = 0.5
@export var arc_start_degrees: float = 0.0
@export var arc_sweep_degrees: float = 300.0
@export var arc_rise: float = 0.0
## The ribbon's full width in table units.
@export var width: float = 0.2
## Place along the shown span (0 tail, 1 head) -> width multiplier; none
## keeps 1.
@export var width_curve: Curve
## Life (0 to 1) -> how far along the path (0 to 1) the head has reached.
@export var head_curve: Curve
## Life -> how far along the path the tail has reached; none keeps 0.
@export var tail_curve: Curve
## Life -> erosion; none keeps 0.
@export var erosion_curve: Curve
## The ribbon lies on the table; otherwise it faces the camera.
@export var lies_flat: bool = true
## The tail fades in over this much of the shown span (0: no fade).
@export var tail_fade: float = 0.0
## A swimming bend: sideways waves of this amplitude, this many along the
## shown span, travelling this many times a second, strongest at the tail.
@export var wave_amplitude: float = 0.0
@export var waves_along: float = 1.0
@export var waves_per_second: float = 0.0
@export var segment_count: int = 48
## The brush head drawn at the ribbon's head while it is still travelling;
## none draws no head.
@export var brush_look: ShapeLook
@export var brush_size: float = 0.3
## The press where the brush first lands, a round pool of ink at the path's
## start, shown with the stroke; none draws no press.
@export var press_look: ShapeLook
@export var press_size: float = 0.4
@export var noise_seed: float = 0.0
## How hand-made each play is, 0 to 1: from the play's variation seed, the
## path sways into an arc or an S, the whole stroke turns and stretches a
## little, the pressure swells and thins along it, and it carries more or
## less ink (wetter or drier, with its own streaks and edge). 0 plays the
## same every time.
@export var variation: float = 0.0

var _sway: float = 0.0
var _sway_waves: int = 1
var _pressure: float = 0.0
var _pressure_waves: float = 1.0
var _pressure_phase: float = 0.0
var _turn: Basis = Basis.IDENTITY
var _stretch: float = 1.0
var _clock: EffectClock
var _mesh: ImmediateMesh
var _instance: MeshInstance3D
var _material: ShaderMaterial
var _brush: MeshInstance3D
var _brush_material: ShaderMaterial
var _press: MeshInstance3D
var _press_material: ShaderMaterial
var _facing: CameraFacing = CameraFacing.new()
var _facing_direction: Vector3 = CameraFacing.FALLBACK_DIRECTION


func begin(palette: EffectPalette, variation_seed: int) -> void:
	# Plain-English implementation:
	# 1. Draw this play's hand-made differences from a generator seeded with
	#    the variation seed and the noise seed (none at variation 0).
	# 2. Make an empty ImmediateMesh drawn with the look's material, its ink
	#    load (streaks) and edge roughness varied, its noise shifted.
	# 3. With a brush look, make the brush head's quad too; with a press
	#    look, the press's quad, lying at the path's start.
	# 4. Remember which way the camera is.
	_clock = EffectClock.new(start_milliseconds, length_milliseconds)
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = hash([variation_seed, noise_seed])
	_sway = generator.randf_range(-0.2, 0.2) * variation
	_sway_waves = generator.randi_range(1, 2)
	_pressure = generator.randf_range(0.12, 0.3) * variation
	_pressure_waves = generator.randf_range(0.8, 2.6)
	_pressure_phase = generator.randf_range(0.0, TAU)
	_turn = Basis(Vector3.UP, deg_to_rad(generator.randf_range(-16.0, 16.0) * variation))
	_stretch = 1.0 + generator.randf_range(-0.15, 0.15) * variation
	var ink_load: float = 1.0 + generator.randf_range(-0.5, 0.35) * variation
	var roughness: float = 1.0 + generator.randf_range(-0.35, 0.5) * variation
	_mesh = ImmediateMesh.new()
	_material = look.make_material(palette, noise_seed + generator.randf_range(0.0, 90.0) * variation)
	_material.set_shader_parameter("streak_amount", clampf(look.streak_amount * ink_load, 0.0, 1.0))
	_material.set_shader_parameter("ragged_amount", look.ragged_amount * roughness)
	_instance = MeshInstance3D.new()
	_instance.mesh = _mesh
	_instance.material_override = _material
	_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_instance)
	if brush_look != null:
		var quad: QuadMesh = QuadMesh.new()
		quad.size = Vector2.ONE
		_brush_material = brush_look.make_material(palette, noise_seed + 3.0)
		_brush = MeshInstance3D.new()
		_brush.mesh = quad
		_brush.material_override = _brush_material
		_brush.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_brush.visible = false
		add_child(_brush)
	if press_look != null:
		var press_quad: QuadMesh = QuadMesh.new()
		press_quad.size = Vector2.ONE
		_press_material = press_look.make_material(palette, noise_seed + 5.0)
		_press = MeshInstance3D.new()
		_press.mesh = press_quad
		_press.material_override = _press_material
		_press.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_press.visible = false
		add_child(_press)
	_facing_direction = _facing.direction_from(self)


## The span of the path shown at that time: x the tail, y the head (0 to 1
## along the path); nothing shows before the start or after the end.
func revealed_span_at(elapsed_milliseconds: int) -> Vector2:
	# Plain-English implementation:
	# 1. Nothing (0, 0) outside the layer's time.
	# 2. Otherwise the head and tail curves at the life (the tail never past
	#    the head).
	if not _clock_made().is_showing_at(elapsed_milliseconds):
		return Vector2.ZERO
	var life: float = _clock_made().life_at(elapsed_milliseconds)
	var head: float = clampf(1.0 if head_curve == null else head_curve.sample(life), 0.0, 1.0)
	var tail: float = clampf(0.0 if tail_curve == null else tail_curve.sample(life), 0.0, head)
	return Vector2(tail, head)


## The point `fraction` (0 to 1) of the way along the path, with this
## play's sway, turn and stretch.
func path_point(fraction: float) -> Vector3:
	# Plain-English implementation:
	# 1. The sway at the fraction: one bulge (an arc) or two (an S), zero at
	#    both ends.
	# 2. CURVE: the quadratic Bézier at the fraction, pushed sideways across
	#    its chord by the sway.
	# 3. ARC: the angle, radius (widened by the sway) and rise at the
	#    fraction, about the centre.
	# 4. Stretch and turn the point about the effect's middle.
	var sway: float = _sway * sin(PI * fraction * _sway_waves)
	var point: Vector3
	if path == Path.CURVE:
		var remaining: float = 1.0 - fraction
		point = path_start * remaining * remaining + path_control * 2.0 * remaining * fraction + path_end * fraction * fraction
		var chord: Vector3 = path_end - path_start
		var across: Vector3 = Vector3(-chord.z, 0.0, chord.x).normalized() if Vector2(chord.x, chord.z).length() > 0.001 else Vector3.RIGHT
		point += across * sway * chord.length()
	else:
		var angle: float = deg_to_rad(arc_start_degrees + arc_sweep_degrees * fraction)
		var radius: float = lerpf(arc_radius, arc_end_radius, fraction) * (1.0 + sway)
		point = arc_centre + Vector3(cos(angle) * radius, arc_rise * fraction, -sin(angle) * radius)
	var level: float = point.y
	point = _turn * Vector3(point.x * _stretch, 0.0, point.z * _stretch)
	point.y = level
	return point


func show_at(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Find the shown span; with none, clear the mesh and hide the brush.
	# 2. Walk segment_count + 1 points from tail to head; at each, find the
	#    path's direction, the sideways direction (across it on the table, or
	#    across it facing the camera), the swimming bend and the width (with
	#    this play's pressure).
	# 3. Build a triangle strip of those edges: U the place along the path,
	#    V across; the vertex colour's alpha fades the tail in.
	# 4. Set the erosion and hand-drawn frame.
	# 5. Show the brush head at the head while it is still travelling: a
	#    round, blunt bristle tip, a little wider than long.
	# 6. Show the press at the start while the stroke shows from its start,
	#    eroding with it.
	_mesh.clear_surfaces()
	var span: Vector2 = revealed_span_at(elapsed_milliseconds)
	var life: float = _clock.life_at(elapsed_milliseconds)
	var seconds: float = maxf(elapsed_milliseconds - start_milliseconds, 0) / 1000.0
	if span.y - span.x > 0.0005:
		_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for step: int in range(segment_count + 1):
			var along_span: float = float(step) / segment_count
			var fraction: float = lerpf(span.x, span.y, along_span)
			var centre: Vector3 = path_point(fraction)
			var direction: Vector3 = (path_point(minf(fraction + 0.01, 1.0)) - path_point(maxf(fraction - 0.01, 0.0))).normalized()
			var across_axis: Vector3 = Vector3.UP if lies_flat else _facing_direction
			var side: Vector3 = direction.cross(across_axis)
			side = Vector3.RIGHT if side.length() < 0.0001 else side.normalized()
			var bend: float = wave_amplitude * (1.0 - along_span) * sin(TAU * (waves_along * along_span - waves_per_second * seconds))
			centre += side * bend
			var pressure: float = 1.0 + _pressure * sin(TAU * _pressure_waves * fraction + _pressure_phase)
			var half_width: float = 0.5 * width * pressure * (1.0 if width_curve == null else width_curve.sample(along_span))
			var alpha: float = 1.0 if tail_fade <= 0.0 else clampf(along_span / tail_fade, 0.0, 1.0)
			_mesh.surface_set_color(Color(1.0, 1.0, 1.0, alpha))
			_mesh.surface_set_uv(Vector2(fraction, 0.0))
			_mesh.surface_add_vertex(centre + side * half_width)
			_mesh.surface_set_color(Color(1.0, 1.0, 1.0, alpha))
			_mesh.surface_set_uv(Vector2(fraction, 1.0))
			_mesh.surface_add_vertex(centre - side * half_width)
		_mesh.surface_end()
	_material.set_shader_parameter("erosion", 0.0 if erosion_curve == null else erosion_curve.sample(life))
	_material.set_shader_parameter("boil_frame", float(_clock.boil_frame_at(maxi(elapsed_milliseconds, 0))))
	_material.set_shader_parameter("flow_offset", look.flow_offset_at(elapsed_milliseconds))
	if _brush != null:
		var travelling: bool = span.y > 0.0 and span.y < 0.999 and _clock.is_showing_at(elapsed_milliseconds)
		_brush.visible = travelling
		if travelling:
			var head_point: Vector3 = path_point(span.y)
			var heading: Vector3 = (path_point(minf(span.y + 0.01, 1.0)) - path_point(maxf(span.y - 0.01, 0.0))).normalized()
			var brush_basis: Basis = _facing.basis_facing(Vector3.UP, heading) if lies_flat else _facing.basis_facing(_facing_direction, heading)
			_brush.transform = Transform3D(brush_basis * Basis.from_scale(Vector3(brush_size * 1.15, brush_size, 1.0)), head_point + Vector3.UP * 0.005)
			_brush_material.set_shader_parameter("boil_frame", float(_clock.boil_frame_at(elapsed_milliseconds)))
	if _press != null:
		var pressing: bool = span.y > 0.0 and span.x <= 0.0 and _clock.is_showing_at(elapsed_milliseconds)
		_press.visible = pressing
		if pressing:
			var start_point: Vector3 = path_point(0.0)
			var press_basis: Basis = _facing.basis_facing(Vector3.UP, Vector3.FORWARD) if lies_flat else _facing.basis_facing(_facing_direction, Vector3.UP)
			var swelling: float = minf(span.y / 0.08, 1.0)
			_press.transform = Transform3D(press_basis * Basis.from_scale(Vector3.ONE * press_size * (0.6 + 0.4 * swelling)), start_point + Vector3.UP * 0.004)
			_press_material.set_shader_parameter("erosion", 0.0 if erosion_curve == null else erosion_curve.sample(life))
			_press_material.set_shader_parameter("boil_frame", float(_clock.boil_frame_at(elapsed_milliseconds)))


func end_milliseconds() -> int:
	# Plain-English implementation:
	# 1. Its start plus its length.
	return start_milliseconds + length_milliseconds


func _clock_made() -> EffectClock:
	# Plain-English implementation:
	# 1. The layer's clock, made on first use so the span can be asked before
	#    begin() (tests do).
	if _clock == null:
		_clock = EffectClock.new(start_milliseconds, length_milliseconds)
	return _clock
