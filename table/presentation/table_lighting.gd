class_name TableLighting
extends Node3D

## The room the table stands in: a dark wooden table top under the mats, a
## warm key light from behind the near player, and soft ambient light, so the
## art reads on a TV without glare. A soft bloom makes the effects' glowing
## parts glow; only colours brighter than white bloom, so the art and the mats
## don't.

const TABLE_TOP_COLOUR: Color = Color(0.16, 0.1, 0.07)
const TABLE_TOP_SIZE: Vector2 = Vector2(120.0, 90.0)
## Only colours brighter than this bloom: the effects' glow (drawn past 1), not
## the lit art and mats.
const BLOOM_THRESHOLD: float = 1.0


func _ready() -> void:
	# Plain-English implementation:
	# 1. Lay a large dark table top just under the mats.
	# 2. Add a directional key light angled down from behind the near edge,
	#    with soft shadows.
	# 3. Add an environment: a dark background, a grey-blue ambient light,
	#    and a soft bloom above HDR white, keeping the linear tonemapper.
	var plane: PlaneMesh = PlaneMesh.new()
	plane.size = TABLE_TOP_SIZE
	var table_material: StandardMaterial3D = StandardMaterial3D.new()
	table_material.albedo_color = TABLE_TOP_COLOUR
	table_material.roughness = 0.9
	var table_top: MeshInstance3D = MeshInstance3D.new()
	table_top.mesh = plane
	table_top.material_override = table_material
	table_top.position.y = -0.02
	add_child(table_top)

	var key_light: DirectionalLight3D = DirectionalLight3D.new()
	key_light.rotation_degrees = Vector3(-55.0, 20.0, 0.0)
	key_light.light_energy = 1.1
	key_light.light_color = Color(1.0, 0.96, 0.9)
	key_light.shadow_enabled = true
	add_child(key_light)

	var environment: Environment = Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.04, 0.04, 0.06)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.55, 0.58, 0.68)
	environment.ambient_light_energy = 0.7
	environment.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	environment.glow_enabled = true
	environment.glow_hdr_threshold = BLOOM_THRESHOLD
	environment.glow_intensity = 0.9
	environment.glow_strength = 1.1
	environment.glow_bloom = 0.0
	environment.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	var world: WorldEnvironment = WorldEnvironment.new()
	world.environment = environment
	add_child(world)
