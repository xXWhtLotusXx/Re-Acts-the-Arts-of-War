@abstract
class_name BoardDisplay
extends Node3D

## The 3D board: two playmats, each covering its owner's 5 × 3 half (the user,
## 2026-12-06: "each half shows its owner's mat", as at a real table), the
## zone grid on them, and the tokens and zone tiles lying in the zones.

## Lays `near_mat` under player 0's half and `far_mat` under player 1's,
## turned to face its player.
@abstract func show_mats(near_mat: Texture2D, far_mat: Texture2D) -> void

## The centre of a zone's surface, in the board's own space.
@abstract func zone_position(zone: Vector2i) -> Vector3

## Shows exactly these tokens lying in a zone (token id -> count); an empty
## dictionary clears the zone.
@abstract func show_zone_tokens(zone: Vector2i, tokens: Dictionary[StringName, int]) -> void

## Shows a zone tile, or clears it when `tile_id` is &"".
@abstract func show_zone_tile(zone: Vector2i, tile_id: StringName) -> void

## The tile a zone shows now (&"" for none), for settling on a view.
@abstract func zone_tile_shown(zone: Vector2i) -> StringName

## The tokens a zone shows now, for tests and for settling on a view.
@abstract func zone_tokens_shown(zone: Vector2i) -> Dictionary[StringName, int]
