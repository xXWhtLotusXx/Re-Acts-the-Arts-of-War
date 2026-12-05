class_name CardDefinition
extends Resource

## One card's static information. Action cards (name on the left) are drawn and
## discarded; Ability cards (name on the right) stay in front of their owner and
## can be used again whenever their cost can be paid (rulebook).

enum Kind {
	ACTION,
	ABILITY,
}

@export var id: StringName
@export var name: String
@export var kind: Kind
## Copies in the 30-card deck; 0 for Ability cards.
@export var copies: int
## The unit this Ability card belongs to (an Artist or Summon definition id), or
## empty for Ability cards that belong to no single unit.
@export var unit_definition_id: StringName
@export var effects: Array[EffectDefinition]
