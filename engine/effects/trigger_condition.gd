@abstract
class_name TriggerCondition
extends Resource

## A passive ability that fires on an event (for example "when a unit enters this
## Mural" or "when a third Scale lands in a zone"). Triggered effects resolve
## immediately, pausing whatever was resolving (rulebook); the Turn Player's
## triggers go first, then in unit-id order.

## Whether `event` fires this passive for the Artist owned by `owner_player`.
@abstract func fires_on(event: GameEvent, state: GameState, owner_player: int) -> bool

## The behaviour to resolve when it fires.
@abstract func triggered_behaviour() -> CardEffect
