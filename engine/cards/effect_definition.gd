class_name EffectDefinition
extends Resource

## One effect box printed on a card: its type, the printed cost and text, and
## the behaviour that carries it out. Static information only.

enum Type {
	INTENTION,
	REACTION,
	PASSIVE,
}

@export var type: Type
## "A", "B", or empty when the card has a single effect.
@export var label: String
@export_multiline var printed_cost: String
@export_multiline var printed_text: String
## The code that pays this effect's cost and resolves it. Embedded in the card's
## .tres; Godot creates it on load (decision: behaviour Resources).
@export var behaviour: CardEffect
