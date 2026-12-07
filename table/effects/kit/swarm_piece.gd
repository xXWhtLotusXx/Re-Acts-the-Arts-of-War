class_name SwarmPiece
extends RefCounted

## One piece of a swarm (an ink drop, a scale, a spark): where it starts, how
## it is thrown, and how it looks. Its position is a closed-form function of
## its age, so any moment can be shown without stepping through the ones
## before it.

var birth_milliseconds: int = 0
var life_milliseconds: int = 1
var start_position: Vector3 = Vector3.ZERO
var velocity: Vector3 = Vector3.ZERO
## Gravity for a thrown piece, or the pull towards the middle for a gathering
## one.
var acceleration: Vector3 = Vector3.ZERO
var size: float = 0.1
var colour: Color = Color.WHITE
var spin_radians: float = 0.0
var noise_seed: float = 0.0


## Where the piece is `age_seconds` after its birth: start + velocity·t +
## ½·acceleration·t².
func position_at(age_seconds: float) -> Vector3:
	# Plain-English implementation:
	# 1. Return the closed-form ballistic position.
	return start_position + velocity * age_seconds + acceleration * (0.5 * age_seconds * age_seconds)


func velocity_at(age_seconds: float) -> Vector3:
	# Plain-English implementation:
	# 1. Return velocity + acceleration·t.
	return velocity + acceleration * age_seconds


## When a falling piece first reaches the table (height 0), in seconds after
## its birth, or -1 when it never does.
func landing_seconds() -> float:
	# Plain-English implementation:
	# 1. Solve start.y + velocity.y·t + ½·acceleration.y·t² = 0 for the first
	#    t after 0; with no downward pull, it never lands unless already
	#    falling straight down.
	var squared_term: float = 0.5 * acceleration.y
	var linear_term: float = velocity.y
	var constant_term: float = start_position.y
	if is_zero_approx(squared_term):
		return -constant_term / linear_term if linear_term < 0.0 else -1.0
	var discriminant: float = linear_term * linear_term - 4.0 * squared_term * constant_term
	if discriminant < 0.0:
		return -1.0
	var root: float = sqrt(discriminant)
	var first: float = (-linear_term - root) / (2.0 * squared_term)
	var second: float = (-linear_term + root) / (2.0 * squared_term)
	var earliest: float = INF
	for candidate: float in [first, second]:
		if candidate > 0.0 and candidate < earliest:
			earliest = candidate
	return earliest if earliest < INF else -1.0
