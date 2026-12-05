@abstract
class_name EffectRunner
extends RefCounted

## Runs one resolution (paying a cost, resolving a chain slot, or resolving a
## trigger) from its record. Never changes the record or any state it is given.

@abstract func run(record: ResolutionRecord) -> ResolutionOutcome
