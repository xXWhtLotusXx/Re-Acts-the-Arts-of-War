class_name KoiLayer
extends EffectLayer

## A koi swimming across the table, seen from above: its body is a strip bent
## along its swim path every time it is shown, a travelling S-wave running
## down it and growing towards the long forked tail fin, with two long
## pectoral fins fluttering near the head. It darts, then glides (its head
## curve), its wave quickening while it darts.

const SHADER: Shader = preload("res://table/effects/shaders/koi.gdshader")
const BODY_SEGMENTS: int = 36
const FIN_SEGMENTS: int = 6
## Samples of the path kept for measuring distance along it.
const PATH_SAMPLES: int = 64

@export var start_milliseconds: int = 0
@export var length_milliseconds: int = 700
## The swim path: a quadratic Bézier on the table, lifted by `lift` at its
## middle (a koi rising towards the surface and sinking again).
@export var path_start: Vector3 = Vector3(-1.0, 0.0, 0.4)
@export var path_control: Vector3 = Vector3(0.0, 0.0, -0.8)
@export var path_end: Vector3 = Vector3(1.0, 0.0, 0.3)
@export var height: float = 0.12
@export var lift: float = 0.15
## Nose to tail-fin tip, and the body's widest, in table units.
@export var body_length: float = 0.95
@export var body_width: float = 0.3
@export var pectoral_length: float = 0.3
@export var colour_role: EffectPalette.Role = EffectPalette.Role.FIRST_ACCENT
@export var spot_role: EffectPalette.Role = EffectPalette.Role.IVORY
@export var bead_role: EffectPalette.Role = EffectPalette.Role.BODY
## Life (0 to 1) -> how far along the path (0 to 1) the nose is; a koi enters
## from behind the path's start.
@export var head_curve: Curve
@export var erosion_curve: Curve
@export var opacity_curve: Curve
## The swimming wave: its sideways reach at the tail, how many waves lie
## along the body, and how many pass down it a second.
@export var wave_amplitude: float = 0.09
@export var waves_along: float = 1.1
@export var waves_per_second: float = 2.2
@export var noise_seed: float = 0.0

var _clock: EffectClock
var _mesh: ImmediateMesh
var _material: ShaderMaterial
## Distance along the path at each sample, for finding a point by distance.
var _distances: PackedFloat32Array = PackedFloat32Array()
var _path_length: float = 0.0


func begin(palette: EffectPalette, variation_seed: int) -> void:
	# Plain-English implementation:
	# 1. Measure the path by sampling it.
	# 2. Make an empty ImmediateMesh drawn with the koi shader in the koi's
	#    colours: its own colour, a pale belly, a foam rim, its markings and
	#    the glowing beads; its markings follow the noise seed and the play.
	_clock = EffectClock.new(start_milliseconds, length_milliseconds)
	_distances.clear()
	_path_length = 0.0
	var previous: Vector3 = _bezier(0.0)
	for sample: int in range(PATH_SAMPLES + 1):
		var point: Vector3 = _bezier(float(sample) / PATH_SAMPLES)
		_path_length += point.distance_to(previous)
		_distances.append(_path_length)
		previous = point
	_mesh = ImmediateMesh.new()
	_material = ShaderMaterial.new()
	_material.shader = SHADER
	_material.set_shader_parameter("koi_colour", palette.colour(colour_role))
	_material.set_shader_parameter("belly_colour", palette.light)
	_material.set_shader_parameter("rim_colour", palette.light)
	_material.set_shader_parameter("spot_colour", palette.colour(spot_role))
	_material.set_shader_parameter("bead_colour", palette.colour(bead_role))
	_material.set_shader_parameter("noise_seed", noise_seed + float(posmod(variation_seed, 1000)) * 0.13)
	var instance: MeshInstance3D = MeshInstance3D.new()
	instance.mesh = _mesh
	instance.material_override = _material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)


## Where the nose is at that time: the distance along the path (negative
## while still entering from behind its start).
func nose_distance_at(elapsed_milliseconds: int) -> float:
	# Plain-English implementation:
	# 1. The head curve at the life, as a share of the path's length; the
	#    koi starts a body length behind the start.
	var life: float = _clock.life_at(elapsed_milliseconds)
	var share: float = life if head_curve == null else head_curve.sample(life)
	return lerpf(-body_length * 0.5, _path_length, share)


