class_name GeneralVisualEffect
extends RefCounted

## The visual effects every Artist shares, as opposed to each card effect's
## own.

enum Kind {
	DAMAGE_HIT,
	BLOCK_SHATTER,
	HIT_ON_EMPTY_ZONE,
	SUMMON_APPEAR,
	SUMMON_VANISH,
	MASTERPIECE_COMPLETED,
	ASCEND,
	DESCEND,
}
