class_name DamageHit
extends RefCounted

## One hit of damage on one zone. Hit modifiers may prevent it or change it before
## it lands. Each hit is separate: a zone hit twice takes two hits (ruling R7).

var zone: Vector2i
var attacking_player: int
## "Unblockable" damage ignores Block tokens and similar (Storyteller, pull request 8).
var is_unblockable: bool
var is_prevented: bool
