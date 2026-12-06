class_name LeapEffect
extends PlayedVisualEffect

## A glowing trail leaping in an arc over a point and diving back down, like a
## fish breaking the water: the Dancer's jumps and her Dancing Fish.

@export var colour: Color = Color(1.0, 0.75, 0.2)
## How many glowing beads make up the trail.
@export var bead_count: int = 9
@export var arc_length: float = 1.6
@export var arc_height: float = 1.0
@export var bead_size: float = 0.09
## The leap's direction across the board, in degrees.
@export var angle_degrees: float = 20.0
@export var duration_milliseconds: int = 1000

var _beads: Array[MeshInstance3D] = []
var _materials: Array[StandardMaterial3D] = []
var _elapsed_milliseconds: int = 0


func start(_owner_player: int) -> int:
	# Plain-English implementation:
	# 1. Turn the effect to its angle and make bead_count glowing beads, each
	#    smaller than the one before (the head of the trail first).
	# 2. Show the first frame and return the duration.
	rotation.y = deg_to_rad(angle_degrees)
	for bead_index: int in range(bead_count):
		var sphere: SphereMesh = SphereMesh.new()
		var size: float = bead_size * (1.0 - 0.6 * bead_index / max(bead_count, 1))
		sphere.radius = size
		sphere.height = size * 2.0
		var material: StandardMaterial3D = StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		material.albedo_color = colour
		var bead: MeshInstance3D = MeshInstance3D.new()
		bead.mesh = sphere
		bead.material_override = material
		add_child(bead)
		_beads.append(bead)
		_materials.append(material)
	advance(0)
	return duration_milliseconds


func advance(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Move the clock on and work out how far through the effect it is.
	# 2. The trail's head runs along the arc over the first 80%; each bead
	#    follows a little behind the one before it.
	# 3. A bead not yet out of the water, or back in it, is hidden; the whole
	#    trail fades over the last 30%.
	_elapsed_milliseconds += elapsed_milliseconds
	var progress: float = clampf(float(_elapsed_milliseconds) / max(duration_milliseconds, 1), 0.0, 1.0)
	var fade: float = clampf((progress - 0.7) / 0.3, 0.0, 1.0)
	for bead_index: int in range(_beads.size()):
		var along: float = progress / 0.8 - 0.06 * bead_index
		var bead: MeshInstance3D = _beads[bead_index]
		bead.visible = along > 0.0 and along < 1.0
		var clamped: float = clampf(along, 0.0, 1.0)
		bead.position = Vector3(-arc_length * 0.5 + arc_length * clamped, arc_height * 4.0 * clamped * (1.0 - clamped) + 0.03, 0.0)
		_materials[bead_index].albedo_color.a = colour.a * (1.0 - fade)
