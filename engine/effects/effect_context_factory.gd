@abstract
class_name EffectContextFactory
extends RefCounted

## Creates the EffectRunContext for one run of one resolution. Injected from the
## composition root so the runner never names a concrete context class.

## `working_state` is a private copy the context may change. `answers` are the
## recorded answers to replay in order.
@abstract func create_context(
		record: ResolutionRecord,
		working_state: GameState,
		answers: Array[int]) -> EffectRunContext
