class_name SwarmLayer
extends EffectLayer

## A seeded swarm of small shapes (ink drops, scales, sparks, foam) drawn as
## one MultiMesh. Every piece is made once from a random number generator
## seeded per layer, and its place at any moment is a closed-form function of
## its age (SwarmPiece), so the swarm is exactly the same on every run, in
## tests and in recordings alike.

enum Motion {
	## Thrown out from the middle, then pulled down by gravity.
	BURST,
	## Starts around the middle and is pulled in, arriving as its life ends.
	GATHER,
}

@export var look: ShapeLook
@export var start_milliseconds: int = 0
## Pieces are born one after another over this long after the start.
@export var stagger_milliseconds: int = 0
@export var piece_life_milliseconds: int = 500
@export var piece_count: int = 12
@export var random_seed: int = 1
@export var motion: Motion = Motion.BURST
## Pieces start this far out from the middle (a BURST's spread at birth, a
## GATHER's starting ring).
@export var start_radius: float = 0.05
@export var start_height_minimum: float = 0.1
@export var start_height_maximum: float = 0.2
## A BURST throws each piece at a heading around the middle, within the spread
## either side of `heading_degrees`, tilted up between the elevations.
@export var heading_degrees: float = 0.0
@export var spread_degrees: float = 360.0
@export var elevation_minimum_degrees: float = 20.0
@export var elevation_maximum_degrees: float = 60.0
@export var speed_minimum: float = 1.5
@export var speed_maximum: float = 3.0
## Pulls pieces down (negative values float them up).
@export var gravity: float = 9.0
## Turns every piece's position about the middle this fast (a whirl).
@export var swirl_degrees_per_second: float = 0.0
@export var size_minimum: float = 0.08
@export var size_maximum: float = 0.14
## Piece life (0 to 1) -> size multiplier; none keeps 1.
@export var size_curve: Curve
## Piece life -> erosion; none keeps 0.
@export var erosion_curve: Curve
## Lengthens a piece along its motion by this much per unit of speed (a spark
## streak).
@export var stretch_per_speed: float = 0.0
## Points each piece along its motion (a drop's tail behind it); otherwise
## each spins at its own angle.
@export var follows_motion: bool = true
## A piece reaching the table splats flat there for the rest of its life,
## drawn as a splat with satellite droplets.
@export var splats_on_landing: bool = false
## Each piece takes one of these colours, picked by the seeded generator.
@export var colour_roles: Array[EffectPalette.Role] = [EffectPalette.Role.BODY]

var _clock: EffectClock
var _pieces: Array[SwarmPiece] = []
var _multimesh: MultiMesh
var _instance: MultiMeshInstance3D
var _material: ShaderMaterial
var _facing_direction: Vector3 = CameraFacing.FALLBACK_DIRECTION
var _facing: CameraFacing = CameraFacing.new()


func begin(palette: EffectPalette, variation_seed: int) -> void:
	# Plain-English implementation:
	# 1. Make the pieces from a generator seeded with random_seed and the
	#    play's variation seed, so each play throws different pieces.
	# 2. Make one MultiMesh of unit quads with per-piece colours and data,
	#    drawn with the look's material, every piece hidden.
	# 3. Remember which way the camera is, so pieces face it.
	_clock = EffectClock.new(start_milliseconds, end_milliseconds() - start_milliseconds)
	_pieces = make_pieces(palette, variation_seed)
	var quad: QuadMesh = QuadMesh.new()
	quad.size = Vector2.ONE
	_multimesh = MultiMesh.new()
	_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_multimesh.use_colors = true
	_multimesh.use_custom_data = true
	_multimesh.mesh = quad
	_multimesh.instance_count = _pieces.size()
	_material = look.make_material(palette, float(random_seed % 97))
	_material.set_shader_parameter("use_instance_custom", true)
	# Each piece's own colour (colour_roles) is its whole colour.
	_material.set_shader_parameter("body_colour", Color.WHITE)
	_instance = MultiMeshInstance3D.new()
	_instance.multimesh = _multimesh
	_instance.material_override = _material
	_instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_instance)
	_facing_direction = _facing.direction_from(self)
	for index: int in range(_pieces.size()):
		_multimesh.set_instance_color(index, _pieces[index].colour)
		_multimesh.set_instance_custom_data(index, Color(0.0, _pieces[index].noise_seed, 0.0, 0.0))
	show_at(-1)


