@abstract
class_name EffectContext
extends RefCounted

## Everything a card effect may ask or do, in game terms. Card effects never touch
## GameState directly. Every action follows the rulebook's "resolve as much as you
## can" rule: an action that can't happen (moving off the board or into an occupied
## zone, summoning into an occupied zone, placing a token you don't have) does
## nothing and returns false, and the effect carries on.
##
## Choices return the recorded answer when there is one. When there isn't, the run
## stops: the question is raised, every later action does nothing, and choices
## return a stand-in value until the effect function returns. The resolution is
## then re-run from its start once the player answers.
##
## Rules every implementation keeps:
## - Everything that happened before the question stays: the re-run from the
##   recorded starting state reproduces it exactly. After the question, no action
##   changes the working state or records an event.
## - Reads after a stop (unit, units, board, zone_token_count) see the board as it
##   stood at the question. Effect code must not act on anything it reads after a
##   stop, because choices then return stand-ins; the run's remaining work only
##   happens in the next run, once the answer exists.
## - There is one question at a time: the first unanswered choice in run order,
##   whether the effect's own or a trigger's nested inside it.
## - Events are recorded in the order actions happen. A trigger's events come
##   right after the event that fired it, before the outer effect's next action.
##   A private part never changes an event's position.

## What summon_unit returns when the summon fails.
const SUMMON_FAILED: int = -1

# --- Who and what this resolution is about ---

## The player whose effect is resolving.
@abstract func controlling_player() -> int

## The unit whose Ability card is resolving, or EffectReference.NO_UNIT.
@abstract func source_unit_id() -> int

## The target zone chosen when this chain slot's cost was paid.
@abstract func chain_target_zone() -> Vector2i

## The direction chosen when this chain slot's cost was paid.
@abstract func chain_direction() -> Direction.Kind

# --- Reading the board (copies; changing them changes nothing) ---

@abstract func unit(unit_id: int) -> Unit

## Units on the board, ordered by unit id.
@abstract func units() -> Array[Unit]

## The unit standing in `zone`, or -1 when the zone is unoccupied.
@abstract func unit_in_zone(zone: Vector2i) -> int

@abstract func zone_token_count(zone: Vector2i, token: StringName) -> int

@abstract func board() -> Board

# --- Recording choices made while paying a cost ---

@abstract func set_chain_target_zone(zone: Vector2i) -> void

@abstract func set_chain_direction(direction: Direction.Kind) -> void

# --- Asking a player ---

## Asks `player` to pick one of `zones` (offered in the order given).
@abstract func choose_zone(player: int, zones: Array[Vector2i], prompt: String) -> Vector2i

@abstract func choose_unit(player: int, unit_ids: Array[int], prompt: String) -> int

## Offers all four directions, including blocked ones (deliberate failure is allowed).
@abstract func choose_direction(player: int, prompt: String) -> Direction.Kind

@abstract func choose_number(player: int, numbers: Array[int], prompt: String) -> int

@abstract func choose_yes_or_no(player: int, prompt: String) -> bool

## One round of an "any number" / "up to N" choice: returns the picked candidate,
## or an empty dictionary when the player says done.
@abstract func pick_one_or_done(player: int, candidates: Array[Dictionary], prompt: String) -> Dictionary

# --- Randomness ---

## A random integer in [0, limit), from the game's own seeded generator.
@abstract func random_integer_below(limit: int) -> int

# --- Acting on the game ---

@abstract func move_unit(unit_id: int, direction: Direction.Kind, spaces: int) -> bool

## Moves to the first empty zone in `direction`, skipping occupied zones (rulebook).
@abstract func jump_unit(unit_id: int, direction: Direction.Kind) -> bool

## Swapping counts as entering the new zone; riding tokens travel along (rulebook).
@abstract func swap_units(first_unit_id: int, second_unit_id: int) -> bool

@abstract func teleport_unit(unit_id: int, zone: Vector2i) -> bool

## Places a refreshed summon; not "entering" the zone (rulebook). Returns the new
## unit's id, or SUMMON_FAILED.
@abstract func summon_unit(owner_player: int, definition_id: StringName, zone: Vector2i) -> int

@abstract func remove_unit(unit_id: int) -> bool

## Deals one hit to each zone in order (zones off the board are skipped). Each
## hit is separate (ruling R7), but one call is one effect's damage: all its hits
## land before the game-end check and before the passives they trigger (R20).
## Hits meant to be simultaneous, such as a possible tie, belong in one call.
@abstract func damage_zones(zones: Array[Vector2i]) -> void

@abstract func add_tokens_to_unit(unit_id: int, token: StringName, count: int) -> bool

@abstract func remove_tokens_from_unit(unit_id: int, token: StringName, count: int) -> bool

@abstract func add_tokens_to_zone(zone: Vector2i, token: StringName, count: int) -> bool

@abstract func remove_tokens_from_zone(zone: Vector2i, token: StringName, count: int) -> bool

@abstract func place_zone_tile(zone: Vector2i, tile: StringName) -> bool

## Draws up to `count`; each draw at the hand limit fails; an empty deck loses
## the game unless the Artist has no deck (ruling R4).
@abstract func draw_cards(player: int, count: int) -> int

@abstract func discard_card(player: int, card_id: StringName) -> bool

@abstract func exhaust_unit(unit_id: int) -> bool

@abstract func refresh_unit(unit_id: int) -> bool

@abstract func progress_masterpiece(player: int) -> void

@abstract func end_turn() -> void
