class_name Phase
extends RefCounted

## Where a match is in its turn. Start-of-turn effects resolve before the
## Masterpiece phase, the Turn Player's first (rulebook).
enum Kind {
	SETUP,
	START_OF_TURN,
	MASTERPIECE,
	DRAW,
	MAIN,
	END,
	GAME_OVER,
}
