class_name SeededRandomNumberGenerator
extends RefCounted

## The only source of randomness in the engine (shuffles, coin flips, dice). Its
## whole position is two integers kept inside GameState, so saving, restoring and
## replaying a match reproduces every random result exactly. Uses the PCG32
## algorithm (https://www.pcg-random.org/), which is small and well specified.
##
## Integer handling: GDScript integers are signed 64-bit. Every operation masks to
## its width (64 bits for the state, 32 for outputs); right shifts mask first so
## they behave as logical (unsigned) shifts; 64-bit multiplication wraps, which
## matches the reference implementation's unsigned arithmetic once masked. The
## known-answer test (published reference output) proves this on every platform.

## The stream every match uses (the reference demo's sequence), so only the seed
## varies between matches.
const STREAM_SEQUENCE: int = 54
const MULTIPLIER: int = 6364136223846793005
const LOW_32_BITS: int = 0xFFFFFFFF
const TWO_TO_THE_32: int = 0x100000000

var generator_state: int
var stream_increment: int


static func from_seed(seed_value: int) -> SeededRandomNumberGenerator:
	# Plain-English implementation (the reference pcg32_srandom(seed, sequence)):
	# 1. Create a new generator with generator_state = 0 and
	#    stream_increment = (STREAM_SEQUENCE << 1) | 1 (PCG32 needs an odd increment).
	# 2. Advance once, add seed_value to generator_state (64-bit addition wraps),
	#    advance once more.
	# 3. Return it.
	# The reference pcg32_srandom(seed, sequence).
	var generator: SeededRandomNumberGenerator = SeededRandomNumberGenerator.new()
	generator.generator_state = 0
	generator.stream_increment = (STREAM_SEQUENCE << 1) | 1
	generator.next_unsigned_32()
	generator.generator_state += seed_value
	generator.next_unsigned_32()
	return generator


## Returns the next 32-bit unsigned value and advances the position.
func next_unsigned_32() -> int:
	# Plain-English implementation:
	# 1. Remember the old state; advance:
	#    state = old_state * MULTIPLIER + stream_increment (signed 64-bit
	#    arithmetic wraps, which matches the reference's unsigned arithmetic).
	# 2. Compute the output from the old state (PCG32 XSH RR):
	#    xorshifted = ((old_state >> 18) ^ old_state) >> 27, masked to 32 bits;
	#    rotation = old_state >> 59;
	#    result = rotate xorshifted right by rotation, masked to 32 bits.
	# 3. Every right shift of the 64-bit state goes through _logical_shift_right,
	#    because GDScript integers are signed.
	var old_state: int = generator_state
	generator_state = old_state * MULTIPLIER + stream_increment
	# PCG32 output function XSH RR, computed from the old state.
	var xorshifted: int = (_logical_shift_right(_logical_shift_right(old_state, 18) ^ old_state, 27)) & LOW_32_BITS
	var rotation: int = _logical_shift_right(old_state, 59)
	return ((xorshifted >> rotation) | (xorshifted << ((-rotation) & 31))) & LOW_32_BITS


## Returns an integer in [0, limit) without modulo bias.
func next_integer_below(limit: int) -> int:
	# Plain-English implementation:
	# 1. Assert limit is between 1 and 2^32.
	# 2. threshold = (2^32 - limit) % limit.
	# 3. Draw next_unsigned_32() until the value is >= threshold, then return
	#    value % limit (the standard unbiased bounded draw).
	assert(limit >= 1 and limit <= TWO_TO_THE_32, "A bounded draw needs a limit between 1 and 2^32.")
	var threshold: int = (TWO_TO_THE_32 - limit) % limit
	while true:
		var value: int = next_unsigned_32()
		if value >= threshold:
			return value % limit
	return 0  # Never reached; GDScript requires a return after the loop.


## Returns a shuffled copy of `values`; the input array is not changed.
func shuffled(values: Array) -> Array:
	# Plain-English implementation:
	# 1. Copy the array.
	# 2. Fisher-Yates from the last index down to 1: pick
	#    next_integer_below(index + 1) and swap the two positions.
	# 3. Return the copy.
	var result: Array = values.duplicate()
	# Fisher-Yates, from the last position down.
	for index: int in range(result.size() - 1, 0, -1):
		var other_index: int = next_integer_below(index + 1)
		var held_value: Variant = result[index]
		result[index] = result[other_index]
		result[other_index] = held_value
	return result


func to_dict() -> Dictionary:
	# Plain-English implementation:
	# 1. Return {"generator_state": generator_state, "stream_increment": stream_increment}
	#    with keys in sorted order.
	return {
		"generator_state": generator_state,
		"stream_increment": stream_increment,
	}


static func from_dict(data: Dictionary) -> SeededRandomNumberGenerator:
	# Plain-English implementation:
	# 1. Create a generator and copy both integers from `data`.
	# 2. A missing key stops with a script error rather than defaulting.
	var generator: SeededRandomNumberGenerator = SeededRandomNumberGenerator.new()
	generator.generator_state = data["generator_state"]
	generator.stream_increment = data["stream_increment"]
	return generator


## A right shift that fills with zeros, as for an unsigned 64-bit value.
func _logical_shift_right(value: int, places: int) -> int:
	# Plain-English implementation:
	# 1. Return the value unchanged when shifting by zero places.
	# 2. Otherwise shift right, then mask off the sign bits copied in from the left so
	#    the top `places` bits are zero.
	if places == 0:
		return value
	return (value >> places) & ((1 << (64 - places)) - 1)