func show_at(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Clear the mesh; nothing shows outside the layer's time.
	# 2. Find the nose and how fast it is going now (a dart quickens the
	#    swimming wave and widens it).
	# 3. Walk the body from the tail fin's tip to the nose: each point lies
	#    on the path a share of the body length behind the nose, pushed
	#    sideways by the wave (growing towards the tail); its width follows
	#    the koi's outline (a flaring forked fin, a narrow root, a full body,
	#    a rounded head). Build the strip.
	# 4. Add the two pectoral fins near the head, swept back and fluttering.
	# 5. Set the erosion, opacity, hand-drawn frame and the fins' flow.
	_mesh.clear_surfaces()
	if not _clock.is_showing_at(elapsed_milliseconds):
		return
	var seconds: float = (elapsed_milliseconds - start_milliseconds) / 1000.0
	var nose: float = nose_distance_at(elapsed_milliseconds)
	var speed: float = absf(nose_distance_at(elapsed_milliseconds + 16) - nose) / 0.016
	var urgency: float = clampf(speed / 4.0, 0.0, 1.0)
	var phase: float = TAU * waves_per_second * seconds * (1.0 + urgency)
	var spine: Array[Vector3] = []
	var sides: Array[Vector3] = []
	for step: int in range(BODY_SEGMENTS + 1):
		var along: float = float(step) / BODY_SEGMENTS
		var distance: float = nose - (1.0 - along) * body_length
		var direction: Vector3 = _direction_at(distance)
		var side: Vector3 = direction.cross(Vector3.UP).normalized()
		var reach: float = wave_amplitude * (0.7 + 0.6 * urgency) * pow(1.0 - along, 1.5)
		var bend: float = reach * sin(TAU * waves_along * (1.0 - along) - phase)
		spine.append(_point_at(distance) + side * bend)
		sides.append(side)
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for step: int in range(BODY_SEGMENTS + 1):
		var along: float = float(step) / BODY_SEGMENTS
		var half_width: float = 0.5 * body_width * _outline_width(along, seconds)
		_add_pair(spine[step], sides[step] * half_width, along, 1.0)
	_mesh.surface_end()
	var root_index: int = int(BODY_SEGMENTS * 0.74)
	var root: Vector3 = spine[root_index]
	var forward: Vector3 = (spine[mini(root_index + 1, BODY_SEGMENTS)] - spine[root_index - 1]).normalized()
	for side_sign: float in [-1.0, 1.0]:
		var flutter: float = 0.35 * sin(seconds * 9.0 + side_sign * 1.3)
		var sweep: Vector3 = (sides[root_index] * side_sign * (0.85 + flutter) - forward * 0.75).normalized()
		_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for step: int in range(FIN_SEGMENTS + 1):
			var along_fin: float = float(step) / FIN_SEGMENTS
			var curl: Vector3 = -forward * 0.25 * along_fin * along_fin * pectoral_length
			var centre: Vector3 = root + sides[root_index] * side_sign * body_width * 0.3 + sweep * pectoral_length * along_fin + curl
			var fin_width: float = body_width * 0.42 * sin(PI * clampf(along_fin * 0.85 + 0.15, 0.0, 1.0))
			_add_pair(centre + Vector3.UP * 0.002, forward * fin_width * 0.5, along_fin, 0.0)
		_mesh.surface_end()
	var life: float = _clock.life_at(elapsed_milliseconds)
	_material.set_shader_parameter("erosion", 0.0 if erosion_curve == null else erosion_curve.sample(life))
	_material.set_shader_parameter("opacity", 1.0 if opacity_curve == null else opacity_curve.sample(life))
	_material.set_shader_parameter("boil_frame", float(_clock.boil_frame_at(elapsed_milliseconds)))
	_material.set_shader_parameter("flow_offset", seconds * 3.0)


func end_milliseconds() -> int:
	# Plain-English implementation:
	# 1. Its start plus its length.
	return start_milliseconds + length_milliseconds


func _add_pair(centre: Vector3, half_across: Vector3, along: float, is_body: float) -> void:
	# Plain-English implementation:
	# 1. Add the strip's two vertices either side of the centre: U along, V
	#    across, the vertex colour's red marking body or fin.
	_mesh.surface_set_color(Color(is_body, 0.0, 0.0, 1.0))
	_mesh.surface_set_uv(Vector2(along, 0.0))
	_mesh.surface_add_vertex(centre + half_across)
	_mesh.surface_set_color(Color(is_body, 0.0, 0.0, 1.0))
	_mesh.surface_set_uv(Vector2(along, 1.0))
	_mesh.surface_add_vertex(centre - half_across)


func _outline_width(along: float, seconds: float) -> float:
	# Plain-English implementation:
	# 1. The tail fin flares wide at its tip, fluttering, and narrows to the
	#    tail's root at 30% of the body.
	# 2. The body swells to its widest at 62% and rounds off into the head.
	if along < 0.3:
		var flutter: float = 1.0 + 0.15 * sin(seconds * 11.0 + along * 8.0)
		return lerpf(1.5 * flutter, 0.2, smoothstep(0.0, 0.3, along))
	if along < 0.62:
		return lerpf(0.2, 1.0, smoothstep(0.3, 0.62, along))
	var head: float = (along - 0.62) / 0.38
	return sqrt(maxf(1.0 - head * head * head, 0.0)) * lerpf(1.0, 0.75, head)


func _bezier(fraction: float) -> Vector3:
	# Plain-English implementation:
	# 1. The quadratic Bézier at the fraction, at the swim height plus the
	#    lift (most at the middle).
	var remaining: float = 1.0 - fraction
	var point: Vector3 = path_start * remaining * remaining + path_control * 2.0 * remaining * fraction + path_end * fraction * fraction
	point.y = height + lift * sin(PI * fraction)
	return point


func _point_at(distance: float) -> Vector3:
	# Plain-English implementation:
	# 1. Before the start, straight back along the start's direction; past
	#    the end, straight on along the end's direction.
	# 2. Otherwise find the samples either side of the distance and blend
	#    between their points.
	if distance <= 0.0:
		return _bezier(0.0) + _direction_at(0.0) * distance
	if distance >= _path_length:
		return _bezier(1.0) + _direction_at(_path_length) * (distance - _path_length)
	var index: int = _distances.bsearch(distance)
	var before: float = _distances[index - 1]
	var share: float = (distance - before) / maxf(_distances[index] - before, 0.0001)
	return _bezier((index - 1 + share) / PATH_SAMPLES)


func _direction_at(distance: float) -> Vector3:
	# Plain-English implementation:
	# 1. The path's flat direction at the distance (clamped onto the path),
	#    from points a little either side.
	var fraction: float = clampf(distance / maxf(_path_length, 0.0001), 0.0, 1.0)
	var ahead: Vector3 = _bezier(minf(fraction + 0.01, 1.0)) - _bezier(maxf(fraction - 0.01, 0.0))
	ahead.y = 0.0
	return ahead.normalized() if ahead.length() > 0.0001 else Vector3.RIGHT
