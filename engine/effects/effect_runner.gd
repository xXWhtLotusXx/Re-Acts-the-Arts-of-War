@abstract
class_name EffectRunner
extends RefCounted

## Runs one resolution (paying a cost, resolving a chain slot, or resolving a
## trigger) from its record. Never changes the record or any state it is given.

@abstract func run(record: ResolutionRecord) -> ResolutionOutcome

## Whether the behaviour named by a PAYING_COST record could pay its cost from
## the record's starting state. Asks no questions and changes nothing.
@abstract func can_pay_cost(record: ResolutionRecord) -> bool
