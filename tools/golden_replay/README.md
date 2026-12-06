# Golden replay

`tests/cards/golden/` records three scripted games of the Calligrapher against the Dancer with their real cards, one file per seed (`ScriptedCardGame.GOLDEN_SEEDS`). The answers come from `tests/cards/support/varied_scripted_answers.gd`, which rotates through every play on offer. No single game plays every card effect, so the seeds were chosen from 200 as the fewest whose games together play every playable effect box (a test checks that they still do). Each file holds the seed, the effect boxes played, the readable command log, and a SHA-256 over every step's fingerprint. `tests/cards/test_golden_replay.gd` plays each game again and fails if anything differs.

## What it is for

A golden replay is a fixed reference game. Any change to the engine or the cards that alters how a game plays out, even one no specific test was written for, changes a replay and fails the test. Later pull requests rely on it: the phone controller and online play need every machine to play a game identically, and the plan runs the same replays on an Android phone.

## Recording it again

Only when a change is meant to alter how those games play (a rules fix, a card fix, a new card in either Artist's data). Use the same Godot as the tests: set `GODOT_BIN` to the Godot 4.7.2 executable (on Windows, the `_console.exe`).

```
"$GODOT_BIN" --headless --path . --import
"$GODOT_BIN" --headless --path . --script res://tools/golden_replay/record_golden_replay.gd
powershell -ExecutionPolicy Bypass -File tools/run_tests.ps1
```

The import step builds Godot's class-name cache, which a fresh clone doesn't have yet. The tool plays all the games first and records nothing if any had an answer rejected or never finished; it then exits with code 1. If a change means the games no longer play every card, the coverage test fails: choose new seeds (try a range, keep the fewest that cover everything) and record again.

Then read the command logs' diff to check the games changed the way you meant, and say so in the commit message. A golden replay that changes without an intended reason is a bug.

The SHA-256 covers Godot's binary encoding of each saved state (`var_to_bytes`). So a Godot upgrade, or a change of a container's type (for example `Array` to `Array[Vector2i]` in an event's details), can change the hash while the readable log stays the same. Record again in that case too, and say why.
