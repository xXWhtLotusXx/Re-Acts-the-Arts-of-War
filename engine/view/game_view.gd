class_name GameView
extends RefCounted

## What one viewer (a player, or the shared table) is allowed to see of a match.
## Built only by GameState.view_for, so hidden information can't leak by accident:
## phones, the table screen and the computer opponent all read views, never
## GameState itself.

## The viewer value for the shared table screen.
const TABLE: int = -1

var viewer: int
## A GameState.to_dict() with hidden information removed.
var visible_state: Dictionary


## SHA-256 (hex) of var_to_bytes(visible_state); the non-interference tests compare these.
func fingerprint() -> String:
	# Plain-English implementation:
	# 1. Same as GameState.fingerprint, over visible_state.
	var hashing: HashingContext = HashingContext.new()
	hashing.start(HashingContext.HASH_SHA256)
	hashing.update(var_to_bytes(visible_state))
	return hashing.finish().hex_encode()
