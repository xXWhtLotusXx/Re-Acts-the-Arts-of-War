class_name FlashLightLayer
extends EffectLayer

## A burst of real light at the impact: an OmniLight3D whose energy follows a
## curve, so the standees and mats around the effect light up with it.

@export var start_milliseconds: int = 0
@export var length_milliseconds: int = 300
@export var colour_role: EffectPalette.Role = EffectPalette.Role.IVORY
## Life (0 to 1) -> share of the peak energy.
@export var energy_curve: Curve
@export var peak_energy: float = 4.0
@export var light_range: float = 2.5
@export var height: float = 0.5

var _clock: EffectClock
var _light: OmniLight3D


func begin(palette: EffectPalette, _variation_seed: int) -> void:
	# Plain-English implementation:
	# 1. Make an unshadowed omni light of the role's colour and range, off.
	_clock = EffectClock.new(start_milliseconds, length_milliseconds)
	_light = OmniLight3D.new()
	_light.light_color = palette.colour(colour_role)
	_light.omni_range = light_range
	_light.shadow_enabled = false
	_light.light_energy = 0.0
	_light.position = Vector3(0.0, height, 0.0)
	add_child(_light)


func show_at(elapsed_milliseconds: int) -> void:
	# Plain-English implementation:
	# 1. Outside its time the light is off; inside, its energy is the peak
	#    times the curve at its life.
	var showing: bool = _clock.is_showing_at(elapsed_milliseconds)
	var share: float = 0.0
	if showing:
		share = 1.0 if energy_curve == null else energy_curve.sample(_clock.life_at(elapsed_milliseconds))
	_light.light_energy = peak_energy * maxf(share, 0.0)
	_light.visible = showing


func end_milliseconds() -> int:
	# Plain-English implementation:
	# 1. Its start plus its length.
	return start_milliseconds + length_milliseconds


## The light's energy now, for tests.
func energy() -> float:
	# Plain-English implementation:
	# 1. Return the light's current energy.
	return _light.light_energy