## The swarm's pieces as begin() makes them: the same seeds always give the
## same pieces.
func make_pieces(palette: EffectPalette, variation_seed: int) -> Array[SwarmPiece]:
	# Plain-English implementation:
	# 1. Seed a generator with random_seed mixed with the variation seed.
	# 2. For each piece: its birth spread evenly over the stagger, a size, a
	#    colour from colour_roles, a spin and a noise seed.
	# 3. BURST: start near the middle at a random height and throw it along a
	#    random heading and elevation at a random speed, under gravity.
	#    GATHER: start on the ring at a random heading and height, and pull it
	#    in with the constant acceleration that brings it to the middle (at
	#    the swarm's lowest start height) just as its life ends.
	var generator: RandomNumberGenerator = RandomNumberGenerator.new()
	generator.seed = hash([random_seed, variation_seed])
	var pieces: Array[SwarmPiece] = []
	for index: int in range(piece_count):
		var piece: SwarmPiece = SwarmPiece.new()
		piece.birth_milliseconds = start_milliseconds + (stagger_milliseconds * index / maxi(piece_count - 1, 1) if piece_count > 1 else 0)
		piece.life_milliseconds = maxi(piece_life_milliseconds, 1)
		piece.size = generator.randf_range(size_minimum, size_maximum)
		piece.colour = palette.colour(colour_roles[generator.randi_range(0, colour_roles.size() - 1)]) if not colour_roles.is_empty() else palette.body
		piece.spin_radians = generator.randf_range(-PI, PI)
		piece.noise_seed = generator.randf_range(0.0, 50.0)
		var heading: float = deg_to_rad(heading_degrees + generator.randf_range(-0.5, 0.5) * spread_degrees)
		var outward: Vector3 = Vector3(cos(heading), 0.0, -sin(heading))
		var height: float = generator.randf_range(start_height_minimum, start_height_maximum)
		if motion == Motion.BURST:
			var elevation: float = deg_to_rad(generator.randf_range(elevation_minimum_degrees, elevation_maximum_degrees))
			var speed: float = generator.randf_range(speed_minimum, speed_maximum)
			piece.start_position = outward * generator.randf_range(0.0, start_radius) + Vector3.UP * height
			piece.velocity = (outward * cos(elevation) + Vector3.UP * sin(elevation)) * speed
			piece.acceleration = Vector3.DOWN * gravity
		else:
			var life_seconds: float = piece.life_milliseconds / 1000.0
			piece.start_position = outward * start_radius * generator.randf_range(0.8, 1.2) + Vector3.UP * height
			var target: Vector3 = Vector3.UP * start_height_minimum
			piece.acceleration = (target - piece.start_position) * (2.0 / (life_seconds * life_seconds))
		pieces.append(piece)
	return pieces


func show_at(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. For each piece: hidden (zero size) before its birth and after its
	#    life.
	# 2. Otherwise place it at its closed-form position, turned about the
	#    middle by the swirl. A piece that splats and has reached the table
	#    lies flat where it landed, spreading briefly, pointed the way it was
	#    going.
	# 3. An airborne piece faces the camera, pointed along its motion (and
	#    stretched by its speed) or at its own spin.
	# 4. Size it by its size curve; give it its erosion for its life, and
	#    mark a landed piece so it is drawn as a splat.
	# 5. Set the swarm's hand-drawn frame.
	for index: int in range(_pieces.size()):
		var piece: SwarmPiece = _pieces[index]
		var age_milliseconds: int = elapsed_milliseconds - piece.birth_milliseconds
		if age_milliseconds < 0 or age_milliseconds >= piece.life_milliseconds:
			_multimesh.set_instance_transform(index, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))
			continue
		var age_seconds: float = age_milliseconds / 1000.0
		var life: float = float(age_milliseconds) / piece.life_milliseconds
		var growth: float = piece.size * (1.0 if size_curve == null else size_curve.sample(life))
		var landing: float = piece.landing_seconds() if splats_on_landing else -1.0
		var swirl: Basis = Basis(Vector3.UP, deg_to_rad(swirl_degrees_per_second) * age_seconds)
		var transform_now: Transform3D
		var has_landed: bool = landing >= 0.0 and age_seconds >= landing
		if has_landed:
			var landed_at: Vector3 = swirl * piece.position_at(landing)
			landed_at.y = 0.012 + 0.0005 * (index % 8)
			var travel: Vector3 = piece.velocity_at(landing)
			travel.y = 0.0
			var spreading: float = 1.0 + 0.7 * clampf((age_seconds - landing) / 0.08, 0.0, 1.0)
			var flat: Basis = _facing.basis_facing(Vector3.UP, travel if travel.length() > 0.001 else Vector3.FORWARD)
			transform_now = Transform3D(flat * Basis.from_scale(Vector3(growth * spreading * 1.3, growth * spreading * 1.6, 1.0)), landed_at)
		else:
			var moving: Vector3 = swirl * piece.velocity_at(age_seconds)
			var up_hint: Vector3 = moving if follows_motion and moving.length() > 0.001 else Basis(_facing_direction, piece.spin_radians) * Vector3.UP
			var stretch: float = 1.0 + stretch_per_speed * moving.length()
			var standing: Basis = _facing.basis_facing(_facing_direction, up_hint)
			transform_now = Transform3D(standing * Basis.from_scale(Vector3(growth, growth * stretch, 1.0)), swirl * piece.position_at(age_seconds))
		_multimesh.set_instance_transform(index, transform_now)
		var erosion: float = 0.0 if erosion_curve == null else erosion_curve.sample(life)
		_multimesh.set_instance_custom_data(index, Color(erosion, piece.noise_seed, 1.0 if has_landed else 0.0, 0.0))
	_material.set_shader_parameter("boil_frame", float(_clock.boil_frame_at(maxi(elapsed_milliseconds, 0))))
	_material.set_shader_parameter("flow_offset", look.flow_offset_at(elapsed_milliseconds))


func end_milliseconds() -> int:
	# Plain-English implementation:
	# 1. The last piece's birth plus a piece's life.
	return start_milliseconds + stagger_milliseconds + piece_life_milliseconds


## Where piece `index` is at that time, for tests.
func piece_position_at(index: int, elapsed_milliseconds: int) -> Vector3:
	# Plain-English implementation:
	# 1. The piece's closed-form position at its age then, turned by the
	#    swirl.
	var piece: SwarmPiece = _pieces[index]
	var age_seconds: float = (elapsed_milliseconds - piece.birth_milliseconds) / 1000.0
	return Basis(Vector3.UP, deg_to_rad(swirl_degrees_per_second) * age_seconds) * piece.position_at(age_seconds)


## The transform piece `index` is drawn with now, for tests.
func piece_transform(index: int) -> Transform3D:
	# Plain-English implementation:
	# 1. Read it back from the MultiMesh.
	return _multimesh.get_instance_transform(index)
